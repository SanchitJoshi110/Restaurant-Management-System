-- Records which logged-in Cashier/Admin actually generated each bill, so
-- Bill Summary can be filtered by cashier. Nullable - historical bills
-- can't be retroactively attributed and simply won't appear under a
-- specific cashier filter (only under "All Cashiers").

ALTER TABLE `billMain`
  ADD COLUMN `userId` INT(11) DEFAULT NULL AFTER `DocType`;
