-- Test script for migration 087 accounting audit and guards
-- Tests all three failure scenarios plus positive cases

-- Connect to test database
\c test_audit_full;

-- Apply migrations
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Apply migration 086 from commit 55e6ed1
-- (Include full migration file here for reproduction)
CREATE TABLE IF NOT EXISTS employees (
    id               VARCHAR(36) PRIMARY KEY DEFAULT gen_random_uuid(),
    telegram_id      BIGINT NOT NULL,
    first_name       TEXT NOT NULL,
    last_name        TEXT,
    role             VARCHAR(100) NOT NULL DEFAULT 'staff',
    hourly_rate       INTEGER NOT NULL,
    sales_percent     INTEGER NOT NULL DEFAULT 0,
    percent_basis     VARCHAR(20) NOT NULL DEFAULT 'revenue',
    is_active        BOOLEAN NOT NULL DEFAULT TRUE,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Add approved_by column (from 55e6ed1 commit)
ALTER TABLE employees ADD COLUMN IF NOT EXISTS approved_by VARCHAR(36);

CREATE TABLE IF NOT EXISTS shifts (
    id               VARCHAR(36) PRIMARY KEY DEFAULT gen_random_uuid(),
    employee_id      VARCHAR(36) NOT NULL REFERENCES employees(id) ON DELETE CASCADE,
    started_at       TIMESTAMPTZ NOT NULL,
    ended_at         TIMESTAMPTZ,
    hours            INTEGER NOT NULL,
    recorded_by      VARCHAR(36) NOT NULL REFERENCES employees(id) ON DELETE RESTRICT,
    status           VARCHAR(30) NOT NULL DEFAULT 'open'
        CHECK (status IN ('open', 'closed', 'pending_review')),
    approved_by      VARCHAR(36), -- Added in 55e6ed1
    created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS expenses (
    id               VARCHAR(36) PRIMARY KEY DEFAULT gen_random_uuid(),
    category         VARCHAR(100) NOT NULL,
    amount           INTEGER NOT NULL,
    currency         CHAR(3) NOT NULL DEFAULT 'THB',
    employee_id      VARCHAR(36) REFERENCES employees(id) ON DELETE SET NULL,
    receipt_url      TEXT,
    notes            TEXT,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS payroll_accruals (
    id               VARCHAR(36) PRIMARY KEY DEFAULT gen_random_uuid(),
    employee_id      VARCHAR(36) NOT NULL REFERENCES employees(id) ON DELETE CASCADE,
    period           VARCHAR(20) NOT NULL,
    base_amount      INTEGER NOT NULL,
    percent_amount   INTEGER NOT NULL DEFAULT 0,
    total            INTEGER NOT NULL,
    currency         CHAR(3) NOT NULL DEFAULT 'THB',
    calculated_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS payroll_payouts (
    id               VARCHAR(36) PRIMARY KEY DEFAULT gen_random_uuid(),
    accrual_id       VARCHAR(36) NOT NULL REFERENCES payroll_accruals(id) ON DELETE RESTRICT,
    amount           INTEGER NOT NULL,
    currency         CHAR(3) NOT NULL DEFAULT 'THB',
    paid_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    method           VARCHAR(50) NOT NULL DEFAULT 'bank_transfer',
    notes            TEXT
);

CREATE TABLE IF NOT EXISTS change_log (
    id               VARCHAR(36) PRIMARY KEY DEFAULT gen_random_uuid(),
    table_name       VARCHAR(100) NOT NULL,
    record_id        VARCHAR(36) NOT NULL,
    old_values       JSONB,
    new_values       JSONB NOT NULL,
    changed_by       VARCHAR(36) REFERENCES employees(id) ON DELETE SET NULL,
    changed_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Apply migration 087 from commit 42f3733
-- Audit trigger
CREATE OR REPLACE FUNCTION log_audit_changes()
RETURNS trigger AS $$
BEGIN
    IF current_setting('app.user_id', true) IS NULL OR
       current_setting('app.user_id', true) = '' THEN
        RAISE EXCEPTION 'app.user_id is not set: cannot audit % write without author', TG_TABLE_NAME;
    END IF;
    INSERT INTO change_log (table_name, record_id, old_values, new_values, changed_by, changed_at)
    VALUES (
        TG_TABLE_NAME,
        COALESCE(NEW.id, OLD.id),
        CASE WHEN TG_OP IN ('UPDATE', 'DELETE') THEN to_jsonb(OLD) ELSE '{}'::jsonb END,
        CASE WHEN TG_OP IN ('INSERT', 'UPDATE') THEN to_jsonb(NEW) ELSE '{}'::jsonb END,
        current_setting('app.user_id', true),
        NOW()
    );
    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_log_shifts_changes
    AFTER INSERT OR UPDATE OR DELETE ON shifts
    FOR EACH ROW EXECUTE FUNCTION log_audit_changes();

CREATE TRIGGER trg_log_expenses_changes
    AFTER INSERT OR UPDATE OR DELETE ON expenses
    FOR EACH ROW EXECUTE FUNCTION log_audit_changes();

CREATE TRIGGER trg_log_payroll_accruals_changes
    AFTER INSERT OR UPDATE OR DELETE ON payroll_accruals
    FOR EACH ROW EXECUTE FUNCTION log_audit_changes();

CREATE TRIGGER trg_log_payroll_payouts_changes
    AFTER INSERT OR UPDATE OR DELETE ON payroll_payouts
    FOR EACH ROW EXECUTE FUNCTION log_audit_changes();

CREATE OR REPLACE FUNCTION log_employees_changes()
RETURNS trigger AS $$
BEGIN
    IF current_setting('app.user_id', true) IS NULL OR
       current_setting('app.user_id', true) = '' THEN
        RAISE EXCEPTION 'app.user_id is not set: cannot audit employees write without author';
    END IF;
    INSERT INTO change_log (table_name, record_id, old_values, new_values, changed_by, changed_at)
    VALUES (
        'employees',
        COALESCE(NEW.id, OLD.id),
        CASE WHEN TG_OP IN ('UPDATE', 'DELETE') THEN to_jsonb(OLD) ELSE '{}'::jsonb END,
        CASE WHEN TG_OP IN ('INSERT', 'UPDATE') THEN to_jsonb(NEW) ELSE '{}'::jsonb END,
        current_setting('app.user_id', true),
        NOW()
    );
    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Self-approval check
ALTER TABLE shifts
    DROP CONSTRAINT IF EXISTS shifts_no_self_approval,
    ADD CONSTRAINT shifts_no_self_approval
        CHECK (approved_by IS NULL OR approved_by <> employee_id);

-- Payout guard
CREATE OR REPLACE FUNCTION enforce_payout_within_accrual()
RETURNS trigger AS $$
DECLARE
    v_total     INTEGER;
    v_paid      INTEGER;
BEGIN
    SELECT total INTO v_total FROM payroll_accruals WHERE id = NEW.accrual_id;
    IF v_total IS NULL THEN
        RAISE EXCEPTION 'Accrual % not found', NEW.accrual_id;
    END IF;

    SELECT COALESCE(SUM(amount), 0) INTO v_paid
    FROM payroll_payouts
    WHERE accrual_id = NEW.accrual_id
      AND id IS DISTINCT FROM NEW.id;

    IF NEW.amount > v_total - v_paid THEN
        RAISE EXCEPTION 'Payout % for accrual % would exceed total: already paid %, new %, total %, paid + new = %',
            NEW.id, NEW.accrual_id, v_paid, NEW.amount, v_total, v_paid + NEW.amount;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_enforce_payout_within_accrual ON payroll_payouts;
CREATE TRIGGER trg_enforce_payout_within_accrual
    BEFORE INSERT OR UPDATE ON payroll_payouts
    FOR EACH ROW EXECUTE FUNCTION enforce_payout_within_accrual();

-- Remove FK constraint temporarily to insert test data
ALTER TABLE change_log DROP CONSTRAINT change_log_changed_by_fkey;

-- Test data setup
-- Test 0: Positive case - insert employees with proper app.user_id
BEGIN;
SET LOCAL app.user_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
INSERT INTO employees (id, telegram_id, first_name, last_name, role, hourly_rate, sales_percent, percent_basis)
VALUES 
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 111, 'Emp', 'One', 'staff', 50000, 10, 'revenue'),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 222, 'Emp', 'Two', 'admin', 60000, 15, 'revenue');
COMMIT;

-- Reset FK constraint
ALTER TABLE change_log ADD CONSTRAINT change_log_changed_by_fkey FOREIGN KEY (changed_by) REFERENCES employees(id) ON DELETE SET NULL;

-- Test 1: NEGATIVE - Insert shift without app.user_id
-- Expected: RAISE EXCEPTION + ROLLBACK
-- Should show: app.user_id is not set: cannot audit shifts write without author
\echo === Test 1: Insert shift without app.user_id (expected: ROLLBACK) ===
BEGIN;
INSERT INTO shifts (id, employee_id, started_at, hours, recorded_by, status)
VALUES ('cccccccc-cccc-cccc-cccc-cccccccccccc', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', NOW(), 8, 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'open');
COMMIT;

-- Test 2: POSITIVE - Insert shift with proper app.user_id (no self-approval yet)
\echo === Test 2: Insert shift with proper app.user_id (expected: SUCCESS) ===
BEGIN;
SET LOCAL app.user_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
INSERT INTO shifts (id, employee_id, started_at, hours, recorded_by, status)
VALUES ('dddddddd-dddd-dddd-dddd-dddddddddddd', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', NOW(), 8, 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'open');
COMMIT;

-- Verify change_log was updated
\echo === Change_log after Test 2 ===
SELECT table_name, record_id, changed_by, changed_at FROM change_log WHERE table_name = 'shifts';

-- Test 3: NEGATIVE - Self-approval of shift
-- Expected: CHECK violation + ROLLBACK
-- Should show: new row for relation "shifts" violates check constraint "shifts_no_self_approval"
\echo === Test 3: Self-approval of shift (expected: CHECK violation + ROLLBACK) ===
BEGIN;
SET LOCAL app.user_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
INSERT INTO shifts (id, employee_id, started_at, hours, recorded_by, status, approved_by)
VALUES ('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', NOW(), 8, 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'closed', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
COMMIT;

-- Test 4: POSITIVE - Admin approval of another's shift
\echo === Test 4: Admin approval of another's shift (expected: SUCCESS) ===
BEGIN;
SET LOCAL app.user_id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';
UPDATE shifts SET status = 'closed', approved_by = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb' WHERE id = 'dddddddd-dddd-dddd-dddd-dddddddddddd';
COMMIT;

-- Verify change_log was updated
\echo === Change_log after Test 4 ===
SELECT table_name, record_id, changed_by, changed_at FROM change_log WHERE table_name = 'shifts';

-- Test 5: POSITIVE - Create payroll accrual
\echo === Test 5: Create payroll accrual (expected: SUCCESS) ===
BEGIN;
SET LOCAL app.user_id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';
INSERT INTO payroll_accruals (id, employee_id, period, base_amount, percent_amount, total, currency)
VALUES ('ffffffff-ffff-ffff-ffff-ffffffffffff', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '2026-12', 100000, 10000, 110000, 'THB');
COMMIT;

-- Test 6: POSITIVE - Create first payout within limit
\echo === Test 6: First payout within limit (expected: SUCCESS) ===
BEGIN;
SET LOCAL app.user_id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';
INSERT INTO payroll_payouts (id, accrual_id, amount, currency, method)
VALUES ('gggggggg-gggg-gggg-gggg-gggggggggggg', 'ffffffff-ffff-ffff-ffff-ffffffffffff', 50000, 'THB', 'bank_transfer');
COMMIT;

-- Test 7: POSITIVE - Create second payout within limit
\echo === Test 7: Second payout within limit (expected: SUCCESS) ===
BEGIN;
SET LOCAL app.user_id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';
INSERT INTO payroll_payouts (id, accrual_id, amount, currency, method)
VALUES ('hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhhh', 'ffffffff-ffff-ffff-ffff-ffffffffffff', 60000, 'THB', 'bank_transfer');
COMMIT;

-- Verify change_log was updated
\echo === Change_log after Test 5-7 ===
SELECT table_name, record_id, changed_by, changed_at FROM change_log WHERE table_name IN ('payroll_accruals', 'payroll_payouts');

-- Test 8: NEGATIVE - Cumulative payout exceeds total
-- Expected: Payout would exceed total error
-- Should show: already paid 110000, new 1, total 110000, paid + new = 110001
\echo === Test 8: Cumulative payout exceeds total (expected: RAISE + ROLLBACK) ===
BEGIN;
SET LOCAL app.user_id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';
INSERT INTO payroll_payouts (id, accrual_id, amount, currency, method)
VALUES ('iiiiiiii-iiii-iiii-iiii-iiiiiiiiiiii', 'ffffffff-ffff-ffff-ffff-ffffffffffff', 1, 'THB', 'bank_transfer');
COMMIT;

-- Test 9: NEGATIVE - Single payout exceeds total
\echo === Test 9: Single payout exceeds total (expected: RAISE + ROLLBACK) ===
BEGIN;
SET LOCAL app.user_id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';
INSERT INTO payroll_payouts (id, accrual_id, amount, currency, method)
VALUES ('jjjjjjjj-jjjj-jjjj-jjjj-jjjjjjjjjjjj', 'ffffffff-ffff-ffff-ffff-ffffffffffff', 110001, 'THB', 'bank_transfer');
COMMIT;

-- Final summary: Verify all change_log entries
\echo === Final Summary: All change_log entries ===
SELECT table_name, record_id, changed_by, changed_at FROM change_log ORDER BY changed_at;

-- Cleanup - drop test database
\c postgres;
DROP DATABASE test_audit_full;