# B8A3 · EventHive — PostgreSQL Database Design & Queries

Relational database design, ERD, sample dataset, and SQL query solutions for **EventHive** built with **PostgreSQL** and verified in **Beekeeper Studio**, with the ERD designed in **DrawSQL**.

## Database Overview

- **Database name:** `eventhive_b8a3`
- **Normalization:** 3NF
- **Primary keys:** `id` across all three tables (`users`, `events`, `bookings`)
- **Timezone & currency:** Dhaka (`UTC+06:00`), Bangladeshi Taka (`BDT`, `NUMERIC(8, 2)`)

## Schema Summary

| Table      | Key Columns                                                                 | Constraints & Rules                                                                                      |
| ---------- | --------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| `users`    | `id` (PK), `email` (UNIQUE), `role`                                         | `role` in `('attendee', 'organizer')`, default `'attendee'`, `created_at` / `updated_at` (`TIMESTAMPTZ`) |
| `events`   | `id` (PK), `organizer_id` (FK -> `users.id`)                                | `total_seats > 0`, `0 <= available_seats <= total_seats`, `price >= 0` (`NUMERIC(8, 2)`)                 |
| `bookings` | `id` (PK), `event_id` (FK -> `events.id`), `attendee_id` (FK -> `users.id`) | `tickets_booked >= 1`, `total_price >= 0` (`NUMERIC(8, 2)`), `status` in `('confirmed', 'cancelled')`    |

### Relationships (1:N)

- `users.id` (1) -> `events.organizer_id` (N)
- `users.id` (1) -> `bookings.attendee_id` (N)
- `events.id` (1) -> `bookings.event_id` (N)

## Setup & Execution (PostgreSQL + Beekeeper Studio)

1. Create the database in PostgreSQL (run on its own, not in the same batch as `CREATE TABLE`):

```sql
CREATE DATABASE eventhive_b8a3;
```

# Connect to eventhive_b8a3 in Beekeeper Studio and run the table definitions:

- CREATE TABLE IF NOT EXISTS users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  password TEXT NOT NULL,
  role VARCHAR(20) NOT NULL DEFAULT 'attendee' CHECK (role IN ('attendee', 'organizer')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
  );

- CREATE TABLE IF NOT EXISTS events (
  id SERIAL PRIMARY KEY,
  title VARCHAR(200) NOT NULL,
  description TEXT NOT NULL,
  category VARCHAR(80) NOT NULL,
  date TIMESTAMPTZ NOT NULL,
  location VARCHAR(200) NOT NULL,
  total_seats INTEGER NOT NULL CHECK (total_seats > 0),
  available_seats INTEGER NOT NULL CHECK (available_seats >= 0 AND available_seats <= total_seats),
  price NUMERIC(8, 2) NOT NULL CHECK (price >= 0),
  organizer_id INTEGER NOT NULL REFERENCES users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
  );

- CREATE TABLE IF NOT EXISTS bookings (
  id SERIAL PRIMARY KEY,
  event_id INTEGER NOT NULL REFERENCES events(id),
  attendee_id INTEGER NOT NULL REFERENCES users(id),
  tickets_booked INTEGER NOT NULL CHECK (tickets_booked >= 1),
  total_price NUMERIC(8, 2) NOT NULL CHECK (total_price >= 0),
  status VARCHAR(50) NOT NULL DEFAULT 'confirmed' CHECK (status IN ('confirmed', 'cancelled')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
  );

  # Load the sample dataset (27 rows total: 5 users, 7 events, 15 bookings) and sync sequences:

- INSERT INTO users (id, name, email, password, role)
  OVERRIDING SYSTEM VALUE VALUES
  ('Farah Ahmed', 'farah@example.com', '$2b$10$dummyhash01farahahmed', 'organizer'),
  ('Sami Khan', 'sami@example.com', '$2b$10$dummyhash02samikhan', 'organizer'),
  ('Nadia Islam', 'nadia@example.com', '$2b$10$dummyhash03nadiaislam', 'attendee'),
  ('Arif Rahman', 'arif@example.com', '$2b$10$dummyhash04arifrahman', 'attendee'),
  ('Jui Roy', 'jui@example.com', '$2b$10$dummyhash05juiroy', 'attendee');

INSERT INTO events (
id, title, description, category, date, location,
total_seats, available_seats, price, organizer_id
)
VALUES
(101, 'SQL Bootcamp', 'Hands-on PostgreSQL and query design bootcamp.', 'tech', '2027-02-12 10:00:00+06', 'Dhaka', 12, 6, 500.00, 1),
(102, 'Acoustic Night', 'Live acoustic music evening with local artists.', 'music', '2027-02-08 18:00:00+06', 'Dhaka', 10, 5, 800.00, 2),
(103, 'Git Workshop', 'Beginner-friendly Git and branching session.', 'tech', '2027-02-01 09:00:00+06', 'Online', 20, 20, 0.00, 1),
(104, 'SQL Bootcamp', 'Intensive SQL cohort in Chattogram.', 'tech', '2027-02-20 10:00:00+06', 'Chattogram', 6, 0, 350.00, 2),
(105, 'Design Lab', 'Interactive UI/UX prototyping workshop.', 'workshop', '2027-02-18 15:00:00+06', 'Khulna', 25, 25, 350.00, 1),
(106, 'Cloud Basics', 'Introduction to cloud infrastructure.', 'tech', '2027-01-31 14:00:00+06', 'Online', 15, 15, 250.00, 2),
(107, 'Photo Walk', 'Morning street photography walk.', 'workshop', '2027-02-14 08:00:00+06', 'Sylhet', 10, 5, 600.00, 2);

INSERT INTO bookings (
id, event_id, attendee_id, tickets_booked, total_price, status
)
VALUES
(1, 101, 3, 2, 1000.00, 'confirmed'),
(2, 102, 4, 4, 3200.00, 'confirmed'),
(3, 101, 2, 1, 500.00, 'confirmed'),
(4, 104, 3, 1, 300.00, 'confirmed'),
(5, 102, 3, 1, 800.00, 'cancelled'),
(6, 101, 5, 3, 1500.00, 'confirmed'),
(7, 104, 4, 2, 600.00, 'confirmed'),
(8, 102, 1, 1, 800.00, 'confirmed'),
(9, 104, 5, 1, 350.00, 'confirmed'),
(10, 106, 4, 2, 500.00, 'cancelled'),
(11, 104, 3, 2, 700.00, 'confirmed'),
(12, 101, 4, 2, 1000.00, 'cancelled'),
(13, 107, 3, 2, 1200.00, 'confirmed'),
(14, 107, 5, 2, 1200.00, 'confirmed'),
(15, 107, 1, 1, 600.00, 'confirmed');

SELECT setval(pg_get_serial_sequence('users', 'id'), COALESCE((SELECT MAX(id) FROM users), 1), true);
SELECT setval(pg_get_serial_sequence('events', 'id'), COALESCE((SELECT MAX(id) FROM events), 1), true);
SELECT setval(pg_get_serial_sequence('bookings', 'id'), COALESCE((SELECT MAX(id) FROM bookings), 1), true);

## Run and verify the four queries in queries.sql:

Query 1: Booking history (15 rows, INNER JOIN, ordered by booking_id ASC)
Query 2: Events with no booking history (2 rows: 103, 105, using NOT EXISTS)
Query 3: Available tech events from 2027-02-01 09:00:00+06 onward (2 rows: 103, 101)
Query 4: Ticket sales and revenue for events with > 2 confirmed bookings (3 rows: 101, 107, 104)
