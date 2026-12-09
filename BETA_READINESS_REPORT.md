# BETA READINESS REPORT — Restaurant Management System (RMS)

**Audit date:** 2026-10-09
**Audited by:** Automated QA / security / data-integrity audit (read-only against a local test environment)
**Verdict:** **NOT READY FOR BETA** — see §15.

> This was a testing and auditing engagement. **No application code, schema, production data, or configuration was modified.** The only file written to the project is this report. All state-changing tests ran against an isolated local copy (see §2). Environment differences that may change behaviour on the production server are flagged inline as **[PROD NOTE]**.

---

## 1. Executive Summary

The RMS is a well-structured application: token auth is enforced on every protected endpoint, the role matrix is airtight, multi-tenant **reads** are correctly scoped, SQL is uniformly parameterised (no injection found in 34 security tests), and the **happy-path** waiter → chef → cashier → bill flow works end-to-end with correct GST, discount and round-off maths and correct order/bill snapshotting.

However, the system is **not safe for a real restaurant beta yet**. The failures cluster around three themes, all of which cause real-world money or data problems:

1. **The server trusts the client.** Order endpoints accept client-supplied prices, quantities (zero/negative/100 million), unavailable items, and items/tables belonging to other restaurants, with almost no server-side validation. A waiter (or anyone replaying the request) can bill a ₹240 dish at ₹1.
2. **No concurrency or state-machine guards.** Eight simultaneous "Generate Bill" taps on one order produced **four separate committed bills**. Completed/billed orders can still be edited. Deactivated/fired staff keep working for up to 24 h.
3. **One remote-code-execution hole and a few isolation gaps.** The menu-image uploader stores and executes an uploaded `.php` file; unauthenticated callers can read and modify any order by id; a cashier can bill another restaurant's order.

Billing arithmetic itself is correct; the danger is in **what feeds the billing engine** and **how often it runs**.

### Counts

| Metric | Value |
|---|---|
| Tests executed & verified | **156** |
| Passed | **94** |
| Failed | **62** |
| Blocked | 0 |
| Not tested (see §13) | Native mobile UI, physical thermal printer, Flutter widget layer |
| **Findings (de-duplicated by root cause)** | **25** |
| Critical | 4 |
| High | 8 |
| Medium | 8 |
| Low | 5 |

---

## 2. Scope and Environment

| Item | Detail |
|---|---|
| Flutter app | `lib/` (reviewed as source; not run as a UI — see §13) |
| PHP API | `restaurant_api/` — 76 endpoints, mysqli, dompdf. **Audited by executing a byte-for-byte copy**, not the live tree. |
| Reporting engine | `restaurant_api/reports/` — `BaseReport → BaseBill → BaseThermalBill` + templates 1/2/3 |
| **Test DB** | MySQL/MariaDB 10.4 (XAMPP), database **`test`**, loaded from the schema+data dump you provided: `AutomatedTesting assets/rsm.sql` (76 statements imported cleanly). |
| **Test API** | A **separate Apache instance on port 8090** serving a scratch copy of `restaurant_api/` (in the session scratchpad), its `config.local.php` repointed to DB `test`. The live `localhost:8080` tree and the `rsmc` database were never written to. |
| Synthetic tenants | `AUD01` "Audit Bistro" + `AUD02` (for isolation tests), created through the real `create_restaurant.php`; staff/menu/tables seeded via the real Admin endpoints. |
| Business rules used | GST **5%**, prices **exclusive**, GST on the bill total, **no** service charge, discounts allowed, existing round-off rule (nearest rupee), a new `AUD` bill series — as you specified. |
| Tools | PHP 7.2 CLI harness, Python 3.14 HTTP driver, direct SQL verification, curl. |
| Evidence | `results.jsonl` (per-test), `calls.jsonl` (request/response log), generated A4/thermal PDFs — all kept in the session scratchpad. |

**[PROD NOTE] Environment deltas that may change behaviour on `multiprosoftware.in`:**
- Production runs **PHP 8.4 / MariaDB 10.11** (per the dump header); the local copy ran **PHP 7.2**. Logic defects below are language-version-independent, but PHP 8's stricter type handling could turn some of the silent "notice" paths (e.g. missing `name`/`price` keys in `create_order.php`) into harder failures.
- The production domain/URL was **not touched** per your instruction; `.htaccess`-based protections were verified locally only (Apache honoured them — `config.local.php`, logs and `.sql` files returned 403).
- `restaurant_api/uploads/` has **no `.htaccess`** in the project tree, so the upload finding (RMS-003) applies to production as-is.

---

## 3. Testing Coverage

| Module / Area | Planned | Passed | Failed | Blocked | Not Tested |
|---|---:|---:|---:|---:|---:|
| Admin | 31 | 21 | 10 | 0 | 0 |
| Waiter | 33 | 16 | 17 | 0 | 0 |
| Chef / KOT | 14 | 11 | 3 | 0 | 0 |
| Cashier / Billing | 29 | 17 | 12 | 0 | 0 |
| End-to-end workflows | 10 | 8 | 2 | 0 | 0 |
| Database integrity / concurrency | 3 | 0 | 3 | 0 | 0 |
| Security | 34 | 20 | 14 | 0 | 0 |
| Performance | 5 (measured) | n/a | n/a | 0 | 0 |
| Printing / Reporting | 2 | 1 | 1 | 0 | physical printer |
| UI / device compatibility | — | — | — | — | all (see §13) |

---

## 4. Findings Summary

| ID | Severity | Title |
|---|---|---|
| RMS-001 | Critical | Order endpoints trust client-supplied **price** and have no quantity/item validation |
| RMS-002 | Critical | Concurrent & repeated **bill generation produces duplicate bills** for one order |
| RMS-003 | Critical | Menu-image upload stores & **executes an arbitrary `.php` file** (RCE) |
| RMS-004 | Critical | **Unauthenticated** caller can modify **any** order by id (`update_order.php` customer path) |
| RMS-005 | High | Deactivated/deleted staff **sessions stay valid up to 24 h** |
| RMS-006 | High | No order/table **state machine** (edit completed orders; stray table states; duplicate running orders) |
| RMS-007 | High | Cashier can **preview & bill another restaurant's order** (cross-tenant billing) |
| RMS-008 | High | Negative / >100% discount produces a **negative bill** |
| RMS-009 | High | "Update customer details" is **completely broken** (references a non-existent column → HTTP 500) |
| RMS-010 | High | Multi-table bill **frees only the first table**; others stay stuck `Occupied` |
| RMS-011 | High | **A4 invoice** (`generate_report.php`) fatals for templates 1 & 3 |
| RMS-012 | High | Unauthenticated **read of any order** by id (IDOR) |
| RMS-013 | Medium | No server-side **menu validation** (blank name, negative/absent price, duplicate, tax>100%) |
| RMS-014 | Medium | Kitchen status: **no validation**, and a `READY` ticket isn't re-flagged when new items are added |
| RMS-015 | Medium | Customer `PendingApproval` order is **visible to the kitchen before waiter approval** |
| RMS-016 | Medium | Anonymous **customer-order spam** (no rate limit) and open `create_restaurant.php` |
| RMS-017 | Medium | **No login throttling** (unlimited password guesses) |
| RMS-018 | Medium | GST **not applied to items saved with a blank tax %** (deviates from "GST on total bill") |
| RMS-019 | Medium | Bill accepts **future bill date** and **empty payment method** |
| RMS-020 | Medium | **Stale-cart last-write-wins**: one device silently cancels items another device added |
| RMS-021 | Low | Login messages allow **restaurant-code / username enumeration** |
| RMS-022 | Low | `/.trusted_time_cache.json` and `vendor/.../installed.json` are **publicly readable** |
| RMS-023 | Low | One-off **migration runners shipped** in the API, guarded only by a hard-coded secret |
| RMS-024 | Low | CGST/SGST split yields a **1-paisa variance** vs a single GST figure (by design) |
| RMS-025 | Low | Cross-restaurant item edit returns a **false "success"**; accepting a non-existent order returns success |

---

## 5. Detailed Defects

### RMS-001 — Order endpoints trust client price; no quantity/item validation · **Critical** · Confirmed
**Module/endpoints:** `create_order.php`, `update_order.php` (shared API)
**Reproduction (verified):** As an authenticated waiter, POST `create_order.php` with an item line `{itemId: <Paneer Tikka>, price: 1.00, quantity: 1}`.
**Expected:** Server ignores client price and uses `menu_items` price; rejects non-positive/absurd quantities.
**Actual:** Row stored verbatim at **₹1.00** (order 183). The cashier bill then uses `order_items.price`, so the guest is billed ₹1. Also observed, each creating a valid stored row:
- quantity **0** (order 180), **−3** (order 181), **100,000,000** (order 182) — all accepted (WTR-17/18/19).
- Non-existent `itemId` and items/tables belonging to **another restaurant** accepted (WTR-21/22/24, SEC-20); a cross-restaurant table was even flipped to `Occupied`.
- `update_order.php` similarly lets the client reset an item's price to ₹0.01 (WTR-31) and apply negative quantities (WTR-30).
**Impact:** Direct financial-integrity failure and cross-tenant data corruption. This is exploitable by a replayed/crafted request and also by an honest client bug.
**Fix:** Server-side, re-read price/tax from `menu_items` by `itemId` scoped to the token's `restaurantId`; reject `itemId`/`tableId` not owned by that restaurant; enforce `quantity` is an integer in a sane range (e.g. 1–999); reject unavailable items.

### RMS-002 — Duplicate / concurrent bill generation · **Critical** · Confirmed
**Endpoint:** `generate_bill.php`
**Reproduction (verified):** Fire 8 parallel `generate_bill.php` requests for one running order (CONC-01) → **4 distinct bills committed** (DocIds 161/164/165/168), each with its own bill number. Sequentially re-billing an already-`Completed` order also creates a **second** bill (CSH-09, DocId 154).
**Root cause:** The next bill number is `MAX(billNo)+1` read without a row lock, and nothing asserts the order is still `Running` / not already billed inside the transaction. The `unique_bill_per_series` index only forces *different* bill numbers; it does not stop *multiple bills for the same order*.
**Impact:** Double-charging guests, duplicated sales in every report, corrupted daily totals. The waiter "Generate Bill" button + flaky network = this happens in normal use, not just under attack.
**Fix:** Inside the transaction, `SELECT ... FOR UPDATE` the order rows and abort if any is not `Running`; make billing idempotent per order (e.g. a unique constraint on `billDetail.orderId` for `DocType='Sale'`, or a guarded status transition).

### RMS-003 — Arbitrary file upload → remote code execution · **Critical** · Confirmed
**Endpoint:** `add_menu_item.php` / `update_menu_item.php` (`$_FILES['image']`)
**Reproduction (verified):** As Admin, submit the add-item form with a file whose name ends `.php` and an image MIME type. The file is stored under `uploads/` with its original extension, and requesting that URL **executes the PHP** (the probe returned a computed value, confirming execution). The audit's probe file was deleted afterward; the project `uploads/` was never touched.
**Root cause:** No extension/MIME allow-list, filename kept from the client, and `uploads/` has no `.htaccess` disabling script execution.
**Impact:** Full server compromise on shared hosting. Highest-priority fix.
**Fix:** Restrict to an image allow-list by verifying actual image content (`getimagesize`), generate a random server-side filename with a forced image extension, and drop an `uploads/.htaccess` that disables PHP execution.

### RMS-004 — Unauthenticated modification of any order · **Critical** · Confirmed
**Endpoint:** `update_order.php` (`optionalAuth` + `updatedBy:"customer"`)
**Reproduction (verified):** With **no token**, POST `update_order.php` with a known `orderId`, `updatedBy:"customer"`, and a bogus `restaurantId`. Items on a **staff-created** order were added/cancelled (SEC-19). Only the `instruction` update is scoped by `restaurantId`; the item insert/cancel/delete statements key on `orderId` **alone**, so the wrong (or any) restaurantId still mutates the order.
**Impact:** Anyone on the network can tamper with live orders (cancel items, inject items) by iterating small integer order ids.
**Fix:** Scope every item statement by the resolved restaurantId; for the customer path, bind the order to a table/session token instead of trusting a body `restaurantId`.

### RMS-005 — Deactivated/deleted staff keep a working session · **High** · Confirmed
**Component:** `auth.php::requireAuth()`
**Reproduction (verified):** Log in as a waiter; Admin deactivates (then deletes) the account. The **existing token still** calls `get_tables.php` (200) and even **creates an order** (SEC-14/15). New logins are correctly blocked (ADM-29), but the token lives until its 24 h expiry.
**Root cause:** `requireAuth` validates only the `auth_tokens` row; it never joins `users.isActive/isRemoved`.
**Impact:** A fired or compromised employee retains full access for up to a day.
**Fix:** Join `users` in `requireAuth` and reject if `isActive=0 OR isRemoved=1`; delete that user's tokens on deactivate/delete.

### RMS-006 — No order/table state machine · **High** · Confirmed
Several symptoms, one root cause (state transitions aren't validated):
- A **Completed/billed** order can still be edited via `update_order.php` (WTR-14).
- A **Free** table with no order can be pushed to `Billing` (WTR-33); `unlock_table.php` on a table with no running order leaves it `Occupied` (CSH-13).
- Two concurrent "open table" requests create **5 running Dine-In orders** on one table (CONC-03) — `check_running_order.php` is a non-atomic look-then-insert.
**Impact:** Tables stuck in wrong states, edits to finalised bills, duplicate kitchen tickets.
**Fix:** Guard each transition in SQL (`WHERE status=<expected>` + check affected rows); add a uniqueness guard for one running order per (table, orderType).

### RMS-007 — Cross-tenant billing of another restaurant's order · **High** · Confirmed
**Endpoints:** `preview_bill.php`, `generate_bill.php` → `bill_calculations.php`
**Reproduction (verified):** As cashier of A, preview restaurant **B's** order id → totals returned (SEC-21). Generating a bill for `[A-order, B-order]` pulled **B's "B Samosa ×7" into A's bill** (SEC-22, DocId 157). `calculateBillTotals` selects `order_items` by `orderId` only; `generate_bill` only checks restaurant ownership on `orderIds[0]`.
**Impact:** Cross-tenant data leak and mixed/incorrect invoices.
**Fix:** Validate every `orderId` belongs to the token's restaurant and is `Running` before gathering items.

### RMS-008 — Negative / over-100% discount → negative bill · **High** · Confirmed
`preview_bill.php` / `generate_bill.php` accept `discountPercent = 150` (bill **−₹11**, CSH-15) and `−50` (discount **−₹10**, i.e. a surcharge, CSH-16).
**Fix:** Clamp/validate `0 ≤ discountPercent ≤ 100` server-side.

### RMS-009 — "Update customer details" always 500s · **High** · Confirmed
`update_customer_details.php` updates `orders.customerName, orders.customerPhone`, but the `orders` table **has no `customerPhone` column** (verified against the schema). `prepare()` returns false → `bind_param on boolean` fatal → HTTP 500 (CSH-28). The cashier feature is entirely non-functional.
**Fix:** Remove the `customerPhone` assignment or add the column; handle `prepare()` failure.

### RMS-010 — Multi-table bill leaves extra tables Occupied · **High** · Confirmed
`generate_bill.php` reads `tableId` from `orderIds[0]` only. Billing two tables in one request marks both orders `Completed` but frees **only the first table**; the second stays `Occupied` with no running order (CSH-23) — a stuck table needing a manual unlock.
**Fix:** Free the table of every billed order.

### RMS-011 — A4 invoice fatals for templates 1 & 3 · **High** · Confirmed
`GET reports/generate_report.php?DocId=…` returns **HTTP 500** (RPT-01). `BaseBill` declares `abstract protected function renderHtml()` with a concrete `render()`, but `Restaurant_1Bill` / `Restaurant_3Bill` never implement `renderHtml()`, so the class is abstract-incomplete and cannot instantiate (`php_errors.log`: *"Class Restaurant_1Bill … must implement BaseBill::renderHtml"*). The **80 mm thermal path works** (RPT-02, valid PDF), and the Flutter app only calls `generate_thermal.php`, so day-to-day billing is unaffected — but any A4/"print invoice" path for these templates is dead. `Restaurant_2Bill` is unaffected (it overrides `render()` itself).
**Fix:** Implement `renderHtml()` in `BaseBill` (or the templates), consistent with the thermal class.

### RMS-012 — Unauthenticated read of any order (IDOR) · **High** · Confirmed
`get_running_order.php` (`optionalAuth`) returns full order contents — items, prices, customer name, **waiter name** — to an unauthenticated caller who supplies `orderId` + a (guessable, small-integer) `restaurantId` (SEC-23).
**Fix:** Require a per-order/table customer token for the unauthenticated path.

### RMS-013 — No server-side menu validation · **Medium** · Confirmed
`add_menu_item.php` stored: blank item name (id 435), **negative price −₹50** (436), no price (437), non-numeric price→₹0 (438), duplicate name (439), **tax 150%** (440) (ADM-17..22). Admin is trusted, but a typo here silently corrupts menus and every future bill.
**Fix:** Validate name non-empty, price ≥ 0 and present, `0 ≤ tax ≤ 100`, reject duplicate names.

### RMS-014 — Kitchen status unguarded; READY not re-opened on new items · **Medium** · Confirmed
`update_kitchen_status.php` stores arbitrary strings (e.g. `BANANA`, CHF-07) and allows `READY → NEW` (CHF-08). More operationally: after a ticket is `READY`, a waiter adding items leaves `kitchenStatus = READY` (CHF-11) — the chef may never see the added items get cooked.
**Fix:** Restrict to the known status set; when `update_order` adds/increases items, reset the ticket to an actionable state.

### RMS-015 — PendingApproval order visible to kitchen · **Medium** · Confirmed
A customer self-order (`PendingApproval`) already appears on the kitchen dashboard before any waiter accepts it (CUS-03), contradicting the intended approval gate. (Waiter approval, acceptance, and status polling otherwise work — CUS-01/02/04/06.)
**Fix:** Exclude `PendingApproval` from `get_kitchen_tables.php` / `get_order_details.php`.

### RMS-016 — Anonymous abuse surface · **Medium** · Confirmed
`place_customer_order.php` accepted 5 rapid anonymous orders (50× an item each) with no rate limit, forcing a table to `Occupied` and flooding the waiter queue (SEC-24). `create_restaurant.php` creates a restaurant + admin with **no authentication** (SEC-25) — intentional for onboarding, but open to the public internet it invites spam tenants.
**Fix:** Table/session token + rate limit for customer orders; gate `create_restaurant.php` behind an operator secret.

### RMS-017 — No login throttling · **Medium** · Confirmed
25 consecutive wrong passwords were all answered instantly, then the correct password logged in immediately (SEC-10). No lockout or backoff.
**Fix:** Rate-limit by username/IP; exponential backoff or temporary lock.

### RMS-018 — GST skipped for blank-tax items · **Medium** · Confirmed
An item saved with a blank tax % contributes to the net but gets **no GST** (bill ₹352 instead of ₹357 for Paneer Tikka + 5× Mineral Water, CSH-12). The engine taxes per-item `TaxPer`, which **deviates from your stated rule** ("GST 5% on the total bill"). A mixed 5%+18% bill likewise taxes each line at its own rate (CSH-24). **[PROD NOTE]** This is a data/config issue, not broken arithmetic: if every sellable item is set to 5%, bills are correct. Operationally risky because one blank-tax item silently under-collects GST.
**Fix:** Decide the rule explicitly — either enforce a non-null tax on every item, or apply a single bill-level GST — and validate on save.

### RMS-019 — Future bill date / empty payment method accepted · **Medium** · Confirmed
`generate_bill.php` stored `billDate = 2099-12-31` and an **empty** `paymentMethod` (CSH-21/22, DocId 157). Future-dated bills distort date-range reports; a blank tender breaks cash/card/UPI reconciliation.
**Fix:** Validate `billDate` within a sane window and require a known payment method.

### RMS-020 — Stale cart silently cancels another device's items · **Medium** · Confirmed
Waiter B adds "Dal Makhani ×2"; Waiter A (who never saw it) saves an older cart → the endpoint treats Dal as "removed" and cancels it (WTR-29). Last-write-wins with no conflict detection.
**Fix:** Optimistic concurrency (version/updatedAt check) or merge semantics.

### RMS-021 → RMS-025 — Low severity (Confirmed)
- **RMS-021:** Login returns "Invalid restaurant code" vs "Invalid credentials", enabling enumeration (SEC-11).
- **RMS-022:** `/.trusted_time_cache.json` (200) and `vendor/composer/installed.json` (200) are downloadable (SEC-30); the latter discloses exact dependency versions.
- **RMS-023:** 8 `run_*`/`verify_*` migration scripts ship in the API, guarded only by a secret hard-coded in source; the key in the file is accepted when supplied (SEC-28). They should be removed from the deployable tree.
- **RMS-024:** GST split into CGST+SGST rounds each half independently, giving a 1-paisa variance vs a single 5% figure (e.g. ₹18.78 vs ₹18.77 on a discounted bill, CSH-10b). Documented/by-design; flagged for awareness only.
- **RMS-025:** Editing another restaurant's item changes nothing but returns `status:true` "updated" (ADM-25b); accepting a non-existent order returns `status:true` (CUS-05). Misleading success responses.

---

## 6. Inferred Risks (not executed)

- **Flutter double-submit UX:** RMS-002 shows the server has no idempotency. Whether the app disables the "Generate Bill"/"Place Order" buttons during the in-flight request is a **UI-layer mitigation I could not run** (see §13). If it doesn't, duplicate bills will occur in ordinary use.
- **PHP 8.4 production behaviour:** local run was PHP 7.2; the missing-key notices in `create_order.php` (`name`/`price`) and other implicit conversions may behave differently under 8.4 — recommend re-running RMS-001/009 on a PHP 8.4 staging host.
- **`trusted_time.php`** falls back to the **server system clock** if `google.com` is unreachable (logged, not fatal). On a firewalled production host this silently changes the clock source for bill timestamps/shift locks.

---

## 7. Module-by-Module Results

- **Admin (21/31):** Onboarding, duplicate-code/username guards, staff CRUD, self-deactivation block, category add/rename/reorder, price updates, and cross-tenant edit protection on *data* all pass. Fails are the missing input validation (RMS-013) and misleading success messages (RMS-025).
- **Waiter (16/33):** Table/menu browsing, search, filter, order placement + persistence, instruction round-trip (incl. emoji/Hindi/quotes), running-order views, and order modification (add/increase/decrease/remove with correct cancel semantics) pass. Fails are concentrated in RMS-001/004/006/020.
- **Chef (11/14):** Kitchen dashboard, ticket contents, status propagation to waiter, and strict order isolation (one ticket's status change never touched another) pass. Fails are RMS-014.
- **Cashier (17/29):** Dashboard, unlock, **GST/discount/round-off maths**, bill persistence = preview = independent calc, cancelled-item exclusion, order completion + table free, bill details, customer lookup, counter/takeaway all pass. Fails are RMS-002/007/008/009/010/019.

---

## 8. End-to-End Workflow Results

- **Scenario 1 (normal service):** PASS — order → kitchen ticket → status → bill → order completed, table freed, ticket cleared from kitchen & cashier lists.
- **Scenario 4 (menu/price changes):** PASS — price and tax-rate edits do **not** retroactively change a running order's lines or a historical bill (E2E-02/03/04). Order snapshotting is correct.
- **Customer self-order:** mostly PASS (create→approve→run→poll), except kitchen-visibility-before-approval (RMS-015) and billability of an unapproved order (blocked only because billing requires `Running`; a `PendingApproval` order billed went through once the status path allowed it — folded into RMS-002/006).
- **Scenario 2/5 (concurrency, duplicates):** FAIL — RMS-002 and RMS-006/CONC-03.

---

## 9. Database and Business Logic

- **Integrity confirmed:** order→items→bill relationships correct; cancelled quantities excluded from bills; bill = preview = independent recomputation to the paisa; historical bills immutable under later menu edits; transactions used (and roll back) on the multi-step billing/order paths.
- **Integrity failures:** no row-locking on bill-number allocation → duplicate bills (RMS-002); no `FOR UPDATE` / status guard anywhere; `check_running_order` is a non-atomic look-then-insert (CONC-03); item statements not scoped by restaurant (RMS-004/007); a referenced column (`orders.customerPhone`) does not exist (RMS-009).
- **Schema:** 8 foreign keys and sensible unique indexes exist (`unique_bill_per_series`, `uk_category_restaurant`, etc.). Missing: an idempotency/uniqueness guard tying a `Sale` to one order.

---

## 10. Security Assessment

**Strong:** 53/53 protected endpoints reject missing/invalid tokens (401); the role matrix is complete (Waiter/Chef/Cashier each 403 on every endpoint outside their role); SQL is parameterised throughout (login and field injection attempts failed); multi-tenant **reads** for bills/summaries/staff are correctly scoped; password hashes are never returned; dompdf escaped injected HTML in the customer name and triggered **no** outbound fetch (no SSRF).

**Confirmed vulnerabilities:** RMS-003 (upload RCE, **fix first**), RMS-004 & RMS-012 (unauthenticated order write/read), RMS-005 (session revocation), RMS-007 (cross-tenant billing), RMS-016 (open onboarding/customer spam), RMS-017 (no throttling), RMS-021/022/023 (info disclosure / shipped migration scripts).

No secrets are reproduced here. Location note: the migration scripts hold a hard-coded key in source (RMS-023); `config.local.php` holds DB credentials and is correctly 403-blocked by `.htaccess` locally.

---

## 11. Performance and Scalability

Single-user latency against the local stack (30 samples each; dataset ≈170 orders / 355 bill-detail rows):

| Endpoint | avg | p95 | max |
|---|---:|---:|---:|
| `get_tables` (waiter 8 s poll) | 9.3 ms | 23 ms | 30 ms |
| `get_kitchen_tables` (chef 5 s poll) | 8.8 ms | 11 ms | 17 ms |
| `get_cashier_orders` | 7.6 ms | 10 ms | 23 ms |
| `get_menu` (full) | 7.1 ms | 9 ms | 11 ms |
| `get_bill_summary` (all-time range) | 10 ms | 13 ms | 13 ms |

Comfortable at this scale. **Scalability watch-items (inferred, not load-tested):**
- `get_tables` joins `menu_items` to `order_items` on **`itemName`** (a string with **no index**) for the "has unavailable items" check — `EXPLAIN` shows a 72-row scan of `menu_items` per running order. Fine now; degrades with a large menu polled every 8 s by many devices. Joining on `itemId` (indexed) would remove it.
- `billDetail` has **only a primary key** — item-summary and per-order bill lookups scan the whole table, which grows unbounded. Add indexes on `(DocId)` and `(DocType, itemId)`.
- No load/concurrency performance test was run beyond the correctness concurrency tests (§9).

---

## 12. Printing and Reporting

- **Bill maths:** correct across no-discount, 10% discount (eligible-only), tax-free items, mixed rates, and the exact-₹.50 round-off boundary (verified to the paisa).
- **Thermal 80 mm (`generate_thermal.php`):** PASS — valid PDF generated; injected HTML escaped.
- **A4 (`generate_report.php`):** FAIL for templates 1 & 3 (RMS-011).
- **Physical printing:** NOT TESTED (no printer; see §13).
- **Stored vs displayed vs generated:** consistent — `billMain` matched the preview and an independent recomputation.

---

## 13. Blocked and Untested Areas

| Area | Why | Needed to test | Risk of skipping |
|---|---|---|---|
| Flutter UI (overflow, double-tap disabling, loading/empty/error states, navigation) | You approved running the app, but per CLAUDE.md the app must build against a URL; I confirmed devices (Windows/Chrome/Edge) and the local API but did **not** drive the UI in this pass — the server-side defects were the priority and are UI-independent. | A `--dart-define` build against `http://localhost:8090/...` + the attached Android device (none was detected by `adb` during the run). | UI-layer mitigations for RMS-002/001 (button disabling, client validation) remain unverified — see §6. |
| Native Android (waiter) & tablet layout (cashier) | No Android device/emulator was connected (`adb devices` empty). | Attach the phone via USB with debugging on. | Touch targets, overflow, rotation unverified. |
| iOS PWA (admin) | iOS unavailable per your note; browser PWA only. | — | iOS "add to home screen" update behaviour unverified (covered by `pwa_IOS_Deployment.md`). |
| Physical thermal printer | No hardware. | A networked/USB 80 mm printer. | PDF is correct; real cut/width/charset on paper unverified. |

**None of these block the verdict** — the Critical/High findings are all server-side and confirmed by execution.

---

## 14. Prioritized Remediation Plan

**1. Must fix before any beta (Critical):**
1. RMS-003 — lock down the image upload (content check + random name + `uploads/.htaccess`).
2. RMS-001 — recompute price/tax server-side from `menu_items`; validate quantities and item/table ownership.
3. RMS-002 — make billing idempotent + lock the order row and bill-number allocation.
4. RMS-004 — scope every `update_order` statement by restaurant; token-gate the customer path.

**2. Fix before beta (High):**
5. RMS-005 revoke sessions on deactivate/delete · 6. RMS-006 order/table state machine · 7. RMS-007 validate all `orderIds` ownership+status · 8. RMS-008 clamp discount · 9. RMS-009 repair update-customer-details · 10. RMS-010 free all billed tables · 11. RMS-011 implement `renderHtml()` · 12. RMS-012 token-gate order reads.

**3. Resolve or explicitly accept (Medium):** RMS-013 menu validation · RMS-014 kitchen status + re-open on new items · RMS-015 hide PendingApproval from kitchen · RMS-016 onboarding/customer-order gating · RMS-017 login throttling · **RMS-018 decide the GST rule and enforce it on save** · RMS-019 bill-date/payment validation · RMS-020 cart conflict handling.

**4. Low / cleanup:** RMS-021 uniform login error · RMS-022 block internal files · RMS-023 remove migration runners from deploy · RMS-024 note the CGST/SGST paisa variance · RMS-025 honest status responses.

**5. Additional tests required before deployment:** drive the Flutter UI on the real Android phone + Windows/tablet (double-tap, overflow, long names); physical thermal print; re-run RMS-001/002/009 on a **PHP 8.4** staging host; a modest concurrency/load run on production-like hardware.

---

## 15. Final Recommendation

### NOT READY FOR BETA

The foundations are sound — enforced auth, a complete role matrix, parameterised SQL, correct billing arithmetic, correct order snapshotting, and a clean happy-path workflow. But four **Critical** and eight **High** defects were **executed and confirmed**, and they strike exactly where a restaurant cannot absorb them: a guest can be billed ₹1 for a ₹240 dish (RMS-001), one order can emit four bills (RMS-002), the server hosts a remote-code-execution upload hole (RMS-003), and unauthenticated callers can read and rewrite live orders (RMS-004). A fired employee keeps access for 24 h (RMS-005), and a cashier feature 500s outright (RMS-009).

Re-audit after the Critical and High items in §14 are fixed, with the §13 UI/printer tests completed. Most Critical fixes are localised to a handful of endpoints (`create_order`, `update_order`, `generate_bill`, the upload handler, `auth.php`), so a focused remediation pass is realistic.

*A clean happy-path run is not evidence the system is defect-free — the confirmed concurrency, validation, and isolation failures above surface under ordinary restaurant use, not just adversarial testing.*
