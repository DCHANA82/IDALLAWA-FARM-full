# Project memory

## Product intent & audience

- Enterprise web application for **Idallawa Agro Pvt Ltd** (a farm/agribusiness), single-organization internal use, owner-operated, multi-device.
- Modules: Nursery, seasonal crops, labor payroll, financial accounting, AI assistant.
- Ongoing B2 series: data-integrity fixes phased (Phase 1 done; attendance sync and B3/B4 explicitly deferred pending owner go-ahead).

## Brand personality & voice

- Professional, enterprise-grade but approachable; production-worthy (per `.bolt/prompt`).
- Audit/fix reports: precise, accounting-aware; always confirm scope boundaries and stop for owner approval before further changes.

## Visual design & UX direction

- Stack: Vite + React + JSX, Tailwind CSS, lucide-react icons; `@/` → `src/` alias (per `.bolt/prompt`).
- Patterns: tabbed modules (Finance, Crops, Nursery, Labor, Reports, Dashboard), DataTables, modal forms (ExpenseModal, LedgerModal, AttendanceModal, HarvestModal), Dashboard summary cards; upcoming Finance Funding tab (monthly + bulk entry, subtotals/confirm, funding summary cards), repayment allocation in HarvestModal.
- Prefer clear financial tables with subtotals, validation feedback, confirm-before-save flows, reconciliation tables (root cause → recommendation → test cases). Avoid cookie-cutter layouts.
- User-visible success/error feedback on sync operations ("Voucher synchronized" toast; explicit error prompting re-save to retry).

## Decisions, constraints & rationale

- **Read-only discipline** for audits: findings await owner approval before edits.
- Ledger has 7 historical entries (Shop Credit ~LKR 640,210; Owner Equity Return ~LKR 2,702,180; Bank Loan LKR 5,000,000). Do NOT create opening-balance entries; proposed `is_opening` flag is labeling only.
- Funding entries write to `ledger_entries` only, never vouchers/expenses (LedgerModal creates a voucher — don't reuse for funding). New `LedgerKind` `'Owner Funding'` distinct from `'Owner Equity Return'`.
- Repayments = `direction='Out'` ledger entries; must not reduce revenue/P&L; `ledgerBalance()` handles In/Out netting.
- Multi-device consistency via Supabase; `loadAllData()` refreshes on load. Store `save` toasts failures and uses idempotent upserts (safe retries).
- **Expense ↔ voucher relationship**: linked by reference strings (`LABOR-{attendanceId}` or `f.description` on manual expenses), not stable IDs; expenses may have blank references — match on date + worker + amount + crop as fallback.
- **B2 Phase 1 (implemented)**: in `Crops.tsx` `ExpenseModal.doSave()`, editing an expense now updates its linked voucher in place (date, amount, category/crop description, reference). Sync runs only when exactly one voucher matches the reference; ambiguous matches left untouched. Failed voucher sync shows visible error; retry via re-save creates no duplicates (idempotent upsert). Voucher IDs/numbers preserved. No migration needed.
- **Historical protection (owner-mandated)**: never touch the 4 Sept 17, 2026 records (PV-2026-036–039, blank references), the 6 reconciled October vouchers (PV-077/078/079/081/084/085); no bulk backfill of blank references; no historical migrations.
- Remaining known gaps: deleting an expense still orphans its voucher; attendance sync (AttendanceModal delete-recreate with silent `.catch`) not yet fixed — original cause of orphaned vouchers (~10 historical failures; true unreconciled LKR 18,000).
- Pending approvals: attendance sync fix; backfill 4 blank Sept references; recast 4 Sept "seed paddy preparation" expenses from plot `මායිවෙල පලුගොල්ල නඹඩවෙල` to බිත්තර වී වගාව 2026.

## Open questions & assumptions

- Classification of 3 custom-kind entries ("Agri Inpurt by shop lone" LKR 523,791.25; "best seeds co pvt ltd" LKR 500,000; "Assets ddisposal account" LKR 6,000).
- "Owner Equity Return": recast as "Owner Funding" (liability) or "Owner Capital" (equity)?
- Do Bank Loan repayments exist, or still zero? Can repayments come from manual cash entries, not only harvest/sales?
- Should the 7 historical entries be tagged `is_opening`?
- Excel import for funding via existing `src/lib/import.ts` pattern — assumed feasible, not implemented.
- Awaiting owner go-ahead for Phase 2 (Labor Attendance synchronization) and subsequent B3/B4 phases.
- Phase 1 logic verified by code re-read only; runtime click-through testing of expense-edit sync still pending owner confirmation in-app.