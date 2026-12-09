import 'package:flutter/material.dart';

/// Shared status colors/cards for the "unavailable"/"low stock" item and
/// "active table" tiles used on both the Chef dashboard (full design,
/// including the low-stock confirmation flow) and the Cashier dashboard
/// (a read-only unavailable-items view - cashiers aren't authorized to
/// change item availability, see update_menu_availability.php's
/// requireAuth(["Chef", "Admin"])). Kept here instead of duplicated in
/// both screens so the two stay visually identical by construction.

const Color kBrandPurple = Color(0xFF6C63FF);
const Color kStatusRed = Color(0xFFEF4444);
const Color kStatusAmber = Color(0xFFF59E0B);
const Color kStatusGreen = Color(0xFF22C55E);

/// Small uppercase, letter-spaced section title with a status dot and a
/// count pill - e.g. "● UNAVAILABLE & LOW STOCK ITEMS  2".
Widget buildKitchenSectionHeader({
  required Color dotColor,
  required String label,
  required int count,
  String countLabel = "",
}) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
    child: Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: dotColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            countLabel.isEmpty ? "$count" : "$count $countLabel",
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: dotColor,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Small rounded status/type label - either a soft-filled "badge" (the
/// default) or an outlined variant for a secondary/neutral label. [dense]
/// shrinks it further for card-header pills, which have much less room to
/// work with than a section header.
Widget buildKitchenPill({
  IconData? icon,
  required String text,
  required Color color,
  bool outlined = false,
  bool dense = false,
}) {
  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: dense ? 7 : 10,
      vertical: dense ? 3 : 5,
    ),
    decoration: BoxDecoration(
      color: outlined ? Colors.transparent : color.withOpacity(0.15),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withOpacity(outlined ? 0.5 : 0.3)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: dense ? 10 : 12, color: color),
          const SizedBox(width: 3),
        ],
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: dense ? 9 : 10,
              fontWeight: FontWeight.bold,
              letterSpacing: .2,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Solid gradient action button (Material has no built-in gradient
/// button, so this wraps a plain Container+InkWell) - used for every
/// "Available"/"Unavailable" confirmation across the flagged-items cards.
Widget buildKitchenGradientButton({
  required String label,
  required IconData icon,
  required List<Color> colors,
  required VoidCallback onPressed,
}) {
  return Material(
    color: Colors.transparent,
    borderRadius: BorderRadius.circular(10),
    child: InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: Colors.white),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 11.5,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The card frame shared by every flagged-item/table card - a soft
/// colored glow border/shadow keyed to that card's status, on top of the
/// theme's own card color so light/dark mode both stay legible.
BoxDecoration kitchenGlowCardDecoration(
  Color statusColor,
  ThemeData theme,
  bool isDark,
) {
  return BoxDecoration(
    color: theme.cardColor,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: statusColor.withOpacity(0.35), width: 1.2),
    boxShadow: [
      BoxShadow(
        color: statusColor.withOpacity(isDark ? 0.18 : 0.10),
        blurRadius: 18,
        spreadRadius: 1,
        offset: const Offset(0, 6),
      ),
    ],
  );
}

/// Card for a manually-marked-unavailable item (see get_unavailable_
/// items.php). Pass [onMarkAvailable] to show the "Available" action
/// (Chef dashboard); leave it null for a read-only card with no button
/// (Cashier dashboard - cashiers aren't authorized to change item
/// availability).
Widget buildUnavailableItemCard({
  required Map<String, dynamic> item,
  required ThemeData theme,
  required bool isDark,
  VoidCallback? onMarkAvailable,
}) {
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: kitchenGlowCardDecoration(kStatusRed, theme, isDark),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        buildKitchenPill(
          icon: Icons.block,
          text: "UNAVAILABLE",
          color: kStatusRed,
          dense: true,
        ),

        const SizedBox(height: 8),

        Center(
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: kStatusRed.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.restaurant, color: kStatusRed, size: 20),
          ),
        ),

        const SizedBox(height: 8),

        Text(
          item["itemName"],
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 2),

        Text(
          (item["category"] ?? "").toString(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 11,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),

        const Spacer(),

        if (onMarkAvailable != null) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: buildKitchenGradientButton(
              label: "Available",
              icon: Icons.check_circle,
              colors: [kBrandPurple, kBrandPurple.withOpacity(0.75)],
              onPressed: onMarkAvailable,
            ),
          ),
        ],
      ],
    ),
  );
}

/// Column count for the flagged-items/tables grids - 2 on a phone, more
/// on a wider PC/tablet screen instead of leaving most of the window
/// empty. Pass the actual available width for the grid (not necessarily
/// the whole window - e.g. minus a sidebar), so it fits its layout.
int kitchenGridColumnsForWidth(double width) {
  if (width >= 1400) return 6;
  if (width >= 1100) return 5;
  if (width >= 800) return 4;
  if (width >= 600) return 3;
  return 2;
}
