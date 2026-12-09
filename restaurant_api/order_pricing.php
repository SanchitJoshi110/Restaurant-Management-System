<?php

/**
 * Shared, server-authoritative validation + pricing for order item lines.
 *
 * Used by create_order.php, update_order.php and place_customer_order.php so
 * that the price actually stored/charged is ALWAYS the menu price for the
 * item (never a value sent by the client), and every line is checked to
 * exist, belong to this restaurant and be available before anything is
 * written. Kept in one place for the same reason bill_calculations.php is:
 * the three order entry points can never drift apart.
 *
 * On any bad line a OrderValidationException is thrown so the caller can
 * reject the WHOLE order (nothing partially saved).
 */

class OrderValidationException extends Exception
{
}

/**
 * Picks the correct menu price for an item given the order type and portion,
 * using the same fall-backs the Flutter app uses when it builds the cart
 * (takeaway falls back to dine-in and vice-versa; half uses the *H columns).
 * Returns null when no usable price is set.
 */
function resolveMenuPrice(array $menuRow, $orderType, $portionType)
{
    $isTakeaway = ($orderType === "Takeaway");

    if ($portionType === "HALF") {
        $price = $isTakeaway
            ? ($menuRow["takeawayPriceH"] ?? $menuRow["dineinPriceH"])
            : ($menuRow["dineinPriceH"] ?? $menuRow["takeawayPriceH"]);
    } else {
        $price = $isTakeaway
            ? ($menuRow["takeawayPrice"] ?? $menuRow["dineinPrice"])
            : ($menuRow["dineinPrice"] ?? $menuRow["takeawayPrice"]);
    }

    return $price === null ? null : (float)$price;
}

/**
 * Validates the raw item lines sent by a client and returns trusted rows,
 * each as ["itemId","itemName","portionType","price","quantity"], with the
 * price and name taken from menu_items (not the client). Throws
 * OrderValidationException on the first invalid line.
 *
 * @param mixed  $rawItems     whatever the client sent as "items"
 * @param int    $restaurantId the authenticated / resolved restaurant id
 * @param string $orderType    "Dine-In" or "Takeaway"
 */
function resolveOrderItems($conn, $restaurantId, $orderType, $rawItems)
{
    if (!is_array($rawItems) || count($rawItems) === 0) {
        throw new OrderValidationException("Order has no items.");
    }

    $restaurantId = (int)$restaurantId;

    $stmt = $conn->prepare(
        "SELECT itemName, isAvailable,
                dineinPrice, dineinPriceH, takeawayPrice, takeawayPriceH
         FROM menu_items
         WHERE itemId = ? AND restaurantId = ?"
    );

    if (!$stmt) {
        throw new OrderValidationException("Could not validate order items.");
    }

    $resolved = [];

    foreach ($rawItems as $line) {

        if (!is_array($line)) {
            throw new OrderValidationException("Invalid item in order.");
        }

        $itemId = isset($line["itemId"]) ? (int)$line["itemId"] : 0;
        if ($itemId <= 0) {
            throw new OrderValidationException("Invalid item in order.");
        }

        $portionType = $line["portionType"] ?? "FULL";
        if ($portionType !== "HALF") {
            $portionType = "FULL";
        }

        // Quantity must be a positive whole number within a sane range.
        $qtyRaw = $line["quantity"] ?? null;
        if (!is_numeric($qtyRaw) || floor($qtyRaw + 0) != ($qtyRaw + 0)) {
            throw new OrderValidationException("Invalid quantity in order.");
        }
        $quantity = (int)$qtyRaw;
        if ($quantity < 1 || $quantity > 999) {
            throw new OrderValidationException("Quantity must be between 1 and 999.");
        }

        $stmt->bind_param("ii", $itemId, $restaurantId);
        $stmt->execute();
        $menuRow = $stmt->get_result()->fetch_assoc();

        if (!$menuRow) {
            throw new OrderValidationException("An item is not on this restaurant's menu.");
        }
        if ((int)$menuRow["isAvailable"] !== 1) {
            throw new OrderValidationException(
                $menuRow["itemName"] . " is currently unavailable."
            );
        }

        $price = resolveMenuPrice($menuRow, $orderType, $portionType);
        if ($price === null) {
            throw new OrderValidationException(
                $menuRow["itemName"] . " has no price set for this option."
            );
        }

        $resolved[] = [
            "itemId" => $itemId,
            "itemName" => $menuRow["itemName"],
            "portionType" => $portionType,
            "price" => $price,
            "quantity" => $quantity,
        ];
    }

    $stmt->close();

    return $resolved;
}

/**
 * Confirms a table exists and belongs to this restaurant. Throws
 * OrderValidationException otherwise. Skipped by callers for counter /
 * takeaway orders that have no table.
 */
function assertTableBelongsToRestaurant($conn, $restaurantId, $tableId)
{
    $stmt = $conn->prepare(
        "SELECT tableId FROM tables WHERE tableId = ? AND restaurantId = ?"
    );
    if (!$stmt) {
        throw new OrderValidationException("Could not validate the table.");
    }
    $tableId = (int)$tableId;
    $restaurantId = (int)$restaurantId;
    $stmt->bind_param("ii", $tableId, $restaurantId);
    $stmt->execute();
    $found = $stmt->get_result()->fetch_assoc();
    $stmt->close();

    if (!$found) {
        throw new OrderValidationException("Invalid table for this restaurant.");
    }
}
