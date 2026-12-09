-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Oct 09, 2026 at 02:02 AM
-- Server version: 10.11.19-MariaDB-cll-lve
-- PHP Version: 8.4.26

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

--
-- Dumping data for table `auth_tokens`
--

INSERT INTO `auth_tokens` (`tokenId`, `token`, `userId`, `restaurantId`, `role`, `expiresAt`, `createdAt`) VALUES
(4, '75feb7cf601f1129506fbd93e2488c59853200a63f9fcb744cc4634df010b24e', 1, 1, 'Waiter', '2026-08-02 15:33:40', '2026-08-01 19:03:40'),
(14, '3fdf7e2b7bd3e84b5f29c2704a8885d062fd6302dd1f1fd24424a6cb1e6c649d', 1, 1, 'Waiter', '2026-08-02 16:16:21', '2026-08-01 19:46:21'),
(23, '86a549ae168748dbafb0047df5666a3628b8d20882ba17610d8d5c9e19a4c02e', 1, 1, 'Waiter', '2026-08-04 21:31:16', '2026-08-03 14:31:16'),
(25, '025a1125a5eaed7e88f1531078bc1413f6f37adc90d6d3422c455d7783d89646', 10, 1, 'Cashier', '2026-08-04 21:32:20', '2026-08-03 14:32:20'),
(28, '9ef70009627842e20f2e183525403ce85f9de07f98a59de786d468a90097d9fc', 1, 1, 'Waiter', '2026-08-05 07:48:47', '2026-08-04 00:48:47'),
(46, 'baf2bc9fcd6dead12cec383d07dc07c3f4e63e14f8f95fbff93688d9134d1352', 1, 1, 'Waiter', '2026-08-05 08:34:09', '2026-08-04 01:34:09'),
(52, '2ccb8664cd9bce43fbb21c23799360c5486bc5544cf55e6cf134853a291157f0', 1, 1, 'Waiter', '2026-08-06 09:21:02', '2026-08-05 02:21:02'),
(53, '3d8fe10a2bc042b67ada5ff6da19a68467c58f46feb271cea9e27d7142fa78c0', 1, 1, 'Waiter', '2026-08-06 09:46:13', '2026-08-05 02:46:13'),
(66, '132b0654c2b82ead25f8104fe48fe705e304749cd3009ce38131b473b6e29239', 10, 1, 'Cashier', '2026-08-06 12:48:20', '2026-08-05 05:48:20'),
(67, '4c836a00dbf00f19bf97ec0a246c5180417a37e3053b08ac5466fa33bfbf4978', 1, 1, 'Waiter', '2026-08-06 12:55:35', '2026-08-05 05:55:35'),
(73, '8bacc29a94e968248c04d0ec00903d6c3ee6acd48a1dadb52baf1214a0a206ba', 5, 2, 'Waiter', '2026-08-06 13:09:01', '2026-08-05 06:09:01'),
(74, '5bc028f730d7bd44dd0dc2e38601f096879104372f5409c95d827ec65074e3ca', 6, 2, 'Cashier', '2026-08-06 13:10:22', '2026-08-05 06:10:22'),
(83, '0770dfad83f6f5b6decb68ff8c4ea6eef792b8682f77d96902b84e990e21cb37', 12, 3, 'Waiter', '2026-08-07 09:44:54', '2026-08-06 02:44:54'),
(91, '1dbe8b0559a1116e8a4ac163db4956da231941e36dfa93301c2dcdfa50fe1b6c', 12, 3, 'Waiter', '2026-08-07 10:11:46', '2026-08-06 03:11:46'),
(97, 'b324b83287f3dae015a51e91e5df415cce6e5adf8065c60f215da4d63dabe002', 12, 3, 'Waiter', '2026-08-07 10:50:19', '2026-08-06 03:50:19'),
(99, '360666fe0f965134d7fcdf16afb76c2b5de217b2be64ccaff1472f17e0ea4e09', 12, 3, 'Waiter', '2026-08-07 10:59:04', '2026-08-06 03:59:04'),
(101, 'e01dc4ebc5210bb1b1737128f6d9e0e6e0224d3e9bc61e0c89d86bbcf54485d8', 12, 3, 'Waiter', '2026-08-09 15:34:28', '2026-08-08 08:34:28'),
(104, '0fca2cc165370962674fd9919ab8edd9df9f1f27f6bdeb6a2a9e7ac270d7dc62', 13, 3, 'Cashier', '2026-08-12 14:02:07', '2026-08-11 07:02:07'),
(105, '5aba0eafdbd09519bf63c1d39af2e266e5dab2302389abb46608e8886bca3662', 13, 3, 'Cashier', '2026-08-12 14:54:39', '2026-08-11 07:54:39'),
(106, '7f4d237df3c02cf7ab18ed8a504dedfd9b7fc184f7ca551c9e0e90b2924c731b', 13, 3, 'Cashier', '2026-08-12 14:58:39', '2026-08-11 07:58:39'),
(107, 'd754251c5818fa60ebb7719875a28bcd63f9b59903ea7a49c8d9dae4d40e0328', 13, 3, 'Cashier', '2026-08-12 18:15:08', '2026-08-11 11:15:08'),
(121, 'b8535467dce034099dbe8d1429e1ba63027ceee2e1b12103d9673bb711b1164f', 13, 3, 'Cashier', '2026-08-13 13:37:27', '2026-08-12 06:37:27'),
(123, '311831c19a58f62434d57d375d101dea8ad160c4abbe2cfd24263684932447c6', 15, 6, 'Admin', '2026-08-15 08:02:45', '2026-08-14 01:02:45'),
(124, '1c762bde5a6bcfdf2303218ba196281f5847bfb8c6df76c0245ce1ae79acbc01', 17, 7, 'Admin', '2026-08-15 08:12:51', '2026-08-14 01:12:51'),
(173, '28818a970d616de0156db4dd90f3fe2f9f599e3c1d2778af47e41f33e51f2787', 13, 3, 'Cashier', '2026-08-23 07:35:11', '2026-08-22 00:35:11'),
(174, '7e1cd6089a5256c35320b78bf9dc82a7b1a0d6e046badc124b64e217938cfd73', 11, 3, 'Admin', '2026-08-23 09:46:59', '2026-08-22 02:46:59'),
(185, '0163d4ac4db7451e259e72d2e4d9e2780fd95c08e747babf2f9f0df576b34f38', 11, 3, 'Admin', '2026-08-23 14:14:03', '2026-08-22 07:14:03'),
(186, '2a90f9242c4bc7bfd7ea85cd06511c7c9ad3e76e81fd92130eae4e2047a651ce', 11, 3, 'Admin', '2026-08-23 14:31:36', '2026-08-22 07:31:36'),
(192, '4606fc60129fa33b94ca1b2e995737df50a5503347dab72fd5171f8a93ebfbda', 11, 3, 'Admin', '2026-08-25 14:17:16', '2026-08-24 07:17:16'),
(202, '12b41644fc9a53ace01ceb3a3a8a17b46462cb8e39c39d9f9bee260c6a885c82', 11, 3, 'Admin', '2026-08-28 13:07:14', '2026-08-27 06:07:14'),
(204, '60f0b2acbae6f3b987ecd315f73ee7feaa134f9dc9aeed49a40e4be66ecb4ddc', 13, 3, 'Cashier', '2026-08-28 14:18:16', '2026-08-27 07:18:16'),
(214, 'cff6005a23c564e776df23dfa1f30603c29d0d21a21954e157ee313714a377d6', 11, 3, 'Admin', '2026-08-30 07:48:28', '2026-08-29 00:48:28'),
(215, 'cbaf6eb57c8bf5f7c53650b664e0ddf5b30f3ebc424519bd92cf43c8ba4bb00e', 11, 3, 'Admin', '2026-09-01 10:09:27', '2026-08-31 03:09:27'),
(216, 'f0bfc4ae01305ec37f75923bd95c1f91b56854b16a6a7295c842f9b351afcf8d', 11, 3, 'Admin', '2026-09-02 06:15:45', '2026-08-31 23:15:45'),
(219, '269716221f4fe4c1187f3edf2955ff7c7feebe524ea986997116148cd71b7bd6', 12, 3, 'Waiter', '2026-09-07 15:31:21', '2026-09-06 08:31:21'),
(222, '05af3fef78377641352072aa991062cc15be8045be555739cc5373abfd943eab', 11, 3, 'Admin', '2026-09-13 10:42:55', '2026-09-12 03:42:55'),
(254, '43ab4e3dcc59851d05312b8a2e77608a6adfb64706b76d5064f569c5365a9123', 14, 3, 'Chef', '2026-09-18 20:31:27', '2026-09-17 08:01:27'),
(255, '0a57a56049ba203c87cbd83c78aa01f1a108f3f38b8c9dec202db656fb2f5889', 14, 3, 'Chef', '2026-09-19 10:49:37', '2026-09-17 22:19:37'),
(262, 'ed3f4f8f50b3d6bad5e6346d9448916141210e4ee44c624253999bd2c5b91f20', 14, 3, 'Chef', '2026-09-19 11:16:41', '2026-09-17 22:46:41'),
(267, '7c79e06a38d455cf2acebc2e5076e2d3f8744236d79019fd7a4187382d7f7e94', 13, 3, 'Cashier', '2026-09-22 10:08:03', '2026-09-20 21:38:03'),
(268, 'a09cc06edde2098e9473aebc63ab85be528be1f3214b3cac80cae5c5b2c0ec13', 13, 3, 'Cashier', '2026-10-02 18:57:23', '2026-10-01 06:27:23');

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

--
-- Dumping data for table `billDetail`
--

INSERT INTO `billDetail` (`billDetailId`, `DocType`, `DocId`, `orderId`, `itemId`, `itemName`, `portionType`, `price`, `quantity`, `DateTime`) VALUES
(1, 'Sale', 21, 30, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1.00, '2026-08-24 11:24:50'),
(2, 'Sale', 21, 30, 3, 'Dal Makhni', 'FULL', 250.00, 2.00, '2026-08-24 11:24:50'),
(3, 'Sale', 21, 30, 11, 'ThumbsUp', 'FULL', 60.00, 2.00, '2026-08-24 11:24:50'),
(4, 'Sale', 21, 30, 1, 'Spring Roll', 'HALF', 85.00, 1.00, '2026-08-24 11:24:50'),
(5, 'Sale', 22, 29, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(6, 'Sale', 23, 31, 14, 'Chilli Mushroom', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(7, 'Sale', 23, 31, 14, 'Chilli Mushroom', 'HALF', 139.00, 1.00, '2026-08-24 11:24:50'),
(8, 'Sale', 23, 31, 3, 'Dal Makhni', 'FULL', 250.00, 1.00, '2026-08-24 11:24:50'),
(9, 'Sale', 23, 31, 11, 'ThumbsUp', 'FULL', 60.00, 3.00, '2026-08-24 11:24:50'),
(10, 'Sale', 23, 32, 14, 'Chilli Mushroom', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(11, 'Sale', 23, 32, 14, 'Chilli Mushroom', 'HALF', 139.00, 1.00, '2026-08-24 11:24:50'),
(12, 'Sale', 23, 32, 3, 'Dal Makhni', 'FULL', 250.00, 1.00, '2026-08-24 11:24:50'),
(13, 'Sale', 23, 32, 11, 'ThumbsUp', 'FULL', 60.00, 2.00, '2026-08-24 11:24:50'),
(14, 'Sale', 23, 33, 14, 'Chilli Mushroom', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(15, 'Sale', 23, 33, 14, 'Chilli Mushroom', 'HALF', 139.00, 1.00, '2026-08-24 11:24:50'),
(16, 'Sale', 23, 33, 3, 'Dal Makhni', 'FULL', 250.00, 1.00, '2026-08-24 11:24:50'),
(17, 'Sale', 23, 33, 11, 'ThumbsUp', 'FULL', 60.00, 2.00, '2026-08-24 11:24:50'),
(18, 'Sale', 24, 34, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1.00, '2026-08-24 11:24:50'),
(19, 'Sale', 24, 34, 7, 'Channa Masala', 'FULL', 250.00, 1.00, '2026-08-24 11:24:50'),
(20, 'Sale', 24, 34, 1, 'Spring Roll', 'FULL', 150.00, 1.00, '2026-08-24 11:24:50'),
(21, 'Sale', 24, 34, 8, 'Palak Corn', 'FULL', 250.00, 2.00, '2026-08-24 11:24:50'),
(22, 'Sale', 25, 35, 14, 'Chilli Mushroom', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(23, 'Sale', 26, 36, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(24, 'Sale', 27, 37, 7, 'Channa Masala', 'FULL', 250.00, 3.00, '2026-08-24 11:24:50'),
(25, 'Sale', 28, 39, 14, 'Chilli Mushroom', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(26, 'Sale', 28, 39, 3, 'Dal Makhni', 'FULL', 250.00, 1.00, '2026-08-24 11:24:50'),
(27, 'Sale', 28, 39, 7, 'Channa Masala', 'FULL', 250.00, 1.00, '2026-08-24 11:24:50'),
(28, 'Sale', 28, 39, 11, 'ThumbsUp', 'FULL', 60.00, 2.00, '2026-08-24 11:24:50'),
(29, 'Sale', 28, 39, 1, 'Spring Roll', 'HALF', 85.00, 2.00, '2026-08-24 11:24:50'),
(30, 'Sale', 29, 40, 4, 'Burger', 'FULL', 60.00, 1.00, '2026-08-24 11:24:50'),
(31, 'Sale', 30, 41, 4, 'Burger', 'FULL', 60.00, 1.00, '2026-08-24 11:24:50'),
(32, 'Sale', 30, 41, 5, 'Fries', 'FULL', 70.00, 1.00, '2026-08-24 11:24:50'),
(33, 'Sale', 30, 41, 6, 'Paneer Butter Masala', 'FULL', 300.00, 1.00, '2026-08-24 11:24:50'),
(34, 'Sale', 31, 38, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(35, 'Sale', 31, 38, 9, 'Honey Chilli Potato', 'HALF', 250.00, 1.00, '2026-08-24 11:24:50'),
(36, 'Sale', 31, 38, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(37, 'Sale', 31, 38, 3, 'Dal Makhni', 'FULL', 260.00, 1.00, '2026-08-24 11:24:50'),
(38, 'Sale', 31, 38, 11, 'ThumbsUp', 'FULL', 60.00, 4.00, '2026-08-24 11:24:50'),
(39, 'Sale', 32, 42, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(40, 'Sale', 32, 42, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(41, 'Sale', 32, 42, 10, 'Non-Veg Kabab', 'HALF', 120.00, 3.00, '2026-08-24 11:24:50'),
(42, 'Sale', 32, 42, 8, 'Palak Corn', 'FULL', 300.00, 1.00, '2026-08-24 11:24:50'),
(43, 'Sale', 33, 43, 14, 'Chilli Mushroom', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(44, 'Sale', 33, 43, 10, 'Non-Veg Kabab', 'FULL', 160.00, 1.00, '2026-08-24 11:24:50'),
(45, 'Sale', 34, 44, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(46, 'Sale', 35, 45, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(47, 'Sale', 35, 45, 3, 'Dal Makhni', 'HALF', 200.00, 1.00, '2026-08-24 11:24:50'),
(48, 'Sale', 36, 49, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(49, 'Sale', 37, 48, 1, 'Spring Roll', 'FULL', 160.00, 4.00, '2026-08-24 11:24:50'),
(50, 'Sale', 37, 48, 2, 'Manchurian', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(51, 'Sale', 38, 47, 14, 'Chilli Mushroom', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(52, 'Sale', 38, 47, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1.00, '2026-08-24 11:24:50'),
(53, 'Sale', 38, 47, 10, 'Non-Veg Kabab', 'FULL', 160.00, 1.00, '2026-08-24 11:24:50'),
(54, 'Sale', 39, 50, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(55, 'Sale', 40, 51, 14, 'Chilli Mushroom', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(56, 'Sale', 41, 52, 14, 'Chilli Mushroom', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(57, 'Sale', 41, 52, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1.00, '2026-08-24 11:24:50'),
(58, 'Sale', 42, 53, 14, 'Chilli Mushroom', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(59, 'Sale', 43, 54, 14, 'Chilli Mushroom', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(60, 'Sale', 43, 54, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1.00, '2026-08-24 11:24:50'),
(61, 'Sale', 43, 54, 8, 'Palak Corn', 'FULL', 250.00, 1.00, '2026-08-24 11:24:50'),
(62, 'Sale', 44, 55, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(63, 'Sale', 45, 56, 1, 'Spring Roll', 'FULL', 160.00, 1.00, '2026-08-24 11:24:50'),
(64, 'Sale', 46, 57, 14, 'Chilli Mushroom', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(65, 'Sale', 47, 58, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(66, 'Sale', 48, 59, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(67, 'Sale', 49, 61, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(68, 'Sale', 49, 61, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(69, 'Sale', 50, 62, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(70, 'Sale', 50, 63, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(71, 'Sale', 51, 64, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(72, 'Sale', 52, 65, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(73, 'Sale', 53, 66, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(74, 'Sale', 53, 66, 8, 'Palak Corn', 'FULL', 300.00, 1.00, '2026-08-24 11:24:50'),
(75, 'Sale', 53, 66, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(76, 'Sale', 54, 67, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(77, 'Sale', 54, 67, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(78, 'Sale', 55, 68, 1, 'Spring Roll', 'FULL', 160.00, 1.00, '2026-08-24 11:24:50'),
(79, 'Sale', 55, 68, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(80, 'Sale', 55, 68, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(81, 'Sale', 56, 69, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(82, 'Sale', 57, 71, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(83, 'Sale', 58, 70, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(84, 'Sale', 59, 72, 2, 'Manchurian', 'FULL', 180.00, 1.00, '2026-08-24 11:24:50'),
(85, 'Sale', 59, 73, 14, 'Chilli Mushroom', 'HALF', 146.00, 1.00, '2026-08-24 11:24:50'),
(86, 'Sale', 60, 74, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(87, 'Sale', 61, 75, 14, 'Chilli Mushroom', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(88, 'Sale', 61, 75, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1.00, '2026-08-24 11:24:50'),
(89, 'Sale', 61, 75, 10, 'Non-Veg Kabab', 'FULL', 160.00, 1.00, '2026-08-24 11:24:50'),
(90, 'Sale', 62, 78, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(91, 'Sale', 62, 78, 10, 'Non-Veg Kabab', 'FULL', 170.00, 2.00, '2026-08-24 11:24:50'),
(92, 'Sale', 62, 78, 7, 'Channa Masala', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(93, 'Sale', 63, 77, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(94, 'Sale', 64, 76, 14, 'Chilli Mushroom', 'FULL', 290.00, 2.00, '2026-08-24 11:24:50'),
(95, 'Sale', 65, 79, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1.00, '2026-08-24 11:24:50'),
(96, 'Sale', 65, 80, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(97, 'Sale', 66, 81, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1.00, '2026-08-24 11:24:50'),
(98, 'Sale', 66, 81, 10, 'Non-Veg Kabab', 'FULL', 160.00, 1.00, '2026-08-24 11:24:50'),
(99, 'Sale', 66, 82, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(100, 'Sale', 66, 82, 7, 'Channa Masala', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(101, 'Sale', 67, 83, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1.00, '2026-08-24 11:24:50'),
(102, 'Sale', 67, 84, 8, 'Palak Corn', 'FULL', 300.00, 1.00, '2026-08-24 11:24:50'),
(103, 'Sale', 67, 85, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(104, 'Sale', 68, 86, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1.00, '2026-08-24 11:24:50'),
(105, 'Sale', 68, 86, 7, 'Channa Masala', 'FULL', 250.00, 1.00, '2026-08-24 11:24:50'),
(106, 'Sale', 68, 87, 2, 'Manchurian', 'FULL', 180.00, 1.00, '2026-08-24 11:24:50'),
(107, 'Sale', 68, 87, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(108, 'Sale', 69, 88, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1.00, '2026-08-24 11:24:50'),
(109, 'Sale', 70, 90, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(110, 'Sale', 70, 90, 7, 'Channa Masala', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(111, 'Sale', 70, 90, 11, 'ThumbsUp', 'FULL', 0.00, 1.00, '2026-08-24 11:24:50'),
(112, 'Sale', 71, 89, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(113, 'Sale', 71, 89, 11, 'ThumbsUp', 'FULL', 60.00, 1.00, '2026-08-24 11:24:50'),
(114, 'Sale', 71, 89, 1, 'Spring Roll', 'FULL', 160.00, 1.00, '2026-08-24 11:24:50'),
(115, 'Sale', 72, 91, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(116, 'Sale', 72, 91, 7, 'Channa Masala', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(117, 'Sale', 72, 91, 11, 'ThumbsUp', 'FULL', 0.00, 1.00, '2026-08-24 11:24:50'),
(118, 'Sale', 72, 92, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(119, 'Sale', 72, 92, 7, 'Channa Masala', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(120, 'Sale', 72, 92, 11, 'ThumbsUp', 'FULL', 0.00, 1.00, '2026-08-24 11:24:50'),
(121, 'Sale', 72, 92, 3, 'Dal Makhni', 'FULL', 260.00, 1.00, '2026-08-24 11:24:50'),
(122, 'Sale', 73, 93, 7, 'Channa Masala', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(123, 'Sale', 73, 94, 7, 'Channa Masala', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(124, 'Sale', 73, 94, 3, 'Dal Makhni', 'FULL', 260.00, 1.00, '2026-08-24 11:24:50'),
(125, 'Sale', 74, 95, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(126, 'Sale', 74, 96, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(127, 'Sale', 74, 96, 7, 'Channa Masala', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(128, 'Sale', 75, 97, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(129, 'Sale', 75, 98, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(130, 'Sale', 75, 98, 9, 'Honey Chilli Potato', 'HALF', 200.00, 1.00, '2026-08-24 11:24:50'),
(131, 'Sale', 76, 99, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(132, 'Sale', 77, 100, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(133, 'Sale', 77, 100, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(134, 'Sale', 77, 100, 1, 'Spring Roll', 'FULL', 160.00, 1.00, '2026-08-24 11:24:50'),
(135, 'Sale', 77, 100, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(136, 'Sale', 78, 101, 7, 'Channa Masala', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(137, 'Sale', 78, 101, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(138, 'Sale', 78, 101, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(139, 'Sale', 79, 102, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(140, 'Sale', 79, 102, 10, 'Non-Veg Kabab', 'FULL', 170.00, 2.00, '2026-08-24 11:24:50'),
(141, 'Sale', 79, 102, 7, 'Channa Masala', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(142, 'Sale', 80, 103, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(143, 'Sale', 80, 103, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(144, 'Sale', 80, 103, 7, 'Channa Masala', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(145, 'Sale', 81, 104, 14, 'Chilli Mushroom', 'FULL', 290.00, 5.00, '2026-08-24 11:24:50'),
(146, 'Sale', 81, 104, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(147, 'Sale', 81, 104, 1, 'Spring Roll', 'FULL', 150.00, 1.00, '2026-08-24 11:24:50'),
(148, 'Sale', 81, 104, 11, 'ThumbsUp', 'FULL', 60.00, 1.00, '2026-08-24 11:24:50'),
(149, 'Sale', 81, 104, 2, 'Manchurian', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(150, 'Sale', 82, 105, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(151, 'Sale', 82, 105, 11, 'ThumbsUp', 'FULL', 60.00, 1.00, '2026-08-24 11:24:50'),
(152, 'Sale', 83, 106, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(153, 'Sale', 83, 106, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(154, 'Sale', 83, 106, 1, 'Spring Roll', 'FULL', 160.00, 1.00, '2026-08-24 11:24:50'),
(155, 'Sale', 84, 107, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(156, 'Sale', 84, 107, 9, 'Honey Chilli Potato', 'FULL', 330.00, 2.00, '2026-08-24 11:24:50'),
(157, 'Sale', 84, 107, 7, 'Channa Masala', 'FULL', 270.00, 2.00, '2026-08-24 11:24:50'),
(158, 'Sale', 84, 107, 10, 'Non-Veg Kabab', 'FULL', 160.00, 2.00, '2026-08-24 11:24:50'),
(159, 'Sale', 85, 108, 14, 'Chilli Mushroom', 'FULL', 290.00, 4.00, '2026-08-24 11:24:50'),
(160, 'Sale', 85, 108, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(161, 'Sale', 86, 109, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(162, 'Sale', 86, 109, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(163, 'Sale', 86, 109, 7, 'Channa Masala', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(164, 'Sale', 87, 110, 14, 'Chilli Mushroom', 'FULL', 270.00, 3.00, '2026-08-24 11:24:50'),
(165, 'Sale', 87, 110, 9, 'Honey Chilli Potato', 'FULL', 310.00, 2.00, '2026-08-24 11:24:50'),
(166, 'Sale', 87, 110, 8, 'Palak Corn', 'FULL', 250.00, 1.00, '2026-08-24 11:24:50'),
(167, 'Sale', 87, 110, 3, 'Dal Makhni', 'FULL', 250.00, 1.00, '2026-08-24 11:24:50'),
(168, 'Sale', 88, 111, 9, 'Honey Chilli Potato', 'FULL', 330.00, 2.00, '2026-08-24 11:24:50'),
(169, 'Sale', 88, 111, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(170, 'Sale', 89, 112, 14, 'Chilli Mushroom', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(171, 'Sale', 89, 112, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1.00, '2026-08-24 11:24:50'),
(172, 'Sale', 90, 113, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(173, 'Sale', 90, 113, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(174, 'Sale', 90, 113, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(175, 'Sale', 90, 113, 1, 'Spring Roll', 'FULL', 160.00, 2.00, '2026-08-24 11:24:50'),
(176, 'Sale', 91, 114, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(177, 'Sale', 91, 114, 7, 'Channa Masala', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(178, 'Sale', 92, 115, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(179, 'Sale', 92, 115, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(180, 'Sale', 92, 115, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(181, 'Sale', 92, 115, 7, 'Channa Masala', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(182, 'Sale', 92, 115, 3, 'Dal Makhni', 'FULL', 260.00, 1.00, '2026-08-24 11:24:50'),
(183, 'Sale', 93, 116, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(184, 'Sale', 93, 116, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(185, 'Sale', 93, 116, 10, 'Non-Veg Kabab', 'FULL', 170.00, 6.00, '2026-08-24 11:24:50'),
(186, 'Sale', 93, 116, 8, 'Palak Corn', 'FULL', 300.00, 1.00, '2026-08-24 11:24:50'),
(187, 'Sale', 94, 117, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(188, 'Sale', 94, 117, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(189, 'Sale', 94, 117, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(190, 'Sale', 94, 117, 8, 'Palak Corn', 'FULL', 300.00, 1.00, '2026-08-24 11:24:50'),
(191, 'Sale', 95, 118, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(192, 'Sale', 95, 118, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(193, 'Sale', 95, 118, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(194, 'Sale', 96, 119, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(195, 'Sale', 96, 119, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(196, 'Sale', 96, 119, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(197, 'Sale', 96, 119, 7, 'Channa Masala', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(198, 'Sale', 96, 119, 3, 'Dal Makhni', 'FULL', 260.00, 1.00, '2026-08-24 11:24:50'),
(199, 'Sale', 96, 119, 2, 'Manchurian', 'FULL', 180.00, 1.00, '2026-08-24 11:24:50'),
(200, 'Sale', 96, 119, 8, 'Palak Corn', 'FULL', 300.00, 1.00, '2026-08-24 11:24:50'),
(201, 'Sale', 96, 119, 1, 'Spring Roll', 'FULL', 160.00, 1.00, '2026-08-24 11:24:50'),
(202, 'Sale', 97, 120, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(203, 'Sale', 97, 120, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(204, 'Sale', 97, 120, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(205, 'Sale', 98, 121, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(206, 'Sale', 98, 121, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(207, 'Sale', 99, 123, 14, 'Chilli Mushroom', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(208, 'Sale', 99, 123, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1.00, '2026-08-24 11:24:50'),
(209, 'Sale', 100, 122, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(210, 'Sale', 101, 124, 14, 'Chilli Mushroom', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(211, 'Sale', 102, 125, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(212, 'Sale', 103, 126, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1.00, '2026-08-24 11:24:50'),
(213, 'Sale', 103, 126, 10, 'Non-Veg Kabab', 'FULL', 160.00, 1.00, '2026-08-24 11:24:50'),
(214, 'Sale', 104, 127, 14, 'Chilli Mushroom', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(215, 'Sale', 105, 128, 14, 'Chilli Mushroom', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(216, 'Sale', 105, 128, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1.00, '2026-08-24 11:24:50'),
(217, 'Sale', 106, 129, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(218, 'Sale', 107, 130, 14, 'Chilli Mushroom', 'FULL', 270.00, 2.00, '2026-08-24 11:24:50'),
(219, 'Sale', 107, 130, 7, 'Channa Masala', 'FULL', 250.00, 2.00, '2026-08-24 11:24:50'),
(220, 'Sale', 107, 130, 11, 'ThumbsUp', 'FULL', 60.00, 3.00, '2026-08-24 11:24:50'),
(221, 'Sale', 107, 130, 16, 'Ice Cream', 'FULL', 70.00, 1.00, '2026-08-24 11:24:50'),
(222, 'Sale', 107, 130, 17, 'Chocolate Ice cream', 'FULL', 90.00, 1.00, '2026-08-24 11:24:50'),
(223, 'Sale', 107, 130, 8, 'Palak Corn', 'HALF', 150.00, 1.00, '2026-08-24 11:24:50'),
(224, 'Sale', 108, 131, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(225, 'Sale', 108, 131, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(226, 'Sale', 108, 131, 11, 'ThumbsUp', 'FULL', 0.00, 1.00, '2026-08-24 11:24:50'),
(227, 'Sale', 108, 131, 7, 'Channa Masala', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(228, 'Sale', 109, 132, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(229, 'Sale', 109, 132, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(230, 'Sale', 109, 133, 3, 'Dal Makhni', 'FULL', 260.00, 1.00, '2026-08-24 11:24:50'),
(231, 'Sale', 110, 134, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(232, 'Sale', 110, 134, 11, 'ThumbsUp', 'FULL', 60.00, 1.00, '2026-08-24 11:24:50'),
(233, 'Sale', 111, 135, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(234, 'Sale', 111, 135, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(235, 'Sale', 111, 135, 11, 'ThumbsUp', 'FULL', 60.00, 1.00, '2026-08-24 11:24:50'),
(236, 'Sale', 112, 136, 14, 'Chilli Mushroom', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(237, 'Sale', 113, 137, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(238, 'Sale', 113, 137, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(239, 'Sale', 113, 137, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1.00, '2026-08-24 11:24:50'),
(240, 'Sale', 114, 138, 4, 'Burger', 'FULL', 60.00, 2.00, '2026-08-24 11:24:50'),
(241, 'Sale', 114, 138, 6, 'Paneer Butter Masala', 'FULL', 300.00, 1.00, '2026-08-24 11:24:50'),
(242, 'Sale', 115, 139, 4, 'Burger', 'FULL', 70.00, 4.00, '2026-08-24 11:24:50'),
(243, 'Sale', 115, 139, 5, 'Fries', 'FULL', 80.00, 4.00, '2026-08-24 11:24:50'),
(244, 'Sale', 116, 140, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(245, 'Sale', 116, 140, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(246, 'Sale', 117, 141, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(247, 'Sale', 118, 142, 14, 'Chilli Mushroom', 'FULL', 290.00, 2.00, '2026-08-24 11:24:50'),
(248, 'Sale', 119, 143, 14, 'Chilli Mushroom', 'FULL', 290.00, 1.00, '2026-08-24 11:24:50'),
(249, 'Sale', 119, 143, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1.00, '2026-08-24 11:24:50'),
(250, 'Sale', 120, 144, 68, 'Allu Tikki Grill Wrap', 'FULL', 129.00, 1.00, '2026-08-24 11:24:50'),
(251, 'Sale', 120, 144, 75, 'Chicken Grill Wrap', 'FULL', 169.00, 1.00, '2026-08-24 11:24:50'),
(252, 'Sale', 120, 144, 80, 'Fish Fry Wrap', 'FULL', 229.00, 1.00, '2026-08-24 11:24:50'),
(253, 'Sale', 120, 144, 39, 'Cheese Pizza', 'FULL', 230.00, 1.00, '2026-08-24 11:24:50'),
(254, 'Sale', 121, 146, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(255, 'Sale', 121, 146, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(256, 'Sale', 121, 146, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(257, 'Sale', 122, 147, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(258, 'Sale', 122, 147, 346, 'Hell', 'FULL', 80.00, 1.00, '2026-08-24 11:24:50'),
(259, 'Sale', 123, 148, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 3.00, '2026-08-24 11:24:50'),
(260, 'Sale', 123, 148, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(261, 'Sale', 123, 148, 346, 'Hell', 'FULL', 80.00, 2.00, '2026-08-24 11:24:50'),
(262, 'Sale', 124, 149, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(263, 'Sale', 124, 149, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(264, 'Sale', 124, 149, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(265, 'Sale', 125, 150, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(266, 'Sale', 125, 150, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(267, 'Sale', 125, 150, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(268, 'Sale', 126, 151, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(269, 'Sale', 126, 151, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(270, 'Sale', 126, 151, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(271, 'Sale', 126, 151, 346, 'Hell', 'FULL', 80.00, 1.00, '2026-08-24 11:24:50'),
(272, 'Sale', 127, 152, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(273, 'Sale', 127, 152, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(274, 'Sale', 127, 152, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(275, 'Sale', 128, 145, 302, 'Butter Chicken', 'FULL', 549.00, 1.00, '2026-08-24 11:24:50'),
(276, 'Sale', 128, 145, 307, 'Chicken Methi Malai', 'FULL', 549.00, 1.00, '2026-08-24 11:24:50'),
(277, 'Sale', 129, 154, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 3.00, '2026-08-24 11:24:50'),
(278, 'Sale', 129, 154, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(279, 'Sale', 129, 154, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(280, 'Sale', 130, 149, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(281, 'Sale', 130, 149, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(282, 'Sale', 130, 149, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(283, 'Sale', 131, 153, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(284, 'Sale', 131, 153, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(285, 'Sale', 131, 153, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(286, 'Sale', 131, 153, 21, 'Mushroom Burger', 'FULL', 65.00, 1.00, '2026-08-24 11:24:50'),
(287, 'Sale', 131, 153, 23, 'Paneer Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(288, 'Sale', 132, 159, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 2.00, '2026-08-24 11:24:50'),
(289, 'Sale', 132, 159, 414, 'Chocolate Shake', 'FULL', 149.00, 2.00, '2026-08-24 11:24:50'),
(290, 'Sale', 133, 157, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(291, 'Sale', 133, 157, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(292, 'Sale', 133, 157, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(293, 'Sale', 133, 157, 346, 'Hell', 'FULL', 80.00, 1.00, '2026-08-24 11:24:50'),
(294, 'Sale', 134, 160, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(295, 'Sale', 134, 160, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(296, 'Sale', 134, 160, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(297, 'Sale', 134, 160, 28, 'Chicken Tikki Burger', 'FULL', 109.00, 1.00, '2026-08-24 11:24:50'),
(298, 'Sale', 134, 160, 346, 'Hell', 'FULL', 80.00, 1.00, '2026-08-24 11:24:50'),
(299, 'Sale', 135, 158, 48, 'B.B.Q. Chicken Pizza', 'FULL', 300.00, 1.00, '2026-08-24 11:24:50'),
(300, 'Sale', 136, 155, 54, 'All Meat Pizza', 'FULL', 310.00, 1.00, '2026-08-24 11:24:50'),
(301, 'Sale', 136, 155, 40, 'Cheese Corn Pizza', 'FULL', 270.00, 1.00, '2026-08-24 11:24:50'),
(302, 'Sale', 137, 161, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(303, 'Sale', 137, 161, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(304, 'Sale', 137, 161, 23, 'Paneer Burger', 'FULL', 119.00, 2.00, '2026-08-24 11:24:50'),
(305, 'Sale', 137, 161, 27, 'FFC Special Burger', 'FULL', 159.00, 1.00, '2026-08-24 11:24:50'),
(306, 'Sale', 138, 162, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(307, 'Sale', 138, 162, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1.00, '2026-08-24 11:24:50'),
(308, 'Purchase', 308, NULL, 422, 'Bun', NULL, NULL, 10.00, '2026-08-24 11:51:12'),
(309, 'Purchase', 309, NULL, 423, 'Aloo Patty', NULL, NULL, 10.00, '2026-08-24 11:53:11'),
(310, 'Purchase', 310, NULL, 424, 'Paneer', NULL, NULL, 2.00, '2026-08-24 11:53:28'),
(311, 'Sale', 144, 168, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1.00, '2026-08-24 12:03:05'),
(312, 'Sale', 144, 168, 22, 'Double Tikki Burger', 'FULL', 90.00, 1.00, '2026-08-24 12:03:05'),
(313, 'RawMaterial', 144, 168, 422, 'Bun', NULL, NULL, 1.00, '2026-08-24 12:03:05'),
(314, 'RawMaterial', 144, 168, 423, 'Aloo Patty', NULL, NULL, 2.00, '2026-08-24 12:03:05'),
(315, 'Purchase', 315, NULL, 422, 'Bun', NULL, NULL, 5.00, '2026-08-24 23:56:22'),
(316, 'Purchase', 316, NULL, 424, 'Paneer', NULL, NULL, 0.50, '2026-08-25 07:04:46'),
(317, 'Purchase', 317, NULL, 422, 'Bun', NULL, NULL, 2.00, '2026-08-25 07:05:29'),
(318, 'Purchase', 318, NULL, 423, 'Aloo Patty', NULL, NULL, 5.00, '2026-08-25 12:44:24'),
(319, 'Purchase', 319, NULL, 423, 'Aloo Patty', NULL, NULL, 10.00, '2026-08-27 19:43:01'),
(320, 'Purchase', 320, NULL, 425, 'PIZZA BASE', NULL, NULL, 5.00, '2026-08-27 19:47:58'),
(321, 'Sale', 145, 169, 54, 'All Meat Pizza', 'FULL', 310.00, 2.00, '2026-08-27 19:49:07'),
(322, 'RawMaterial', 145, 169, 425, 'PIZZA BASE', NULL, NULL, 2.00, '2026-08-27 19:49:07'),
(323, 'Sale', 146, 163, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1.00, '2026-08-28 15:17:06'),
(324, 'Sale', 147, 164, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1.00, '2026-08-28 15:17:23'),
(325, 'Sale', 148, 165, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1.00, '2026-08-28 15:17:48'),
(326, 'Sale', 149, 166, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1.00, '2026-08-28 15:18:00'),
(327, 'Sale', 150, 167, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1.00, '2026-08-28 15:18:22'),
(328, 'Sale', 151, 170, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1.00, '2026-09-17 20:27:25'),
(329, 'Sale', 151, 170, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1.00, '2026-09-17 20:27:25'),
(330, 'Sale', 151, 170, 54, 'All Meat Pizza', 'FULL', 310.00, 3.00, '2026-09-17 20:27:25'),
(331, 'RawMaterial', 151, 170, 425, 'PIZZA BASE', NULL, NULL, 3.00, '2026-09-17 20:27:25'),
(332, 'Sale', 152, 171, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 2.00, '2026-10-03 13:15:00'),
(333, 'Sale', 152, 171, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1.00, '2026-10-03 13:15:00');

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

--
-- Dumping data for table `billMain`
--

INSERT INTO `billMain` (`DocId`, `DocType`, `userId`, `restaurantId`, `tableId`, `seriesId`, `billNo`, `pDocNo`, `NetAmt`, `discountableAmt`, `nonDiscountableAmt`, `discountPercent`, `discountAmt`, `paymentMethod`, `customerName`, `customerPhone`, `paidAt`, `seriesName`, `billDate`, `ROAmt`, `GSTPer`, `GSTAmt`, `VATPer`, `VATAmt`, `AssAmtGST`, `AssAmtVAT`, `CGSTRate`, `CGSTAmt`, `SGSTRate`, `SGSTAmt`, `SurAmt`, `billAmt`) VALUES
(11, 'Sale', NULL, 1, NULL, 3, 1, NULL, 350.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Rahul', '9815466112', '2026-06-19 17:15:31', 'Demo1-A', '2026-06-19', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 350.00),
(12, 'Sale', NULL, 1, 1, 4, 1, NULL, 1989.00, 0.00, 0.00, 0.00, 0.00, 'Card', 'Test Customer', '9814566778', '2026-06-19 17:16:23', 'Demo1-B', '2026-06-19', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1989.00),
(13, 'Sale', NULL, 1, NULL, 3, 2, NULL, 330.00, 0.00, 0.00, 0.00, 0.00, 'UPI', 'Sanchit', '123456780', '2026-06-19 17:19:47', 'Demo1-A', '2026-06-19', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 330.00),
(14, 'Sale', NULL, 1, 2, 3, 3, NULL, 350.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-06-19 17:22:13', 'Demo1-A', '2026-06-19', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 350.00),
(15, 'Sale', NULL, 1, 1, 3, 4, NULL, 620.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Test Customer', '9814566778', '2026-06-19 17:48:46', 'Demo1-A', '2026-06-19', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 620.00),
(16, 'Sale', NULL, 1, NULL, 3, 5, NULL, 290.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Demo Customer2', '', '2026-06-19 17:50:11', 'Demo1-A', '2026-06-19', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 290.00),
(17, 'Sale', NULL, 1, NULL, 3, 6, NULL, 290.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-06-20 13:29:40', 'Demo1-A', '2026-06-20', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 290.00),
(18, 'Sale', NULL, 1, NULL, 3, 7, NULL, 330.00, 0.00, 0.00, 0.00, 0.00, 'Card', 'Test 2', '', '2026-06-20 13:31:34', 'Demo1-A', '2026-06-18', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 330.00),
(19, 'Sale', NULL, 1, NULL, 3, 8, NULL, 380.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Demo customer', '', '2026-06-20 14:10:14', 'Demo1-A', '2026-06-20', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 380.00),
(20, 'Sale', NULL, 1, NULL, 3, 9, NULL, 290.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Test Customer', '9814566778', '2026-06-20 14:19:00', 'Demo1-A', '2026-06-20', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 290.00),
(21, 'Sale', NULL, 1, 2, 3, 10, NULL, 1015.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Rahul', '9815466112', '2026-06-22 14:01:35', 'Demo1-A', '2026-06-22', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1015.00),
(22, 'Sale', NULL, 1, NULL, 3, 11, NULL, 290.00, 0.00, 0.00, 0.00, 0.00, 'UPI', 'bcad', '7859632154', '2026-06-22 14:03:07', 'Demo1-A', '2026-06-22', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 290.00),
(23, 'Sale', NULL, 1, 1, 3, 12, NULL, 2397.00, 0.00, 0.00, 0.00, 0.00, 'Cash', '9814566772', 'aaaa', '2026-06-22 14:10:40', 'Demo1-A', '2026-06-22', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 2397.00),
(24, 'Sale', NULL, 1, 2, 3, 13, NULL, 1210.00, 0.00, 0.00, 0.00, 0.00, 'UPI', NULL, NULL, '2026-06-22 14:12:43', 'Demo1-A', '2026-06-22', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1210.00),
(25, 'Sale', NULL, 1, 1, 3, 14, NULL, 270.00, 0.00, 0.00, 0.00, 0.00, 'Card', NULL, NULL, '2026-06-22 15:08:46', 'Demo1-A', '2026-06-22', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 270.00),
(26, 'Sale', NULL, 1, NULL, 3, 15, NULL, 330.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'hello takeaway', '9814966112', '2026-06-24 12:53:29', 'Demo1-A', '2026-06-24', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 330.00),
(27, 'Sale', NULL, 1, 3, 3, 16, NULL, 750.00, 0.00, 0.00, 0.00, 0.00, 'UPI', 'NewBill Customer', '9815466110', '2026-06-27 15:32:15', 'Demo1-A', '2026-06-27', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 750.00),
(28, 'Sale', NULL, 1, 2, 3, 17, NULL, 1060.00, 0.00, 0.00, 0.00, 0.00, 'Card', 'Sanchit Joshi', '6239733021', '2026-06-27 15:37:03', 'Demo1-A', '2026-06-27', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1060.00),
(29, 'Sale', NULL, 2, 4, 5, 1, NULL, 60.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-06-27 15:40:21', 'Demo2-A', '2026-06-27', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 60.00),
(30, 'Sale', NULL, 2, 5, 5, 2, NULL, 430.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-06-27 15:55:54', 'Demo2-A', '2026-06-27', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 430.00),
(31, 'Sale', NULL, 1, NULL, 3, 18, NULL, 1370.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Counter customer', '9814366110', '2026-06-29 14:53:46', 'Demo1-A', '2026-06-29', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1370.00),
(32, 'Sale', NULL, 1, NULL, 3, 19, NULL, 1280.00, 0.00, 0.00, 0.00, 0.00, 'Card', 'Demo Customer', '9814166110', '2026-06-29 15:27:13', 'Demo1-A', '2026-06-29', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1280.00),
(33, 'Sale', NULL, 1, 2, 3, 20, NULL, 430.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Counter customer', '9814366110', '2026-06-30 13:41:38', 'Demo1-A', '2026-06-30', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 430.00),
(34, 'Sale', NULL, 1, NULL, 3, 21, NULL, 330.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Thermal Customer', '', '2026-06-30 13:46:43', 'Demo1-A', '2026-06-30', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 330.00),
(35, 'Sale', NULL, 1, 2, 3, 22, NULL, 490.00, 0.00, 0.00, 0.00, 0.00, 'UPI', 'Sanchit Joshi', '', '2026-07-07 18:03:33', 'Demo1-A', '2026-07-07', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 490.00),
(36, 'Sale', NULL, 1, NULL, 3, 23, NULL, 290.00, 0.00, 0.00, 0.00, 0.00, 'Card', 'Hello Customer', '', '2026-07-07 18:10:53', 'Demo1-A', '2026-07-07', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 290.00),
(37, 'Sale', NULL, 1, 3, 3, 24, NULL, 810.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-07-07 18:11:16', 'Demo1-A', '2026-07-07', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 810.00),
(38, 'Sale', NULL, 1, 1, 3, 25, NULL, 740.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-07-07 18:11:31', 'Demo1-A', '2026-07-07', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 740.00),
(39, 'Sale', NULL, 1, 2, 3, 26, NULL, 290.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-07-08 13:01:09', 'Demo1-A', '2026-07-08', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 290.00),
(40, 'Sale', NULL, 1, 1, 3, 27, NULL, 270.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-07-08 13:01:19', 'Demo1-A', '2026-07-08', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 270.00),
(41, 'Sale', NULL, 1, 3, 3, 28, NULL, 580.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-07-08 13:01:30', 'Demo1-A', '2026-07-08', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 580.00),
(42, 'Sale', NULL, 1, 1, 3, 29, NULL, 270.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-07-08 13:11:02', 'Demo1-A', '2026-07-08', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 270.00),
(43, 'Sale', NULL, 1, 1, 3, 30, NULL, 830.00, 0.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-07-08 13:29:43', 'Demo1-A', '2026-07-08', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 830.00),
(44, 'Sale', NULL, 1, 3, 3, 31, NULL, 330.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-07-08 13:29:56', 'Demo1-A', '2026-07-08', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 330.00),
(45, 'Sale', NULL, 1, NULL, 3, 32, NULL, 160.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-07-08 13:30:06', 'Demo1-A', '2026-07-08', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 160.00),
(46, 'Sale', NULL, 1, 1, 3, 33, NULL, 270.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-07-08 13:39:59', 'Demo1-A', '2026-07-08', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 270.00),
(47, 'Sale', NULL, 1, NULL, 3, 34, NULL, 330.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-07-08 13:44:08', 'Demo1-A', '2026-07-08', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 330.00),
(48, 'Sale', NULL, 1, 2, 3, 35, NULL, 290.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-07-08 14:13:26', 'Demo1-A', '2026-07-08', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 290.00),
(49, 'Sale', NULL, 1, 1, 3, 36, NULL, 620.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-07-09 18:10:49', 'Demo1-A', '2026-07-09', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 620.00),
(50, 'Sale', NULL, 1, 3, 3, 37, NULL, 620.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-07-09 18:10:58', 'Demo1-A', '2026-07-09', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 620.00),
(51, 'Sale', NULL, 1, 2, 3, 38, NULL, 290.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-07-09 18:45:02', 'Demo1-A', '2026-07-09', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 290.00),
(52, 'Sale', NULL, 1, 1, 3, 39, NULL, 290.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-07-09 18:45:12', 'Demo1-A', '2026-07-09', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 290.00),
(53, 'Sale', NULL, 1, 1, 3, 40, NULL, 800.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-07-10 13:57:29', 'Demo1-A', '2026-07-10', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 800.00),
(54, 'Sale', NULL, 1, 1, 3, 41, NULL, 620.00, 0.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-07-10 14:19:29', 'Demo1-A', '2026-07-10', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 620.00),
(55, 'Sale', NULL, 1, 2, 3, 42, NULL, 660.00, 0.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-07-10 15:38:12', 'Demo1-A', '2026-07-10', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 660.00),
(56, 'Sale', NULL, 1, 1, 3, 43, NULL, 290.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-07-10 15:45:37', 'Demo1-A', '2026-07-10', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 290.00),
(57, 'Sale', NULL, 1, 2, 3, 44, NULL, 290.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Test Customer', '', '2026-07-10 16:24:08', 'Demo1-A', '2026-07-10', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 290.00),
(58, 'Sale', NULL, 1, NULL, 3, 45, NULL, 290.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Hello', '', '2026-07-10 16:24:22', 'Demo1-A', '2026-07-10', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 290.00),
(59, 'Sale', NULL, 1, 3, 3, 46, NULL, 326.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Sanchit Joshi', '', '2026-07-13 18:13:37', 'Demo1-A', '2026-07-13', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 326.00),
(60, 'Sale', NULL, 1, 1, 3, 47, NULL, 330.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Test', '', '2026-07-13 18:13:49', 'Demo1-A', '2026-07-13', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 330.00),
(61, 'Sale', NULL, 1, 2, 3, 48, NULL, 740.00, 0.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-07-13 18:14:00', 'Demo1-A', '2026-07-13', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 740.00),
(62, 'Sale', NULL, 1, 3, 3, 49, NULL, 940.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'A', '', '2026-07-15 13:51:57', 'Demo1-A', '2026-07-15', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 940.00),
(63, 'Sale', NULL, 1, 2, 3, 50, NULL, 290.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Aa', '', '2026-07-15 13:52:21', 'Demo1-A', '2026-07-15', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 290.00),
(64, 'Sale', NULL, 1, 1, 3, 51, NULL, 580.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Aaa', '', '2026-07-15 13:52:31', 'Demo1-A', '2026-07-15', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 580.00),
(65, 'Sale', NULL, 1, 1, 3, 52, NULL, 480.00, 0.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-07-15 18:08:27', 'Demo1-A', '2026-07-15', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 480.00),
(66, 'Sale', NULL, 1, 2, 3, 53, NULL, 910.00, 0.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-07-15 18:08:36', 'Demo1-A', '2026-07-15', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 910.00),
(67, 'Sale', NULL, 1, 3, 3, 54, NULL, 780.00, 0.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-07-15 18:08:44', 'Demo1-A', '2026-07-15', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 780.00),
(68, 'Sale', NULL, 1, 1, 3, 55, NULL, 1070.00, 0.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-07-17 14:24:22', 'Demo1-A', '2026-07-17', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1070.00),
(69, 'Sale', NULL, 1, 2, 3, 56, NULL, 310.00, 0.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-07-17 14:24:31', 'Demo1-A', '2026-07-17', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 310.00),
(70, 'Sale', NULL, 1, 3, 3, 57, NULL, 560.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Sanchit Joshi', '', '2026-07-17 14:24:39', 'Demo1-A', '2026-07-17', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 560.00),
(71, 'Sale', NULL, 1, NULL, 3, 58, NULL, 390.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Abcd Customer', '', '2026-07-17 14:24:46', 'Demo1-A', '2026-07-17', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 390.00),
(72, 'Sale', NULL, 1, 3, 3, 59, NULL, 1380.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Sanchit Joshi', '', '2026-07-17 14:27:01', 'Demo1-A', '2026-07-17', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1380.00),
(73, 'Sale', NULL, 1, 1, 3, 60, NULL, 800.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'aa', '', '2026-07-17 19:09:02', 'Demo1-A', '2026-07-17', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 800.00),
(74, 'Sale', NULL, 1, 3, 3, 61, NULL, 930.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'aa', '', '2026-07-17 19:09:09', 'Demo1-A', '2026-07-17', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 930.00),
(75, 'Sale', NULL, 1, 2, 3, 62, NULL, 860.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'abcdcustomer', '', '2026-07-17 19:09:16', 'Demo1-A', '2026-07-17', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 860.00),
(76, 'Sale', NULL, 1, 1, 3, 63, NULL, 290.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'abcdefgh', '', '2026-07-17 19:24:05', 'Demo1-A', '2026-07-17', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 290.00),
(77, 'Sale', NULL, 1, 1, 3, 64, NULL, 950.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'afasdfad', '', '2026-07-21 13:12:39', 'Demo1-A', '2026-07-21', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 950.00),
(78, 'Sale', NULL, 1, 3, 3, 65, NULL, 770.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'abcdefgh', '', '2026-07-21 13:12:49', 'Demo1-A', '2026-07-21', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 770.00),
(79, 'Sale', NULL, 1, 1, 3, 66, NULL, 900.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'hi', '', '2026-07-21 13:54:24', 'Demo1-A', '2026-07-21', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 900.00),
(80, 'Sale', NULL, 1, 2, 3, 67, NULL, 770.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'test demo', '', '2026-07-21 13:54:37', 'Demo1-A', '2026-07-21', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 770.00),
(81, 'Sale', NULL, 1, 1, 3, 68, NULL, 2000.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'aa', '', '2026-07-21 17:42:06', 'Demo1-A', '2026-07-21', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 2000.00),
(82, 'Sale', NULL, 1, 2, 3, 69, NULL, 350.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'a1', '', '2026-07-21 17:42:15', 'Demo1-A', '2026-07-21', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 350.00),
(83, 'Sale', NULL, 1, 3, 3, 70, NULL, 780.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'aa', '', '2026-07-21 17:42:23', 'Demo1-A', '2026-07-21', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 780.00),
(84, 'Sale', NULL, 1, 2, 3, 71, NULL, 1810.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'abcdefgh', '', '2026-07-22 00:20:27', 'Demo1-A', '2026-07-22', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1810.00),
(85, 'Sale', NULL, 1, 1, 3, 72, NULL, 1490.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'asdfda', '', '2026-07-22 00:20:34', 'Demo1-A', '2026-07-22', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1490.00),
(86, 'Sale', NULL, 1, 3, 3, 73, NULL, 890.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'abcxd', '', '2026-07-22 00:20:40', 'Demo1-A', '2026-07-22', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 890.00),
(87, 'Sale', NULL, 1, 1, 3, 74, NULL, 1930.00, 0.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-07-22 00:58:26', 'Demo1-A', '2026-07-22', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1930.00),
(88, 'Sale', NULL, 1, 2, 3, 75, NULL, 950.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'a', '', '2026-07-22 00:58:35', 'Demo1-A', '2026-07-22', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 950.00),
(89, 'Sale', NULL, 1, 1, 3, 76, NULL, 580.00, 0.00, 0.00, 0.00, 0.00, 'UPI', 'NewBill Customer', '9815466110', '2026-07-23 13:18:56', 'Demo1-A', '2026-07-23', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 580.00),
(90, 'Sale', NULL, 1, 2, 3, 77, NULL, 1110.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'b', '', '2026-07-23 13:33:16', 'Demo1-A', '2026-07-23', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1110.00),
(91, 'Sale', NULL, 1, NULL, 3, 78, NULL, 440.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'abcd', '', '2026-07-23 14:22:33', 'Demo1-A', '2026-07-23', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 440.00),
(92, 'Sale', NULL, 1, NULL, 3, 79, NULL, 1320.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'aaa', '', '2026-07-23 15:49:56', 'Demo1-A', '2026-07-23', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1320.00),
(93, 'Sale', NULL, 1, NULL, 3, 80, NULL, 1940.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'aaaaaa', '', '2026-07-23 15:50:41', 'Demo1-A', '2026-07-23', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1940.00),
(94, 'Sale', NULL, 1, NULL, 3, 81, NULL, 1090.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'bcda', '', '2026-07-23 17:36:52', 'Demo1-A', '2026-07-23', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1090.00),
(95, 'Sale', NULL, 1, NULL, 3, 82, NULL, 790.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Sanchit Joshi', '', '2026-07-25 18:28:01', 'Demo1-A', '2026-07-25', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 790.00),
(96, 'Sale', NULL, 1, NULL, 3, 83, NULL, 1960.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Sanchit Joshi', '9814966110', '2026-07-27 00:09:45', 'Demo1-A', '2026-07-27', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1960.00),
(97, 'Sale', NULL, 1, NULL, 3, 84, NULL, 790.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Sanchit', '', '2026-07-27 13:36:59', 'Demo1-A', '2026-07-27', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 790.00),
(98, 'Sale', NULL, 1, NULL, 3, 85, NULL, 620.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'abcd', '', '2026-07-27 13:53:52', 'Demo1-A', '2026-07-27', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 620.00),
(99, 'Sale', NULL, 1, 1, 3, 86, NULL, 580.00, 0.00, 0.00, 0.00, 0.00, 'Cash', NULL, NULL, '2026-08-01 13:11:15', 'Demo1-A', '2026-08-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 580.00),
(100, 'Sale', NULL, 1, NULL, 3, 87, NULL, 290.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'aa', '', '2026-08-01 13:12:03', 'Demo1-A', '2026-08-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 290.00),
(101, 'Sale', NULL, 1, 1, 3, 88, NULL, 270.00, 0.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-08-01 18:56:49', 'Demo1-A', '2026-08-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 270.00),
(102, 'Sale', NULL, 1, 1, 3, 89, NULL, 330.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'abc', '', '2026-08-01 19:04:18', 'Demo1-A', '2026-08-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 330.00),
(103, 'Sale', NULL, 1, 1, 3, 90, NULL, 470.00, 0.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-08-01 19:19:08', 'Demo1-A', '2026-08-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 470.00),
(104, 'Sale', NULL, 1, 1, 3, 91, NULL, 270.00, 0.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-08-01 19:22:39', 'Demo1-A', '2026-08-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 270.00),
(105, 'Sale', NULL, 1, 1, 3, 92, NULL, 580.00, 0.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-08-01 19:42:24', 'Demo1-A', '2026-08-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 580.00),
(106, 'Sale', NULL, 1, 1, 3, 93, NULL, 330.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Abcd', '', '2026-08-04 01:05:06', 'Demo1-A', '2026-08-04', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 330.00),
(107, 'Sale', NULL, 1, 2, 3, 94, NULL, 1530.00, 0.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-08-04 01:32:28', 'Demo1-A', '2026-08-04', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1530.00),
(108, 'Sale', NULL, 1, 1, 3, 95, NULL, 770.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Sanchit', '', '2026-08-04 02:00:44', 'Demo1-A', '2026-08-04', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 770.00),
(109, 'Sale', NULL, 1, 1, 3, 96, NULL, 760.00, 0.00, 0.00, 0.00, 0.00, 'Cash', 'Sanchit Joshi', '9814266117', '2026-08-05 03:27:44', 'Demo1-A', '2026-08-05', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 760.00),
(110, 'Sale', NULL, 1, NULL, 3, 97, NULL, 321.00, 290.00, 60.00, 10.00, 29.00, 'UPI', 'Ramesh', '', '2026-08-05 05:06:35', 'Demo1-A', '2026-08-05', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 321.00),
(111, 'Sale', NULL, 1, NULL, 3, 98, NULL, 680.00, 620.00, 60.00, 0.00, 0.00, 'Cash', 'Sanchit', '', '2026-08-05 05:23:23', 'Demo1-A', '2026-08-05', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 680.00),
(112, 'Sale', NULL, 1, 3, 3, 99, NULL, 270.00, 270.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-08-05 05:33:31', 'Demo1-A', '2026-08-05', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 270.00),
(113, 'Sale', NULL, 1, 1, 3, 100, NULL, 790.00, 790.00, 0.00, 0.00, 0.00, 'Cash', 'Sanchit', '', '2026-08-05 05:35:46', 'Demo1-A', '2026-08-05', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 790.00),
(114, 'Sale', NULL, 2, 5, 5, 3, NULL, 420.00, 420.00, 0.00, 0.00, 0.00, 'Cash', 'customer care', '9814012345', '2026-08-05 06:00:36', 'Demo2-A', '2026-08-04', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 420.00),
(115, 'Sale', NULL, 2, 4, 5, 4, NULL, 600.00, 600.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-08-05 06:11:15', 'Demo2-A', '2026-08-05', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 600.00),
(116, 'Sale', NULL, 1, NULL, 3, 101, NULL, 620.00, 620.00, 0.00, 0.00, 0.00, 'Cash', 'Sanchit', '9814066112', '2026-08-05 12:12:56', 'Demo1-A', '2026-08-06', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 620.00),
(117, 'Sale', NULL, 1, NULL, 3, 102, NULL, 290.00, 290.00, 0.00, 0.00, 0.00, 'Cash', 'Ramesh', '9814966113', '2026-08-05 12:14:09', 'Demo1-A', '2026-08-03', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 290.00),
(118, 'Sale', NULL, 1, NULL, 3, 103, NULL, 580.00, 580.00, 0.00, 0.00, 0.00, 'Cash', 'hi', '', '2026-08-05 12:27:47', 'Demo1-A', '2026-08-02', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 580.00),
(119, 'Sale', NULL, 1, NULL, 3, 104, NULL, 620.00, 620.00, 0.00, 0.00, 0.00, 'Cash', 'Helo', '', '2026-08-05 12:38:27', 'Demo1-A', '2026-08-06', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 620.00),
(120, 'Sale', NULL, 3, 7, 7, 1, NULL, 704.30, 527.00, 230.00, 10.00, 52.70, 'Cash', 'RAJESH JOSHI', '9814066110', '2026-08-06 03:03:07', 'Demo3-A', '2026-08-06', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 704.30),
(121, 'Sale', NULL, 3, NULL, 7, 2, NULL, 357.00, 357.00, 0.00, 0.00, 0.00, 'Cash', 'Test Order', '', '2026-08-11 07:03:15', 'Demo3-A', '2026-08-11', 0.14, 5.00, 17.86, NULL, NULL, 357.00, 0.00, 2.50, 8.93, 2.50, 8.93, NULL, 357.00),
(122, 'Sale', NULL, 3, NULL, 7, 3, NULL, 199.00, 199.00, 0.00, 0.00, 0.00, 'Cash', 'TestOrder 2', '', '2026-08-11 07:06:34', 'Demo3-A', '2026-08-11', -0.40, 5.00, 5.96, 13.00, 10.40, 119.00, 80.00, 2.50, 2.98, 2.50, 2.98, 1.04, 199.00),
(123, 'Sale', NULL, 3, NULL, 7, 4, NULL, 636.00, 636.00, 0.00, 0.00, 0.00, 'Cash', 'TestOrder 3', '', '2026-08-11 07:58:58', 'Demo3-A', '2026-08-11', 0.32, 5.00, 23.80, 13.00, 20.80, 476.00, 160.00, 2.50, 11.90, 2.50, 11.90, 2.08, 683.00),
(124, 'Sale', NULL, 3, NULL, 7, 5, NULL, 357.00, 357.00, 0.00, 0.00, 0.00, 'Cash', 'TestOrder 4', NULL, '2026-08-11 11:16:13', 'Demo3-A', '2026-08-11', 0.14, 5.00, 17.86, NULL, NULL, 357.00, 0.00, 2.50, 8.93, 2.50, 8.93, NULL, 375.00),
(125, 'Sale', NULL, 3, NULL, 7, 6, NULL, 357.00, 357.00, 0.00, 0.00, 0.00, 'Cash', 'TestOrder 5', '', '2026-08-11 11:39:21', 'Demo3-A', '2026-08-12', 0.14, 5.00, 17.86, NULL, NULL, 357.00, 0.00, 2.50, 8.93, 2.50, 8.93, NULL, 375.00),
(126, 'Sale', NULL, 3, NULL, 7, 7, NULL, 437.00, 437.00, 0.00, 0.00, 0.00, 'Cash', 'TestOrder 6', '', '2026-08-11 11:41:40', 'Demo3-A', '2026-08-12', -0.30, 5.00, 17.86, 13.00, 10.40, 357.00, 80.00, 2.50, 8.93, 2.50, 8.93, 1.04, 466.00),
(127, 'Sale', NULL, 3, NULL, 7, 8, NULL, 357.00, 357.00, 0.00, 0.00, 0.00, 'Cash', 'TestOrder 6', '', '2026-08-11 12:33:39', 'Demo3-A', '2026-08-12', 0.14, 5.00, 17.86, NULL, NULL, 357.00, 0.00, 2.50, 8.93, 2.50, 8.93, NULL, 375.00),
(128, 'Sale', NULL, 3, 7, 7, 9, NULL, 1098.00, 1098.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-08-11 12:36:08', 'Demo3-A', '2026-08-12', 0.00, NULL, NULL, NULL, NULL, 0.00, 0.00, NULL, NULL, NULL, NULL, NULL, 1098.00),
(129, 'Sale', NULL, 3, 7, 7, 10, NULL, 595.00, 595.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-08-12 00:48:53', 'Demo3-A', '2026-08-12', 0.24, 5.00, 29.76, NULL, NULL, 595.00, 0.00, 2.50, 14.88, 2.50, 14.88, NULL, 625.00),
(130, 'Sale', NULL, 3, NULL, 7, 11, NULL, 321.30, 357.00, 0.00, 10.00, 35.70, 'Cash', 'TestOrder 4', NULL, '2026-08-12 05:39:49', 'Demo3-A', '2026-08-12', -0.38, 5.00, 16.08, NULL, NULL, 321.30, 0.00, 2.50, 8.04, 2.50, 8.04, NULL, 337.00),
(131, 'Sale', NULL, 3, NULL, 7, 12, NULL, 541.00, 541.00, 0.00, 0.00, 0.00, 'Cash', 'abcd', '', '2026-08-12 06:21:29', 'Demo3-A', '2026-08-12', 0.14, 5.00, 17.86, NULL, NULL, 357.00, 0.00, 2.50, 8.93, 2.50, 8.93, NULL, 559.00),
(132, 'Sale', NULL, 3, 9, 7, 13, NULL, 0.00, 536.00, 0.00, 100.00, 536.00, 'Cash', '', '', '2026-08-17 02:29:12', 'Demo3-A', '2026-08-17', 0.00, 5.00, 0.00, NULL, NULL, 0.00, 0.00, 2.50, 0.00, 2.50, 0.00, NULL, 0.00),
(133, 'Sale', NULL, 3, NULL, 7, 14, NULL, 415.15, 437.00, 0.00, 5.00, 21.85, 'Cash', 'Abcd2', '', '2026-08-18 04:59:55', 'Demo3-A', '2026-08-18', 0.02, 5.00, 16.96, 13.00, 9.88, 339.15, 76.00, 2.50, 8.48, 2.50, 8.48, 0.99, 443.00),
(134, 'Sale', NULL, 3, NULL, 7, 15, NULL, 546.00, 546.00, 0.00, 0.00, 0.00, 'Cash', 'Test', '', '2026-08-18 05:31:42', 'Demo3-A', '2026-08-18', 0.26, 5.00, 23.30, 13.00, 10.40, 466.00, 80.00, 2.50, 11.65, 2.50, 11.65, 1.04, 581.00),
(135, 'Sale', NULL, 3, 8, 7, 16, NULL, 300.00, 300.00, 0.00, 0.00, 0.00, 'Cash', '', '', '2026-08-20 05:55:23', 'Demo3-A', '2026-08-20', 0.00, NULL, NULL, NULL, NULL, 0.00, 0.00, NULL, NULL, NULL, NULL, NULL, 300.00),
(136, 'Sale', NULL, 3, 7, 7, 17, NULL, 580.00, 580.00, 0.00, 0.00, 0.00, 'Cash', 'Sanchit Joshi', '9814966111', '2026-08-21 01:46:30', 'Demo3-A', '2026-08-21', 0.00, NULL, NULL, NULL, NULL, 0.00, 0.00, NULL, NULL, NULL, NULL, NULL, 580.00),
(137, 'Sale', NULL, 3, 7, 7, 18, NULL, 635.00, 635.00, 0.00, 0.00, 0.00, 'Card', 'Sanchit Joshi', '9814266115', '2026-08-21 02:56:42', 'Demo3-A', '2026-08-21', 0.10, 5.00, 11.90, NULL, NULL, 238.00, 0.00, 2.50, 5.95, 2.50, 5.95, NULL, 647.00),
(138, 'Sale', NULL, 3, NULL, 7, 19, NULL, 238.00, 238.00, 0.00, 0.00, 0.00, 'Card', 'Sanchit', '', '2026-08-21 03:31:29', 'Demo3-A', '2026-08-21', 0.10, 5.00, 11.90, NULL, NULL, 238.00, 0.00, 2.50, 5.95, 2.50, 5.95, NULL, 250.00),
(144, 'Sale', NULL, 3, 7, 7, 20, NULL, 198.55, 209.00, 0.00, 5.00, 10.45, 'Cash', '', '', '2026-08-24 12:03:05', 'Demo3-A', '2026-08-25', -0.21, 5.00, 5.66, NULL, NULL, 113.05, 0.00, 2.50, 2.83, 2.50, 2.83, NULL, 204.00),
(145, 'Sale', NULL, 3, NULL, 7, 21, NULL, 620.00, 620.00, 0.00, 0.00, 0.00, 'Cash', 'Sanchit joshi Demo', '', '2026-08-27 07:19:07', 'Demo3-A', '2026-08-27', 0.00, NULL, NULL, NULL, NULL, 0.00, 0.00, NULL, NULL, NULL, NULL, NULL, 620.00),
(146, 'Sale', 13, 3, NULL, 7, 22, NULL, 119.00, 119.00, 0.00, 0.00, 0.00, 'Cash', 'Abcd', '', '2026-08-28 02:47:09', 'Demo3-A', '2026-08-28', 0.04, 5.00, 5.96, NULL, NULL, 119.00, 0.00, 2.50, 2.98, 2.50, 2.98, NULL, 125.00),
(147, 'Sale', 13, 3, NULL, 7, 23, NULL, 119.00, 119.00, 0.00, 0.00, 0.00, 'Cash', 'Bbb', '', '2026-08-28 02:47:25', 'Demo3-A', '2026-08-28', 0.04, 5.00, 5.96, NULL, NULL, 119.00, 0.00, 2.50, 2.98, 2.50, 2.98, NULL, 125.00),
(148, 'Sale', 18, 3, NULL, 7, 24, NULL, 119.00, 119.00, 0.00, 0.00, 0.00, 'Cash', '123', '', '2026-08-28 02:47:51', 'Demo3-A', '2026-08-28', 0.04, 5.00, 5.96, NULL, NULL, 119.00, 0.00, 2.50, 2.98, 2.50, 2.98, NULL, 125.00),
(149, 'Sale', 18, 3, NULL, 7, 25, NULL, 119.00, 119.00, 0.00, 0.00, 0.00, 'Cash', '11', '', '2026-08-28 02:48:03', 'Demo3-A', '2026-08-28', 0.04, 5.00, 5.96, NULL, NULL, 119.00, 0.00, 2.50, 2.98, 2.50, 2.98, NULL, 125.00),
(150, 'Sale', 19, 3, NULL, 7, 26, NULL, 119.00, 119.00, 0.00, 0.00, 0.00, 'Cash', 'safdasdfsdaf', '', '2026-08-28 02:48:25', 'Demo3-A', '2026-08-28', 0.04, 5.00, 5.96, NULL, NULL, 119.00, 0.00, 2.50, 2.98, 2.50, 2.98, NULL, 125.00),
(151, 'Sale', 13, 3, 7, 7, 27, NULL, 1109.60, 1168.00, 0.00, 5.00, 58.40, 'Cash', '', '', '2026-09-17 20:27:25', 'Demo3-A', '2026-09-17', 0.08, 5.00, 11.32, NULL, NULL, 226.10, 0.00, 2.50, 5.66, 2.50, 5.66, NULL, 1121.00),
(152, 'Sale', 13, 3, 7, 7, 28, NULL, 357.00, 357.00, 0.00, 0.00, 0.00, 'UPI', '', '', '2026-10-03 13:15:00', 'Demo3-A', '2026-10-03', 0.14, 5.00, 17.86, NULL, NULL, 357.00, 0.00, 2.50, 8.93, 2.50, 8.93, NULL, 375.00);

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

--
-- Dumping data for table `bill_series`
--

INSERT INTO `bill_series` (`seriesId`, `restaurantId`, `seriesName`, `prefix`, `createdAt`) VALUES
(3, 1, 'Demo1-A', NULL, '2026-06-15 12:17:23'),
(4, 1, 'Demo1-B', NULL, '2026-06-15 12:17:23'),
(5, 2, 'Demo2-A', NULL, '2026-06-15 12:18:14'),
(6, 2, 'Demo2-B', NULL, '2026-06-15 12:18:14'),
(7, 3, 'Demo3-A', NULL, '2026-08-06 10:02:09');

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

--
-- Dumping data for table `GstState`
--

INSERT INTO `GstState` (`GSTSTATEID`, `GSTSTATE`, `GSTSTATECODE`, `CHECKPINSTATE`) VALUES
(0, '', '0', ''),
(1, 'Jammu and Kashmir', '01', 'JAMMU AND KASHMIR'),
(2, 'Himachal Pradesh', '02', 'HIMACHAL PRADESH'),
(3, 'Punjab', '03', 'PUNJAB'),
(4, 'Chandigarh', '04', 'CHANDIGARH'),
(5, 'Uttarakhand', '05', 'UTTARAKHAND'),
(6, 'Haryana', '06', 'HARYANA'),
(7, 'Delhi', '07', 'DELHI'),
(8, 'Rajasthan', '08', 'RAJASTHAN'),
(9, 'Uttar Pradesh', '09', 'UTTAR PRADESH'),
(10, 'Bihar', '10', 'BIHAR'),
(11, 'Sikkim', '11', 'SIKKIM'),
(12, 'Arunachal Pradesh', '12', 'ARUNACHAL PRADESH'),
(13, 'Nagaland', '13', 'NAGALAND'),
(14, 'Manipur', '14', 'MANIPUR'),
(15, 'Mizoram', '15', 'MIZORAM'),
(16, 'Tripura', '16', 'TRIPURA'),
(17, 'Meghalaya', '17', 'MEGHALAYA'),
(18, 'Assam', '18', 'ASSAM'),
(19, 'West Bengal', '19', 'WEST BENGAL'),
(20, 'Jharkhand', '20', 'JHARKHAND'),
(21, 'Orissa', '21', 'ODISHA'),
(22, 'Chhattisgarh', '22', 'CHHATTISGARH'),
(23, 'Madhya Pradesh', '23', 'MADHYA PRADESH'),
(24, 'Gujarat', '24', 'GUJARAT'),
(25, 'XXXXXX  Daman and Diu', '25', 'DAMAN & DIU'),
(26, 'Dadra & Nagar Haveli & Daman & Diu', '26', 'DADRA & NAGAR HAVELI'),
(27, 'Maharashtra', '27', 'MAHARASHTRA'),
(28, 'N.A. (Andhra Pradesh)', '28', 'N.A. (Andhra Pradesh)'),
(29, 'Karnataka', '29', 'KARNATAKA'),
(30, 'Goa', '30', 'GOA'),
(31, 'Lakshadweep', '31', 'LAKSHADWEEP'),
(32, 'Kerala', '32', 'KERALA'),
(33, 'Tamil Nadu', '33', 'TAMIL NADU'),
(34, 'Puducherry', '34', 'PONDICHERRY'),
(35, 'Andaman and Nicobar Islands', '35', 'ANDAMAN & NICOBAR'),
(36, 'Telengana', '36', 'TELANGANA'),
(37, 'Andhra Pradesh', '37', 'ANDHRA PRADESH'),
(38, 'Ladakh', '38', 'LADAKH'),
(97, 'Other Territory', '97', 'Other Territory');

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

--
-- Dumping data for table `menu_categories`
--

INSERT INTO `menu_categories` (`categId`, `categName`, `displayOrder`, `restaurantId`) VALUES
(1, 'Starters', 1, 1),
(2, 'Main Course', 2, 1),
(3, 'Starters B ', 1, 2),
(4, 'Main Course B', 2, 2),
(5, 'Beverages', 3, 1),
(6, 'Desserts', 4, 1),
(7, 'Burger', 1, 3),
(8, 'Pizza', 2, 3),
(9, 'Sandwich', 3, 3),
(10, 'Wrap', 4, 3),
(11, 'Champs', 5, 3),
(12, 'Pasta', 6, 3),
(13, 'Momos', 7, 3),
(14, 'Noodles', 8, 3),
(15, 'Dips', 9, 3),
(16, 'Soups', 10, 3),
(17, 'Snacks', 11, 3),
(18, 'Fries', 12, 3),
(19, 'Salad', 13, 3),
(20, 'Chinese', 14, 3),
(21, 'Fish', 15, 3),
(22, 'Mutton', 16, 3),
(23, 'Chicken Wings', 17, 3),
(24, 'Tandoori Me', 18, 3),
(25, 'Rice', 19, 3),
(26, 'Indian Main Course', 20, 3),
(27, 'Raita', 21, 3),
(28, 'Indian Breads', 22, 3),
(29, 'Tea', 23, 3),
(30, 'Coffee', 24, 3),
(31, 'Energy Drinks', 25, 3),
(32, 'Juice', 26, 3),
(33, 'Soft Drinks', 27, 3),
(34, 'Mojito', 28, 3),
(35, 'Icecream', 29, 3),
(36, 'Shakes', 30, 3),
(37, 'Crushers', 31, 3),
(38, 'Raw Materials', 0, 3);

-- --------------------------------------------------------

--
-- Table structure for table `menu_items`
--

CREATE TABLE `menu_items` (
  `itemId` int(11) NOT NULL,
  `itemName` varchar(255) NOT NULL,
  `category` int(11) NOT NULL,
  `itemType` char(1) DEFAULT NULL,
  `currentStock` decimal(10,2) DEFAULT NULL,
  `stockUnit` varchar(20) DEFAULT NULL,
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
  `restaurantId` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `menu_items`
--

INSERT INTO `menu_items` (`itemId`, `itemName`, `category`, `itemType`, `currentStock`, `stockUnit`, `image`, `isAvailable`, `createdAt`, `dineinPrice`, `dineinPriceH`, `takeawayPrice`, `takeawayPriceH`, `discount`, `isNonVeg`, `TaxPer`, `restaurantId`) VALUES
(1, 'Spring Roll', 2, 'F', NULL, NULL, NULL, 1, '2026-06-15 12:26:03', 150.00, 85.00, 160.00, 100.00, 1, 0, NULL, 1),
(2, 'Manchurian', 2, 'F', NULL, NULL, NULL, 1, '2026-06-15 12:26:03', 170.00, NULL, 180.00, NULL, 1, 0, NULL, 1),
(3, 'Dal Makhni', 2, 'F', NULL, NULL, NULL, 1, '2026-06-15 12:26:35', 250.00, 200.00, 260.00, 0.00, 1, 0, NULL, 1),
(4, 'Burger', 4, 'F', NULL, NULL, NULL, 1, '2026-06-15 12:27:14', 60.00, NULL, 70.00, NULL, 1, 0, NULL, 2),
(5, 'Fries', 4, 'F', NULL, NULL, NULL, 1, '2026-06-15 12:27:14', 70.00, NULL, 80.00, NULL, 1, 0, NULL, 2),
(6, 'Paneer Butter Masala', 4, 'F', NULL, NULL, NULL, 1, '2026-06-15 12:27:39', 300.00, NULL, 310.00, NULL, 1, 0, NULL, 2),
(7, 'Channa Masala', 2, 'F', NULL, NULL, 'uploads/6a5747c2e3900_chanamasala.jpg', 1, '2026-06-16 08:36:34', 250.00, 0.00, 270.00, 190.00, 1, 0, NULL, 1),
(8, 'Palak Corn', 2, 'F', NULL, NULL, 'uploads/6a71a0b187390_palakcorn.webp', 1, '2026-06-16 08:46:49', 250.00, 150.00, 300.00, 180.00, 1, 0, NULL, 1),
(9, 'Honey Chilli Potato', 1, 'F', NULL, NULL, 'uploads/6a324a6326100_Screenshot 2026-06-16 141154.png', 1, '2026-06-16 08:47:25', 310.00, 200.00, 330.00, 250.00, 1, 0, NULL, 1),
(10, 'Non-Veg Kabab', 1, 'F', NULL, NULL, 'uploads/6a324a79be6f3_Namelogo.jpg', 1, '2026-06-16 09:26:08', 160.00, 100.00, 170.00, 120.00, 1, 1, NULL, 1),
(11, 'ThumbsUp', 5, 'F', NULL, NULL, NULL, 1, '2026-06-16 10:05:20', 60.00, NULL, NULL, NULL, 0, 0, NULL, 1),
(14, 'Chilli Mushroom', 1, 'F', NULL, NULL, NULL, 1, '2026-06-17 08:19:52', 270.00, 139.00, 290.00, 146.00, 1, 0, NULL, 1),
(16, 'Ice Cream', 6, 'F', NULL, NULL, 'uploads/6a71a11e1f2e2_ice cream.jpeg', 1, '2026-08-04 08:21:50', 70.00, NULL, 80.00, NULL, 1, 0, NULL, 1),
(17, 'Chocolate Ice cream', 6, 'F', NULL, NULL, 'uploads/6a71a18e7e379_ice cream.jpeg', 1, '2026-08-04 08:23:42', 90.00, NULL, 100.00, NULL, 1, 0, NULL, 1),
(18, 'Veg Burger', 7, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 50.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(19, 'Veg Grill Burger', 7, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 55.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(20, 'Veg Cheese Burger', 7, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 65.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(21, 'Mushroom Burger', 7, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 65.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(22, 'Double Tikki Burger', 7, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 90.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(23, 'Paneer Burger', 7, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 119.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(24, 'Paneer Grill Burger', 7, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 119.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(25, 'Mexican Cheese Burger', 7, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 119.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(26, 'Crispy Burger', 7, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 129.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(27, 'FFC Special Burger', 7, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 159.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(28, 'Chicken Tikki Burger', 7, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 109.00, NULL, NULL, NULL, 1, 1, 5.00, 3),
(29, 'Cheese Chicken Burger', 7, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 119.00, NULL, NULL, NULL, 1, 1, 5.00, 3),
(30, 'Chicken Grilled Burger', 7, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 119.00, NULL, NULL, NULL, 1, 1, 5.00, 3),
(31, 'Chicken Crispy Burger', 7, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 119.00, NULL, NULL, NULL, 1, 1, 5.00, 3),
(32, 'Double Chicken Tikki Burger', 7, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 179.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(33, 'Double-2 Chicken Grill Burger', 7, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 189.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(34, 'Extra Cheese', 7, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 20.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(35, 'Mix Veg Pizza', 8, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 260.00, 220.00, NULL, NULL, 1, 0, NULL, 3),
(36, 'Grill Vegetables Pizza (Pesto Sauce)', 8, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 270.00, 230.00, NULL, NULL, 1, 0, NULL, 3),
(37, 'Onion Capsicum Pizza', 8, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 260.00, 220.00, NULL, NULL, 1, 0, NULL, 3),
(38, 'Onion Tomato Pizza', 8, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 250.00, 210.00, NULL, NULL, 1, 0, NULL, 3),
(39, 'Cheese Pizza', 8, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 230.00, 210.00, NULL, NULL, 0, 0, NULL, 3),
(40, 'Cheese Corn Pizza', 8, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 270.00, 230.00, NULL, NULL, 1, 0, NULL, 3),
(41, 'Mushroom Tikka Pizza', 8, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 270.00, 230.00, NULL, NULL, 1, 0, NULL, 3),
(42, 'Paneer Tikka Pizza', 8, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 280.00, 230.00, NULL, NULL, 1, 0, NULL, 3),
(43, 'Marcaroni Tapping Pizza', 8, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 250.00, 220.00, NULL, NULL, 1, 0, NULL, 3),
(44, 'Mozzarella Sweet Basila & Sun', 8, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 270.00, 240.00, NULL, NULL, 1, 0, NULL, 3),
(45, 'Family Food Court Special Pizza', 8, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 350.00, 300.00, NULL, NULL, 1, 0, NULL, 3),
(46, 'Chicken Pizza', 8, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 300.00, 250.00, NULL, NULL, 1, 1, NULL, 3),
(47, 'Chicken Tikka Pizza', 8, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 300.00, 250.00, NULL, NULL, 1, 1, NULL, 3),
(48, 'B.B.Q. Chicken Pizza', 8, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 300.00, 250.00, NULL, NULL, 1, 1, NULL, 3),
(49, 'Mexican Chicken Pizza', 8, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 300.00, 250.00, NULL, NULL, 1, 1, NULL, 3),
(50, 'Roasted Chicken Pizza', 8, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 300.00, 250.00, NULL, NULL, 1, 1, NULL, 3),
(51, 'Chilly Chicken Pizza', 8, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 300.00, 250.00, NULL, NULL, 1, 1, NULL, 3),
(52, 'Garlic Chicken Pizza', 8, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 300.00, 250.00, NULL, NULL, 1, 1, NULL, 3),
(53, 'Chicken Salami Pizza', 8, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 300.00, 250.00, NULL, NULL, 1, 1, NULL, 3),
(54, 'All Meat Pizza', 8, 'F', NULL, NULL, 'uploads/6aaccf9d9dc5d_Pizza_pie.jpg', 0, '2026-08-06 07:45:25', 310.00, 260.00, NULL, NULL, 1, 1, NULL, 3),
(55, 'Egg Sandwich', 9, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 139.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(56, 'Chicken Sandwich', 9, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 159.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(57, 'Grill Chicken Sandwich', 9, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 179.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(58, 'B.B.Q. Chicken Sandwich', 9, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 199.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(59, 'Crispy Chicken Fried Sandwich', 9, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 209.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(60, 'Chicken Jambo Sandwich', 9, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 219.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(61, 'Fish Sandwich', 9, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 219.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(62, 'Veg Sandwich', 9, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 139.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(63, 'Paneer Sandwich', 9, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 159.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(64, 'Veg Jambo Sandwich', 9, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 169.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(65, 'Paneer Tikka Sand', 9, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 189.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(66, 'Allu Tikki Wrap', 10, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 129.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(67, 'Paneer Tikka Wrap', 10, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 149.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(68, 'Allu Tikki Grill Wrap', 10, 'F', NULL, NULL, NULL, 0, '2026-08-06 07:45:25', 129.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(69, 'Paneer Tikka Fry Wrap', 10, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 149.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(70, 'Grill Paneer Tikka Wrap', 10, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 149.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(71, 'Falafel Wrap', 10, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 149.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(72, 'Family Food Court Special Wrap', 10, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 219.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(73, 'Boiled Egg Wrap', 10, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 129.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(74, 'Omelette Wrap', 10, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 129.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(75, 'Chicken Grill Wrap', 10, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 169.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(76, 'Chicken Fry Wrap', 10, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 169.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(77, 'Crispy Fried Chicken Wrap', 10, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 179.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(78, 'Tandoori Chicken Tikka Wrap', 10, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 199.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(79, 'Crispy Fried Fish Wrap', 10, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 229.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(80, 'Fish Fry Wrap', 10, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 229.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(81, 'Fish Grill Wrap', 10, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 229.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(82, 'Kadhai Champ Gravy', 11, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 309.00, 249.00, NULL, NULL, 1, 1, NULL, 3),
(83, 'Butter Champ Masala Gravy', 11, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 309.00, 249.00, NULL, NULL, 1, 1, NULL, 3),
(84, 'Champ Lababdar Gravy', 11, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 309.00, 249.00, NULL, NULL, 1, 1, NULL, 3),
(85, 'Tawa Champ Gravy', 11, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 309.00, 249.00, NULL, NULL, 1, 1, NULL, 3),
(86, 'Tandoori Champ', 11, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(87, 'Tandoori Malai Champ', 11, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(88, 'Tandoori Afghani Champ', 11, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(89, 'Tandoori Achari Champ', 11, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(90, 'White Sauce Pasta (Veg)', 12, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 249.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(91, 'White Sauce Pasta (Non-Veg)', 12, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 289.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(92, 'Red Sauce Pasta (Veg)', 12, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 249.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(93, 'Red Sauce Pasta (Non-Veg)', 12, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 289.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(94, 'Mix Sauce Pasta (Veg)', 12, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 249.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(95, 'Mix Sauce Pasta (Non-Veg)', 12, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 289.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(96, 'Pink Sauce Pasta (Veg)', 12, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 249.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(97, 'Pink Sauce Pasta (Non-Veg)', 12, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 289.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(98, 'Cheese Sauce Pasta (Veg)', 12, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 249.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(99, 'Cheese Sauce Pasta (Non-Veg)', 12, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(100, 'Spaghetti Aglio Dlio Pasta (Veg)', 12, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 309.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(101, 'Spaghetti Aglio Dlio Pasta (Non-Veg)', 12, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 339.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(102, 'Veg Momos', 13, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 139.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(103, 'Veg Tandoori Momos', 13, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 169.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(104, 'Veg Schezwan Momos', 13, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 149.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(105, 'Cheese Momos', 13, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 159.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(106, 'Chicken Momos', 13, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 199.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(107, 'Chicken Schezwan Momos', 13, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 249.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(108, 'Chicken Tandoori Momos', 13, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 249.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(109, 'Veg Noodles', 14, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 169.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(110, 'Garlic Noodles', 14, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 169.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(111, 'Veg. Schezwan Noodles', 14, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 189.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(112, 'Mushroom Noodles', 14, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 189.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(113, 'Cheese Noodles', 14, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 199.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(114, 'Singapori Noodles', 14, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 209.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(115, 'Hakka Noodles', 14, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 209.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(116, 'Rara Noodles', 14, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 209.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(117, 'Egg Noodles', 14, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 199.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(118, 'Chicken Noodles', 14, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 239.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(119, 'Chicken Singapori Noodles', 14, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 229.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(120, 'Chicken Hakka Noodles', 14, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 239.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(121, 'Chicken Garlic Noodles', 14, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 239.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(122, 'Chicken Schezwan Noodles', 14, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 249.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(123, 'Per Peri Dip', 15, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 20.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(124, 'Garlic Dip', 15, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 20.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(125, 'Chilly Garlic', 15, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 20.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(126, 'Sweet Chilly Dip', 15, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 20.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(127, 'Tomato Soup', 16, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 110.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(128, 'Swet Corn Soup', 16, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 110.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(129, 'Manchow Soup', 16, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 110.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(130, 'Lemon Coriander Soup', 16, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 110.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(131, 'Hot & Sour Soup', 16, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 110.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(132, 'Talumoni Soup', 16, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 110.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(133, 'Creamy Veg Soup', 16, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 209.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(134, 'Cream of Mushroom Soup', 16, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 209.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(135, 'Chicken Hot & Sour Soup', 16, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 139.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(136, 'Chicken Manchow Soup', 16, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 139.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(137, 'Chicken Sweet Corn Soup', 16, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 139.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(138, 'Chicken Lemon Coriander Soup', 16, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 139.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(139, 'Chicken Talumani Soup', 16, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 139.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(140, 'Chicken Creamy Soup', 16, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 159.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(141, 'Peanut', 17, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 69.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(142, 'Peanut Masala', 17, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 119.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(143, 'Spring Roll', 17, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 139.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(144, 'Dahi Kabab (8pc)', 17, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 169.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(145, 'Cheese Corn Roll', 17, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 179.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(146, 'Veg Cutlet (2pc)', 17, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 149.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(147, 'Hara Bhara Kabab', 17, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 159.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(148, 'Cheese Corn Fritcters', 17, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 169.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(149, 'Veg Cocktail Kabab', 17, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 179.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(150, 'Paneer Cocktail Kabab (8pc)', 17, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 189.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(151, 'Cheese Fingure (8pc)', 17, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 209.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(152, 'Mushroom Golden Fried', 17, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 209.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(153, 'Mushroom Duplex', 17, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 269.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(154, 'Mexican Paneer', 17, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 309.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(155, 'Cheese 65', 17, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 309.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(156, 'Hot Pan Grilled Mushroom Chilly Garlic Lemon', 17, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 239.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(157, 'French Fries', 18, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 119.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(158, 'Peri Peri Fries', 18, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 129.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(159, 'Masala French Fries', 18, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 139.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(160, 'Cheese French Fries', 18, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 139.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(161, 'Chicken Breast Cheese Fries', 18, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 229.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(162, 'Green Salad', 19, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 139.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(163, 'Veg Salad', 19, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 149.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(164, 'Paneer Salad', 19, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 169.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(165, 'Veg Special Salad', 19, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 199.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(166, 'Almond Balsamic Vinegar', 19, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 209.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(167, 'Boiled Egg Salad', 19, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 159.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(168, 'Chicken Salad', 19, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 169.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(169, 'Chicken Special Salad', 19, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 209.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(170, 'Fish Salad', 19, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 209.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(171, 'Chicken Grill Salad', 19, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 209.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(172, 'Honey Chilly Potato', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 209.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(173, 'Veg. Manchurian', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 209.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(174, 'Gobi Manchurian', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 209.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(175, 'Honey Gobi Flower', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 209.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(176, 'Crispy Veg.', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 219.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(177, 'Honey Chilly Paneer', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 279.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(178, 'Cheese Manchurian', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 279.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(179, 'Mushroom Chilly', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 289.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(180, 'Cheese Chilly', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(181, 'Garlic Panner', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(182, 'Chicken Pop Corn (150gm)', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 219.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(183, 'Chicken Nuggets (6pcs)', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 279.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(184, 'Chicken Grilled Breast', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 260.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(185, 'Lemon Chicken', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 509.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(186, 'Chicken 65', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 359.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(187, 'Chicken Kum Pao', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 259.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(188, 'Chicken Manchurian', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 329.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(189, 'Mexican Chicken', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 339.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(190, 'Chicken Golden Fried', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 309.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(191, 'Crispy Chicken', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 309.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(192, 'Chicken Hot Garlic', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 309.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(193, 'Ginger Chicken', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 309.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(194, 'Chest Cheese Fried', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 319.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(195, 'Chicken Lolipop', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 359.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(196, 'Crispy Chicken Fry (Boneless)', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 369.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(197, 'Chicken Chips', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 399.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(198, 'Grill Chicken With Pan', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 509.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(199, 'Fried Chicken', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 539.00, 339.00, NULL, NULL, 1, 1, NULL, 3),
(200, 'Chicken Chilly (BL/WB)', 20, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 539.00, 339.00, NULL, NULL, 1, 1, NULL, 3),
(201, 'Fish Popcorn (150gm)', 21, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 259.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(202, 'Fish n Chips', 21, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 409.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(203, 'Fish Chilly', 21, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 409.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(204, 'Garlic Fish', 21, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 409.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(205, 'Fish Tikka', 21, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 459.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(206, 'Fish Malai', 21, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 459.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(207, 'Fish Afgani', 21, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 459.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(208, 'Fish Fried', 21, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 459.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(209, 'Fish Finger', 21, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 459.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(210, 'Grill Fish', 21, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 459.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(211, 'Tandoori Fish', 21, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 459.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(212, 'Family Food Court Special Fish', 21, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 499.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(213, 'Mutton Rogan Josh', 22, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 600.00, 400.00, NULL, NULL, 1, 1, NULL, 3),
(214, 'Mutton Seekh Kabab', 22, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 400.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(215, 'Mutton Kima', 22, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 600.00, 400.00, NULL, NULL, 1, 1, NULL, 3),
(216, 'Mutton Rara', 22, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 600.00, 400.00, NULL, NULL, 1, 1, NULL, 3),
(217, 'Mutton Do Pyaza', 22, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 600.00, 400.00, NULL, NULL, 1, 1, NULL, 3),
(218, 'Mutton Masala', 22, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 600.00, 400.00, NULL, NULL, 1, 1, NULL, 3),
(219, 'Mutton Curry', 22, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 600.00, 400.00, NULL, NULL, 1, 1, NULL, 3),
(220, 'B.B.Q Chicken Wings', 23, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 159.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(221, 'Lemon Chicken Wings', 23, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 159.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(222, 'Peri Peri Chicken Wings', 23, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 169.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(223, 'Black Pepper Chicken Wings', 23, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 169.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(224, 'Fry Chicken Wings', 23, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 169.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(225, 'Tandoori Chicken Wings (6pcs)', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 310.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(226, 'Chicken Tandoori Tangri', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 329.00, 190.00, NULL, NULL, 1, 1, NULL, 3),
(227, 'Chicken Mexican Tangri', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 329.00, 190.00, NULL, NULL, 1, 1, NULL, 3),
(228, 'Tandoori Chicken', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 539.00, 339.00, NULL, NULL, 1, 1, NULL, 3),
(229, 'Chicken Irani', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 539.00, 339.00, NULL, NULL, 1, 1, NULL, 3),
(230, 'Chicken Afgani', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 539.00, 339.00, NULL, NULL, 1, 1, NULL, 3),
(231, 'Chicken Afgani Tikka', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 510.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(232, 'Chicken Tikka', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 439.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(233, 'Chicken Malai Tikka', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 439.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(234, 'Chicken Achari Tikka', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 439.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(235, 'Chicken Irani Tikka', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 439.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(236, 'Chicken Seekh Kabab', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 389.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(237, 'Chicken Reshmi Kabab', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 459.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(238, 'Chicken Tangri Kabab (Only Leg 4pc)', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 429.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(239, 'Chicken Hara Bhara Kabab', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 459.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(240, 'Murg Punjabi', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 529.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(241, 'Chicken Tandoori Leg (6pcs)', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 579.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(242, 'Chicken Charcoal', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 609.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(243, 'Chicken Tikka Sizzler (12 pcs)', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 660.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(244, 'Sol. Chicken Seekh Kabab Sizzler (4pcs)', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 660.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(245, 'FFC Special Chicken Platter', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 809.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(246, 'Veg Seekh Kabab', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 229.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(247, 'Paneer Seekh Kabab', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 249.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(248, 'Hara Bhara Seekh Kabab', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 249.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(249, 'Mushroom Tikka', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 259.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(250, 'Paneer Tikka', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(251, 'Paneer Malai Tikka', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(252, 'Paneer Achari Tikko', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(253, 'Paneer Irani Tikka', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(254, 'Parper Afgani Tikka', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(255, 'Makhmali Paneer Tikko', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(256, 'Paneer Hara Bhara Tikka', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(257, 'Veg Pallter', 24, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 449.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(258, 'Egg Fried Rice', 25, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 209.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(259, 'Chicken Fried', 25, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 219.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(260, 'Chicken Sausage Schezwan Fried Rice', 25, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 239.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(261, 'Chicken Singapori Fried', 25, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 239.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(262, 'Lamb Fried Rice', 25, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, NULL, NULL, NULL, 1, 1, NULL, 3),
(263, 'Plain Rice', 25, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 139.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(264, 'Zira Rice', 25, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 149.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(265, 'Peas Pulao', 25, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 179.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(266, 'Garl Fried Rice', 25, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 179.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(267, 'Mix Veg Pulao', 25, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 179.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(268, 'Veg Fried Rice', 25, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 179.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(269, 'Cheese Fried Rice', 25, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 199.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(270, 'Mushroom Rice', 25, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 199.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(271, 'Singapori Fried Rice', 25, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 219.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(272, 'Navratan Pulao', 25, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 219.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(273, 'Dal Tadka', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 239.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(274, 'Yellow Dal Fry', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 239.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(275, 'Mix Veg', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 289.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(276, 'Paneer Butter Masala', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 319.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(277, 'Paneer Bhurji', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 309.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(278, 'Dal Makhni', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 269.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(279, 'Matter Methi Malal', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 289.00, 179.00, NULL, NULL, 1, 0, NULL, 3),
(280, 'Mushroom Butter Masala', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 289.00, 179.00, NULL, NULL, 1, 0, NULL, 3),
(281, 'Channa Masala', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 289.00, 189.00, NULL, NULL, 1, 0, NULL, 3),
(282, 'Matter Paneer', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, 189.00, NULL, NULL, 1, 0, NULL, 3),
(283, 'Palak Paneer', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, 189.00, NULL, NULL, 1, 0, NULL, 3),
(284, 'Palak Corn', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, 189.00, NULL, NULL, 1, 0, NULL, 3),
(285, 'Paneer Do Pyaza', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, 189.00, NULL, NULL, 1, 0, NULL, 3),
(286, 'Malai Kofto', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 299.00, 189.00, NULL, NULL, 1, 0, NULL, 3),
(287, 'Palak Kofto', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 319.00, 189.00, NULL, NULL, 1, 0, NULL, 3),
(288, 'Mushroom Matter', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 319.00, 189.00, NULL, NULL, 1, 0, NULL, 3),
(289, 'Mushroom Do Pyaza', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 329.00, 189.00, NULL, NULL, 1, 0, NULL, 3),
(290, 'Kadhai Mushroom', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 329.00, 199.00, NULL, NULL, 1, 0, NULL, 3),
(291, 'Paneer Tikka Butter Masala', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 329.00, 199.00, NULL, NULL, 1, 0, NULL, 3),
(292, 'Paneer Laung Latta', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 319.00, 189.00, NULL, NULL, 1, 0, NULL, 3),
(293, 'Panner Tikka Lobabdar', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 349.00, 219.00, NULL, NULL, 1, 0, NULL, 3),
(294, 'Paneer Methi Malai', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 309.00, 219.00, NULL, NULL, 1, 0, NULL, 3),
(295, 'Shahi Paneer', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 319.00, 199.00, NULL, NULL, 1, 0, NULL, 3),
(296, 'Kadhai Paneer', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 319.00, 199.00, NULL, NULL, 1, 0, NULL, 3),
(297, 'Paneer Lababdar', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 319.00, 199.00, NULL, NULL, 1, 0, NULL, 3),
(298, 'Kadhal Chicken', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 549.00, 349.00, NULL, NULL, 1, 1, NULL, 3),
(299, 'Handi Chicken', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 549.00, 349.00, NULL, NULL, 1, 1, NULL, 3),
(300, 'Chicken Tikka Tak', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 549.00, 349.00, NULL, NULL, 1, 1, NULL, 3),
(301, 'Kari Chicken', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 549.00, 349.00, NULL, NULL, 1, 1, NULL, 3),
(302, 'Butter Chicken', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 549.00, 349.00, NULL, NULL, 1, 1, NULL, 3),
(303, 'Rara Chicken', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 549.00, 349.00, NULL, NULL, 1, 1, NULL, 3),
(304, 'Chicken Masala', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 549.00, 349.00, NULL, NULL, 1, 1, NULL, 3),
(305, 'Chicken Tikka Butter Masala', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 549.00, 349.00, NULL, NULL, 1, 1, NULL, 3),
(306, 'Chicken Kali Mirch', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 549.00, 349.00, NULL, NULL, 1, 1, NULL, 3),
(307, 'Chicken Methi Malai', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 549.00, 349.00, NULL, NULL, 1, 1, NULL, 3),
(308, 'Tava Chicken', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 549.00, 349.00, NULL, NULL, 1, 1, NULL, 3),
(309, 'Chicken Do Pyaza', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 549.00, 349.00, NULL, NULL, 1, 1, NULL, 3),
(310, 'Egg Curry Masala', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 549.00, 349.00, NULL, NULL, 1, 1, NULL, 3),
(311, 'Lababdar Chicken', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 549.00, 349.00, NULL, NULL, 1, 1, NULL, 3),
(312, 'Mushroom Tikka Butter Masala', 26, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 319.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(313, 'Sirka Onion', 27, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 30.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(314, 'Plain Curd', 27, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 109.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(315, 'Bondi Raita', 27, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 119.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(316, 'Mix Raita', 27, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 129.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(317, 'Pineapple Raita', 27, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 139.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(318, 'Mix Fruit Raita', 27, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 149.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(319, 'Roti', 28, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 20.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(320, 'Butter Roti', 28, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 25.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(321, 'Misi Roti', 28, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 35.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(322, 'Pudiana Prantha', 28, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 40.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(323, 'Green Chilly Prantha', 28, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 40.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(324, 'Lacha Prantha', 28, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 40.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(325, 'Plain Naan', 28, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 40.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(326, 'Butter Naan', 28, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 50.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(327, 'Garlic Naan', 28, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 79.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(328, 'Onion Naan', 28, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 79.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(329, 'Stuff Naan', 28, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 79.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(330, 'Garlic Bread', 28, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 99.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(331, 'Cheese Garlic Bread', 28, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 129.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(332, 'FFC Special Naan', 28, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 149.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(333, 'Green Tea', 29, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 59.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(334, 'Lemon Ice Tea', 29, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 99.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(335, 'Peach Ice Tea', 29, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 99.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(336, 'Black Coffee', 30, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 69.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(337, 'Simple Coffee', 30, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 99.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(338, 'Latte Coffee', 30, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 109.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(339, 'Cold Coffee', 30, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 129.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(340, 'Irish Coffee', 30, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 149.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(341, 'Cappuccino Coffee', 30, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 149.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(342, 'Chocolate Coffee', 30, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 149.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(343, 'Caramel Coffee', 30, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 149.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(344, 'Hazelnut Coffee', 30, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 149.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(345, 'Frappe Coffee', 30, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 169.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(346, 'Hell', 31, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 80.00, NULL, NULL, NULL, 1, 0, 13.00, 3),
(347, 'Red Bull', 31, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 150.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(348, 'Monster', 31, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 140.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(349, 'Monster Important.', 31, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 200.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(350, 'Mix Fruit Juice', 32, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 99.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(351, 'Canberry Juice', 32, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 99.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(352, 'Orange Juice', 32, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 99.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(353, 'Pineapple Juice', 32, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 109.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(354, 'Coca Cola 250', 33, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 25.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(355, 'Coca Cola 500', 33, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 35.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(356, 'Coke 2 Ltr.', 33, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 150.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(357, 'Fanta', 33, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 25.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(358, 'Sprite 250 ml', 33, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 25.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(359, 'Sprite 500 ml', 33, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 40.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(360, 'Coke Can Flavour', 33, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 100.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(361, 'Limca', 33, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 25.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(362, '7 Up', 33, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 30.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(363, 'Pepsi', 33, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 30.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(364, 'Pepsi Can', 33, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 50.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(365, 'Mirinda', 33, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 30.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(366, 'Maaza', 33, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 25.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(367, 'Water Bottle', 33, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 30.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(368, 'Soda', 33, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 30.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(369, 'Soda Glass', 33, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 20.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(370, 'Flavoured Soda', 33, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 50.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(371, 'Fresh Lime Mojito', 34, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 119.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(372, 'Black Virgin Mojito', 34, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 119.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(373, 'Lemonade Mojito', 34, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 119.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(374, 'Sky Blue Mojito', 34, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 119.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(375, 'Virgin Mojito', 34, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 129.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(376, 'Green Apple Mojito', 34, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 129.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(377, 'Peach mojito', 34, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 129.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(378, 'Green mint mojito', 34, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 129.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(379, 'Watermelon Mojito', 34, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 129.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(380, 'Triple sec mojito', 34, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 129.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(381, 'Passion Fruit Mojito', 34, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 129.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(382, 'Vanilla', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 150.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(383, 'Strawberry', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 150.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(384, 'Pine Apple', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 190.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(385, 'Mango', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 190.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(386, 'Butter Scotch', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 190.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(387, 'Tuity-fruity', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 190.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(388, 'Kaju Kishmish', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 190.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(389, 'Pista Kaju', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 190.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(390, 'blind Love', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 190.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(391, 'Black Current', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 190.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(392, 'Cookie & Cream', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 180.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(393, 'Red Velvet', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 180.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(394, 'Kesar Pista Badam', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 190.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(395, 'Choco Chips', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 210.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(396, 'Paan Ice Cream', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 180.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(397, 'Dry Fruit', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 250.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(398, 'Rich Dry Fruit', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 320.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(399, 'Mango Dry Fruit', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 320.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(400, 'American Nut', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 320.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(401, 'Plan Khoya Kulfi', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 30.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(402, 'Pista Kulfi', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 40.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(403, 'Mango Stick', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 30.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(404, 'Chocobar', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 25.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(405, 'Feast', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 40.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(406, 'Cornatto', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 40.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(407, 'MANGO DUTE', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 20.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(408, 'CAKE', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 200.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(409, 'Any Flavour Two Scoops', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 80.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(410, 'Garam Gulab Jamun (2 Pc.)', 35, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 55.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(411, 'Mango Shake', 36, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 119.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(412, 'Banana Shake', 36, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 119.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(413, 'Oreo Shake', 36, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 149.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(414, 'Chocolate Shake', 36, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 149.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(415, 'Black Current Shake', 36, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 149.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(416, 'Strawberry Shake', 36, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 149.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(417, 'Kit Kat Shake', 36, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 159.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(418, 'Orange Crusher', 37, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 79.00, NULL, NULL, NULL, 1, 0, NULL, 3);
INSERT INTO `menu_items` (`itemId`, `itemName`, `category`, `itemType`, `currentStock`, `stockUnit`, `image`, `isAvailable`, `createdAt`, `dineinPrice`, `dineinPriceH`, `takeawayPrice`, `takeawayPriceH`, `discount`, `isNonVeg`, `TaxPer`, `restaurantId`) VALUES
(419, 'Black Current Crusher', 37, 'F', NULL, NULL, NULL, 1, '2026-08-06 07:45:25', 79.00, NULL, NULL, NULL, 1, 0, NULL, 3),
(420, 'TestItem', 7, 'F', NULL, NULL, NULL, 1, '2026-08-11 13:59:57', 100.00, NULL, 120.00, NULL, 1, 0, NULL, 3),
(421, 'TestItem2', 7, 'F', NULL, NULL, NULL, 1, '2026-08-11 14:00:22', 150.00, NULL, 160.00, NULL, 1, 0, 5.00, 3),
(422, 'Bun', 7, 'R', 19.00, 'Pieces', NULL, 1, '2026-08-22 10:41:06', 10.00, NULL, NULL, NULL, 1, 0, 5.00, 3),
(423, 'Aloo Patty', 7, 'R', 29.00, 'Pieces', NULL, 1, '2026-08-22 12:05:53', 20.00, NULL, NULL, NULL, 1, 0, 5.00, 3),
(424, 'Paneer', 38, 'R', 12.50, 'Kilograms', NULL, 1, '2026-08-22 14:02:26', NULL, NULL, NULL, NULL, 1, 0, 5.00, 3),
(425, 'PIZZA BASE', 38, 'R', 0.00, 'Pieces', NULL, 1, '2026-08-27 14:15:34', NULL, NULL, NULL, NULL, 1, 0, 5.00, 3);

-- --------------------------------------------------------

--
-- Table structure for table `mp_registry`
--

CREATE TABLE `mp_registry` (
  `id` int(11) NOT NULL,
  `restaurantId` int(11) NOT NULL,
  `regId` varchar(50) NOT NULL,
  `description` varchar(150) NOT NULL,
  `detail` varchar(255) NOT NULL,
  `createdAt` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `mp_registry`
--

INSERT INTO `mp_registry` (`id`, `restaurantId`, `regId`, `description`, `detail`, `createdAt`) VALUES
(1, 3, 'ShiftID', 'C4', '9:30 - 17:30', '2026-08-29 07:59:42'),
(2, 3, 'ShiftID', 'Surinder Singh', '9:30 - 17:30', '2026-08-29 08:03:19'),
(3, 3, 'ShiftID', 'Cashier', '9:00 - 17:00', '2026-08-29 08:03:58'),
(6, 3, 'ShiftID', 'c1', '9:00 - 21:00', '2026-09-17 14:57:01');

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

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`orderId`, `tableId`, `waiterId`, `status`, `createdAt`, `kitchenStatus`, `instruction`, `orderType`, `customerName`, `hasCustomerUpdate`, `hasChefUpdate`, `restaurantId`) VALUES
(1, 1, 1, 'Completed', '2026-06-15 12:40:23', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(2, 1, 1, 'Completed', '2026-06-15 12:55:22', 'NEW', '', 'Takeaway', NULL, 0, 0, 1),
(3, NULL, NULL, 'Completed', '2026-06-15 13:08:55', 'NEW', '', 'Takeaway', 'Sanchit Joshi', 0, 0, 1),
(4, NULL, NULL, 'Completed', '2026-06-16 11:46:19', 'NEW', '', 'Takeaway', 'Demo Customer', 0, 0, 1),
(5, 2, 1, 'Completed', '2026-06-16 12:14:19', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(6, 2, 1, 'Completed', '2026-06-16 12:14:25', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(7, 3, 1, 'Completed', '2026-06-16 12:20:48', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(8, 3, 1, 'Completed', '2026-06-16 12:32:34', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(9, 3, 1, 'Completed', '2026-06-16 12:40:52', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(10, 3, 1, 'Completed', '2026-06-16 12:54:26', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(11, 3, 1, 'Completed', '2026-06-16 13:00:01', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(13, 3, 1, 'Completed', '2026-06-16 13:04:03', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(14, 3, 1, 'Completed', '2026-06-16 13:09:43', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(15, 3, 1, 'Completed', '2026-06-16 13:12:35', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(16, 1, 1, 'Completed', '2026-06-17 10:45:20', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(17, 1, 1, 'Completed', '2026-06-17 10:46:52', 'NEW', '', 'Takeaway', NULL, 0, 0, 1),
(18, 2, 1, 'Completed', '2026-06-17 11:40:05', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(19, 1, 1, 'Completed', '2026-06-17 12:29:40', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(20, NULL, NULL, 'Completed', '2026-06-19 09:36:45', 'NEW', '', 'Takeaway', 'Rahul', 0, 0, 1),
(21, NULL, NULL, 'Completed', '2026-06-19 11:49:32', 'NEW', '', 'Takeaway', 'Sanchit', 0, 0, 1),
(22, 2, 1, 'Completed', '2026-06-19 11:51:57', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(23, 1, 1, 'Completed', '2026-06-19 12:16:42', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(24, NULL, NULL, 'Completed', '2026-06-19 12:19:55', 'NEW', '', 'Takeaway', 'Demo Customer2', 0, 0, 1),
(25, NULL, NULL, 'Completed', '2026-06-20 07:41:38', 'NEW', '', 'Takeaway', 'Test', 0, 0, 1),
(26, NULL, NULL, 'Completed', '2026-06-20 08:00:51', 'NEW', '', 'Takeaway', 'Test 2', 0, 0, 1),
(27, NULL, NULL, 'Completed', '2026-06-20 08:39:39', 'NEW', '', 'Takeaway', 'Demo customer', 0, 0, 1),
(28, NULL, NULL, 'Completed', '2026-06-20 08:42:27', 'NEW', '', 'Takeaway', 'abcd', 0, 0, 1),
(29, NULL, NULL, 'Completed', '2026-06-20 08:53:00', 'NEW', '', 'Takeaway', 'bcad', 0, 0, 1),
(30, 2, 1, 'Completed', '2026-06-20 09:00:33', 'PREPARING', '', 'Dine-In', NULL, 0, 0, 1),
(31, 1, 1, 'Completed', '2026-06-22 08:38:13', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(32, 1, 1, 'Completed', '2026-06-22 08:38:25', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(33, 1, 1, 'Completed', '2026-06-22 08:39:05', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(34, 2, 1, 'Completed', '2026-06-22 08:41:45', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(35, 1, 1, 'Completed', '2026-06-22 09:34:24', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(36, NULL, NULL, 'Completed', '2026-06-22 13:24:02', 'NEW', '', 'Takeaway', 'hello', 0, 0, 1),
(37, 3, 1, 'Completed', '2026-06-22 13:24:57', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(38, NULL, NULL, 'Completed', '2026-06-24 09:43:45', 'NEW', '', 'Takeaway', 'Counter customer', 0, 0, 1),
(39, 2, 1, 'Completed', '2026-06-27 10:03:13', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(40, 4, 5, 'Completed', '2026-06-27 10:09:54', 'NEW', '', 'Dine-In', NULL, 0, 0, 2),
(41, 5, 5, 'Completed', '2026-06-27 10:24:35', 'NEW', '', 'Dine-In', NULL, 0, 0, 2),
(42, NULL, NULL, 'Completed', '2026-06-29 09:56:39', 'NEW', '', 'Takeaway', 'Demo Customer', 0, 0, 1),
(44, NULL, NULL, 'Completed', '2026-06-30 08:16:32', 'NEW', '', 'Takeaway', 'Thermal Customer', 0, 0, 1),
(45, 2, 1, 'Completed', '2026-07-07 08:19:47', 'NEW', 'This is a Customer Order', 'Dine-In', 'Sanchit Joshi', 0, 0, 1),
(46, 2, 1, 'Completed', '2026-07-07 10:49:37', 'NEW', '', 'Dine-In', 'Sanchit Joshi', 0, 0, 1),
(47, 1, 1, 'Completed', '2026-07-07 12:34:09', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(48, 3, 1, 'Completed', '2026-07-07 12:34:56', 'NEW', '', 'Dine-In', 'Trial Customer', 0, 0, 1),
(49, NULL, NULL, 'Completed', '2026-07-07 12:40:38', 'NEW', '', 'Takeaway', 'Hello Customer', 0, 0, 1),
(50, 2, 1, 'Completed', '2026-07-07 12:49:14', 'NEW', '', 'Dine-In', 'heyabc', 0, 0, 1),
(51, 1, 1, 'Completed', '2026-07-08 07:27:15', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(52, 3, 1, 'Completed', '2026-07-08 07:30:46', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(53, 1, 1, 'Completed', '2026-07-08 07:38:32', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(54, 1, 10, 'Completed', '2026-07-08 07:57:51', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(55, 3, 1, 'Completed', '2026-07-08 07:58:21', 'NEW', '', 'Dine-In', 'TestOrder', 0, 0, 1),
(56, NULL, NULL, 'Completed', '2026-07-08 07:58:53', 'NEW', '', 'Takeaway', 'HelloABCD', 0, 0, 1),
(57, 1, 10, 'Completed', '2026-07-08 08:09:29', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(58, NULL, NULL, 'Completed', '2026-07-08 08:10:22', 'NEW', '', 'Takeaway', 'abcd', 0, 0, 1),
(59, 2, 10, 'Completed', '2026-07-08 08:10:36', 'NEW', '', 'Dine-In', 'bcda', 0, 0, 1),
(60, 2, NULL, 'Completed', '2026-07-08 10:54:04', 'NEW', '', 'Dine-In', 'hello', 0, 0, 1),
(61, 1, 1, 'Completed', '2026-07-08 10:59:38', 'NEW', '', 'Dine-In', 'abcdef', 0, 0, 1),
(62, 3, 1, 'Completed', '2026-07-09 10:54:13', 'NEW', '', 'Dine-In', 'SanchitAbcd', 0, 0, 1),
(63, 3, 1, 'Completed', '2026-07-09 10:55:20', 'NEW', '', 'Dine-In', 'SanchitAbcd', 0, 0, 1),
(64, 2, 1, 'Completed', '2026-07-09 12:42:34', 'NEW', '', 'Dine-In', 'aldjfla', 0, 0, 1),
(65, 1, 1, 'Completed', '2026-07-09 12:54:53', 'NEW', '', 'Dine-In', 'abcdefgh', 0, 0, 1),
(66, 1, 1, 'Completed', '2026-07-09 13:16:01', 'NEW', '', 'Dine-In', 'baafkadfn', 0, 0, 1),
(67, 1, 1, 'Completed', '2026-07-10 08:48:36', 'NEW', '', 'Dine-In', 'abcdefghijk', 0, 0, 1),
(68, 2, 1, 'Completed', '2026-07-10 09:59:49', 'NEW', 'Should be extra crunchy', 'Dine-In', 'asdfjladflkq', 0, 0, 1),
(69, 1, 1, 'Completed', '2026-07-10 10:14:39', 'NEW', '', 'Dine-In', 'aaaaaaa', 0, 0, 1),
(70, NULL, NULL, 'Completed', '2026-07-10 10:21:58', 'NEW', '', 'Takeaway', 'Hello', 0, 0, 1),
(71, 2, 1, 'Completed', '2026-07-10 10:34:26', 'NEW', '', 'Dine-In', 'Test Customer', 0, 0, 1),
(72, 3, 1, 'Completed', '2026-07-13 08:37:54', 'READY', 'hi', 'Dine-In', 'Sanchit Joshi', 0, 0, 1),
(73, 3, 1, 'Completed', '2026-07-13 08:41:24', 'READY', 'hello there', 'Takeaway', NULL, 0, 0, 1),
(74, 1, 1, 'Completed', '2026-07-13 09:24:54', 'NEW', '', 'Dine-In', 'Test', 0, 0, 1),
(75, 2, 1, 'Completed', '2026-07-13 12:14:24', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(76, 1, 1, 'Completed', '2026-07-13 12:44:51', 'NEW', '', 'Dine-In', 'Aaa', 0, 0, 1),
(77, 2, 1, 'Completed', '2026-07-14 10:16:56', 'NEW', '', 'Dine-In', 'Aa', 0, 0, 1),
(78, 3, 1, 'Completed', '2026-07-15 08:06:26', 'NEW', '', 'Dine-In', 'A', 0, 0, 1),
(79, 1, 1, 'Completed', '2026-07-15 09:04:14', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(80, 1, 1, 'Completed', '2026-07-15 09:24:56', 'NEW', '', 'Takeaway', NULL, 0, 0, 1),
(81, 2, 1, 'Completed', '2026-07-15 09:39:06', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(82, 2, 1, 'Completed', '2026-07-15 09:39:22', 'NEW', '', 'Takeaway', NULL, 0, 0, 1),
(83, 3, 1, 'Completed', '2026-07-15 12:18:45', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(84, 3, 1, 'Completed', '2026-07-15 12:19:04', 'NEW', '', 'Takeaway', NULL, 0, 0, 1),
(85, 3, 1, 'Completed', '2026-07-15 12:19:13', 'NEW', '', 'Takeaway', NULL, 0, 0, 1),
(86, 1, 1, 'Completed', '2026-07-15 12:39:09', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(87, 1, 1, 'Completed', '2026-07-15 12:39:38', 'NEW', '', 'Takeaway', NULL, 0, 0, 1),
(88, 2, 1, 'Completed', '2026-07-15 13:19:43', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(89, NULL, NULL, 'Completed', '2026-07-16 08:14:28', 'NEW', '', 'Takeaway', 'Abcd Customer', 0, 0, 1),
(90, 3, 1, 'Completed', '2026-07-17 08:43:27', 'NEW', '', 'Dine-In', 'Sanchit Joshi', 1, 0, 1),
(91, 3, 1, 'Completed', '2026-07-17 08:55:09', 'NEW', '', 'Dine-In', 'Sanchit Joshi', 1, 0, 1),
(92, 3, 1, 'Completed', '2026-07-17 08:56:19', 'NEW', '', 'Dine-In', 'Sanchit Joshi', 1, 0, 1),
(93, 1, 1, 'Completed', '2026-07-17 12:23:16', 'NEW', '', 'Dine-In', 'aa', 0, 0, 1),
(94, 1, 1, 'Completed', '2026-07-17 12:24:10', 'NEW', '', 'Dine-In', 'aa', 0, 0, 1),
(95, 3, 1, 'Completed', '2026-07-17 13:31:38', 'NEW', '', 'Dine-In', 'aa', 0, 0, 1),
(96, 3, 1, 'Completed', '2026-07-17 13:32:08', 'NEW', '', 'Dine-In', 'aa', 0, 0, 1),
(97, 2, 1, 'Completed', '2026-07-17 13:34:41', 'NEW', '', 'Dine-In', 'abcdcustomer', 0, 0, 1),
(98, 2, 1, 'Completed', '2026-07-17 13:35:11', 'NEW', '', 'Dine-In', 'abcdcustomer', 0, 0, 1),
(99, 1, 1, 'Completed', '2026-07-17 13:41:12', 'NEW', '', 'Dine-In', 'abcdefgh', 0, 0, 1),
(100, 1, 1, 'Completed', '2026-07-17 13:57:09', 'NEW', '', 'Dine-In', 'afasdfad', 1, 0, 1),
(101, 3, 1, 'Completed', '2026-07-21 07:21:06', 'NEW', '', 'Dine-In', 'abcdefgh', 1, 0, 1),
(102, 1, 1, 'Completed', '2026-07-21 07:48:19', 'NEW', '', 'Dine-In', 'hi', 0, 0, 1),
(103, 2, 1, 'Completed', '2026-07-21 08:00:21', 'READY', '', 'Dine-In', 'test demo', 0, 0, 1),
(104, 1, 1, 'Completed', '2026-07-21 08:25:40', 'READY', '', 'Dine-In', 'aa', 0, 0, 1),
(105, 2, 1, 'Completed', '2026-07-21 10:11:00', 'NEW', '', 'Dine-In', 'a1', 0, 0, 1),
(106, 3, 1, 'Completed', '2026-07-21 10:32:01', 'NEW', '', 'Dine-In', 'aa', 0, 0, 1),
(107, 2, 1, 'Completed', '2026-07-21 12:13:53', 'PREPARING', '', 'Dine-In', 'abcdefgh', 0, 0, 1),
(108, 1, 1, 'Completed', '2026-07-21 12:51:09', 'NEW', '', 'Dine-In', 'asdfda', 0, 0, 1),
(109, 3, 1, 'Completed', '2026-07-21 13:47:33', 'NEW', '', 'Dine-In', 'abcxd', 0, 0, 1),
(110, 1, 1, 'Completed', '2026-07-21 18:51:22', 'PREPARING', '', 'Dine-In', NULL, 0, 0, 1),
(111, 2, 1, 'Completed', '2026-07-21 18:53:36', 'PREPARING', '', 'Dine-In', 'a', 0, 0, 1),
(112, 1, 1, 'Completed', '2026-07-21 19:34:31', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(113, 2, 1, 'Completed', '2026-07-21 19:35:11', 'NEW', '', 'Dine-In', 'b', 0, 0, 1),
(114, NULL, NULL, 'Completed', '2026-07-21 19:37:52', 'NEW', '', 'Takeaway', 'abcd', 0, 0, 1),
(115, NULL, NULL, 'Completed', '2026-07-23 10:19:49', 'NEW', '', 'Takeaway', 'aaa', 0, 0, 1),
(116, NULL, NULL, 'Completed', '2026-07-23 10:20:32', 'NEW', '', 'Takeaway', 'aaaaaa', 0, 0, 1),
(117, NULL, NULL, 'Completed', '2026-07-23 12:06:46', 'NEW', '', 'Takeaway', 'bcda', 0, 0, 1),
(118, NULL, NULL, 'Completed', '2026-07-25 12:57:52', 'NEW', '', 'Takeaway', 'Sanchit Joshi', 0, 0, 1),
(119, NULL, NULL, 'Completed', '2026-07-26 18:39:26', 'NEW', '', 'Takeaway', 'Sanchit Joshi', 0, 0, 1),
(120, NULL, NULL, 'Completed', '2026-07-27 08:05:45', 'NEW', '', 'Takeaway', 'Sanchit', 0, 0, 1),
(121, NULL, NULL, 'Completed', '2026-07-27 08:22:16', 'NEW', '', 'Takeaway', 'abcd', 0, 0, 1),
(122, NULL, NULL, 'Completed', '2026-07-27 08:27:14', 'NEW', '', 'Takeaway', 'aa', 0, 0, 1),
(123, 1, 10, 'Completed', '2026-08-01 07:40:20', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(124, 1, 1, 'Completed', '2026-08-01 13:25:40', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(125, 1, 1, 'Completed', '2026-08-01 13:33:53', 'NEW', '', 'Dine-In', 'abc', 0, 1, 1),
(126, 1, 1, 'Completed', '2026-08-01 13:48:49', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(127, 1, 1, 'Completed', '2026-08-01 13:52:12', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(128, 1, 1, 'Completed', '2026-08-01 14:12:07', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(129, 1, 1, 'Completed', '2026-08-03 21:29:59', 'READY', '', 'Dine-In', 'Abcd', 0, 0, 1),
(130, 2, 1, 'Completed', '2026-08-04 07:33:42', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(131, 1, 1, 'Completed', '2026-08-04 08:33:49', 'NEW', '', 'Dine-In', 'Sanchit', 0, 1, 1),
(132, 1, 1, 'Completed', '2026-08-04 09:14:06', 'READY', '', 'Dine-In', 'Sanchit Joshi', 0, 0, 1),
(133, 1, 1, 'Completed', '2026-08-05 10:16:33', 'NEW', 'DAL MAKHNI SPICY AND LESS SALT', 'Takeaway', NULL, 0, 0, 1),
(134, NULL, NULL, 'Completed', '2026-08-05 10:56:02', 'NEW', '', 'Takeaway', 'Ramesh', 0, 1, 1),
(135, NULL, NULL, 'Completed', '2026-08-05 12:22:13', 'NEW', '', 'Takeaway', 'Sanchit', 0, 0, 1),
(136, 3, 1, 'Completed', '2026-08-05 12:32:55', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(137, 1, 1, 'Completed', '2026-08-05 12:34:43', 'NEW', '', 'Dine-In', 'Sanchit', 0, 1, 1),
(138, 5, 5, 'Completed', '2026-08-05 12:56:20', 'NEW', '', 'Dine-In', NULL, 0, 0, 2),
(139, 4, 5, 'Completed', '2026-08-05 13:04:25', 'READY', '', 'Takeaway', NULL, 0, 0, 2),
(140, NULL, NULL, 'Completed', '2026-08-05 19:11:06', 'NEW', '', 'Takeaway', 'Sanchit', 0, 0, 1),
(141, NULL, NULL, 'Completed', '2026-08-05 19:13:34', 'NEW', '', 'Takeaway', 'Ramesh', 0, 0, 1),
(142, NULL, NULL, 'Completed', '2026-08-05 19:27:23', 'NEW', '', 'Takeaway', 'hi', 0, 0, 1),
(143, NULL, NULL, 'Completed', '2026-08-05 19:38:08', 'NEW', '', 'Takeaway', 'Helo', 0, 0, 1),
(144, 7, 12, 'Completed', '2026-08-06 09:48:33', 'NEW', '', 'Dine-In', NULL, 0, 1, 3),
(145, 7, 12, 'Completed', '2026-08-06 10:19:01', 'NEW', '', 'Dine-In', NULL, 0, 0, 3),
(146, NULL, NULL, 'Completed', '2026-08-11 14:02:27', 'NEW', '', 'Takeaway', 'Test Order', 0, 0, 3),
(147, NULL, NULL, 'Completed', '2026-08-11 14:06:24', 'NEW', '', 'Takeaway', 'TestOrder 2', 0, 0, 3),
(148, NULL, NULL, 'Completed', '2026-08-11 14:29:50', 'NEW', '', 'Takeaway', 'TestOrder 3', 0, 0, 3),
(149, NULL, NULL, 'Completed', '2026-08-11 18:10:27', 'NEW', '', 'Takeaway', 'TestOrder 4', 0, 0, 3),
(150, NULL, NULL, 'Completed', '2026-08-11 18:38:50', 'NEW', '', 'Takeaway', 'TestOrder 5', 0, 0, 3),
(151, NULL, NULL, 'Completed', '2026-08-11 18:41:22', 'NEW', '', 'Takeaway', 'TestOrder 6', 0, 0, 3),
(152, NULL, NULL, 'Completed', '2026-08-11 19:08:57', 'NEW', '', 'Takeaway', 'TestOrder 6', 0, 0, 3),
(153, NULL, NULL, 'Completed', '2026-08-11 19:36:38', 'NEW', '', 'Takeaway', 'abcd', 0, 1, 3),
(154, 7, 12, 'Completed', '2026-08-12 06:46:21', 'NEW', '', 'Dine-In', NULL, 0, 0, 3),
(155, 7, 12, 'Completed', '2026-08-12 07:50:52', 'NEW', '', 'Dine-In', NULL, 0, 0, 3),
(156, 1, 1, 'Running', '2026-08-12 07:51:36', 'NEW', '', 'Dine-In', NULL, 0, 0, 1),
(157, NULL, NULL, 'Completed', '2026-08-12 13:37:58', 'NEW', '', 'Takeaway', 'Abcd2', 0, 0, 3),
(158, 8, 12, 'Completed', '2026-08-13 16:59:07', 'NEW', '', 'Dine-In', NULL, 0, 0, 3),
(159, 9, 12, 'Completed', '2026-08-17 09:19:45', 'NEW', '', 'Dine-In', NULL, 0, 0, 3),
(160, NULL, NULL, 'Completed', '2026-08-18 12:13:04', 'NEW', '', 'Takeaway', 'Test', 0, 1, 3),
(161, 7, 12, 'Completed', '2026-08-21 09:54:00', 'READY', '', 'Dine-In', NULL, 0, 0, 3),
(162, NULL, NULL, 'Completed', '2026-08-21 10:30:37', 'NEW', '', 'Takeaway', 'Sanchit', 0, 0, 3),
(163, NULL, NULL, 'Completed', '2026-08-21 10:31:43', 'NEW', '', 'Takeaway', 'Abcd', 0, 0, 3),
(164, NULL, NULL, 'Completed', '2026-08-21 10:34:00', 'NEW', '', 'Takeaway', 'Bbb', 0, 0, 3),
(165, NULL, NULL, 'Completed', '2026-08-21 10:35:12', 'NEW', '', 'Takeaway', '123', 0, 0, 3),
(166, NULL, NULL, 'Completed', '2026-08-21 10:35:30', 'NEW', '', 'Takeaway', '11', 0, 0, 3),
(167, NULL, NULL, 'Completed', '2026-08-21 10:35:37', 'NEW', '', 'Takeaway', 'safdasdfsdaf', 0, 0, 3),
(168, 7, 12, 'Completed', '2026-08-21 10:57:08', 'NEW', '', 'Dine-In', NULL, 0, 1, 3),
(169, NULL, NULL, 'Completed', '2026-08-27 14:18:48', 'NEW', '', 'Takeaway', 'Sanchit joshi Demo', 0, 0, 3),
(170, 7, 12, 'Completed', '2026-09-08 15:21:50', 'READY', '', 'Dine-In', NULL, 0, 1, 3),
(171, 7, 12, 'Completed', '2026-09-21 04:28:15', 'NEW', '', 'Dine-In', NULL, 0, 0, 3),
(172, NULL, NULL, 'Running', '2026-10-03 07:45:54', 'NEW', '', 'Takeaway', 'Test Customer', 0, 0, 3),
(173, 7, 12, 'Running', '2026-10-03 09:48:47', 'NEW', '', 'Dine-In', NULL, 0, 0, 3);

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

--
-- Dumping data for table `order_items`
--

INSERT INTO `order_items` (`id`, `orderId`, `itemId`, `itemName`, `portionType`, `price`, `quantity`, `cancelledQuantity`, `changeType`, `chefChangeType`) VALUES
(1, 1, 2, 'Manchurian', 'FULL', 170.00, 2, 0, 0, 0),
(2, 1, 1, 'Spring Roll', 'FULL', 150.00, 2, 0, 0, 0),
(3, 2, 1, 'Spring Roll', 'FULL', 160.00, 2, 0, 0, 0),
(4, 3, 2, 'Manchurian', 'FULL', 180.00, 2, 0, 0, 0),
(5, 4, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(6, 4, 3, 'Dal Makhni', 'FULL', 260.00, 1, 0, 0, 0),
(7, 11, 9, 'Honey Chilli Potato', 'FULL', 310.00, 2, 0, 0, 0),
(9, 13, 11, 'ThumbsUp', 'FULL', 60.00, 4, 0, 0, 0),
(10, 14, 9, 'Honey Chilli Potato', 'FULL', 310.00, 2, 0, 0, 0),
(11, 15, 9, 'Honey Chilli Potato', 'FULL', 310.00, 2, 0, 0, 0),
(12, 16, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(13, 16, 14, 'Chilli Mushroom', 'HALF', 139.00, 1, 0, 0, 0),
(14, 16, 9, 'Honey Chilli Potato', 'HALF', 200.00, 1, 0, 0, 0),
(15, 16, 1, 'Spring Roll', 'FULL', 150.00, 1, 0, 0, 0),
(16, 17, 9, 'Honey Chilli Potato', 'HALF', 250.00, 1, 0, 0, 0),
(17, 18, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 1, 0, 0),
(18, 19, 3, 'Dal Makhni', 'FULL', 250.00, 3, 1, 0, 0),
(19, 19, 7, 'Channa Masala', 'HALF', 0.00, 3, 1, 0, 0),
(20, 19, 7, 'Channa Masala', 'FULL', 250.00, 1, 1, 0, 0),
(21, 19, 3, 'Dal Makhni', 'HALF', 200.00, 2, 2, 0, 0),
(22, 19, 14, 'Chilli Mushroom', 'FULL', 270.00, 5, 0, 0, 0),
(23, 19, 14, 'Chilli Mushroom', 'HALF', 139.00, 1, 0, 0, 0),
(24, 20, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(25, 20, 11, 'ThumbsUp', 'FULL', 60.00, 1, 0, 0, 0),
(26, 21, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(27, 22, 1, 'Spring Roll', 'FULL', 150.00, 1, 0, 0, 0),
(28, 22, 3, 'Dal Makhni', 'HALF', 200.00, 1, 0, 0, 0),
(29, 23, 9, 'Honey Chilli Potato', 'FULL', 310.00, 2, 0, 0, 0),
(30, 24, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(31, 25, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(32, 26, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(33, 27, 1, 'Spring Roll', 'FULL', 160.00, 2, 0, 0, 0),
(34, 27, 11, 'ThumbsUp', 'FULL', 60.00, 1, 0, 0, 0),
(35, 28, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(36, 29, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(37, 30, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1, 0, 0, 0),
(38, 30, 3, 'Dal Makhni', 'FULL', 250.00, 2, 0, 0, 0),
(39, 30, 11, 'ThumbsUp', 'FULL', 60.00, 2, 0, 0, 0),
(40, 30, 1, 'Spring Roll', 'HALF', 85.00, 1, 0, 0, 0),
(41, 31, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(42, 31, 14, 'Chilli Mushroom', 'HALF', 139.00, 1, 0, 0, 0),
(43, 31, 3, 'Dal Makhni', 'FULL', 250.00, 1, 0, 0, 0),
(44, 31, 11, 'ThumbsUp', 'FULL', 60.00, 3, 0, 0, 0),
(45, 32, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(46, 32, 14, 'Chilli Mushroom', 'HALF', 139.00, 1, 0, 0, 0),
(47, 32, 3, 'Dal Makhni', 'FULL', 250.00, 1, 0, 0, 0),
(48, 32, 11, 'ThumbsUp', 'FULL', 60.00, 2, 0, 0, 0),
(49, 33, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(50, 33, 14, 'Chilli Mushroom', 'HALF', 139.00, 1, 0, 0, 0),
(51, 33, 3, 'Dal Makhni', 'FULL', 250.00, 1, 0, 0, 0),
(52, 33, 11, 'ThumbsUp', 'FULL', 60.00, 3, 1, 0, 0),
(53, 34, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 1, 0, 0),
(54, 34, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1, 0, 0, 0),
(55, 34, 7, 'Channa Masala', 'FULL', 250.00, 1, 0, 0, 0),
(56, 34, 1, 'Spring Roll', 'FULL', 150.00, 1, 0, 0, 0),
(57, 34, 8, 'Palak Corn', 'FULL', 250.00, 2, 0, 0, 0),
(58, 35, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(59, 36, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(60, 37, 7, 'Channa Masala', 'FULL', 250.00, 3, 0, 0, 0),
(61, 38, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(62, 38, 9, 'Honey Chilli Potato', 'HALF', 250.00, 1, 0, 0, 0),
(63, 38, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(64, 38, 3, 'Dal Makhni', 'FULL', 260.00, 1, 0, 0, 0),
(65, 38, 11, 'ThumbsUp', 'FULL', 60.00, 4, 0, 0, 0),
(66, 39, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(67, 39, 3, 'Dal Makhni', 'FULL', 250.00, 1, 0, 0, 0),
(68, 39, 7, 'Channa Masala', 'FULL', 250.00, 1, 0, 0, 0),
(69, 39, 11, 'ThumbsUp', 'FULL', 60.00, 2, 0, 0, 0),
(70, 39, 1, 'Spring Roll', 'HALF', 85.00, 2, 0, 0, 0),
(71, 40, 4, 'Burger', 'FULL', 60.00, 1, 0, 0, 0),
(72, 41, 4, 'Burger', 'FULL', 60.00, 1, 0, 0, 0),
(73, 41, 5, 'Fries', 'FULL', 70.00, 1, 0, 0, 0),
(74, 41, 6, 'Paneer Butter Masala', 'FULL', 300.00, 1, 0, 0, 0),
(75, 42, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(76, 42, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(77, 42, 10, 'Non-Veg Kabab', 'HALF', 120.00, 3, 0, 0, 0),
(78, 42, 8, 'Palak Corn', 'FULL', 300.00, 1, 0, 0, 0),
(81, 44, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(82, 45, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(83, 45, 3, 'Dal Makhni', 'HALF', 200.00, 1, 0, 0, 0),
(84, 46, 8, 'Palak Corn', 'FULL', 300.00, 1, 0, 0, 0),
(85, 46, 1, 'Spring Roll', 'FULL', 160.00, 1, 0, 0, 0),
(86, 47, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(87, 47, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1, 0, 0, 0),
(88, 47, 10, 'Non-Veg Kabab', 'FULL', 160.00, 1, 0, 0, 0),
(89, 48, 1, 'Spring Roll', 'FULL', 160.00, 4, 0, 0, 0),
(90, 48, 2, 'Manchurian', 'FULL', 170.00, 1, 0, 0, 0),
(91, 49, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(92, 50, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(93, 51, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(94, 52, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(95, 52, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1, 0, 0, 0),
(96, 53, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(97, 54, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(98, 54, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1, 0, 0, 0),
(99, 54, 8, 'Palak Corn', 'FULL', 250.00, 1, 0, 0, 0),
(100, 55, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(101, 56, 1, 'Spring Roll', 'FULL', 160.00, 1, 0, 0, 0),
(102, 57, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(103, 58, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(104, 59, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(105, 60, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(106, 61, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(107, 61, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(108, 62, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(109, 63, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(110, 64, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(111, 65, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(112, 66, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(113, 66, 8, 'Palak Corn', 'FULL', 300.00, 1, 0, 0, 0),
(114, 66, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1, 0, 0, 0),
(115, 67, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(116, 67, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(117, 68, 1, 'Spring Roll', 'FULL', 160.00, 1, 0, 0, 0),
(118, 68, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(119, 68, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1, 0, 0, 0),
(120, 69, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(121, 70, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(122, 71, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(123, 72, 2, 'Manchurian', 'FULL', 180.00, 1, 0, 0, 0),
(124, 73, 14, 'Chilli Mushroom', 'HALF', 146.00, 1, 0, 0, 0),
(125, 74, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(126, 75, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(127, 75, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1, 0, 0, 0),
(128, 75, 10, 'Non-Veg Kabab', 'FULL', 160.00, 1, 0, 0, 0),
(129, 76, 14, 'Chilli Mushroom', 'FULL', 290.00, 2, 0, 0, 0),
(130, 77, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(131, 78, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(132, 78, 10, 'Non-Veg Kabab', 'FULL', 170.00, 2, 0, 0, 0),
(133, 78, 7, 'Channa Masala', 'FULL', 270.00, 1, 0, 0, 0),
(134, 79, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1, 0, 0, 0),
(135, 80, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1, 0, 0, 0),
(136, 81, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1, 0, 0, 0),
(137, 82, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1, 0, 0, 0),
(138, 81, 10, 'Non-Veg Kabab', 'FULL', 160.00, 1, 0, 0, 0),
(139, 83, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1, 0, 0, 0),
(140, 84, 8, 'Palak Corn', 'FULL', 300.00, 1, 0, 0, 0),
(141, 85, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1, 0, 0, 0),
(142, 82, 7, 'Channa Masala', 'FULL', 270.00, 1, 0, 0, 0),
(143, 86, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1, 0, 0, 0),
(144, 87, 2, 'Manchurian', 'FULL', 180.00, 1, 0, 0, 0),
(145, 87, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(146, 86, 7, 'Channa Masala', 'FULL', 250.00, 1, 0, 0, 0),
(147, 88, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1, 0, 0, 0),
(148, 89, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1, 0, 0, 0),
(149, 89, 11, 'ThumbsUp', 'FULL', 60.00, 1, 0, 0, 0),
(150, 89, 1, 'Spring Roll', 'FULL', 160.00, 1, 0, 0, 0),
(151, 90, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(152, 90, 7, 'Channa Masala', 'FULL', 270.00, 1, 0, 0, 0),
(153, 90, 11, 'ThumbsUp', 'FULL', 0.00, 1, 0, 0, 0),
(154, 91, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(155, 91, 7, 'Channa Masala', 'FULL', 270.00, 1, 0, 0, 0),
(156, 91, 11, 'ThumbsUp', 'FULL', 0.00, 1, 0, 0, 0),
(157, 92, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(158, 92, 7, 'Channa Masala', 'FULL', 270.00, 1, 0, 0, 0),
(159, 92, 11, 'ThumbsUp', 'FULL', 0.00, 1, 0, 0, 0),
(160, 92, 3, 'Dal Makhni', 'FULL', 260.00, 1, 0, 0, 0),
(161, 93, 7, 'Channa Masala', 'FULL', 270.00, 1, 0, 0, 0),
(162, 94, 7, 'Channa Masala', 'FULL', 270.00, 1, 0, 0, 0),
(163, 94, 3, 'Dal Makhni', 'FULL', 260.00, 1, 0, 0, 0),
(164, 95, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(165, 96, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(166, 96, 7, 'Channa Masala', 'FULL', 270.00, 1, 0, 0, 0),
(167, 97, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(168, 98, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(169, 98, 9, 'Honey Chilli Potato', 'HALF', 200.00, 1, 0, 0, 0),
(170, 99, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(171, 100, 9, 'Honey Chilli Potato', 'FULL', 330.00, 2, 1, 0, 0),
(172, 100, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(173, 100, 1, 'Spring Roll', 'FULL', 160.00, 1, 0, 0, 0),
(174, 100, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1, 0, 0, 0),
(175, 101, 7, 'Channa Masala', 'FULL', 270.00, 1, 0, 0, 0),
(176, 101, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1, 0, 0, 0),
(177, 101, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(178, 102, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(179, 102, 10, 'Non-Veg Kabab', 'FULL', 170.00, 2, 0, 0, 0),
(180, 102, 7, 'Channa Masala', 'FULL', 270.00, 1, 0, 0, 0),
(181, 103, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(182, 103, 10, 'Non-Veg Kabab', 'FULL', 170.00, 2, 1, 0, 0),
(183, 103, 7, 'Channa Masala', 'FULL', 270.00, 1, 0, 0, 0),
(184, 104, 14, 'Chilli Mushroom', 'FULL', 290.00, 6, 1, 0, 0),
(185, 104, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1, 0, 0, 0),
(186, 104, 1, 'Spring Roll', 'FULL', 150.00, 1, 0, 0, 0),
(187, 104, 11, 'ThumbsUp', 'FULL', 60.00, 1, 0, 0, 0),
(188, 104, 2, 'Manchurian', 'FULL', 170.00, 1, 0, 0, 0),
(189, 105, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(190, 105, 11, 'ThumbsUp', 'FULL', 60.00, 1, 0, 0, 0),
(191, 106, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(192, 106, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(193, 106, 1, 'Spring Roll', 'FULL', 160.00, 1, 0, 0, 0),
(194, 107, 14, 'Chilli Mushroom', 'FULL', 290.00, 2, 1, 0, 0),
(195, 107, 9, 'Honey Chilli Potato', 'FULL', 330.00, 2, 0, 2, 0),
(196, 107, 7, 'Channa Masala', 'FULL', 270.00, 2, 0, 0, 0),
(197, 108, 14, 'Chilli Mushroom', 'FULL', 290.00, 4, 0, 2, 0),
(198, 108, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(199, 107, 10, 'Non-Veg Kabab', 'FULL', 160.00, 2, 0, 0, 0),
(200, 109, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(201, 109, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(202, 109, 7, 'Channa Masala', 'FULL', 270.00, 1, 0, 0, 0),
(203, 110, 14, 'Chilli Mushroom', 'FULL', 270.00, 4, 1, 0, 0),
(204, 110, 9, 'Honey Chilli Potato', 'FULL', 310.00, 2, 0, 0, 0),
(205, 111, 9, 'Honey Chilli Potato', 'FULL', 330.00, 3, 1, 0, 0),
(206, 110, 8, 'Palak Corn', 'FULL', 250.00, 1, 0, 0, 0),
(207, 110, 3, 'Dal Makhni', 'FULL', 250.00, 1, 0, 0, 0),
(208, 111, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(209, 112, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(210, 112, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1, 0, 1, 0),
(211, 113, 14, 'Chilli Mushroom', 'FULL', 290.00, 2, 1, 3, 0),
(212, 113, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 1, 0),
(213, 113, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1, 0, 1, 0),
(214, 114, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1, 0, 0, 0),
(215, 114, 7, 'Channa Masala', 'FULL', 270.00, 1, 0, 0, 0),
(216, 113, 1, 'Spring Roll', 'FULL', 160.00, 2, 0, 2, 0),
(217, 115, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(218, 115, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(219, 115, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1, 0, 0, 0),
(220, 115, 7, 'Channa Masala', 'FULL', 270.00, 1, 0, 0, 0),
(221, 115, 3, 'Dal Makhni', 'FULL', 260.00, 1, 0, 0, 0),
(222, 116, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(223, 116, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(224, 116, 10, 'Non-Veg Kabab', 'FULL', 170.00, 6, 0, 0, 0),
(225, 116, 8, 'Palak Corn', 'FULL', 300.00, 1, 0, 0, 0),
(226, 117, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(227, 117, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(228, 117, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1, 0, 0, 0),
(229, 117, 8, 'Palak Corn', 'FULL', 300.00, 1, 0, 0, 0),
(230, 118, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(231, 118, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(232, 118, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1, 0, 0, 0),
(233, 119, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(234, 119, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(235, 119, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1, 0, 0, 0),
(236, 119, 7, 'Channa Masala', 'FULL', 270.00, 1, 0, 0, 0),
(237, 119, 3, 'Dal Makhni', 'FULL', 260.00, 1, 0, 0, 0),
(238, 119, 2, 'Manchurian', 'FULL', 180.00, 1, 0, 0, 0),
(239, 119, 8, 'Palak Corn', 'FULL', 300.00, 1, 0, 0, 0),
(240, 119, 1, 'Spring Roll', 'FULL', 160.00, 1, 0, 0, 0),
(241, 120, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(242, 120, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(243, 120, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1, 0, 0, 0),
(244, 121, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(245, 121, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(246, 122, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(247, 123, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(248, 123, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1, 0, 0, 0),
(249, 124, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(250, 125, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(251, 126, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1, 0, 0, 0),
(252, 126, 10, 'Non-Veg Kabab', 'FULL', 160.00, 1, 0, 0, 0),
(253, 127, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(254, 128, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(255, 128, 9, 'Honey Chilli Potato', 'FULL', 310.00, 1, 0, 0, 0),
(256, 129, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(257, 130, 14, 'Chilli Mushroom', 'FULL', 270.00, 2, 0, 2, 0),
(258, 130, 7, 'Channa Masala', 'FULL', 250.00, 2, 0, 2, 0),
(259, 130, 11, 'ThumbsUp', 'FULL', 60.00, 3, 0, 2, 0),
(260, 130, 16, 'Ice Cream', 'FULL', 70.00, 1, 0, 1, 0),
(261, 130, 17, 'Chocolate Ice cream', 'FULL', 90.00, 1, 0, 1, 0),
(262, 130, 8, 'Palak Corn', 'HALF', 150.00, 1, 0, 1, 0),
(263, 131, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(264, 131, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1, 0, 0, 0),
(265, 131, 11, 'ThumbsUp', 'FULL', 0.00, 1, 0, 0, 0),
(266, 131, 7, 'Channa Masala', 'FULL', 270.00, 1, 0, 1, 0),
(267, 132, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1, 0, 0, 0),
(268, 132, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(269, 133, 3, 'Dal Makhni', 'FULL', 260.00, 1, 0, 0, 0),
(270, 134, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(271, 134, 11, 'ThumbsUp', 'FULL', 60.00, 1, 0, 1, 0),
(272, 135, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(273, 135, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(274, 135, 11, 'ThumbsUp', 'FULL', 60.00, 1, 0, 0, 0),
(275, 136, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(276, 137, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(277, 137, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(278, 137, 10, 'Non-Veg Kabab', 'FULL', 170.00, 1, 0, 1, 0),
(279, 138, 4, 'Burger', 'FULL', 60.00, 2, 0, 0, 0),
(280, 138, 6, 'Paneer Butter Masala', 'FULL', 300.00, 1, 0, 0, 0),
(281, 139, 4, 'Burger', 'FULL', 70.00, 4, 0, 0, 0),
(282, 139, 5, 'Fries', 'FULL', 80.00, 4, 0, 0, 0),
(283, 140, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(284, 140, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(285, 141, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(286, 142, 14, 'Chilli Mushroom', 'FULL', 290.00, 2, 0, 0, 0),
(287, 143, 14, 'Chilli Mushroom', 'FULL', 290.00, 1, 0, 0, 0),
(288, 143, 9, 'Honey Chilli Potato', 'FULL', 330.00, 1, 0, 0, 0),
(289, 144, 68, 'Allu Tikki Grill Wrap', 'FULL', 129.00, 1, 0, 0, 0),
(290, 144, 75, 'Chicken Grill Wrap', 'FULL', 169.00, 1, 0, 0, 0),
(291, 144, 80, 'Fish Fry Wrap', 'FULL', 229.00, 1, 0, 0, 0),
(292, 144, 39, 'Cheese Pizza', 'FULL', 230.00, 1, 0, 1, 0),
(293, 145, 302, 'Butter Chicken', 'FULL', 549.00, 1, 0, 0, 0),
(294, 145, 307, 'Chicken Methi Malai', 'FULL', 549.00, 1, 0, 0, 0),
(295, 146, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1, 0, 0, 0),
(296, 146, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1, 0, 0, 0),
(297, 146, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1, 0, 0, 0),
(298, 147, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1, 0, 0, 0),
(299, 147, 346, 'Hell', 'FULL', 80.00, 1, 0, 0, 0),
(300, 148, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 3, 0, 0, 0),
(301, 148, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1, 0, 0, 0),
(302, 148, 346, 'Hell', 'FULL', 80.00, 2, 0, 0, 0),
(303, 149, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1, 0, 0, 0),
(304, 149, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1, 0, 0, 0),
(305, 149, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1, 0, 0, 0),
(306, 150, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1, 0, 0, 0),
(307, 150, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1, 0, 0, 0),
(308, 150, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1, 0, 0, 0),
(309, 151, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1, 0, 0, 0),
(310, 151, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1, 0, 0, 0),
(311, 151, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1, 0, 0, 0),
(312, 151, 346, 'Hell', 'FULL', 80.00, 1, 0, 0, 0),
(313, 152, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1, 0, 0, 0),
(314, 152, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1, 0, 0, 0),
(315, 152, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1, 0, 0, 0),
(316, 153, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1, 0, 0, 0),
(317, 154, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 3, 0, 0, 0),
(318, 154, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1, 0, 0, 0),
(319, 154, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1, 0, 0, 0),
(320, 155, 54, 'All Meat Pizza', 'FULL', 310.00, 1, 0, 0, 0),
(321, 155, 40, 'Cheese Corn Pizza', 'FULL', 270.00, 1, 0, 0, 0),
(322, 156, 14, 'Chilli Mushroom', 'FULL', 270.00, 1, 0, 0, 0),
(323, 153, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1, 0, 1, 0),
(324, 153, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1, 0, 1, 0),
(325, 153, 21, 'Mushroom Burger', 'FULL', 65.00, 1, 0, 1, 0),
(326, 153, 23, 'Paneer Burger', 'FULL', 119.00, 1, 0, 1, 0),
(327, 157, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1, 0, 0, 0),
(328, 157, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1, 0, 0, 0),
(329, 157, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1, 0, 0, 0),
(330, 157, 346, 'Hell', 'FULL', 80.00, 1, 0, 0, 0),
(331, 158, 48, 'B.B.Q. Chicken Pizza', 'FULL', 300.00, 1, 0, 0, 0),
(332, 159, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 2, 0, 0, 0),
(333, 159, 414, 'Chocolate Shake', 'FULL', 149.00, 2, 0, 0, 0),
(334, 160, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1, 0, 0, 0),
(335, 160, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1, 0, 0, 0),
(336, 160, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1, 0, 0, 0),
(337, 160, 28, 'Chicken Tikki Burger', 'FULL', 109.00, 1, 0, 0, 0),
(338, 160, 346, 'Hell', 'FULL', 80.00, 1, 0, 0, 1),
(339, 161, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1, 0, 0, 0),
(340, 161, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1, 0, 0, 0),
(341, 161, 23, 'Paneer Burger', 'FULL', 119.00, 2, 0, 0, 0),
(342, 161, 27, 'FFC Special Burger', 'FULL', 159.00, 1, 0, 0, 0),
(343, 162, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1, 0, 0, 0),
(344, 162, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1, 0, 0, 0),
(345, 163, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1, 0, 0, 0),
(346, 164, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1, 0, 0, 0),
(347, 165, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1, 0, 0, 0),
(348, 166, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1, 0, 0, 0),
(349, 167, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1, 0, 0, 0),
(350, 168, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1, 0, 0, 0),
(351, 168, 22, 'Double Tikki Burger', 'FULL', 90.00, 1, 0, 0, 1),
(352, 169, 54, 'All Meat Pizza', 'FULL', 310.00, 2, 0, 0, 0),
(353, 170, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1, 0, 0, 0),
(354, 170, 30, 'Chicken Grilled Burger', 'FULL', 119.00, 1, 0, 0, 0),
(355, 170, 54, 'All Meat Pizza', 'FULL', 310.00, 3, 0, 0, 1),
(356, 171, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 2, 0, 0, 0),
(357, 171, 31, 'Chicken Crispy Burger', 'FULL', 119.00, 1, 0, 0, 0),
(358, 172, 29, 'Cheese Chicken Burger', 'FULL', 119.00, 1, 0, 0, 0),
(359, 172, 28, 'Chicken Tikki Burger', 'FULL', 109.00, 1, 0, 0, 0),
(360, 173, 39, 'Cheese Pizza', 'FULL', 230.00, 1, 0, 0, 0),
(361, 173, 48, 'B.B.Q. Chicken Pizza', 'FULL', 300.00, 1, 0, 0, 0),
(362, 173, 51, 'Chilly Chicken Pizza', 'FULL', 300.00, 1, 0, 0, 0);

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

--
-- Dumping data for table `reportsettings`
--

INSERT INTO `reportsettings` (`styleId`, `restaurantId`, `key`, `label`, `type`, `options`, `value`) VALUES
(1, 1, 'headingFontSize', 'Heading Font Size', 'number', NULL, '50'),
(2, 1, 'bodyFontSize', 'Body Font Size', 'number', NULL, '8'),
(3, 1, 'footerFontSize', 'Footer Font Size', 'number', NULL, '15'),
(4, 1, 'headingColor', 'Heading Color', 'color', NULL, '#25D477'),
(5, 1, 'bodyColor', 'Body Color', 'color', NULL, '#C32424'),
(6, 1, 'footerColor', 'Footer Color', 'color', NULL, '#CC3838'),
(7, 1, 'logoWidth', 'Logo Width', 'number', NULL, '150'),
(8, 2, 'headingFontSize', 'Heading Font Size', 'number', NULL, '20'),
(9, 2, 'bodyFontSize', 'Body Font Size', 'number', NULL, '13'),
(10, 2, 'footerFontSize', 'Footer Font Size', 'number', NULL, '11'),
(11, 2, 'headingColor', 'Heading Color', 'color', NULL, '#B00020'),
(12, 2, 'bodyColor', 'Body Color', 'color', NULL, '#000000'),
(13, 2, 'footerColor', 'Footer Color', 'color', NULL, '#444444'),
(14, 2, 'logoWidth', 'Logo Width', 'number', NULL, '130'),
(15, 1, 'headerFontSize', 'Header Font Size', 'number', NULL, '26'),
(16, 1, 'headerColor', 'Header Color', 'color', NULL, '#000000'),
(17, 1, 'headerFontWeight', 'Header Font Weight', 'dropdown', NULL, '700'),
(22, 1, 'logoHeight', 'Logo Height', 'number', NULL, '150'),
(23, 1, 'invTitleFontSize', 'Invoice Title Font Size', 'number', NULL, '18'),
(24, 1, 'invTitleColor', 'Invoice Title Color', 'color', NULL, '#000000'),
(25, 1, 'invTitleFontWeight', 'Invoice Title Font Weight', 'dropdown', NULL, '700'),
(29, 1, 'tableHeaderBg', 'Table Header Background', 'color', NULL, '#F2F2F2'),
(30, 1, 'tableHeaderColor', 'Table Header Color', 'color', NULL, '#000000'),
(31, 1, 'tableBorderColor', 'Table Border Color', 'color', NULL, '#DDDDDD'),
(35, 1, 'borderColor', 'Border Color', 'color', NULL, '#DDDDDD');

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
  `upiId` varchar(100) DEFAULT NULL,
  `DealerType` varchar(30) DEFAULT NULL,
  `GstNo` varchar(15) DEFAULT NULL,
  `PanNo` varchar(50) DEFAULT NULL,
  `FSSAINo` varchar(30) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `restaurants`
--

INSERT INTO `restaurants` (`restaurantId`, `restaurantName`, `restaurantCode`, `isActive`, `createdAt`, `reportTemplate`, `address1`, `address2`, `city`, `state`, `country`, `pincode`, `mobile1`, `mobile2`, `phone`, `email`, `website`, `upiId`, `DealerType`, `GstNo`, `PanNo`, `FSSAINo`) VALUES
(1, 'Demo1', 'Demo001', 1, '2026-06-15 12:16:40', 'Restaurant_1Bill', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(2, 'Demo2', 'Demo002', 1, '2026-06-15 12:16:40', 'Restaurant_2Bill', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(3, 'Family Food Court', 'Demo003', 1, '2026-08-06 06:58:24', 'Restaurant_3Bill', NULL, NULL, NULL, 'Punjab', NULL, NULL, '9814966112', NULL, NULL, NULL, NULL, 'sanchitjoshi41107-1@okicici', 'Unregistered dealer', NULL, NULL, NULL),
(4, 'Demo4', 'Demo004', 1, '2026-08-07 13:41:04', 'restaurant_1', 'SocietyA', 'SocietyA', 'Jalandhar', 'Punjab', 'India', '144008', '9814066112', '9814966112', '01812603111', 'abcd@gmail.com', 'TestWebsite.com', NULL, 'Regular dealer', '1234567890', 'DANPJ1111', '1234567890'),
(5, 'Test Restaurant', 'Demo005', 1, '2026-08-08 12:44:56', 'restaurant_1', NULL, NULL, NULL, 'Punjab', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Regular dealer', '03AJOPS5666B1Z2', NULL, NULL),
(6, 'Admin Bootstrap Test', 'AdminBootTest1', 1, '2026-08-14 08:02:34', 'Restaurant_1Bill', NULL, NULL, NULL, 'Maharashtra', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Unregistered dealer', NULL, NULL, NULL),
(7, 'The Food Factory', 'Demo006', 1, '2026-08-14 08:12:39', 'Restaurant_1Bill', NULL, NULL, NULL, 'Punjab', NULL, NULL, '9815466110', NULL, NULL, NULL, NULL, NULL, 'Unregistered dealer', NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `subitems`
--

CREATE TABLE `subitems` (
  `id` int(11) NOT NULL,
  `itemId` int(11) NOT NULL,
  `rawItemId` int(11) NOT NULL,
  `quantity` decimal(10,2) NOT NULL,
  `unit` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `subitems`
--

INSERT INTO `subitems` (`id`, `itemId`, `rawItemId`, `quantity`, `unit`) VALUES
(1, 22, 422, 1.00, 'Pieces'),
(2, 22, 423, 2.00, 'Pieces'),
(6, 54, 425, 1.00, 'Pieces'),
(10, 23, 422, 2.00, 'Pieces'),
(11, 23, 424, 100.00, 'Grams'),
(12, 23, 423, 1.00, 'Pieces');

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

--
-- Dumping data for table `tables`
--

INSERT INTO `tables` (`tableId`, `tableNumber`, `status`, `createdAt`, `restaurantId`) VALUES
(1, 1, 'Occupied', '2026-06-15 12:21:40', 1),
(2, 2, 'Free', '2026-06-15 12:21:40', 1),
(3, 3, 'Free', '2026-06-15 12:22:26', 1),
(4, 1, 'Free', '2026-06-15 12:22:26', 2),
(5, 2, 'Free', '2026-06-15 12:22:44', 2),
(6, 3, 'Free', '2026-06-15 12:22:44', 2),
(7, 1, 'Occupied', '2026-08-06 08:03:29', 3),
(8, 2, 'Free', '2026-08-06 08:03:29', 3),
(9, 3, 'Free', '2026-08-06 08:03:58', 3),
(10, 4, 'Free', '2026-08-06 08:03:58', 3),
(11, 5, 'Free', '2026-08-06 08:04:29', 3);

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

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`userId`, `username`, `password`, `role`, `mobile`, `isActive`, `createdAt`, `restaurantId`, `isRemoved`) VALUES
(1, 'w1', '$2y$10$Cg9rDVV6aed/PrWjiLCtQ.Bfizg56dHe40UwjkAy99MyXlfRdhtTi', 'Waiter', '', 1, '2026-06-15 12:23:28', 1, 0),
(3, 'Chef', '$2y$10$aBkdCNWyx8/MNLo1xi1Kv.EFXrb96LOHk1wbt5turyYYngcGoy/Fa', 'Chef', '', 1, '2026-06-15 12:23:58', 1, 0),
(4, 'Admin', '$2y$10$6jnSQXU9L1/4gQemniDH6ODOXEoYi1jgBj7n441qf6sZjoBd7kjHu', 'Admin', '', 1, '2026-06-15 12:23:58', 1, 0),
(5, 'w1', '$2y$10$LrjfjDphmvpAYVcw9WvcEOWYaLrpvLVnXXbmSDnNZW.pc6zuOVuv2', 'Waiter', '', 1, '2026-06-15 12:24:28', 2, 0),
(6, 'c1', '$2y$10$RtflW02u7XQSRJpAD.2lLOnU8xudOjGUr1UOvrNwuNADDEGnVJ2v2', 'Cashier', '', 1, '2026-06-15 12:24:28', 2, 0),
(7, 'Chef', '$2y$10$C.pnwXEouQpbT2vovWfJceV7iXEcRwLgC7TD4YHDF15usnvF.Or.2', 'Chef', '', 1, '2026-06-15 12:25:01', 2, 0),
(8, 'Admin', '$2y$10$XeWrsNW1EkwaQgOenKm7J.2zwXQQYhPWspwQ8nTyol/gmvnYoSm/a', 'Admin', '', 1, '2026-06-15 12:25:01', 2, 0),
(9, 'w2', '$2y$10$ESrU0pDObk7AuEPYUTvOyubur6bomW/cF12UAh9pvQgeOUoOgCll.', 'Waiter', '', 1, '2026-06-30 12:26:59', 2, 0),
(10, 'c1', '$2y$10$71pvWlfFcZmyM5MKSM17ieNujtEvWyD76glejq2qzbmoP28y8xDNu', 'Cashier', '', 1, '2026-06-30 13:05:58', 1, 0),
(11, 'admin', '$2y$10$yd32hx0vl4i7jIo6THVNBePlJqliCkGHLUmmPiH3.vWbA9qHr56tS', 'Admin', '', 1, '2026-08-06 07:56:48', 3, 0),
(12, 'w1', '$2y$10$R2EeNKb1.yP/CK2ydMAdcOjBA9hSdn0ko9HXOQj1XvyGtBJ8keFiy', 'Waiter', '', 1, '2026-08-06 08:01:44', 3, 0),
(13, 'c1', '$2y$10$G7wZjoUEKhazFktKa.ndEOv5JK/xQK31MdLdbcr.GPqlvw9k.wOEy', 'Cashier', '9814266112', 1, '2026-08-06 08:01:58', 3, 0),
(14, 'chef', '$2y$10$mF.QC8bkBZc7J7osiqaOVOZthV0NLbJt.qmfJF/kaaGjKNZv6gPjG', 'Chef', '', 1, '2026-08-06 08:02:07', 3, 0),
(15, 'testadmin1', '$2y$10$hS8WtuPHVg3PgK8EvbWVwu4wu9p.bgWidnVsashjQgsZ/l5gusBgO', 'Admin', '', 1, '2026-08-14 08:02:34', 6, 0),
(16, 'teststaff1', '$2y$10$UUoDwTRklD.4ZIzVXerwkuueHOw5AxyP/d5nsnPALn5F45TjIqFly', 'Cashier', '', 1, '2026-08-14 08:03:13', 6, 0),
(17, 'admin', '$2y$10$ZjD15yEmvxs.rRt9ooX1lur2wgXKQvhs6QARyjD.Ly039sBjel20m', 'Admin', '', 1, '2026-08-14 08:12:39', 7, 0),
(18, 'C2', '$2y$10$7v.1lQVVaSdYHpp4Y9rchuH2dPba.8BKYeMtSx.sZE7vNxZ.Xprse', 'Cashier', '9814966111', 1, '2026-08-28 09:46:13', 3, 0),
(19, 'C3', '$2y$10$.CVZ0011ZMELwvLWALI2H.0y8hipWqFny3t3VZHaP.U98z/9u.YVu', 'Cashier', '9814966112', 1, '2026-08-28 09:46:37', 3, 0),
(20, 'C4', '$2y$10$E8pNiZjiPPnfDaG677DB5uwQddIjslFFT2DzyxROpz9KSKrMuiHyO', 'Cashier', '9814966112', 1, '2026-08-29 07:59:42', 3, 0),
(21, 'Waiter', '$2y$10$S0ekJ0r8EKfytBPF6SkREel21ilr2PXl5cJ7GleDoLZQkVnfG7EQS', 'Waiter', '9814966113', 1, '2026-08-29 08:00:46', 3, 0),
(22, 'Sandeep Sharma', '$2y$10$c0XipP2Fe/SZPwLsyFVesungesVlLKWcI7KhuHfeWxpBk8m96kcFO', 'Waiter', '9814966117', 1, '2026-08-29 08:02:21', 3, 0),
(23, 'Mandeep Singh', '$2y$10$yUgfftq1rYLNOqDtHwc9OuQicGhFNoZwhK6aFwsdtXUAR1NVckbZy', 'Cashier', '9814966118', 0, '2026-08-29 08:02:43', 3, 1),
(24, 'Surinder Singh', '$2y$10$Ca9HawlSvF1kJT/vE0gHbuGdss0kemH0Eb9GCkW/WhnyxJiZUusui', 'Cashier', '9814966116', 0, '2026-08-29 08:03:19', 3, 1),
(25, 'Cashier', '$2y$10$DZS6h/txjSGqZiFGZSs1bOanHa3tH5xwuV985ZyqVa0K6JtJzjzf6', 'Cashier', '9814755662', 0, '2026-08-29 08:03:58', 3, 1);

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
  ADD KEY `seriesId` (`seriesId`),
  ADD KEY `idx_billmain_restaurant_billdate` (`restaurantId`,`billDate`);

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
  ADD KEY `fk_menu_category` (`category`),
  ADD KEY `idx_menu_items_restaurant` (`restaurantId`);

--
-- Indexes for table `mp_registry`
--
ALTER TABLE `mp_registry`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_registry_lookup` (`restaurantId`,`regId`,`description`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`orderId`),
  ADD KEY `tableId` (`tableId`),
  ADD KEY `waiterId` (`waiterId`),
  ADD KEY `idx_orders_restaurant_status` (`restaurantId`,`status`);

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
-- Indexes for table `subitems`
--
ALTER TABLE `subitems`
  ADD PRIMARY KEY (`id`),
  ADD KEY `itemId` (`itemId`),
  ADD KEY `rawItemId` (`rawItemId`);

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
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `auth_tokens`
--
ALTER TABLE `auth_tokens`
  MODIFY `tokenId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=291;

--
-- AUTO_INCREMENT for table `billDetail`
--
ALTER TABLE `billDetail`
  MODIFY `billDetailId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=334;

--
-- AUTO_INCREMENT for table `billMain`
--
ALTER TABLE `billMain`
  MODIFY `DocId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=153;

--
-- AUTO_INCREMENT for table `bill_series`
--
ALTER TABLE `bill_series`
  MODIFY `seriesId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `menu_categories`
--
ALTER TABLE `menu_categories`
  MODIFY `categId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=39;

--
-- AUTO_INCREMENT for table `menu_items`
--
ALTER TABLE `menu_items`
  MODIFY `itemId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=426;

--
-- AUTO_INCREMENT for table `mp_registry`
--
ALTER TABLE `mp_registry`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `orderId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=174;

--
-- AUTO_INCREMENT for table `order_items`
--
ALTER TABLE `order_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=363;

--
-- AUTO_INCREMENT for table `reportsettings`
--
ALTER TABLE `reportsettings`
  MODIFY `styleId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=36;

--
-- AUTO_INCREMENT for table `restaurants`
--
ALTER TABLE `restaurants`
  MODIFY `restaurantId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `subitems`
--
ALTER TABLE `subitems`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `tables`
--
ALTER TABLE `tables`
  MODIFY `tableId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `userId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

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
