-- billMain: split pre-tax base (NetAmt) from the tax-inclusive rounded
-- grand total (billAmt, repositioned to the end so it reads as the final
-- figure after every tax/round-off column).

ALTER TABLE `billMain`
  ADD COLUMN `NetAmt` decimal(10,2) NOT NULL DEFAULT 0 AFTER `pDocNo`;

-- Backfill existing bills: before this migration, billAmt WAS the pre-tax
-- net amount (no tax columns were ever populated for these older rows), so
-- copy it into NetAmt before billAmt's meaning changes for new bills.
UPDATE `billMain` SET `NetAmt` = `billAmt` WHERE `NetAmt` = 0;

ALTER TABLE `billMain`
  MODIFY COLUMN `billAmt` decimal(10,2) NOT NULL AFTER `SurAmt`;
