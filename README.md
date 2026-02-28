# BookMyShow — Database Schema Design

A complete, normalized MySQL 8.0 database schema for **BookMyShow**, a movie ticket booking platform. Designed for learning, demonstrations, and interview preparation.

---

## 📋 Overview

This project provides a fully normalized (BCNF) relational database design for a movie ticket booking system. Users can browse theatres, view upcoming shows for the next 7 days, select seats, and make bookings.

### Database Structure (10 Tables)

```
cities
  └── theatres
        └── screens
              └── seats
              └── shows (→ movies)
                    └── show_seats (→ seats)

users
  └── bookings (→ shows)
        └── booking_seats (→ show_seats)
```

| # | Table | Description |
|---|-------|-------------|
| 1 | `cities` | City/location master data |
| 2 | `theatres` | Theatre details with city reference |
| 3 | `screens` | Screens within theatres (IMAX, Dolby, etc.) |
| 4 | `seats` | Individual seats with row, number, category |
| 5 | `movies` | Movie master (title, language, duration, rating) |
| 6 | `shows` | Screenings — movie + screen + date + time |
| 7 | `show_seats` | Per-show seat pricing and availability |
| 8 | `users` | Registered users |
| 9 | `bookings` | Booking header (user + show + total) |
| 10 | `booking_seats` | Seats within a booking |

### Entity-Relationship Diagram

```
┌──────────┐       ┌───────────┐       ┌──────────┐
│  cities  │1────M│  theatres  │1────M│  screens  │
└──────────┘       └───────────┘       └────┬─────┘
                                            │ 1
                                      ┌─────┴──────┐
                                      │             │
                                      M             M
                                ┌─────┴──┐    ┌────┴─────┐
                                │  seats  │    │  shows   │
                                └────┬────┘    └────┬─────┘
                                     │              │
                                     │ M          M │
                                     └──┬───────┬───┘
                                        │       │
                                   ┌────┴───────┴────┐
                                   │   show_seats     │
                                   └────────┬─────────┘
                                            │ M
┌──────────┐       ┌───────────┐       ┌────┴──────────┐
│  users   │1────M│  bookings  │1────M│ booking_seats  │
└──────────┘       └───────────┘       └───────────────┘

                   ┌──────────┐
                   │  movies  │1────M  shows
                   └──────────┘
```

---

## 🚀 Installation & Setup

### Prerequisites

- **MySQL 8.0+** (or MariaDB 10.5+)
- MySQL client or any SQL IDE (MySQL Workbench, DBeaver, DataGrip, etc.)

### Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/<your-username>/db_design_bookmyshow.git
   cd db_design_bookmyshow
   ```

2. **Run the SQL script**
   ```bash
   mysql -u root -p < bookmyshow_schema.sql
   ```
   This will:
   - Create the `bookmyshow_db` database (if it does not already exist)
   - Drop and recreate all 10 tables
   - Insert sample data (3–5 rows per table)

3. **Verify**
   ```bash
   mysql -u root -p -e "USE bookmyshow_db; SHOW TABLES;"
   ```

---

## 🔍 Normalization Compliance

| Normal Form | Criteria | Compliance |
|-------------|----------|------------|
| **1NF** | Atomic values, no repeating groups | ✅ Every column holds a single value |
| **2NF** | No partial dependencies | ✅ All non-key attributes depend on the full primary key |
| **3NF** | No transitive dependencies | ✅ e.g., city info is in `cities`, not duplicated in `theatres` |
| **BCNF** | Every determinant is a candidate key | ✅ All functional dependencies have superkeys as determinants |

---

## 📝 Usage Examples

### P2 Query: List all shows at a theatre on a given date

```sql
-- All shows at PVR Phoenix (theatre_id = 1) on 2026-03-01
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
    sh.show_id, m.title, m.language, m.duration_min, m.rating,
    m.certification, sc.screen_name, sc.screen_type,
    sh.start_time, sh.end_time
ORDER BY
    sh.start_time ASC;
```

### Expected Output

| movie_name | language | duration_minutes | rating | certification | screen_name | screen_type | show_start_time | show_end_time | min_price | max_price |
|------------|----------|-----------------|--------|---------------|-------------|-------------|-----------------|---------------|-----------|-----------|
| Pushpa 2: The Rule | Telugu | 180 | 8.2 | UA | Screen 1 | IMAX | 09:00:00 | 12:00:00 | 250.00 | 600.00 |
| Fighter | Hindi | 160 | 7.0 | UA | Screen 2 | Dolby Atmos | 10:00:00 | 12:40:00 | 200.00 | 800.00 |
| Dune: Part Two | English | 166 | 8.8 | UA | Screen 1 | IMAX | 13:00:00 | 15:46:00 | 300.00 | 700.00 |
| Pushpa 2: The Rule | Telugu | 180 | 8.2 | UA | Screen 2 | Dolby Atmos | 16:00:00 | 19:00:00 | 220.00 | 850.00 |

> **Note:** Show at INOX Naraina (theatre_id = 2) is excluded because the query filters for theatre_id = 1.

---

## 📁 Project Files

| File | Description |
|------|-------------|
| `bookmyshow_schema.sql` | Complete SQL script — tables, data, and queries |
| `BookMyShow_Database_Design.docx` | Professional documentation (Word) |
| `README.md` | This file |

---

## 📄 License

This project is for educational purposes. Feel free to use and modify.
