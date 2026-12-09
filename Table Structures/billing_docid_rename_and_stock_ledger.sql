-- Renames billId -> DocId on billMain (PK) and billDetail (plain column,
-- no FK/index existed on it), preserving all existing data/values under the
-- new name. Adds DocType to both tables (existing rows default to 'Sale',
-- so every historical row keeps behaving exactly as a sale always has).
-- Adds a DateTime column to billDetail to record when each transaction
-- (sale line, raw-material consumption, stock purchase) happened.
--
-- billDetail.orderId is relaxed to nullable: RawMaterial rows reuse the
-- triggering Sale's real orderId, but Purchase (stock-in) rows have no
-- order at all.

ALTER TABLE `billMain`
  CHANGE COLUMN `billId` `DocId` INT(11) NOT NULL AUTO_INCREMENT,
  ADD COLUMN `DocType` VARCHAR(10) NOT NULL DEFAULT 'Sale' AFTER `DocId`;

-- quantity widened int -> decimal(10,2): raw-material consumption/purchase
-- amounts need fractional precision (e.g. 1.5 kg). Existing integer Sale
-- quantities are unaffected (no data loss, decimal is a strict superset).
ALTER TABLE `billDetail`
  CHANGE COLUMN `billId` `DocId` INT(11) NOT NULL,
  ADD COLUMN `DocType` VARCHAR(10) NOT NULL DEFAULT 'Sale' AFTER `billDetailId`,
  ADD COLUMN `DateTime` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP AFTER `quantity`,
  MODIFY COLUMN `orderId` INT(11) DEFAULT NULL,
  MODIFY COLUMN `quantity` DECIMAL(10,2) DEFAULT NULL;
