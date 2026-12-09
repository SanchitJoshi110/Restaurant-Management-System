-- DocType VARCHAR(10) was too short for 'RawMaterial' (11 characters) -
-- MySQL silently truncated it to 'RawMateria' on insert, so consumption
-- rows never matched the 'RawMaterial' filter in get_stock_ledger.php and
-- never appeared in the Stock Ledger. Widens the column and repairs any
-- rows already inserted with the truncated value.

ALTER TABLE `billDetail`
  MODIFY COLUMN `DocType` VARCHAR(20) NOT NULL DEFAULT 'Sale';

ALTER TABLE `billMain`
  MODIFY COLUMN `DocType` VARCHAR(20) NOT NULL DEFAULT 'Sale';

UPDATE `billDetail`
  SET `DocType` = 'RawMaterial'
  WHERE `DocType` = 'RawMateria';
