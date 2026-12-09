-- menu_items: default tax percentage per item (5/18 = GST, 13 = VAT)
ALTER TABLE `menu_items`
  ADD COLUMN `TaxPer` decimal(5,2) DEFAULT NULL AFTER `isNonVeg`;

-- billMain: GST/VAT + round-off breakdown for a bill
ALTER TABLE `billMain`
  ADD COLUMN `ROAmt` decimal(6,2) DEFAULT NULL AFTER `billDate`,
  ADD COLUMN `GSTPer` decimal(5,2) DEFAULT NULL AFTER `ROAmt`,
  ADD COLUMN `GSTAmt` decimal(10,2) DEFAULT NULL AFTER `GSTPer`,
  ADD COLUMN `VATPer` decimal(5,2) DEFAULT NULL AFTER `GSTAmt`,
  ADD COLUMN `VATAmt` decimal(10,2) DEFAULT NULL AFTER `VATPer`,
  ADD COLUMN `AssAmtGST` decimal(10,2) DEFAULT NULL AFTER `VATAmt`,
  ADD COLUMN `AssAmtVAT` decimal(10,2) DEFAULT NULL AFTER `AssAmtGST`,
  ADD COLUMN `CGSTRate` decimal(5,2) DEFAULT NULL AFTER `AssAmtVAT`,
  ADD COLUMN `CGSTAmt` decimal(10,2) DEFAULT NULL AFTER `CGSTRate`,
  ADD COLUMN `SGSTRate` decimal(5,2) DEFAULT NULL AFTER `CGSTAmt`,
  ADD COLUMN `SGSTAmt` decimal(10,2) DEFAULT NULL AFTER `SGSTRate`;
