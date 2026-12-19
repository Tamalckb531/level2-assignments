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

-- Query 2
-- Events with no booking history: every events(id,title,category) without booking history where events with only cancelled bookings still has booking history.
-- not exists subquery for each bookings boolean check, order by events ID from lowest to highest.

select 
  e.id as event_id,
  e.title,
  e.category
from events e
where not exists(
  select 1
  from bookings b
  where b.event_id = e.id
)
order by e.id asc;

-- Query 3
-- Available tech events: every events(id,title,available_seats, price) with tech as catagory, one or more available seats, date after '2027-02-01 09:00:00+06' cutoff.
-- where clause to find relevent events, order by first event date then events ID in ascending order.

select
  e.id as event_id,
  e.title,
  e.available_seats,
  e.price
from events e
where (e.category='tech') and (e.available_seats>=1) and (e.date>='2027-02-01 09:00:00+06')
order by e.date asc, e.id asc;

-- Query 4
-- Ticket sales and revenue: inner join between events and bookings with aggregation operation.
-- having to apply constrains for aggregation, group by to create bucket of event_id's.

select  
  e.id as event_id,
  e.title,
  count(b.id) as confirmed_bookings,
  sum(b.tickets_booked) as tickets_sold,
  sum(b.total_price) as revenue
from events e
inner join bookings b 
  on b.event_id = e.id
where b.status='confirmed' 
group by e.id, e.title
having count(b.id) > 2
order by revenue desc, e.id asc;