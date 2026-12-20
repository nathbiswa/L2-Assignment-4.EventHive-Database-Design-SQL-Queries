-- B8A3 · EventHive — Database Design & SQL Queries · queries.sql
-- Database: eventhive_b8a3
-- Tables used: Users, Events, Bookings

-- Query-1
-- This query retrieves all bookings along with the corresponding attendee names and event details. 
-- It joins the Bookings table with the Users and Events tables to get the necessary information.
SELECT
  b.id AS booking_id,
  u.name AS attendee_name,
  e.id AS event_id,
  e.title AS event_title,
  b.tickets_booked,
  b.total_price,
  b.status
FROM bookings b
INNER JOIN users u ON u.id = b.attendee_id
INNER JOIN events e ON e.id = b.event_id
ORDER BY b.id ASC;


-- Query-2
-- This query retrieves all events that have no bookings associated with them.
SELECT
  e.id AS event_id,
  e.title,
  e.category
FROM events e
WHERE NOT EXISTS (
  SELECT 1
  FROM bookings b
  WHERE b.event_id = e.id
)
ORDER BY e.id ASC;

-- Query-3
-- This query retrieves all events in the 'tech' category that have at least 
-- one available seat and are scheduled to occur on or after February 1, 2027, at 9:00 AM (UTC+6).
--  The results are ordered by event date and event ID.
SELECT
  e.id AS event_id,
  e.title,
  e.available_seats,
  e.price
FROM events e
WHERE e.category = 'tech'
  AND e.available_seats >= 1
  AND e.date >= TIMESTAMPTZ '2027-02-01 09:00:00+06'
ORDER BY e.date ASC, e.id ASC;

-- Query-4
-- This query retrieves the total number of confirmed bookings,
-- total tickets sold, and total revenue for each event.
SELECT
  e.id AS event_id,
  e.title,
  COUNT(b.id) AS confirmed_bookings,
  SUM(b.tickets_booked) AS tickets_sold,
  SUM(b.total_price) AS revenue
FROM events e
INNER JOIN bookings b ON b.event_id = e.id
WHERE b.status = 'confirmed'
GROUP BY e.id, e.title
HAVING COUNT(b.id) > 2
ORDER BY revenue DESC, e.id ASC;
