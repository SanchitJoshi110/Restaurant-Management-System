-- billMain: 10% VAT surcharge amount
ALTER TABLE `billMain`
  ADD COLUMN `SurAmt` decimal(10,2) DEFAULT NULL AFTER `SGSTAmt`;
