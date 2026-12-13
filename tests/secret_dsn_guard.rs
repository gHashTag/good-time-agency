//! Credential guard: no password-bearing DSN on a public host, no `sk-` token.
//!
//! The scan lives in `scripts/check_secret_dsn.py` so it can also run without
//! cargo (`make check-secrets`). Keeping the rule in one place avoids the
//! test and the local check drifting apart.

use std::process::Command;

#[test]
fn no_literal_dsn_password_or_sk_token() {
    let script = concat!(env!("CARGO_MANIFEST_DIR"), "/scripts/check_secret_dsn.py");
    let output = Command::new("python3")
        .arg(script)
        .current_dir(env!("CARGO_MANIFEST_DIR"))
        .output()
        .expect("python3 is required to run the credential guard");
    assert!(
        output.status.success(),
        "credential guard failed:\n{}{}",
        String::from_utf8_lossy(&output.stdout),
        String::from_utf8_lossy(&output.stderr)
    );
}
