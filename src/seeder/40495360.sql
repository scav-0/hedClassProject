-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Apr 11, 2026 at 08:38 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `40495360`
--

-- --------------------------------------------------------

--
-- Table structure for table `assignments`
--

CREATE TABLE `assignments` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `programme_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `assignments`
--

INSERT INTO `assignments` (`id`, `user_id`, `programme_id`) VALUES
(6, 3, 4),
(7, 3, 1),
(10, 3, 2),
(12, 3, 5);

-- --------------------------------------------------------

--
-- Table structure for table `classifications`
--

CREATE TABLE `classifications` (
  `id` int(11) NOT NULL,
  `student_id` int(11) DEFAULT NULL,
  `y2_average` decimal(5,2) DEFAULT NULL,
  `y3_average` decimal(5,2) DEFAULT NULL,
  `final_average` decimal(5,2) DEFAULT NULL,
  `proposed_classification` enum('First Class Honours','Upper Second Class','Lower Second Class','Third Class Honours','Fail') DEFAULT NULL,
  `calculated_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `reason` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `classifications`
--

INSERT INTO `classifications` (`id`, `student_id`, `y2_average`, `y3_average`, `final_average`, `proposed_classification`, `calculated_at`, `reason`) VALUES
(112, 6, 67.83, 71.57, 69.70, 'Upper Second Class', '2026-04-08 18:12:18', 'Good Grades'),
(113, 7, 59.83, 62.57, 61.75, 'Upper Second Class', '2026-04-11 18:20:31', 'Student compensated due to mitigating circumstances'),
(114, 8, 51.17, 52.00, 51.75, 'Lower Second Class', '2026-04-11 18:20:31', 'Auto-Calculated'),
(115, 9, 42.00, 41.67, 41.77, 'Fail', '2026-04-11 18:20:31', '1 failed module(s)'),
(116, 10, 32.50, 39.50, 37.40, 'Fail', '2026-04-11 18:20:31', 'Failed year one'),
(143, 17, 73.83, 74.43, 74.25, 'First Class Honours', '2026-04-11 18:28:44', 'Auto-Calculated'),
(144, 18, 61.83, 62.57, 62.35, 'Upper Second Class', '2026-04-11 18:28:44', 'Auto-Calculated'),
(145, 19, 52.33, 52.00, 52.10, 'Lower Second Class', '2026-04-11 18:28:44', 'Auto-Calculated'),
(146, 20, 42.17, 42.00, 42.05, 'Third Class Honours', '2026-04-11 18:28:44', 'Auto-Calculated'),
(147, 21, 30.50, 31.29, 31.05, 'Fail', '2026-04-11 18:28:44', 'Failed year one');

-- --------------------------------------------------------

--
-- Table structure for table `classification_overrides`
--

CREATE TABLE `classification_overrides` (
  `id` int(11) NOT NULL,
  `student_id` int(11) DEFAULT NULL,
  `original_classification` enum('First Class Honours (1st)','Upper Second Class (2:1)','Lower Second Class (2:2)','Third Class Honours','Fail') DEFAULT NULL,
  `overridden_classification` enum('First Class Honours (1st)','Upper Second Class (2:1)','Lower Second Class (2:2)','Third Class Honours','Fail') DEFAULT NULL,
  `reason` text DEFAULT NULL,
  `overridden_by` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `classification_overrides`
--

INSERT INTO `classification_overrides` (`id`, `student_id`, `original_classification`, `overridden_classification`, `reason`, `overridden_by`, `created_at`) VALUES
(4, 7, '', '', 'Student compensated due to mitigating circumstances', 3, '2026-04-11 18:21:06');

-- --------------------------------------------------------

--
-- Table structure for table `modules`
--

CREATE TABLE `modules` (
  `id` int(11) NOT NULL,
  `name` text DEFAULT NULL,
  `credits` int(11) DEFAULT NULL,
  `year` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `modules`
--

INSERT INTO `modules` (`id`, `name`, `credits`, `year`) VALUES
(1, 'Data Structures', 20, 2),
(2, 'Databases', 20, 2),
(3, 'Operating Systems', 20, 2),
(4, 'Software Engineering', 20, 2),
(5, 'Networks', 40, 2),
(6, 'Dissertation', 40, 3),
(7, 'Machine Learning', 20, 3),
(8, 'Distributed Systems', 20, 3),
(9, 'Cyber Security', 20, 3),
(10, 'Cloud Computing', 20, 3),
(11, 'Introduction to Programming', 20, 1),
(12, 'Mathematics for Computing', 20, 1),
(13, 'Web Development', 20, 1),
(14, 'Computer Architecture', 20, 1),
(15, 'Professional Skills', 40, 1),
(16, 'Advanced Topics', 20, 3),
(17, 'Calculus', 20, 1),
(18, 'Statistics', 20, 1),
(19, 'Linear Algebra', 40, 1),
(20, 'Business Law', 20, 1),
(21, 'Economics', 20, 1),
(22, 'Accounting', 40, 1),
(23, 'Marketing', 20, 2),
(24, 'Management', 20, 2),
(25, 'Business Strategy', 40, 2),
(26, 'Finance', 20, 3),
(27, 'Entrepreneurship', 20, 3),
(28, 'Business Dissertation', 40, 3),
(29, 'Data Analysis', 20, 2),
(30, 'Research Methods', 20, 3);

-- --------------------------------------------------------

--
-- Table structure for table `programmes`
--

CREATE TABLE `programmes` (
  `id` int(11) NOT NULL,
  `name` text NOT NULL,
  `academic_year` varchar(9) DEFAULT NULL,
  `pathway` varchar(100) DEFAULT NULL,
  `award_type` varchar(10) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `programmes`
--

INSERT INTO `programmes` (`id`, `name`, `academic_year`, `pathway`, `award_type`) VALUES
(1, 'Software Development', '2025/2026', NULL, 'MSc'),
(2, 'Mathematical Sciences', '2020/2021', 'Single Honors', 'BSc'),
(4, 'Business Studies', '2020/2021', '', 'BSc'),
(5, 'Computer Science', NULL, NULL, NULL),
(6, 'Cybersecurity', NULL, NULL, NULL),
(7, 'Data Science', NULL, NULL, NULL),
(8, 'Artificial Intelligence', NULL, NULL, NULL),
(9, 'Network Engineering', NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `programme_rules`
--

CREATE TABLE `programme_rules` (
  `id` int(11) NOT NULL,
  `programme_id` int(11) DEFAULT NULL,
  `y2_weight` decimal(5,2) NOT NULL,
  `y3_weight` decimal(5,2) NOT NULL,
  `first_boundary` decimal(5,2) DEFAULT 70.00,
  `upper_second_boundary` decimal(5,2) DEFAULT 60.00,
  `lower_second_boundary` decimal(5,2) DEFAULT 50.00,
  `third_boundary` decimal(5,2) DEFAULT 40.00,
  `max_failed_modules` int(11) DEFAULT 0,
  `compensation_allowed` tinyint(1) DEFAULT NULL,
  `dissertation_min_mark` decimal(5,2) DEFAULT NULL,
  `resit_capped` tinyint(1) DEFAULT 1,
  `resit_capped_at` decimal(5,2) DEFAULT 40.00,
  `pass_mark` decimal(5,2) DEFAULT 40.00,
  `compensation_min_mark` decimal(5,2) DEFAULT 30.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `programme_rules`
--

INSERT INTO `programme_rules` (`id`, `programme_id`, `y2_weight`, `y3_weight`, `first_boundary`, `upper_second_boundary`, `lower_second_boundary`, `third_boundary`, `max_failed_modules`, `compensation_allowed`, `dissertation_min_mark`, `resit_capped`, `resit_capped_at`, `pass_mark`, `compensation_min_mark`) VALUES
(7, NULL, 30.00, 70.00, 70.00, 60.00, 50.00, 40.00, 0, NULL, NULL, 1, 40.00, 40.00, 30.00);

-- --------------------------------------------------------

--
-- Table structure for table `students`
--

CREATE TABLE `students` (
  `id` int(11) NOT NULL,
  `student_number` int(11) DEFAULT NULL,
  `name` text DEFAULT NULL,
  `programme_id` int(11) DEFAULT NULL,
  `current_year` int(11) DEFAULT NULL,
  `final_classification` text DEFAULT NULL,
  `classification_status` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `students`
--

INSERT INTO `students` (`id`, `student_number`, `name`, `programme_id`, `current_year`, `final_classification`, `classification_status`) VALUES
(6, 510001, 'Alice Johnson', 1, 3, 'Upper Second Class', 'Approved'),
(7, 510002, 'Bob Smith', 1, 3, 'Upper Second Class', 'Overridden'),
(8, 510003, 'Charlie Brown', 1, 3, NULL, 'Calculated'),
(9, 510004, 'Diana Prince', 1, 3, NULL, 'Calculated'),
(10, 510005, 'Ethan Hunt', 1, 3, NULL, 'Calculated'),
(17, 40001, 'Alice Johnson', 5, 3, NULL, 'Calculated'),
(18, 40002, 'Ben Clarke', 5, 3, NULL, 'Calculated'),
(19, 40003, 'Carol White', 5, 3, NULL, 'Calculated'),
(20, 40004, 'David Brown', 5, 3, NULL, 'Calculated'),
(21, 40005, 'Emma Davis', 5, 3, NULL, 'Calculated'),
(22, 40006, 'Frank Wilson', 6, 3, NULL, NULL),
(23, 40007, 'Grace Moore', 6, 3, NULL, NULL),
(24, 40008, 'Harry Taylor', 6, 3, NULL, NULL),
(25, 40009, 'Isla Anderson', 6, 3, NULL, NULL),
(26, 40010, 'Jack Thomas', 6, 3, NULL, NULL),
(27, 40011, 'Karen Jackson', 7, 3, NULL, NULL),
(28, 40012, 'Liam Harris', 7, 3, NULL, NULL),
(29, 40013, 'Mia Martin', 7, 3, NULL, NULL),
(30, 40014, 'Noah Thompson', 7, 3, NULL, NULL),
(31, 40015, 'Olivia Garcia', 7, 3, NULL, NULL),
(32, 40016, 'Peter Martinez', 8, 3, NULL, NULL),
(33, 40017, 'Quinn Robinson', 8, 3, NULL, NULL),
(34, 40018, 'Rachel Lewis', 8, 3, NULL, NULL),
(35, 40019, 'Sam Lee', 8, 3, NULL, NULL),
(36, 40020, 'Tara Walker', 8, 3, NULL, NULL),
(37, 40021, 'Uma Hall', 9, 3, NULL, NULL),
(38, 40022, 'Victor Allen', 9, 3, NULL, NULL),
(39, 40023, 'Wendy Young', 9, 3, NULL, NULL),
(40, 40024, 'Xander King', 9, 3, NULL, NULL),
(41, 40025, 'Yara Wright', 9, 3, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `student_modules_marks`
--

CREATE TABLE `student_modules_marks` (
  `id` int(11) NOT NULL,
  `student_id` int(11) DEFAULT NULL,
  `module_id` int(11) DEFAULT NULL,
  `mark` decimal(5,2) DEFAULT NULL,
  `is_resit` tinyint(1) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `student_modules_marks`
--

INSERT INTO `student_modules_marks` (`id`, `student_id`, `module_id`, `mark`, `is_resit`) VALUES
(1, 6, 1, 68.00, 0),
(2, 6, 2, 70.00, 0),
(3, 6, 3, 65.00, 0),
(4, 6, 4, 72.00, 0),
(5, 6, 5, 66.00, 0),
(6, 6, 6, 75.00, 0),
(7, 6, 7, 70.00, 0),
(8, 6, 8, 68.00, 0),
(9, 6, 9, 74.00, 0),
(10, 6, 10, 69.00, 0),
(11, 7, 1, 60.00, 0),
(12, 7, 2, 62.00, 0),
(13, 7, 3, 58.00, 0),
(14, 7, 4, 61.00, 0),
(15, 7, 5, 59.00, 0),
(16, 7, 6, 65.00, 0),
(17, 7, 7, 63.00, 0),
(18, 7, 8, 60.00, 0),
(19, 7, 9, 62.00, 0),
(20, 7, 10, 61.00, 0),
(21, 8, 1, 52.00, 0),
(22, 8, 2, 50.00, 0),
(23, 8, 3, 48.00, 0),
(24, 8, 4, 55.00, 0),
(25, 8, 5, 51.00, 0),
(26, 8, 6, 54.00, 0),
(27, 8, 7, 52.00, 0),
(28, 8, 8, 50.00, 0),
(29, 8, 9, 49.00, 0),
(30, 8, 10, 53.00, 0),
(31, 9, 1, 42.00, 0),
(32, 9, 2, 45.00, 0),
(33, 9, 3, 40.00, 0),
(34, 9, 4, 43.00, 0),
(35, 9, 5, 41.00, 0),
(36, 9, 6, 44.00, 0),
(37, 9, 7, 42.00, 0),
(38, 9, 8, 40.00, 0),
(39, 9, 9, 39.00, 0),
(40, 9, 10, 41.00, 0),
(41, 10, 1, 30.00, 0),
(42, 10, 2, 35.00, 0),
(43, 10, 3, 38.00, 0),
(44, 10, 4, 28.00, 0),
(45, 10, 5, 32.00, 0),
(46, 10, 6, 42.00, 1),
(47, 10, 7, 39.00, 1),
(48, 10, 8, 40.00, 1),
(49, 10, 9, 38.00, 1),
(50, 10, 10, 41.00, 1),
(51, 6, 11, 75.00, 0),
(52, 6, 12, 72.00, 0),
(53, 6, 13, 78.00, 0),
(54, 6, 14, 71.00, 0),
(55, 6, 15, 74.00, 0),
(56, 6, 16, 70.00, 0),
(57, 7, 11, 62.00, 0),
(58, 7, 12, 60.00, 0),
(59, 7, 13, 65.00, 0),
(60, 7, 14, 61.00, 0),
(61, 7, 15, 63.00, 0),
(62, 7, 16, 62.00, 0),
(63, 8, 11, 55.00, 0),
(64, 8, 12, 52.00, 0),
(65, 8, 13, 50.00, 0),
(66, 8, 14, 54.00, 0),
(67, 8, 15, 51.00, 0),
(68, 8, 6, 53.00, 0),
(69, 8, 7, 51.00, 0),
(70, 8, 8, 52.00, 0),
(71, 8, 9, 50.00, 0),
(72, 8, 10, 54.00, 0),
(73, 8, 16, 51.00, 0),
(74, 9, 11, 42.00, 0),
(75, 9, 12, 40.00, 0),
(76, 9, 13, 44.00, 0),
(77, 9, 14, 41.00, 0),
(78, 9, 15, 43.00, 0),
(79, 10, 11, 35.00, 0),
(80, 10, 12, 30.00, 0),
(81, 10, 13, 28.00, 0),
(82, 10, 14, 32.00, 0),
(83, 10, 15, 29.00, 0),
(484, 17, 11, 75.00, 0),
(485, 17, 12, 72.00, 0),
(486, 17, 13, 78.00, 0),
(487, 17, 14, 71.00, 0),
(488, 17, 15, 74.00, 0),
(489, 17, 1, 74.00, 0),
(490, 17, 2, 76.00, 0),
(491, 17, 3, 70.00, 0),
(492, 17, 4, 73.00, 0),
(493, 17, 5, 75.00, 0),
(494, 17, 6, 78.00, 0),
(495, 17, 7, 72.00, 0),
(496, 17, 8, 74.00, 0),
(497, 17, 9, 76.00, 0),
(498, 17, 10, 70.00, 0),
(499, 17, 16, 73.00, 0),
(500, 18, 11, 62.00, 0),
(501, 18, 12, 60.00, 0),
(502, 18, 13, 65.00, 0),
(503, 18, 14, 61.00, 0),
(504, 18, 15, 63.00, 0),
(505, 18, 1, 64.00, 0),
(506, 18, 2, 62.00, 0),
(507, 18, 3, 60.00, 0),
(508, 18, 4, 63.00, 0),
(509, 18, 5, 61.00, 0),
(510, 18, 6, 65.00, 0),
(511, 18, 7, 62.00, 0),
(512, 18, 8, 60.00, 0),
(513, 18, 9, 63.00, 0),
(514, 18, 10, 61.00, 0),
(515, 18, 16, 62.00, 0),
(516, 19, 11, 55.00, 0),
(517, 19, 12, 52.00, 0),
(518, 19, 13, 50.00, 0),
(519, 19, 14, 54.00, 0),
(520, 19, 15, 51.00, 0),
(521, 19, 1, 53.00, 0),
(522, 19, 2, 51.00, 0),
(523, 19, 3, 52.00, 0),
(524, 19, 4, 50.00, 0),
(525, 19, 5, 54.00, 0),
(526, 19, 6, 53.00, 0),
(527, 19, 7, 51.00, 0),
(528, 19, 8, 52.00, 0),
(529, 19, 9, 50.00, 0),
(530, 19, 10, 54.00, 0),
(531, 19, 16, 51.00, 0),
(532, 20, 11, 42.00, 0),
(533, 20, 12, 40.00, 0),
(534, 20, 13, 44.00, 0),
(535, 20, 14, 41.00, 0),
(536, 20, 15, 43.00, 0),
(537, 20, 1, 42.00, 0),
(538, 20, 2, 40.00, 0),
(539, 20, 3, 44.00, 0),
(540, 20, 4, 41.00, 0),
(541, 20, 5, 43.00, 0),
(542, 20, 6, 42.00, 0),
(543, 20, 7, 40.00, 0),
(544, 20, 8, 44.00, 0),
(545, 20, 9, 41.00, 0),
(546, 20, 10, 43.00, 0),
(547, 20, 16, 42.00, 0),
(548, 21, 11, 35.00, 0),
(549, 21, 12, 30.00, 0),
(550, 21, 13, 28.00, 0),
(551, 21, 14, 32.00, 0),
(552, 21, 15, 29.00, 0),
(553, 21, 1, 35.00, 0),
(554, 21, 2, 30.00, 0),
(555, 21, 3, 28.00, 0),
(556, 21, 4, 32.00, 0),
(557, 21, 5, 29.00, 0),
(558, 21, 6, 35.00, 0),
(559, 21, 7, 30.00, 0),
(560, 21, 8, 28.00, 0),
(561, 21, 9, 32.00, 0),
(562, 21, 10, 29.00, 0),
(563, 21, 16, 30.00, 0),
(564, 22, 11, 78.00, 0),
(565, 22, 12, 74.00, 0),
(566, 22, 13, 76.00, 0),
(567, 22, 14, 72.00, 0),
(568, 22, 15, 75.00, 0),
(569, 22, 1, 76.00, 0),
(570, 22, 2, 78.00, 0),
(571, 22, 3, 74.00, 0),
(572, 22, 4, 72.00, 0),
(573, 22, 5, 77.00, 0),
(574, 22, 6, 80.00, 0),
(575, 22, 7, 74.00, 0),
(576, 22, 8, 76.00, 0),
(577, 22, 9, 78.00, 0),
(578, 22, 10, 72.00, 0),
(579, 22, 16, 75.00, 0),
(580, 23, 11, 64.00, 0),
(581, 23, 12, 61.00, 0),
(582, 23, 13, 63.00, 0),
(583, 23, 14, 60.00, 0),
(584, 23, 15, 62.00, 0),
(585, 23, 1, 63.00, 0),
(586, 23, 2, 65.00, 0),
(587, 23, 3, 61.00, 0),
(588, 23, 4, 60.00, 0),
(589, 23, 5, 64.00, 0),
(590, 23, 6, 66.00, 0),
(591, 23, 7, 62.00, 0),
(592, 23, 8, 60.00, 0),
(593, 23, 9, 64.00, 0),
(594, 23, 10, 61.00, 0),
(595, 23, 16, 63.00, 0),
(596, 24, 11, 54.00, 0),
(597, 24, 12, 51.00, 0),
(598, 24, 13, 53.00, 0),
(599, 24, 14, 50.00, 0),
(600, 24, 15, 52.00, 0),
(601, 24, 1, 52.00, 0),
(602, 24, 2, 54.00, 0),
(603, 24, 3, 50.00, 0),
(604, 24, 4, 53.00, 0),
(605, 24, 5, 51.00, 0),
(606, 24, 6, 54.00, 0),
(607, 24, 7, 51.00, 0),
(608, 24, 8, 53.00, 0),
(609, 24, 9, 50.00, 0),
(610, 24, 10, 52.00, 0),
(611, 24, 16, 51.00, 0),
(612, 25, 11, 43.00, 0),
(613, 25, 12, 41.00, 0),
(614, 25, 13, 44.00, 0),
(615, 25, 14, 40.00, 0),
(616, 25, 15, 42.00, 0),
(617, 25, 1, 43.00, 0),
(618, 25, 2, 41.00, 0),
(619, 25, 3, 44.00, 0),
(620, 25, 4, 40.00, 0),
(621, 25, 5, 42.00, 0),
(622, 25, 6, 43.00, 0),
(623, 25, 7, 41.00, 0),
(624, 25, 8, 44.00, 0),
(625, 25, 9, 40.00, 0),
(626, 25, 10, 42.00, 0),
(627, 25, 16, 41.00, 0),
(628, 26, 11, 45.00, 0),
(629, 26, 12, 42.00, 0),
(630, 26, 13, 44.00, 0),
(631, 26, 14, 41.00, 0),
(632, 26, 15, 43.00, 0),
(633, 26, 1, 38.00, 0),
(634, 26, 2, 42.00, 0),
(635, 26, 3, 44.00, 0),
(636, 26, 4, 41.00, 0),
(637, 26, 5, 43.00, 0),
(638, 26, 6, 45.00, 0),
(639, 26, 7, 42.00, 0),
(640, 26, 8, 44.00, 0),
(641, 26, 9, 41.00, 0),
(642, 26, 10, 43.00, 0),
(643, 26, 16, 42.00, 0),
(644, 27, 11, 76.00, 0),
(645, 27, 12, 73.00, 0),
(646, 27, 13, 75.00, 0),
(647, 27, 14, 71.00, 0),
(648, 27, 15, 74.00, 0),
(649, 27, 1, 75.00, 0),
(650, 27, 2, 73.00, 0),
(651, 27, 3, 71.00, 0),
(652, 27, 4, 74.00, 0),
(653, 27, 5, 76.00, 0),
(654, 27, 6, 77.00, 0),
(655, 27, 7, 73.00, 0),
(656, 27, 8, 75.00, 0),
(657, 27, 9, 71.00, 0),
(658, 27, 10, 74.00, 0),
(659, 27, 16, 72.00, 0),
(660, 28, 11, 63.00, 0),
(661, 28, 12, 61.00, 0),
(662, 28, 13, 64.00, 0),
(663, 28, 14, 60.00, 0),
(664, 28, 15, 62.00, 0),
(665, 28, 1, 62.00, 0),
(666, 28, 2, 64.00, 0),
(667, 28, 3, 60.00, 0),
(668, 28, 4, 63.00, 0),
(669, 28, 5, 61.00, 0),
(670, 28, 6, 64.00, 0),
(671, 28, 7, 61.00, 0),
(672, 28, 8, 63.00, 0),
(673, 28, 9, 60.00, 0),
(674, 28, 10, 62.00, 0),
(675, 28, 16, 61.00, 0),
(676, 29, 11, 53.00, 0),
(677, 29, 12, 50.00, 0),
(678, 29, 13, 52.00, 0),
(679, 29, 14, 51.00, 0),
(680, 29, 15, 50.00, 0),
(681, 29, 1, 51.00, 0),
(682, 29, 2, 53.00, 0),
(683, 29, 3, 50.00, 0),
(684, 29, 4, 52.00, 0),
(685, 29, 5, 51.00, 0),
(686, 29, 6, 52.00, 0),
(687, 29, 7, 50.00, 0),
(688, 29, 8, 53.00, 0),
(689, 29, 9, 51.00, 0),
(690, 29, 10, 50.00, 0),
(691, 29, 16, 51.00, 0),
(692, 30, 11, 80.00, 0),
(693, 30, 12, 77.00, 0),
(694, 30, 13, 79.00, 0),
(695, 30, 14, 75.00, 0),
(696, 30, 15, 78.00, 0),
(697, 30, 1, 78.00, 0),
(698, 30, 2, 80.00, 0),
(699, 30, 3, 76.00, 0),
(700, 30, 4, 79.00, 0),
(701, 30, 5, 77.00, 0),
(702, 30, 6, 82.00, 0),
(703, 30, 7, 78.00, 0),
(704, 30, 8, 76.00, 0),
(705, 30, 9, 80.00, 0),
(706, 30, 10, 77.00, 0),
(707, 30, 16, 79.00, 0),
(708, 31, 11, 33.00, 0),
(709, 31, 12, 30.00, 0),
(710, 31, 13, 32.00, 0),
(711, 31, 14, 31.00, 0),
(712, 31, 15, 30.00, 0),
(713, 31, 1, 33.00, 0),
(714, 31, 2, 30.00, 0),
(715, 31, 3, 32.00, 0),
(716, 31, 4, 31.00, 0),
(717, 31, 5, 30.00, 0),
(718, 31, 6, 33.00, 0),
(719, 31, 7, 30.00, 0),
(720, 31, 8, 32.00, 0),
(721, 31, 9, 31.00, 0),
(722, 31, 10, 30.00, 0),
(723, 31, 16, 31.00, 0),
(724, 32, 11, 77.00, 0),
(725, 32, 12, 74.00, 0),
(726, 32, 13, 76.00, 0),
(727, 32, 14, 72.00, 0),
(728, 32, 15, 75.00, 0),
(729, 32, 1, 75.00, 0),
(730, 32, 2, 77.00, 0),
(731, 32, 3, 73.00, 0),
(732, 32, 4, 76.00, 0),
(733, 32, 5, 74.00, 0),
(734, 32, 6, 79.00, 0),
(735, 32, 7, 75.00, 0),
(736, 32, 8, 73.00, 0),
(737, 32, 9, 77.00, 0),
(738, 32, 10, 74.00, 0),
(739, 32, 16, 76.00, 0),
(740, 33, 11, 65.00, 0),
(741, 33, 12, 62.00, 0),
(742, 33, 13, 64.00, 0),
(743, 33, 14, 61.00, 0),
(744, 33, 15, 63.00, 0),
(745, 33, 1, 64.00, 0),
(746, 33, 2, 66.00, 0),
(747, 33, 3, 62.00, 0),
(748, 33, 4, 65.00, 0),
(749, 33, 5, 63.00, 0),
(750, 33, 6, 67.00, 0),
(751, 33, 7, 63.00, 0),
(752, 33, 8, 61.00, 0),
(753, 33, 9, 65.00, 0),
(754, 33, 10, 62.00, 0),
(755, 33, 16, 64.00, 0),
(756, 34, 11, 54.00, 0),
(757, 34, 12, 51.00, 0),
(758, 34, 13, 53.00, 0),
(759, 34, 14, 50.00, 0),
(760, 34, 15, 52.00, 0),
(761, 34, 1, 53.00, 0),
(762, 34, 2, 55.00, 0),
(763, 34, 3, 51.00, 0),
(764, 34, 4, 54.00, 0),
(765, 34, 5, 52.00, 0),
(766, 34, 6, 55.00, 0),
(767, 34, 7, 52.00, 0),
(768, 34, 8, 50.00, 0),
(769, 34, 9, 54.00, 0),
(770, 34, 10, 51.00, 0),
(771, 34, 16, 52.00, 0),
(772, 35, 11, 44.00, 0),
(773, 35, 12, 41.00, 0),
(774, 35, 13, 43.00, 0),
(775, 35, 14, 40.00, 0),
(776, 35, 15, 42.00, 0),
(777, 35, 1, 44.00, 0),
(778, 35, 2, 41.00, 0),
(779, 35, 3, 43.00, 0),
(780, 35, 4, 40.00, 0),
(781, 35, 5, 42.00, 0),
(782, 35, 6, 44.00, 0),
(783, 35, 7, 41.00, 0),
(784, 35, 8, 43.00, 0),
(785, 35, 9, 40.00, 0),
(786, 35, 10, 42.00, 0),
(787, 35, 16, 41.00, 0),
(788, 36, 11, 66.00, 0),
(789, 36, 12, 63.00, 0),
(790, 36, 13, 65.00, 0),
(791, 36, 14, 62.00, 0),
(792, 36, 15, 64.00, 0),
(793, 36, 1, 65.00, 0),
(794, 36, 2, 67.00, 0),
(795, 36, 3, 63.00, 0),
(796, 36, 4, 66.00, 0),
(797, 36, 5, 64.00, 0),
(798, 36, 6, 68.00, 0),
(799, 36, 7, 64.00, 0),
(800, 36, 8, 62.00, 0),
(801, 36, 9, 66.00, 0),
(802, 36, 10, 63.00, 0),
(803, 36, 16, 65.00, 0);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `name` text NOT NULL,
  `email` text NOT NULL,
  `password` text NOT NULL,
  `role` enum('classification','registry') NOT NULL 
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `password`, `role`) VALUES
(2, 'Gus Fring', 'lospollos@hotmail.com', '$2b$10$Snruz/31kxSgVGSNuP4ewuPKg82z8E7m9FSZyAMfRHZ1h4Iy7hYfC', 'registry'),
(3, 'Walter White', 'walterwhite@gmail.com', '$2b$10$ROPtEXbSKru1fhLfmLXPJOGmqCIjGu5PMXfqA5.yFcgcKgLs2GhF2', 'classification');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `assignments`
--
ALTER TABLE `assignments`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `programme_id` (`programme_id`),
  ADD KEY `assignments_ibfk_1` (`user_id`);

--
-- Indexes for table `classifications`
--
ALTER TABLE `classifications`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `student_id` (`student_id`);

--
-- Indexes for table `classification_overrides`
--
ALTER TABLE `classification_overrides`
  ADD PRIMARY KEY (`id`),
  ADD KEY `student_id` (`student_id`),
  ADD KEY `overridden_by` (`overridden_by`);

--
-- Indexes for table `modules`
--
ALTER TABLE `modules`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `programmes`
--
ALTER TABLE `programmes`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `programme_rules`
--
ALTER TABLE `programme_rules`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `programme_id` (`programme_id`),
  ADD UNIQUE KEY `programme_id_2` (`programme_id`);

--
-- Indexes for table `students`
--
ALTER TABLE `students`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `student_number` (`student_number`),
  ADD KEY `programme_id` (`programme_id`);

--
-- Indexes for table `student_modules_marks`
--
ALTER TABLE `student_modules_marks`
  ADD PRIMARY KEY (`id`),
  ADD KEY `student_id` (`student_id`),
  ADD KEY `module_id` (`module_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD UNIQUE KEY `id` (`id`) USING BTREE,
  ADD UNIQUE KEY `Email` (`email`) USING HASH;

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `assignments`
--
ALTER TABLE `assignments`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `classifications`
--
ALTER TABLE `classifications`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=148;

--
-- AUTO_INCREMENT for table `classification_overrides`
--
ALTER TABLE `classification_overrides`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `modules`
--
ALTER TABLE `modules`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT for table `programmes`
--
ALTER TABLE `programmes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `programme_rules`
--
ALTER TABLE `programme_rules`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `students`
--
ALTER TABLE `students`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=42;

--
-- AUTO_INCREMENT for table `student_modules_marks`
--
ALTER TABLE `student_modules_marks`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=804;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `assignments`
--
ALTER TABLE `assignments`
  ADD CONSTRAINT `assignments_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `assignments_ibfk_2` FOREIGN KEY (`programme_id`) REFERENCES `programmes` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `classifications`
--
ALTER TABLE `classifications`
  ADD CONSTRAINT `classifications_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `classification_overrides`
--
ALTER TABLE `classification_overrides`
  ADD CONSTRAINT `classification_overrides_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`),
  ADD CONSTRAINT `classification_overrides_ibfk_2` FOREIGN KEY (`overridden_by`) REFERENCES `users` (`id`);

--
-- Constraints for table `programme_rules`
--
ALTER TABLE `programme_rules`
  ADD CONSTRAINT `fk_programme_rules` FOREIGN KEY (`programme_id`) REFERENCES `programmes` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `students`
--
ALTER TABLE `students`
  ADD CONSTRAINT `students_ibfk_1` FOREIGN KEY (`programme_id`) REFERENCES `programmes` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `student_modules_marks`
--
ALTER TABLE `student_modules_marks`
  ADD CONSTRAINT `student_modules_marks_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `student_modules_marks_ibfk_2` FOREIGN KEY (`module_id`) REFERENCES `modules` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
