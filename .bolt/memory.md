# Project memory

## Product intent & audience

- Enterprise web application for **Idallawa Agro Pvt Ltd** (a farm/agribusiness).
- Single-organization internal use; owner-operated, possibly accessed from multiple authorized devices.
- Modules: Nursery management, seasonal crop tracking, labor payroll, financial accounting, AI assistant.
- Ongoing focus: data-integrity audits (funding/repayments classification, orphaned labor vouchers) — read-only investigation before any owner-approved corrections.

## Brand personality & voice

- Professional, enterprise-grade but approachable. Production-worthy and polished (per `.bolt/prompt`).
- Audit reports: concise, accounting-aware, precise; always flag ambiguity and stop for owner approval before changes.

## Visual design & UX direction

- Stack: **Vite + React + JSX**, **Tailwind CSS**, **lucide-react** icons; no extra UI packages (per `.bolt/prompt`). Alias `@/` → `src/`.
- UI patterns: tabbed module sections (Finance, Crops, Nursery, Labor, Reports, Dashboard), DataTable lists, modal forms (LedgerModal, HarvestModal), Dashboard summary cards.
- Expected upcoming UI: Finance Funding tab (monthly + bulk entry with subtotals/confirm), repayment allocation in HarvestModal, funding summary cards.
- Avoid cookie-cutter layouts; prefer clear financial tables with subtotals, validation feedback, confirm-before-save flows, and reconciliation-status tables for audits.

## Decisions, constraints & rationale

- **Read-only discipline**: audits present findings and wait for approval before any edits, schema changes, or code changes.
- Existing ledger has 7 historical entries (Shop Credit ~LKR 640,210; Owner Equity Return ~LKR 2,702,180; Bank Loan LKR 5,000,000). Do NOT create new opening-balance entries. Proposed `is_opening` flag is for labeling only.
- Funding entries write to `ledger_entries` only — must not create vouchers/expenses (LedgerModal creates a voucher, so don't reuse it for funding).
- Repayments = `direction='Out'` ledger entries; must not reduce sales revenue or P&L. `ledgerBalance()` handles In/Out netting.
- New `LedgerKind`: `'Owner Funding'` distinct from `'Owner Equity Return'` (classification pending confirmation).
- Dedup strategy: batch reference IDs + pre-save existence checks.
- Multi-device consistency via Supabase (not local storage); `loadAllData()` refreshes on load.
- **B2 labor-voucher audit (revised)**: of 10 orphaned vouchers @ LKR 3,000 each, 4 (PV-2026-036/037/038/039, Sept 17) exist in Crop Expenses with **blank reference fields** (status B, already in P&L); 6 (PV-077/078/084 Snake gourd, PV-079/081/085 මාලුමිරිස්, Oct 1–2) genuinely missing. **True unreconciled amount: LKR 18,000** (earlier LKR 30,000 conclusion was too broad — original audit wrongly relied solely on `LABOR-{attendanceId}` reference matching). Pending decision: backfill blank references; how to record the 6 missing October expenses.
- Lesson: expense records may have blank references — match on date + worker + amount + crop, and check for combined entries, not reference strings alone.

## Open questions & assumptions

- Classification of 3 custom-kind entries ("Agri Inpurt by shop lone" LKR 523,791.25; "best seeds co pvt ltd" LKR 500,000; "Assets ddisposal account" LKR 6,000) — pending owner confirmation.
- Whether "Owner Equity Return" should be renamed/recast as "Owner Funding" (liability) or "Owner Capital" (equity).
- Whether Bank Loan repayments exist or are still zero.
- Whether the 7 historical entries should be tagged `is_opening`.
- Whether repayment allocation can come from manual cash entries, not only harvest/sales.
- Excel import for funding via existing `src/lib/import.ts` pattern — assumed feasible, not implemented.
- B2 follow-ups awaiting approval: backfill 4 blank references; handling of 6 missing Oct expenses (LKR 18,000); whether the 4 Sept "seed paddy preparation" expenses should be recast to the බිත්තර වී වගාව 2026 plot (currently on older Paddy plot `මායිවෙල පලුගොල්ල නඹඩවෙල`).