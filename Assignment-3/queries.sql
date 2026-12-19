-- EventHive Database Design · queries.sql
-- Database: PostgreSQL
-- Tables used: Users, Events, Bookings

-- Query 1
-- Booking history: every booking with the user's name and the event's title.
-- INNER JOIN across all three tables, order by booking ID from lowest to highest.

select 
    b.id as booking_id,
    u.name as attendee_name,
    b.event_id,
    e.title as event_title,
    b.tickets_booked,
    b.total_price,
    b.status
from bookings b
inner join events e
  on b.event_id = e.id
inner join users u
  on b.attendee_id = u.id
order by b.id asc;