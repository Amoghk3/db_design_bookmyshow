-- ============================================================================
-- BookMyShow Database Schema Design
-- Complete MySQL 8.0 Database Script
-- ============================================================================
-- This script creates the entire BookMyShow database from scratch, including:
--   1. Database creation
--   2. All table definitions (10 tables, fully normalized to BCNF)
--   3. Sample data (3-5 rows per table)
--   4. P2 Query: List all shows on a given date at a given theatre
-- ============================================================================
-- HOW TO RUN IN DBEAVER:
--   1. Open this file in DBeaver (File > Open File)
--   2. Click "Execute SQL Script" (Alt+X / ⌥X) — NOT "Execute Statement"
--   3. Or right-click in editor > Execute > Execute SQL Script
-- ============================================================================

-- ============================================================================
-- SECTION 1: DATABASE SETUP
-- ============================================================================

CREATE DATABASE IF NOT EXISTS bookmyshow
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_unicode_ci;

USE bookmyshow;

-- Drop tables in reverse dependency order to avoid FK constraint errors
DROP TABLE IF EXISTS booking_seats;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS show_seats;
DROP TABLE IF EXISTS shows;
DROP TABLE IF EXISTS movies;
DROP TABLE IF EXISTS seats;
DROP TABLE IF EXISTS screens;
DROP TABLE IF EXISTS theatres;
DROP TABLE IF EXISTS cities;

-- ============================================================================
-- SECTION 2: TABLE DEFINITIONS
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Table 1: cities
-- Stores city/location master data.
-- ----------------------------------------------------------------------------
CREATE TABLE cities (
    city_id     INT AUTO_INCREMENT PRIMARY KEY,
    city_name   VARCHAR(100) NOT NULL,
    state       VARCHAR(100) NOT NULL,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_city_name (city_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 2: theatres
-- Stores theatre information, each belonging to a city.
-- ----------------------------------------------------------------------------
CREATE TABLE theatres (
    theatre_id      INT AUTO_INCREMENT PRIMARY KEY,
    theatre_name    VARCHAR(200) NOT NULL,
    address         VARCHAR(500) NOT NULL,
    city_id         INT NOT NULL,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_theatre_city (city_id),
    INDEX idx_theatre_name (theatre_name),

    CONSTRAINT fk_theatre_city
        FOREIGN KEY (city_id) REFERENCES cities(city_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 3: screens
-- Each theatre has one or more screens (e.g., IMAX, Dolby Atmos, Regular).
-- ----------------------------------------------------------------------------
CREATE TABLE screens (
    screen_id       INT AUTO_INCREMENT PRIMARY KEY,
    screen_name     VARCHAR(50) NOT NULL,
    screen_type     ENUM('Regular', 'IMAX', 'Dolby Atmos', '4DX', 'Premium') NOT NULL DEFAULT 'Regular',
    total_seats     INT NOT NULL,
    theatre_id      INT NOT NULL,

    INDEX idx_screen_theatre (theatre_id),

    CONSTRAINT fk_screen_theatre
        FOREIGN KEY (theatre_id) REFERENCES theatres(theatre_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 4: seats
-- Individual seats within a screen, each with a category and row/number.
-- ----------------------------------------------------------------------------
CREATE TABLE seats (
    seat_id         INT AUTO_INCREMENT PRIMARY KEY,
    seat_row        VARCHAR(5) NOT NULL,
    seat_number     INT NOT NULL,
    seat_category   ENUM('Silver', 'Gold', 'Platinum', 'Recliner') NOT NULL DEFAULT 'Silver',
    screen_id       INT NOT NULL,

    INDEX idx_seat_screen (screen_id),
    UNIQUE KEY uk_seat_position (screen_id, seat_row, seat_number),

    CONSTRAINT fk_seat_screen
        FOREIGN KEY (screen_id) REFERENCES screens(screen_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 5: movies
-- Master table for movies with details like title, language, duration, rating.
-- ----------------------------------------------------------------------------
CREATE TABLE movies (
    movie_id        INT AUTO_INCREMENT PRIMARY KEY,
    title           VARCHAR(200) NOT NULL,
    language        VARCHAR(50) NOT NULL,
    duration_min    INT NOT NULL COMMENT 'Duration in minutes',
    genre           VARCHAR(100) NOT NULL,
    rating          DECIMAL(2,1) NOT NULL DEFAULT 0.0 COMMENT 'Rating out of 10',
    release_date    DATE NOT NULL,
    certification   ENUM('U', 'UA', 'A', 'S') NOT NULL DEFAULT 'UA',
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_movie_title (title),
    INDEX idx_movie_language (language),
    INDEX idx_movie_release (release_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 6: shows
-- A specific screening of a movie on a particular screen, date, and time.
-- ----------------------------------------------------------------------------
CREATE TABLE shows (
    show_id         INT AUTO_INCREMENT PRIMARY KEY,
    movie_id        INT NOT NULL,
    screen_id       INT NOT NULL,
    show_date       DATE NOT NULL,
    start_time      TIME NOT NULL,
    end_time        TIME NOT NULL,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_show_movie (movie_id),
    INDEX idx_show_screen (screen_id),
    INDEX idx_show_date (show_date),
    INDEX idx_show_screen_date (screen_id, show_date),

    CONSTRAINT fk_show_movie
        FOREIGN KEY (movie_id) REFERENCES movies(movie_id)
        ON DELETE CASCADE ON UPDATE CASCADE,

    CONSTRAINT fk_show_screen
        FOREIGN KEY (screen_id) REFERENCES screens(screen_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 7: show_seats
-- Maps each seat to a show with pricing and availability status.
-- This enables different pricing per show and real-time seat availability.
-- ----------------------------------------------------------------------------
CREATE TABLE show_seats (
    show_seat_id    INT AUTO_INCREMENT PRIMARY KEY,
    show_id         INT NOT NULL,
    seat_id         INT NOT NULL,
    price           DECIMAL(8,2) NOT NULL,
    status          ENUM('Available', 'Booked', 'Blocked') NOT NULL DEFAULT 'Available',

    INDEX idx_showseat_show (show_id),
    INDEX idx_showseat_seat (seat_id),
    INDEX idx_showseat_status (show_id, status),
    UNIQUE KEY uk_show_seat (show_id, seat_id),

    CONSTRAINT fk_showseat_show
        FOREIGN KEY (show_id) REFERENCES shows(show_id)
        ON DELETE CASCADE ON UPDATE CASCADE,

    CONSTRAINT fk_showseat_seat
        FOREIGN KEY (seat_id) REFERENCES seats(seat_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 8: users
-- Registered users of the BookMyShow platform.
-- ----------------------------------------------------------------------------
CREATE TABLE users (
    user_id         INT AUTO_INCREMENT PRIMARY KEY,
    full_name       VARCHAR(150) NOT NULL,
    email           VARCHAR(200) NOT NULL,
    phone           VARCHAR(15) NOT NULL,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    UNIQUE KEY uk_user_email (email),
    UNIQUE KEY uk_user_phone (phone),
    INDEX idx_user_name (full_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 9: bookings
-- Booking header — links a user to a show with total amount and status.
-- ----------------------------------------------------------------------------
CREATE TABLE bookings (
    booking_id      INT AUTO_INCREMENT PRIMARY KEY,
    user_id         INT NOT NULL,
    show_id         INT NOT NULL,
    booking_time    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_amount    DECIMAL(10,2) NOT NULL,
    status          ENUM('Confirmed', 'Cancelled', 'Pending') NOT NULL DEFAULT 'Pending',

    INDEX idx_booking_user (user_id),
    INDEX idx_booking_show (show_id),
    INDEX idx_booking_status (status),

    CONSTRAINT fk_booking_user
        FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON DELETE CASCADE ON UPDATE CASCADE,

    CONSTRAINT fk_booking_show
        FOREIGN KEY (show_id) REFERENCES shows(show_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table 10: booking_seats
-- Individual seats within a booking (junction table).
-- ----------------------------------------------------------------------------
CREATE TABLE booking_seats (
    booking_seat_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id      INT NOT NULL,
    show_seat_id    INT NOT NULL,
    price           DECIMAL(8,2) NOT NULL,

    INDEX idx_bookseat_booking (booking_id),
    INDEX idx_bookseat_showseat (show_seat_id),
    UNIQUE KEY uk_booking_showseat (booking_id, show_seat_id),

    CONSTRAINT fk_bookseat_booking
        FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
        ON DELETE CASCADE ON UPDATE CASCADE,

    CONSTRAINT fk_bookseat_showseat
        FOREIGN KEY (show_seat_id) REFERENCES show_seats(show_seat_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================================
-- SECTION 3: SAMPLE DATA
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 3.1  Cities (5 rows)
-- ----------------------------------------------------------------------------
INSERT INTO cities (city_id, city_name, state) VALUES
(1, 'Mumbai',    'Maharashtra'),
(2, 'Delhi',     'Delhi'),
(3, 'Bangalore', 'Karnataka'),
(4, 'Hyderabad', 'Telangana'),
(5, 'Chennai',   'Tamil Nadu');

-- ----------------------------------------------------------------------------
-- 3.2  Theatres (5 rows)
-- ----------------------------------------------------------------------------
INSERT INTO theatres (theatre_id, theatre_name, address, city_id) VALUES
(1, 'PVR Phoenix',       'Lower Parel, Mumbai',           1),
(2, 'INOX Naraina',      'Naraina Vihar, New Delhi',      2),
(3, 'PVR Orion Mall',    'Rajajinagar, Bangalore',        3),
(4, 'AMB Cinemas',       'Gachibowli, Hyderabad',         4),
(5, 'SPI Palazzo',       'Velachery, Chennai',             5);

-- ----------------------------------------------------------------------------
-- 3.3  Screens (5 rows)
-- ----------------------------------------------------------------------------
INSERT INTO screens (screen_id, screen_name, screen_type, total_seats, theatre_id) VALUES
(1, 'Screen 1', 'IMAX',        120, 1),
(2, 'Screen 2', 'Dolby Atmos', 100, 1),
(3, 'Screen 1', 'Regular',     150, 2),
(4, 'Screen 1', '4DX',          80, 3),
(5, 'Screen 1', 'Premium',      60, 4);

-- ----------------------------------------------------------------------------
-- 3.4  Seats (15 rows — 3 per screen for screens 1-5)
-- Each screen gets Silver / Gold / Platinum sample seats.
-- ----------------------------------------------------------------------------
INSERT INTO seats (seat_id, seat_row, seat_number, seat_category, screen_id) VALUES
-- Screen 1 (PVR Phoenix - IMAX)
(1,  'A', 1, 'Silver',   1),
(2,  'B', 1, 'Gold',     1),
(3,  'C', 1, 'Platinum', 1),
-- Screen 2 (PVR Phoenix - Dolby Atmos)
(4,  'A', 1, 'Silver',   2),
(5,  'B', 1, 'Gold',     2),
(6,  'C', 1, 'Recliner', 2),
-- Screen 3 (INOX Naraina - Regular)
(7,  'A', 1, 'Silver',   3),
(8,  'B', 1, 'Gold',     3),
(9,  'C', 1, 'Platinum', 3),
-- Screen 4 (PVR Orion Mall - 4DX)
(10, 'A', 1, 'Silver',   4),
(11, 'B', 1, 'Gold',     4),
(12, 'C', 1, 'Platinum', 4),
-- Screen 5 (AMB Cinemas - Premium)
(13, 'A', 1, 'Gold',     5),
(14, 'B', 1, 'Platinum', 5),
(15, 'C', 1, 'Recliner', 5);

-- ----------------------------------------------------------------------------
-- 3.5  Movies (5 rows)
-- ----------------------------------------------------------------------------
INSERT INTO movies (movie_id, title, language, duration_min, genre, rating, release_date, certification) VALUES
(1, 'Pushpa 2: The Rule',  'Telugu',  180, 'Action',    8.2, '2024-12-05', 'UA'),
(2, 'Dune: Part Two',      'English', 166, 'Sci-Fi',    8.8, '2024-03-01', 'UA'),
(3, 'Fighter',             'Hindi',   160, 'Action',    7.0, '2024-01-25', 'UA'),
(4, 'Manjummel Boys',      'Malayalam',136, 'Thriller',  8.5, '2024-02-22', 'UA'),
(5, 'Kalki 2898 AD',       'Telugu',  181, 'Sci-Fi',    7.5, '2024-06-27', 'UA');

-- ----------------------------------------------------------------------------
-- 3.6  Shows (5 rows)
-- These shows are at PVR Phoenix on 2026-03-01 for demonstration.
-- ----------------------------------------------------------------------------
INSERT INTO shows (show_id, movie_id, screen_id, show_date, start_time, end_time) VALUES
(1, 1, 1, '2026-03-01', '09:00:00', '12:00:00'),   -- Pushpa 2 on IMAX
(2, 2, 1, '2026-03-01', '13:00:00', '15:46:00'),   -- Dune 2 on IMAX
(3, 3, 2, '2026-03-01', '10:00:00', '12:40:00'),   -- Fighter on Dolby Atmos
(4, 1, 2, '2026-03-01', '16:00:00', '19:00:00'),   -- Pushpa 2 on Dolby Atmos
(5, 4, 3, '2026-03-01', '11:00:00', '13:16:00');   -- Manjummel Boys at INOX

-- ----------------------------------------------------------------------------
-- 3.7  Show Seats (15 rows — 3 per show for shows 1-5)
-- Pricing varies by seat category.
-- ----------------------------------------------------------------------------
INSERT INTO show_seats (show_seat_id, show_id, seat_id, price, status) VALUES
-- Show 1 (Pushpa 2 - IMAX)
(1,  1, 1, 250.00, 'Available'),
(2,  1, 2, 400.00, 'Available'),
(3,  1, 3, 600.00, 'Available'),
-- Show 2 (Dune 2 - IMAX)
(4,  2, 1, 300.00, 'Available'),
(5,  2, 2, 450.00, 'Booked'),
(6,  2, 3, 700.00, 'Available'),
-- Show 3 (Fighter - Dolby Atmos)
(7,  3, 4, 200.00, 'Available'),
(8,  3, 5, 350.00, 'Available'),
(9,  3, 6, 800.00, 'Booked'),
-- Show 4 (Pushpa 2 - Dolby Atmos)
(10, 4, 4, 220.00, 'Available'),
(11, 4, 5, 380.00, 'Available'),
(12, 4, 6, 850.00, 'Available'),
-- Show 5 (Manjummel Boys - Regular at INOX)
(13, 5, 7, 150.00, 'Available'),
(14, 5, 8, 250.00, 'Booked'),
(15, 5, 9, 400.00, 'Available');

-- ----------------------------------------------------------------------------
-- 3.8  Users (5 rows)
-- ----------------------------------------------------------------------------
INSERT INTO users (user_id, full_name, email, phone) VALUES
(1, 'Amogh Kumar',   'amogh@example.com',   '9876543210'),
(2, 'Priya Sharma',  'priya@example.com',    '9876543211'),
(3, 'Rahul Verma',   'rahul@example.com',    '9876543212'),
(4, 'Sneha Reddy',   'sneha@example.com',    '9876543213'),
(5, 'Arjun Nair',    'arjun@example.com',    '9876543214');

-- ----------------------------------------------------------------------------
-- 3.9  Bookings (3 rows)
-- ----------------------------------------------------------------------------
INSERT INTO bookings (booking_id, user_id, show_id, total_amount, status) VALUES
(1, 1, 2, 450.00,  'Confirmed'),   -- Amogh booked Dune 2
(2, 2, 3, 800.00,  'Confirmed'),   -- Priya booked Fighter
(3, 3, 5, 250.00,  'Confirmed');   -- Rahul booked Manjummel Boys

-- ----------------------------------------------------------------------------
-- 3.10 Booking Seats (3 rows)
-- ----------------------------------------------------------------------------
INSERT INTO booking_seats (booking_seat_id, booking_id, show_seat_id, price) VALUES
(1, 1, 5,  450.00),   -- Amogh: Gold seat for Dune 2
(2, 2, 9,  800.00),   -- Priya: Recliner for Fighter
(3, 3, 14, 250.00);   -- Rahul: Gold seat for Manjummel Boys


-- ============================================================================
-- SECTION 4: P2 QUERY
-- List all shows on a given date at a given theatre
-- ============================================================================
-- Returns: Movie name, language, duration, rating, screen name, screen type,
--          show start/end time, and pricing range (min/max by seat category).
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 4.1  Hardcoded Version
-- Theatre: PVR Phoenix (theatre_id = 1), Date: 2026-03-01
-- ----------------------------------------------------------------------------
SELECT
    m.title          AS movie_name,
    m.language       AS language,
    m.duration_min   AS duration_minutes,
    m.rating         AS rating,
    m.certification  AS certification,
    sc.screen_name   AS screen_name,
    sc.screen_type   AS screen_type,
    sh.start_time    AS show_start_time,
    sh.end_time      AS show_end_time,
    MIN(ss.price)    AS min_price,
    MAX(ss.price)    AS max_price
FROM
    shows sh
    INNER JOIN movies m   ON sh.movie_id  = m.movie_id
    INNER JOIN screens sc ON sh.screen_id = sc.screen_id
    INNER JOIN theatres t ON sc.theatre_id = t.theatre_id
    LEFT  JOIN show_seats ss ON sh.show_id  = ss.show_id
WHERE
    t.theatre_id = 1
    AND sh.show_date = '2026-03-01'
GROUP BY
    sh.show_id, m.title, m.language, m.duration_min, m.rating, m.certification,
    sc.screen_name, sc.screen_type, sh.start_time, sh.end_time
ORDER BY
    sh.start_time ASC;

-- ----------------------------------------------------------------------------
-- 4.2  Parameterized Version (use with prepared statements)
-- Replace ? with (theatre_id, show_date) at execution time.
-- ----------------------------------------------------------------------------
-- PREPARE stmt FROM '
-- SELECT
--     m.title          AS movie_name,
--     m.language       AS language,
--     m.duration_min   AS duration_minutes,
--     m.rating         AS rating,
--     m.certification  AS certification,
--     sc.screen_name   AS screen_name,
--     sc.screen_type   AS screen_type,
--     sh.start_time    AS show_start_time,
--     sh.end_time      AS show_end_time,
--     MIN(ss.price)    AS min_price,
--     MAX(ss.price)    AS max_price
-- FROM
--     shows sh
--     INNER JOIN movies m   ON sh.movie_id  = m.movie_id
--     INNER JOIN screens sc ON sh.screen_id = sc.screen_id
--     INNER JOIN theatres t ON sc.theatre_id = t.theatre_id
--     LEFT  JOIN show_seats ss ON sh.show_id  = ss.show_id
-- WHERE
--     t.theatre_id = ?
--     AND sh.show_date = ?
-- GROUP BY
--     sh.show_id, m.title, m.language, m.duration_min, m.rating, m.certification,
--     sc.screen_name, sc.screen_type, sh.start_time, sh.end_time
-- ORDER BY
--     sh.start_time ASC';
--
-- SET @theatre_id = 1;
-- SET @show_date  = '2026-03-01';
-- EXECUTE stmt USING @theatre_id, @show_date;
-- DEALLOCATE PREPARE stmt;

-- ============================================================================
-- END OF SCRIPT
-- ============================================================================
