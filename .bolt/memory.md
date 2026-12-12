# Project memory

## Product intent & audience

- Enterprise web application for **Idallawa Agro Pvt Ltd** (a farm/agribusiness).
- Single-organization internal use; owner-operated, possibly accessed from multiple authorized devices.
- Modules: Nursery management, seasonal crop tracking, labor payroll, financial accounting, AI assistant.
- Ongoing focus: read-only data-integrity audits before any owner-approved corrections.

## Brand personality & voice

- Professional, enterprise-grade but approachable. Production-worthy and polished (per `.bolt/prompt`).
- Audit reports: concise, accounting-aware, precise; always flag ambiguity and stop for owner approval before changes.

## Visual design & UX direction

- Stack: **Vite + React + JSX**, **Tailwind CSS**, **lucide-react** icons; no extra UI packages (per `.bolt/prompt`). Alias `@/` → `src/`.
- UI patterns: tabbed module sections (Finance, Crops, Nursery, Labor, Reports, Dashboard), DataTable lists, modal forms (ExpenseModal, LedgerModal, AttendanceModal, HarvestModal), Dashboard summary cards.
- Expected upcoming UI: Finance Funding tab (monthly + bulk entry with subtotals/confirm), repayment allocation in HarvestModal, funding summary cards.
- Avoid cookie-cutter layouts; prefer clear financial tables with subtotals, validation feedback, confirm-before-save flows, reconciliation-status tables, and audit-report tables (root cause → recommendation → test cases).

## Decisions, constraints & rationale

- **Read-only discipline**: audits present findings and wait for approval before any edits, schema changes, or code changes.
- Existing ledger has 7 historical entries (Shop Credit ~LKR 640,210; Owner Equity Return ~LKR 2,702,180; Bank Loan LKR 5,000,000). Do NOT create new opening-balance entries. Proposed `is_opening` flag is for labeling only.
- Funding entries write to `ledger_entries` only — must not create vouchers/expenses (LedgerModal creates a voucher, so don't reuse it for funding).
- Repayments = `direction='Out'` ledger entries; must not reduce sales revenue or P&L. `ledgerBalance()` handles In/Out netting.
- New `LedgerKind`: `'Owner Funding'` distinct from `'Owner Equity Return'` (classification pending confirmation).
- Multi-device consistency via Supabase (not local storage); `loadAllData()` refreshes on load.
- **B2 labor-voucher audit (resolved)**: 10 originally orphaned vouchers @ LKR 3,000 — 4 (PV-2026-036–039, Sept 17) were in Crop Expenses with blank references; the 6 missing October ones (PV-077/078/079/081/084/085) have since been reconciled 1:1 (reference, date, amount, crop all agree). True unreconciled amount was LKR 18,000. Pending approval: backfill the 4 blank September references; possible recast of 4 Sept "seed paddy preparation" expenses from plot `මායිවෙල පලුගොල්ල නඹඩවෙල` to බිත්තර වී වගාව 2026.
- **B2 sync audit (expense ↔ voucher) — root cause**: relationship is by **reference strings** (`LABOR-{attendanceId}`, or `f.description` on manual expenses), not stable IDs.
  - `Crops.tsx` `ExpenseModal.doSave()`: voucher created only at creation; **never updated on edit** → stale crop/worker/amount/date in voucher; deleting an expense orphans its voucher; no duplicate vouchers/ledger entries on edit.
  - `Labor.tsx` `AttendanceModal.doSave()`: delete-and-recreate of expense/overhead/voucher with silent `.catch(() => {})` — failed writes caused the original orphaned vouchers and blank references. Broader scan: 146 vouchers vs 136 reference-linked expenses (~10 historical failures).
  - Impact: P&L reads expenses only (stale vouchers don't distort it, but a failed expense write understates P&L); Ledger unaffected (vouchers/expenses never write ledger entries); voucher reports show stale data.
  - **Proposed fix (awaiting approval)**: update linked voucher in place on expense edit; replace delete-recreate in AttendanceModal with targeted upserts keyed on stable ID; surface write errors via toast. **No DB migration needed.** Test cases: edit each field, delete expense, simulated write failure, payroll/advance/P&L regression.
- Lesson: expense records may have blank references — match on date + worker + amount + crop and check combined entries, not reference strings alone.

## Open questions & assumptions

- Classification of 3 custom-kind entries ("Agri Inpurt by shop lone" LKR 523,791.25; "best seeds co pvt ltd" LKR 500,000; "Assets ddisposal account" LKR 6,000) — pending owner confirmation.
- Whether "Owner Equity Return" should be recast as "Owner Funding" (liability) or "Owner Capital" (equity).
- Whether Bank Loan repayments exist or are still zero.
- Whether the 7 historical entries should be tagged `is_opening`.
- Whether repayment allocation can come from manual cash entries, not only harvest/sales.
- Excel import for funding via existing `src/lib/import.ts` pattern — assumed feasible, not implemented.
- Awaiting approval to implement the expense↔voucher sync fix (sync audit section F), plus backfilling the 4 blank September references and the plot recast question.