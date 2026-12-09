-- Adds the Raw Material / Finished Goods distinction to menu_items, plus a
-- recipe (bill-of-materials) table linking a Finished Goods item to the
-- Raw Material items + quantities it consumes. Existing rows default to
-- 'F' (Finished Goods) so nothing already in the menu changes behavior.

ALTER TABLE `menu_items`
  ADD COLUMN `itemType` CHAR(1) NOT NULL DEFAULT 'F' AFTER `restaurantId`;

CREATE TABLE `subitems` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `itemId` INT(11) NOT NULL,
  `rawItemId` INT(11) NOT NULL,
  `quantity` DECIMAL(10,2) NOT NULL,
  `unit` VARCHAR(20) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `itemId` (`itemId`),
  KEY `rawItemId` (`rawItemId`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
