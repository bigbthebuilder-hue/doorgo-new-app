# DG-02 production release — 2026-12-10

Approved production baseline: c25fa90f145a3629a7885a1c8b9601f42f7dd6d1.
Approved feature commit: 96c8871412e88681fa725bde18378bf3ce0f0fa1.
Hosted acceptance checkpoint: 455e1a68830425f44181db005024942983baf71c (protected Preview overlay; do not merge its infrastructure into main).

Owner manual acceptance: first independent browser session saved SO 12346; second attempted 12345 and received a stale-revision warning; both reloaded at 12346. Practical concurrent-session protection accepted. Exact simultaneous database lock contention remains unverified.

The only application change is four safe Save error mappings. Reviewed migration adds a private renumber trigger and narrow unchanged-schedule guards in existing synchronization routines. Existing writer/revision/permissions/price contracts remain authoritative. Backorder portion restrictions do not count production allocations; no DG-01/DG-03 work is included.

Release sequence: verify Commercial Apps baseline and rollback definitions, apply the exact tested migration there, verify unchanged rows/security/price protection, publish only the feature plus release documentation to main, verify Ready/Production/Current and read-only smoke checks. No actual Vectis or Crown Isle job changes are authorized.

Rollback: retained Personal Apps package at accepted checkpoint; captured production-specific package in supabase/rollback/20261208000000_dg02_production_rollback.sql. Do not execute without reviewed targeting and rollback authorization. Application rollback may retain DG-02 database compatibility. Permanent selling-price protection must never be removed by application or DG-02 rollback.

Hosted outcome is recorded below after production verification.
