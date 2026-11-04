/*
# Add funding source to crop expenses

1. Modified Tables
- `crop_expenses`: new column `funding_source` (text, not null, default 'Unclassified').

2. Allowed values
- 'Shop Credit - Materials', 'Shop Credit - Cash Funding', 'Owner Funding', 'Farm Cash / Farm Income', 'Unclassified'.

3. Existing records
- Every existing crop expense receives 'Unclassified'. No other column is changed and no amount, category, date, or reference is touched.
- Nothing is inferred from category, description, or labor links.

4. Security
- No RLS or grant changes. The table's existing access settings are unchanged.

5. Notes
- Idempotent: safe to re-run. The check constraint is added only if it does not already exist.
- No ledger, voucher, liability, or P&L records are created or changed.
*/

ALTER TABLE crop_expenses ADD COLUMN IF NOT EXISTS funding_source text NOT NULL DEFAULT 'Unclassified';

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'crop_expenses_funding_source_check'
  ) THEN
    ALTER TABLE crop_expenses ADD CONSTRAINT crop_expenses_funding_source_check
      CHECK (funding_source IN ('Shop Credit - Materials', 'Shop Credit - Cash Funding', 'Owner Funding', 'Farm Cash / Farm Income', 'Unclassified'));
  END IF;
END $$;
