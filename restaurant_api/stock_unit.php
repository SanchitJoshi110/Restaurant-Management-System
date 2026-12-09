<?php

/*
|--------------------------------------------------------------------------
| Raw Material Stock Units
|--------------------------------------------------------------------------
|
| A recipe (subitems.quantity/unit) and a raw material's tracked stock
| (menu_items.currentStock/stockUnit) can each independently be set to any
| of recipe_editor_screen.dart's unit choices (Pieces, Grams, Kilograms,
| Millilitres, Litres) - e.g. a recipe needing "100 Grams" of Paneer while
| that Paneer's stock is tracked in Kilograms. Comparing the raw numbers
| directly (100 vs 12.5) is wrong even though 12.5kg is plenty - both
| sides must be normalized to the same unit first. These two SQL
| fragments convert Kilograms->Grams and Litres->Millilitres (x1000);
| Grams/Millilitres/Pieces pass through unchanged - so as long as both
| sides are the same physical quantity type (both weight, both volume, or
| both count), comparing the normalized values is correct regardless of
| which of the two equivalent units either side happens to use.
*/

define("STOCK_UNIT_NORMALIZE_SQL_STOCK", "
    (CASE raw.stockUnit
        WHEN 'Kilograms' THEN COALESCE(raw.currentStock, 0) * 1000
        WHEN 'Litres' THEN COALESCE(raw.currentStock, 0) * 1000
        ELSE COALESCE(raw.currentStock, 0)
    END)
");

define("STOCK_UNIT_NORMALIZE_SQL_REQUIRED", "
    (CASE s.unit
        WHEN 'Kilograms' THEN s.quantity * 1000
        WHEN 'Litres' THEN s.quantity * 1000
        ELSE s.quantity
    END)
");
