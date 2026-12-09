-- Create the GstState table (matches Table Structures/GSTSTATE.xlsx exactly)

CREATE TABLE `GstState` (
  `GSTSTATEID` int(11) NOT NULL,
  `GSTSTATE` varchar(100) DEFAULT NULL,
  `GSTSTATECODE` varchar(5) DEFAULT NULL,
  `CHECKPINSTATE` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

ALTER TABLE `GstState`
  ADD PRIMARY KEY (`GSTSTATEID`);

-- Seed data (identical to the 40 data rows in GSTSTATE.xlsx)

INSERT INTO `GstState` (`GSTSTATEID`, `GSTSTATE`, `GSTSTATECODE`, `CHECKPINSTATE`) VALUES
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
(0, '', '0', ''),
(97, 'Other Territory', '97', 'Other Territory');
