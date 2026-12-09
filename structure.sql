-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Aug 21, 2026 at 02:09 AM
-- Server version: 10.11.18-MariaDB-cll-lve
-- PHP Version: 8.4.24

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `rsm`
--

-- --------------------------------------------------------

--
-- Table structure for table `auth_tokens`
--

CREATE TABLE `auth_tokens` (
  `tokenId` int(11) NOT NULL,
  `token` varchar(64) NOT NULL,
  `userId` int(11) NOT NULL,
  `restaurantId` int(11) NOT NULL,
  `role` varchar(20) NOT NULL,
  `expiresAt` datetime NOT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `billDetail`
--

CREATE TABLE `billDetail` (
  `billDetailId` int(11) NOT NULL,
  `DocType` varchar(20) NOT NULL DEFAULT 'Sale',
  `DocId` int(11) NOT NULL,
  `orderId` int(11) DEFAULT NULL,
  `itemId` int(11) DEFAULT NULL,
  `itemName` varchar(255) DEFAULT NULL,
  `portionType` varchar(20) DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL,
  `quantity` decimal(10,2) DEFAULT NULL,
  `DateTime` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `billMain`
--

CREATE TABLE `billMain` (
  `DocId` int(11) NOT NULL,
  `DocType` varchar(20) NOT NULL DEFAULT 'Sale',
  `userId` int(11) DEFAULT NULL,
  `restaurantId` int(11) NOT NULL,
  `tableId` int(11) DEFAULT NULL,
  `seriesId` int(11) NOT NULL,
  `billNo` int(11) NOT NULL,
  `pDocNo` varchar(100) DEFAULT NULL,
  `NetAmt` decimal(10,2) NOT NULL DEFAULT 0.00,
  `discountableAmt` decimal(10,2) NOT NULL DEFAULT 0.00,
  `nonDiscountableAmt` decimal(10,2) NOT NULL DEFAULT 0.00,
  `discountPercent` decimal(5,2) NOT NULL DEFAULT 0.00,
  `discountAmt` decimal(10,2) NOT NULL DEFAULT 0.00,
  `paymentMethod` varchar(50) NOT NULL,
  `customerName` varchar(100) DEFAULT NULL,
  `customerPhone` varchar(20) DEFAULT NULL,
  `paidAt` datetime NOT NULL,
  `seriesName` varchar(100) NOT NULL,
  `billDate` date NOT NULL,
  `ROAmt` decimal(6,2) DEFAULT NULL,
  `GSTPer` decimal(5,2) DEFAULT NULL,
  `GSTAmt` decimal(10,2) DEFAULT NULL,
  `VATPer` decimal(5,2) DEFAULT NULL,
  `VATAmt` decimal(10,2) DEFAULT NULL,
  `AssAmtGST` decimal(10,2) DEFAULT NULL,
  `AssAmtVAT` decimal(10,2) DEFAULT NULL,
  `CGSTRate` decimal(5,2) DEFAULT NULL,
  `CGSTAmt` decimal(10,2) DEFAULT NULL,
  `SGSTRate` decimal(5,2) DEFAULT NULL,
  `SGSTAmt` decimal(10,2) DEFAULT NULL,
  `SurAmt` decimal(10,2) DEFAULT NULL,
  `billAmt` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `bill_series`
--

CREATE TABLE `bill_series` (
  `seriesId` int(11) NOT NULL,
  `restaurantId` int(11) NOT NULL,
  `seriesName` varchar(100) NOT NULL,
  `prefix` varchar(100) DEFAULT NULL,
  `createdAt` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `GstState`
--

CREATE TABLE `GstState` (
  `GSTSTATEID` int(11) NOT NULL,
  `GSTSTATE` varchar(100) DEFAULT NULL,
  `GSTSTATECODE` varchar(5) DEFAULT NULL,
  `CHECKPINSTATE` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `menu_categories`
--

CREATE TABLE `menu_categories` (
  `categId` int(11) NOT NULL,
  `categName` varchar(100) DEFAULT NULL,
  `displayOrder` int(11) DEFAULT NULL,
  `restaurantId` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `menu_items`
--

CREATE TABLE `menu_items` (
  `itemId` int(11) NOT NULL,
  `itemName` varchar(255) NOT NULL,
  `category` int(11) NOT NULL,
  `image` varchar(255) DEFAULT NULL,
  `isAvailable` tinyint(1) DEFAULT 1,
  `createdAt` timestamp NOT NULL DEFAULT current_timestamp(),
  `dineinPrice` decimal(10,2) DEFAULT NULL,
  `dineinPriceH` decimal(10,2) DEFAULT NULL,
  `takeawayPrice` decimal(10,2) DEFAULT NULL,
  `takeawayPriceH` decimal(10,2) DEFAULT NULL,
  `discount` tinyint(1) NOT NULL DEFAULT 1,
  `isNonVeg` tinyint(1) NOT NULL DEFAULT 0,
  `TaxPer` decimal(5,2) DEFAULT NULL,
  `restaurantId` int(11) NOT NULL,
  `itemType` char(1) NOT NULL DEFAULT 'F',
  `currentStock` decimal(10,2) DEFAULT NULL,
  `stockUnit` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `subitems`
--
-- Recipe / bill-of-materials rows: which 'R' (Raw Material) menu_items
-- rows, and how much of each, go into one 'F' (Finished Goods) menu_items
-- row. Managed via the Recipe Editor screen.

CREATE TABLE `subitems` (
  `id` int(11) NOT NULL,
  `itemId` int(11) NOT NULL,
  `rawItemId` int(11) NOT NULL,
  `quantity` decimal(10,2) NOT NULL,
  `unit` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `orderId` int(11) NOT NULL,
  `tableId` int(11) DEFAULT NULL,
  `waiterId` int(11) DEFAULT NULL,
  `status` enum('Running','Completed','Cancelled','PendingApproval') DEFAULT 'Running',
  `createdAt` timestamp NOT NULL DEFAULT current_timestamp(),
  `kitchenStatus` varchar(50) DEFAULT 'NEW',
  `instruction` text DEFAULT NULL,
  `orderType` varchar(30) DEFAULT 'Dine-In',
  `customerName` varchar(100) DEFAULT NULL,
  `hasCustomerUpdate` tinyint(1) NOT NULL DEFAULT 0,
  `hasChefUpdate` tinyint(1) NOT NULL DEFAULT 0,
  `restaurantId` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `order_items`
--

CREATE TABLE `order_items` (
  `id` int(11) NOT NULL,
  `orderId` int(11) NOT NULL,
  `itemId` int(11) NOT NULL,
  `itemName` varchar(255) NOT NULL,
  `portionType` varchar(20) DEFAULT NULL,
  `price` decimal(10,2) NOT NULL,
  `quantity` int(11) NOT NULL,
  `cancelledQuantity` int(11) NOT NULL DEFAULT 0,
  `changeType` tinyint(4) NOT NULL DEFAULT 0,
  `chefChangeType` tinyint(4) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `reportsettings`
--

CREATE TABLE `reportsettings` (
  `styleId` int(11) NOT NULL,
  `restaurantId` int(11) NOT NULL,
  `key` varchar(100) NOT NULL,
  `label` varchar(100) NOT NULL,
  `type` varchar(30) NOT NULL,
  `options` text DEFAULT NULL,
  `value` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `restaurants`
--

CREATE TABLE `restaurants` (
  `restaurantId` int(11) NOT NULL,
  `restaurantName` varchar(255) NOT NULL,
  `restaurantCode` varchar(50) NOT NULL,
  `isActive` tinyint(1) DEFAULT 1,
  `createdAt` timestamp NOT NULL DEFAULT current_timestamp(),
  `reportTemplate` varchar(50) DEFAULT 'restaurant_1',
  `address1` varchar(150) DEFAULT NULL,
  `address2` varchar(150) DEFAULT NULL,
  `city` varchar(50) DEFAULT NULL,
  `state` varchar(50) DEFAULT NULL,
  `country` varchar(50) DEFAULT NULL,
  `pincode` varchar(50) DEFAULT NULL,
  `mobile1` varchar(50) DEFAULT NULL,
  `mobile2` varchar(50) DEFAULT NULL,
  `phone` varchar(50) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `website` varchar(100) DEFAULT NULL,
  `DealerType` varchar(30) DEFAULT NULL,
  `GstNo` varchar(15) DEFAULT NULL,
  `PanNo` varchar(50) DEFAULT NULL,
  `FSSAINo` varchar(30) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `tables`
--

CREATE TABLE `tables` (
  `tableId` int(11) NOT NULL,
  `tableNumber` int(11) NOT NULL,
  `status` varchar(20) DEFAULT 'Free',
  `createdAt` timestamp NOT NULL DEFAULT current_timestamp(),
  `restaurantId` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `userId` int(11) NOT NULL,
  `username` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` varchar(50) NOT NULL,
  `mobile` varchar(15) NOT NULL DEFAULT '',
  `isActive` tinyint(1) NOT NULL DEFAULT 1,
  `createdAt` timestamp NOT NULL DEFAULT current_timestamp(),
  `restaurantId` int(11) NOT NULL,
  `isRemoved` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `mp_registry`
--
-- General-purpose key/value settings registry (not just for shifts) -
-- `regId` is a repeatable category key ('ShiftID' for staff shift rows),
-- `description` and `detail` hold the entry's label/value for that
-- category. Future small features/settings can reuse this table with a
-- new `regId` instead of adding a new table each time.

CREATE TABLE `mp_registry` (
  `id` int(11) NOT NULL,
  `restaurantId` int(11) NOT NULL,
  `regId` varchar(50) NOT NULL,
  `description` varchar(150) NOT NULL,
  `detail` varchar(255) NOT NULL,
  `createdAt` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `auth_tokens`
--
ALTER TABLE `auth_tokens`
  ADD PRIMARY KEY (`tokenId`),
  ADD UNIQUE KEY `uniq_token` (`token`),
  ADD KEY `idx_userId` (`userId`),
  ADD KEY `idx_expiresAt` (`expiresAt`);

--
-- Indexes for table `billDetail`
--
ALTER TABLE `billDetail`
  ADD PRIMARY KEY (`billDetailId`);

--
-- Indexes for table `billMain`
--
ALTER TABLE `billMain`
  ADD PRIMARY KEY (`DocId`),
  ADD UNIQUE KEY `unique_bill_per_series` (`restaurantId`,`seriesId`,`billNo`),
  ADD KEY `seriesId` (`seriesId`);

--
-- Indexes for table `bill_series`
--
ALTER TABLE `bill_series`
  ADD PRIMARY KEY (`seriesId`),
  ADD UNIQUE KEY `unique_series_per_restaurant` (`restaurantId`,`seriesName`);

--
-- Indexes for table `GstState`
--
ALTER TABLE `GstState`
  ADD PRIMARY KEY (`GSTSTATEID`);

--
-- Indexes for table `menu_categories`
--
ALTER TABLE `menu_categories`
  ADD PRIMARY KEY (`categId`),
  ADD UNIQUE KEY `uk_category_restaurant` (`categName`,`restaurantId`);

--
-- Indexes for table `menu_items`
--
ALTER TABLE `menu_items`
  ADD PRIMARY KEY (`itemId`),
  ADD KEY `fk_menu_category` (`category`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`orderId`),
  ADD KEY `tableId` (`tableId`),
  ADD KEY `waiterId` (`waiterId`);

--
-- Indexes for table `order_items`
--
ALTER TABLE `order_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `orderId` (`orderId`),
  ADD KEY `fk_orderitems_menuitem` (`itemId`);

--
-- Indexes for table `reportsettings`
--
ALTER TABLE `reportsettings`
  ADD PRIMARY KEY (`styleId`),
  ADD UNIQUE KEY `uk_restaurant_key` (`restaurantId`,`key`);

--
-- Indexes for table `restaurants`
--
ALTER TABLE `restaurants`
  ADD PRIMARY KEY (`restaurantId`),
  ADD UNIQUE KEY `restaurantCode` (`restaurantCode`);

--
-- Indexes for table `tables`
--
ALTER TABLE `tables`
  ADD PRIMARY KEY (`tableId`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`userId`);

--
-- Indexes for table `mp_registry`
--
ALTER TABLE `mp_registry`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_registry_lookup` (`restaurantId`,`regId`,`description`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `auth_tokens`
--
ALTER TABLE `auth_tokens`
  MODIFY `tokenId` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `billDetail`
--
ALTER TABLE `billDetail`
  MODIFY `billDetailId` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `billMain`
--
ALTER TABLE `billMain`
  MODIFY `DocId` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `bill_series`
--
ALTER TABLE `bill_series`
  MODIFY `seriesId` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `menu_categories`
--
ALTER TABLE `menu_categories`
  MODIFY `categId` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `menu_items`
--
ALTER TABLE `menu_items`
  MODIFY `itemId` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `orderId` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `order_items`
--
ALTER TABLE `order_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `reportsettings`
--
ALTER TABLE `reportsettings`
  MODIFY `styleId` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `restaurants`
--
ALTER TABLE `restaurants`
  MODIFY `restaurantId` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `tables`
--
ALTER TABLE `tables`
  MODIFY `tableId` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `userId` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `mp_registry`
--
ALTER TABLE `mp_registry`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `billMain`
--
ALTER TABLE `billMain`
  ADD CONSTRAINT `bills_ibfk_2` FOREIGN KEY (`restaurantId`) REFERENCES `restaurants` (`restaurantId`) ON DELETE CASCADE,
  ADD CONSTRAINT `bills_ibfk_3` FOREIGN KEY (`seriesId`) REFERENCES `bill_series` (`seriesId`);

--
-- Constraints for table `bill_series`
--
ALTER TABLE `bill_series`
  ADD CONSTRAINT `bill_series_ibfk_1` FOREIGN KEY (`restaurantId`) REFERENCES `restaurants` (`restaurantId`) ON DELETE CASCADE;

--
-- Constraints for table `menu_items`
--
ALTER TABLE `menu_items`
  ADD CONSTRAINT `fk_menu_category` FOREIGN KEY (`category`) REFERENCES `menu_categories` (`categId`);

--
-- Constraints for table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`tableId`) REFERENCES `tables` (`tableId`) ON DELETE CASCADE,
  ADD CONSTRAINT `orders_ibfk_2` FOREIGN KEY (`waiterId`) REFERENCES `users` (`userId`) ON DELETE CASCADE;

--
-- Constraints for table `order_items`
--
ALTER TABLE `order_items`
  ADD CONSTRAINT `fk_orderitems_menuitem` FOREIGN KEY (`itemId`) REFERENCES `menu_items` (`itemId`),
  ADD CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`orderId`) REFERENCES `orders` (`orderId`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
