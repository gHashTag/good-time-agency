-- Corrected Test 9: Single payout exceeds fresh accrual total
-- Apply migrations 086+087 as before (simplified for this test)

-- Connect to test_audit_fresh
\c test_audit_fresh;

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Simplified migration setup for this test only
CREATE TABLE employees (
    id               VARCHAR(36) PRIMARY KEY DEFAULT gen_random_uuid(),
    telegram_id      BIGINT NOT NULL,
    first_name       TEXT NOT NULL,
    last_name        TEXT,
    role             VARCHAR(100) NOT NULL DEFAULT 'staff',
    hourly_rate       INTEGER NOT NULL,
    sales_percent     INTEGER NOT NULL DEFAULT 0,
    percent_basis     VARCHAR(20) NOT NULL DEFAULT 'revenue'
);

CREATE TABLE payroll_accruals (
    id               VARCHAR(36) PRIMARY KEY DEFAULT gen_random_uuid(),
    employee_id      VARCHAR(36) NOT NULL REFERENCES employees(id) ON DELETE CASCADE,
    period           VARCHAR(20) NOT NULL,
    base_amount      INTEGER NOT NULL,
    percent_amount   INTEGER NOT NULL DEFAULT 0,
    total            INTEGER NOT NULL,
    currency         CHAR(3) NOT NULL DEFAULT 'THB',
    calculated_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE payroll_payouts (
    id               VARCHAR(36) PRIMARY KEY DEFAULT gen_random_uuid(),
    accrual_id       VARCHAR(36) NOT NULL REFERENCES payroll_accruals(id) ON DELETE RESTRICT,
    amount           INTEGER NOT NULL,
    currency         CHAR(3) NOT NULL DEFAULT 'THB',
    paid_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    method           VARCHAR(50) NOT NULL DEFAULT 'bank_transfer',
    notes            TEXT
);

CREATE TABLE change_log (
    id               VARCHAR(36) PRIMARY KEY DEFAULT gen_random_uuid(),
    table_name       VARCHAR(100) NOT NULL,
    record_id        VARCHAR(36) NOT NULL,
    new_values       JSONB,
    changed_by       VARCHAR(36),
    changed_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Basic audit function
CREATE OR REPLACE FUNCTION log_audit_changes()
RETURNS trigger AS $$
BEGIN
    IF current_setting('app.user_id', true) IS NULL OR
       current_setting('app.user_id', true) = '' THEN
        RAISE EXCEPTION 'app.user_id is not set: cannot audit % write without author', TG_TABLE_NAME;
    END IF;
    INSERT INTO change_log (table_name, record_id, new_values, changed_by, changed_at)
    VALUES (
        TG_TABLE_NAME,
        COALESCE(NEW.id, OLD.id),
        to_jsonb(NEW),
        current_setting('app.user_id', true),
        NOW()
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_log_payroll_accruals_changes
    AFTER INSERT OR UPDATE OR DELETE ON payroll_accruals
    FOR EACH ROW EXECUTE FUNCTION log_audit_changes();

CREATE TRIGGER trg_log_payroll_payouts_changes
    AFTER INSERT OR UPDATE OR DELETE ON payroll_payouts
    FOR EACH ROW EXECUTE FUNCTION log_audit_changes();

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

CREATE TRIGGER trg_enforce_payout_within_accrual
    BEFORE INSERT OR UPDATE ON payroll_payouts
    FOR EACH ROW EXECUTE FUNCTION enforce_payout_within_accrual();

-- Set up test data
BEGIN;
SET LOCAL app.user_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
INSERT INTO employees (id, telegram_id, first_name, last_name, role, hourly_rate)
VALUES ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 111, 'Emp', 'One', 'staff', 50000);

SET LOCAL app.user_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
INSERT INTO payroll_accruals (id, employee_id, period, base_amount, percent_amount, total)
VALUES ('fresh-accrual-001', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '2026-12', 100000, 10000, 110000);
COMMIT;

\echo === Corrected Test 9: Single payout (120000) exceeds fresh accrual total (110000) ===
BEGIN;
SET LOCAL app.user_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
INSERT INTO payroll_payouts (id, accrual_id, amount, currency)
VALUES ('fresh-payout-001', 'fresh-accrual-001', 120000, 'THB');
COMMIT;

-- Check change_log
\echo === Change_log for Corrected Test 9 ===
SELECT table_name, record_id, changed_by, changed_at FROM change_log ORDER BY changed_at;

\c postgres;
DROP DATABASE test_audit_fresh;