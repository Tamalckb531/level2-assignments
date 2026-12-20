# EventHive - Event Organizer

## Project Overview
EventHive is a PostgreSQL database project for booking and managing events.  
It stores users, events and bookings, and manage relations between which user organized or booked and event, how many ticket booked, available, what are the price etc.

The project shows relational design (primary keys, foreign keys, constraints) together with the four core SQL query types: joins, existence checks, filtering and grouping.

---

## Design Considerations
- The database has three tables: users, events and bookings.
- Bookings is the junction table between users and events. One user can book many events, one event can have many attendees, and the same user can book the same event more than once.
- Each event has one organizer through `organizer_id`. An organizer cannot book their own event, which is enforced in the booking logic.
- Roles and booking statuses use ENUM types, so only the allowed values can be stored.
- Available seats always stay between zero and the total seats. Confirming a booking reduces them, and cancelling restores them.
- Cancelled bookings stay in the booking history but are excluded from ticket sales and revenue.
- A booking keeps its total price from the time of booking. A later change to an event's price does not change old bookings.
- Money uses `NUMERIC(8,2)` and event dates use `TIMESTAMPTZ`, so time zone comparisons are correct.
- Events can share a title, so queries group and join by event `id`.
- Passwords are stored as hashes, never as plain text.
- Every table has `created_at` and `updated_at` timestamps that fill in automatically.
---

## Database Tables

### Users Table
Stores the users of EventHive.

Attributes:
- id (Primary Key, auto-generated/serial)
- name (required)
- email (Unique, required)
- password (required, hashed)
- role (attendee or organizer, default attendee)
- created_at, updated_at

---

### Events Table
Stores the books the library owns.

Attributes:
- id (Primary Key, auto-generated)
- title (required, not unique)
- description (required)
- category (required)
- date (timestamp)
- location (text)
- total_seats (greater than 0)
- available_seats (between 0 and total_copies)
- price (0 or more, two decimal places)
- organizer_id (Foreign Key referencing Users)
- created_at, updated_at

---

### Bookings Table
Stores every time a member borrows a book. It links members and books.

Attributes:
- id (Primary Key, auto-generated)
- event_id (Foreign Key referencing Events)
- attendee_id (Foreign Key referencing Users)
- tickets_booked (greater than or equal 1)
- total_price (0 or more, two decimal places)
- status (confirmed or cancelled, default confirmed)
- created_at, updated_at

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| User → Events | 1:N | N:1 | A user can organize zero or more events. Each event has one organizer. |
| User → Bookings | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one user. |
| Event → Bookings | 1:N | N:1 | An event can receive zero or more bookings. Each booking is for one event. |
| Users ↔ Events | M:N | M:N | A user can attend many events and an event can have many attendees. The bookings table sits in the middle and holds the extra data such as tickets booked, total price and status. |

---

## ERD
[EventHive](https://drawsql.app/teams/tamal-chakraborty/diagrams/eventhive)

---

## queries.sql Explanation

All four queries are written in the queries.sql file, in order, and each one is labelled with a comment.

---

### Query 1: INNER JOIN
Requirement:  
Show every booking with the attendee's name and the event's title, lowest booking ID first.

Explanation:  
The bookings table is joined to events through event_id and to users through attendee_id, both with INNER JOIN.  
Every booking has a valid event and a valid user because of the foreign keys, so no booking is lost.  
Confirmed and cancelled bookings both appear, and ORDER BY booking ID gives the required order.

---

### Query 2: NOT EXISTS
Requirement:  
Find events that have never received a booking.

Explanation:  
For each event, the inner SELECT looks for any row in bookings that points to it.  
NOT EXISTS keeps the event only when that search finds nothing.  
An event whose only bookings were cancelled still has history, so it is not listed.

---

### Query 3: WHERE
Requirement:  
List tech events that still have an available seat and start on or after 2027-02-01 09:00:00+06.

Explanation:  
Three conditions are joined with AND: the category is tech, available_seats is at least one, and the event date is on or after the fixed cutoff (the cutoff time itself is included).  
A fully booked event is filtered out.  
The result is sorted by event date, then by event ID.

---

### Query 4: GROUP BY and HAVING
Requirement:  
Find events with more than two confirmed bookings and show their confirmed bookings, tickets sold and revenue.

Explanation:  
WHERE removes cancelled bookings before the grouping happens, because WHERE filters rows.  
GROUP BY event ID makes one group per event, which keeps two events with the same title separate.  
HAVING then removes groups with two or fewer confirmed bookings, because HAVING filters groups after COUNT and SUM are calculated.  
The result is sorted by revenue (highest first), then by event ID.

---

## Key Features
- Clean three-table design with proper keys and constraints
- Price snapshot stored at booking time
- Use of INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING, COUNT and SUM
- Queries tested in PostgreSQL against a small sample dataset (5 users, 7 events, 15 bookings)

---

## Viva Video
[drive link](https://drive.google.com/drive/folders/11b6VYbk_-pO4TFV-4MctTasGbeNn6lnW)
---

## Conclusion
EventHive shows how an event booking system can be modelled with three related tables and queried with joins, existence checks, filters and grouped reports.