
--  EventHive — Database SQL Queries
-- Database: PostgreSQL
-- Tables used: users, events, bookings

-- Query 1 

-- Booking history for all attendees, including event details and booking status.

SELECT
    b.id AS booking_id,
    u.name AS attendee_name,
    e.id AS event_id,
    e.title AS event_title,
    b.tickets_booked AS tickets_booked,
    b.total_price AS total_price,
    b.status AS status

FROM bookings AS b

INNER JOIN users AS u
    ON u.id = b.attendee_id

INNER JOIN events AS e
    ON e.id = b.event_id

ORDER BY b.id ASC;


-- Query 2

-- Events with no booking history 

select
  e.id as event_id,
  e.title,
  e.category
from
  events as e
where
  not exists (
    select
      *
    from
      bookings as b
    where
      b.event_id = e.id
  )
order by
  e.id asc;


-- Query 3

-- Available tech events 

SELECT
  e.id AS event_id,
  e.title,
  e.available_seats,
  e.price
FROM
  events AS e
WHERE
  e.category = 'tech'
  AND e.available_seats >= 1
  AND e.date >= timestamptz '2027-02-01 09:00:00+06'
ORDER BY
  e.date ASC,
  e.id ASC;

-- Query 4

-- Ticket sales and revenue

select
  e.id as event_id,
  e.title,
  count(*) as confrimed_bookings,
  sum(b.tickets_booked) as tickets_sold,
  sum(b.total_price) as revenue
from
  bookings as b
  inner join events as e on e.id = b.event_id
where
  b.status = 'confirmed'
group by
  e.id,
  e.title
having
  count(*) > 2
order by
  revenue desc,
  event_id asc




