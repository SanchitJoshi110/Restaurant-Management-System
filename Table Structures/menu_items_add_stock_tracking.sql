-- Adds real stock-quantity tracking for Raw Material ('R') menu_items, used
-- by the redesigned Stock Management screen. Both columns are nullable and
-- unused by Finished Goods ('F') items, so nothing already in the menu
-- changes behavior.

ALTER TABLE `menu_items`
  ADD COLUMN `currentStock` DECIMAL(10,2) DEFAULT NULL AFTER `itemType`,
  ADD COLUMN `stockUnit` VARCHAR(20) DEFAULT NULL AFTER `currentStock`;
