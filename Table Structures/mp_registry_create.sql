-- General-purpose key/value settings registry, not just for shifts.
-- `regId` is a repeatable category key ('ShiftID' for staff shift rows),
-- `description` and `detail` hold the entry's label/value for that
-- category. Future small features/settings can reuse this table with a
-- new `regId` instead of adding a new table each time.

CREATE TABLE `mp_registry` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `restaurantId` INT(11) NOT NULL,
  `regId` VARCHAR(50) NOT NULL,
  `description` VARCHAR(150) NOT NULL,
  `detail` VARCHAR(255) NOT NULL,
  `createdAt` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_registry_lookup` (`restaurantId`, `regId`, `description`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
