-- Adds a mobile number to staff accounts. Existing rows get '' (not NULL,
-- so the NOT NULL constraint holds without failing on current data) -
-- mandatory-ness for NEW/updated accounts is enforced in application code
-- (create_user.php/update_user.php), not at the DB level, so historical
-- accounts aren't broken until an admin edits them.

ALTER TABLE `users`
  ADD COLUMN `mobile` VARCHAR(15) NOT NULL DEFAULT '' AFTER `role`;
