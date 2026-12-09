# CLAUDE.md — Restaurant Management System

## 1. Project Overview

- **Flutter app** (`lib/`) + **PHP REST API backend** (`restaurant_api/`, mysqli, database `rsmc`).
- State: plain `StatefulWidget`/`setState` (no Provider/Bloc/Riverpod). Networking via `Dio` service classes in `lib/services/` and `lib/customer/services/`, response envelope `{"status", "message", "data"/"items"/"orders"}`. Session via static `UserSession` singleton + `SessionManager`/`shared_preferences` (no JWT). Navigation via plain `Navigator.push`/`MaterialPageRoute`.
- **Modules**:
  - **Waiter** (`lib/features/waiter/`): table dashboard → orders → menu/cart → final order review → kitchen. Polls tables every 8s.
  - **Chef** (`lib/features/chef/`): kitchen ticket dashboard (5s poll) → order detail (NEW/PREPARING/READY) → unavailable-items manager.
  - **Cashier** (`lib/features/cashier/`): dashboard → `BillingScreen` → `BillPreviewScreen` (`lib/features/billing/`) → `generate_bill.php` → bill/item summary reports.
  - **Admin** (`lib/features/admin/`): menu/category CRUD, staff CRUD, `ReportSettingsScreen`.
  - **Customer** (`lib/customer/`): unauthenticated self-order flow, local session only, orders start `PendingApproval` until waiter accepts. Reuses waiter's `FinalOrderScreen` via `isCustomerOrder`/`isPendingApproval` flags — changes there affect both flows.

## 2. Reporting Engine (`restaurant_api/reports/`)

- HTML→PDF via dompdf. "Thermal" = HTML/CSS sized to 80mm, not ESC/POS.
- Hierarchy: `BaseReport` (DB load, `loadStyles()`, formatting helpers) → `BaseBill` (A4 invoice: concrete `render()`/`loadData()`, reusable `renderHeader()`/`renderCustomer()`/`renderItems()`/`renderTotals()`/`renderFooter()`) → `BaseThermalBill` (80mm layout, dynamic height) → `templates/Restaurant_{N}Bill.php` / `Restaurant_{N}Thermal.php`.
- **Rule: `BaseReport`/`BaseBill`/`BaseThermalBill` are the foundation.** Per-restaurant customization = override only the specific section method that differs in a template subclass (e.g. `renderFooter()`). Never duplicate the base render pipeline. Customization should favor overridable sections, theming (`reportsettings`), and config over copy-pasted per-restaurant code.
- Entry points `generate_report.php`/`generate_thermal.php` resolve the template class from `restaurants.reportTemplate`.
- **Thermal billing target**: primary output is the 80mm receipt. Normal cashier billing must stay inside the Flutter app — no browser hand-off during normal billing. Flutter owns in-app preview/print/PDF export; PHP owns document generation (data + HTML/PDF rendering via the class hierarchy above).

## 3. Change Discipline

- Never break existing architecture, rename existing files/classes/methods/variables, or reorganize folders — unless explicitly instructed.
- Preserve backward compatibility: existing restaurants/templates/report settings/bills must keep working.
- Touch only files directly relevant to the task. Don't refactor unrelated code (even known rough edges like debug-log writes or duplicated dialog boilerplate) unless that's the task.
- Reuse existing code first: services, dialogs (`CommonStatusDialog`, `OrderTypeDialog`, `CustomerDetailsDialog`), report base classes/section methods. No new abstractions, wrappers, or state-management frameworks unless asked.

## 4. Efficiency Rules

- Don't re-analyze the repo — architecture/schema/reporting internals are already known from this file and session context.
- Search/read only what the current task needs; skip repo-wide searches and Explore/research agents unless something specific is genuinely unknown.
- Plan the file list and approach before editing; implement in one pass rather than trial-and-error.
- Keep responses and tool usage minimal — no repeated analysis, no unrelated file reads, no unnecessary narration.

## 5. Engineering Philosophy

- Work like a senior engineer on a live, multi-tenant production system: prioritize maintainability, reliability, and backward compatibility over speed or cleverness.
- If a requirement is ambiguous, ask one concise question rather than assuming scope.

# 6. Reference Image Compliance

When a reference report image is provided, treat it as the visual target for implementation.

After each implementation, compare the generated report with the reference and continue refining only the report presentation until it closely matches the reference (approximately 95% visual similarity). Compare layout, spacing, alignment, typography, borders, section order, sizing, margins, padding and overall visual appearance.

Preserve all existing business logic and reporting architecture during this process. Do not redesign or replace the existing reporting engine solely to match the layout. Prefer improving HTML structure, CSS and reusable report sections while keeping the inheritance-based architecture intact.

Do not stop after the first implementation if significant visual differences remain. Continue refining until the report is visually very close to the reference or a technical limitation is reached. If an exact match is not possible due to HTML, CSS, browser, printer or thermal printing limitations, clearly explain the limitation and implement the closest practical solution.

## 7. Build Commands

- `ApiConstants.baseUrl` (`lib/core/constants/api_constants.dart`) is `String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:8080/restaurant_api/')` — if a build is run without `--dart-define=API_BASE_URL=...`, it silently compiles against `localhost` instead of production, which breaks every API call.
- Every `flutter build` (windows, web, apk, etc.) for this project **must** include `--dart-define=API_BASE_URL=http://www.multiprosoftware.in/rsm/` unless the user explicitly asks for a different/local target.
- The web build is deployed under `http://www.multiprosoftware.in/multiprorms/` (a subfolder, not the domain root), so `flutter build web` **must** also include `--base-href /multiprorms/`. Without it, `build/web/index.html`'s `<base href="/">` makes the browser request `flutter.js`/`main.dart.js` from the domain root instead of the subfolder — they 404, and the page is just blank with nothing in it (no error screen, no fallback).
- **Always build web deploys via `scripts/build_web.sh`**, not a bare `flutter build web` — it wraps the two flags above and also writes a fresh `build/web/deploy_version.txt`, which `web/index.html`'s inline script needs to detect a new deployment on iOS "Add to Home Screen" PWAs (see `pwa_IOS_Deployment.md` for why — iOS frequently resumes a frozen page instead of reloading it, so ordinary cache headers alone don't work). Skipping the script leaves that marker stale and silently breaks iOS update detection.
