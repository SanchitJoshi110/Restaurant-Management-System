-- order_items: separate change-flag column for the chef view, so clearing
-- it (per-item, on chef tap) never affects the waiter's own `changeType`
-- flag (cleared in bulk when the waiter presses "Update Order"), and vice
-- versa. Both columns use the same values: 0=none, 1=new, 2=qty increase,
-- 3=qty decrease.
ALTER TABLE `order_items`
  ADD COLUMN `chefChangeType` tinyint(4) NOT NULL DEFAULT 0 AFTER `changeType`;
