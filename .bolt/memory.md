# Project memory

## Product intent & audience

- Enterprise web application for **Idallawa Agro Pvt Ltd** (farm/agribusiness), single-organization internal use, owner-operated, multi-device.
- Modules: Nursery, seasonal crops, labor payroll, financial accounting, AI assistant.
- Ongoing financial voucher & billing audit (read-only); owner requests work in scoped batches with approval gates. Each phase explicitly scoped; work must stop and await approval between phases.

## Brand personality & voice

- Professional, enterprise-grade but approachable; production-worthy (per `.bolt/prompt`).
- Audit/fix reports: precise, accounting-aware, with exact IDs/amounts/dates; always confirm scope boundaries and stop for owner approval before edits.
- Phase reports expected in a fixed format: files changed, exact logic, error-handling behavior, build result, confirmation no DB records modified.

## Visual design & UX direction

- Stack: Vite + React + JSX, Tailwind CSS, lucide-react icons; `@/` → `src/` alias (per `.bolt/prompt`).
- Patterns: tabbed modules (Finance, Crops, Nursery, Labor, Reports, Dashboard), DataTables, modal forms (ExpenseModal, LedgerModal, AttendanceModal, HarvestModal), Dashboard summary cards.
- Prefer reconciliation tables (finding → root cause → recommendation), validation feedback, confirm-before-save flows, subtotaled financial tables. Avoid cookie-cutter layouts.
- User-visible success/error feedback on sync ops ("Voucher synchronized" toast; multi-match warning naming the Vouchers tab; re-save to retry errors).

## Decisions, constraints & rationale

- **Read-only discipline** for audits: findings await owner approval before edits.
- Ledger has 8 entries (In 9,372,181.25; Out 125,000). Do NOT create opening-balance entries; `is_opening` flag proposal is labeling only.
- Funding entries write to `ledger_entries` only, never vouchers/expenses (LedgerModal creates a voucher — don't reuse for funding). New `LedgerKind` `'Owner Funding'` distinct from `'Owner Equity Return'`.
- Repayments = `direction='Out'` ledger entries; must not reduce revenue/P&L; `ledgerBalance()` nets In/Out.
- Multi-device via Supabase; `loadAllData()` refreshes. Store `save` uses idempotent upserts; failures surface in toasts.
- **Expense ↔ voucher link** is by reference string (`LABOR-{attendanceId}` for attendance; overhead uses the expense's Reference field; manual crop expenses fall back to `f.description`), not stable IDs; blank references matched via date+worker+amount+crop fallback.
- **Phase 1 (done)**: editing a crop expense updates its linked voucher in place; sync only on unique reference match; idempotent; voucher IDs/numbers preserved.
- **Phase 2 (done)**: overhead `ExpenseModal.doSave()` in `src/modules/Finance.tsx` now edit-syncs its linked Payment voucher (match by original Reference field, exactly-one-match rule, update in place preserving ID/number, sync date/amount/description/reference). No auto-create on edit; multi-match → warning, nothing modified; DB failure → error toast with re-save-to-retry; new-expense creation behavior unchanged. Build passed. Sensitive in-scope items (crops, payroll, attendance, ledger, P&L, funding, dev costs, schema) untouched.
- **Historical protection (owner-mandated)**: never touch the 4 Sept 17 records (PV-2026-036–039 + their expenses, blank references) or the 6 reconciled October vouchers (PV-077/078/079/081/084/085 — all verified 1:1 with attendance); no bulk backfill, no migrations.
- **Voucher numbering flaw**: `nextVoucherNo()` in `src/lib/store.tsx` uses `vouchers.length + 1`; deletions re-issue numbers → 35 duplicate numbers (259 vouchers, 220 distinct). Cosmetic only — no duplicate transactions. No unique constraint on `vouchers.voucher_no`.
- **Audit findings (awaiting owner decision)**:
  - Confirmed duplicate pair: attendance `at_mvosig0d0ph4p` (2026-10-24, MAHINDA) produced expenses `ce_mvxqnrn5iq3rg`/`ce_mvxr5xlvf8ppo` and vouchers PV-2026-194/PV-2026-202 — LKR 3,000 double-counted in P&L. Likely half-failed attendance delete-recreate.
  - PV-2026-012 vs PV-2026-030 (both LKR 523,791.25, "Agri Inpurt by shop lone"): PV-012 matches ledger entry `le_mt86ph5vkvkdk`; PV-030 has no ledger twin → likely same liability vouched twice. Owner to confirm.
  - 10 manual crop expenses lack vouchers (4 are the protected Sept 17 group; 6 genuine gaps).
  - All 3 overhead expenses lack vouchers (`ex_mv4yg3z5ynqsx`, `ex_mw7lqf94mhq05`, `ex_mwhlb6zf0n0r5`); PV-2026-241 is a possible match for the last. Root cause was overhead `doSave()` creating voucher only at creation — fixed for future edits by Phase 2; existing gaps still need owner-decided backfill.
  - Deleting an expense still orphans its voucher; attendance sync (AttendanceModal delete-recreate with silent `.catch`) not yet fixed.
  - Label mismatch: ledger entry "Land Purchase Contribution" vouched as "Owner Equity Return" (PV-2026-033).
- **Phased plan**: Phase 1 ✅, Phase 2 ✅ (overhead edit-sync). Remaining: Phase 3 = AttendanceModal targeted upserts (fix root cause before cleaning); Phase 4 = max/sequence-based `nextVoucherNo()` + unique constraint (no renumbering of existing); Phase 5 = owner-decided cleanup (MAHINDA pair, PV-2026-030, backfill 6 missing vouchers + 3 overhead voucher gaps). Phase 3 before 5.

## Open questions & assumptions

- Classification of custom-kind entries ("best seeds co pvt ltd" LKR 500,000; "Assets ddisposal account" LKR 6,000).
- "Owner Equity Return": recast as "Owner Funding" (liability) or "Owner Capital" (equity)?
- Do Bank Loan repayments exist beyond the LKR 125,000 Patola settlement (PV-2026-213)? Can repayments come from manual cash entries?
- Should the 8 historical ledger entries be tagged `is_opening`?
- Is PV-2026-030 a second real purchase or re-vouching of the 523,791.25 shop-credit liability?
- Which MAHINDA duplicate pair member to remove (owner decision).
- Excel import for funding via existing `src/lib/import.ts` — assumed feasible, not implemented.
- Phase 2 runtime click-through testing still pending in-app confirmation. Awaiting owner approval to start Phase 3 (attendance sync) and subsequent phases.