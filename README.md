# EventHive — Event Booking & Ticket Management System

> **B8A3 · Batch 8 · Assignment 3 · PostgreSQL**  
> A database design and SQL querying project.

## Project Overview

EventHive is a PostgreSQL database project for a simple event booking platform. It stores user accounts, events, and ticket bookings. The database is designed to help an organizer manage event capacity, keep booking history, identify events that have never received a booking, and report ticket sales and revenue.

The database contains three main tables:

- **users** — stores attendee and organizer accounts.
- **events** — stores event information, capacity, availability, ticket price, and organizer details.
- **bookings** — stores each booking, including the number of tickets, the original booking total, and its status.

I designed the tables around the assignment's business rules and used primary keys, foreign keys, constraints, and relationships to keep the data connected and consistent. The SQL reports use `INNER JOIN`, `NOT EXISTS`, `WHERE`, `GROUP BY`, `HAVING`, `COUNT`, and `SUM`.

---

## Design Considerations

- The database has three tables: `users`, `events`, and `bookings`.
- A user can be an `attendee` or an `organizer`. The default role is `attendee`.
- Each event belongs to one organizer. An organizer can create multiple events.
- Both attendees and organizers can make bookings, but an organizer cannot book an event organised by themselves.
- One booking belongs to one user and one event. A user can book the same event more than once.
- The `bookings` table connects users and events and acts as the associative table for their many-to-many relationship.
- Event titles are not unique. Different events can have the same title, so reports group events by their IDs as well as their titles.
- `total_seats` must be greater than zero. `available_seats` must always remain between zero and `total_seats`.
- A new event starts with all its seats available.
- Ticket prices and booking totals use `NUMERIC(10,2)` to store monetary values with two decimal places. A free event is allowed, but a negative price is not.
- A booking must contain at least one ticket. Its default status is `confirmed`; the only allowed statuses are `confirmed` and `cancelled`.
- A booking stores its `total_price` at the time of booking. If the event's ticket price changes later, the total of an earlier booking remains unchanged.
- Cancelled bookings stay in the database as booking history. They do not count towards confirmed ticket sales or revenue.
- Booking and cancellation operations must update seat availability consistently. These related changes should be handled with a transaction or suitable database logic so that seats are not oversold or restored more than once.
- Every table has `created_at` and `updated_at` timestamps. `updated_at` is refreshed whenever a row changes.
- Passwords are stored as hashes, not as plain-text passwords.
- SQL keywords are written in uppercase and table aliases are used to make queries easier to read.

---

## Database Tables

### 1. Users Table

The `users` table stores all accounts on the platform. A user can have either the `attendee` or `organizer` role.

| Column | PostgreSQL type | Rules |
|---|---|---|
| `id` | `INTEGER` | Primary key, identity-generated, required |
| `name` | `VARCHAR(100)` | Required |
| `email` | `VARCHAR(255)` | Required, unique |
| `password_hash` | `VARCHAR(255)` | Required |
| `role` | `VARCHAR(20)` | Required, default `attendee`, only `attendee` or `organizer` |
| `created_at` | `TIMESTAMPTZ` | Required, default `CURRENT_TIMESTAMP` |
| `updated_at` | `TIMESTAMPTZ` | Required, default `CURRENT_TIMESTAMP`, refreshed on update |

**Important constraints**

- `id` uniquely identifies each user.
- Duplicate email addresses are not allowed.
- The role must be either `attendee` or `organizer`.
- If no role is supplied when a user is created, the database uses `attendee`.

### 2. Events Table

The `events` table stores event details, the organiser of each event, the seat capacity, the number of available seats, and the ticket price.

| Column | PostgreSQL type | Rules |
|---|---|---|
| `id` | `INTEGER` | Primary key, identity-generated, required |
| `title` | `VARCHAR(200)` | Required; not unique |
| `description` | `TEXT` | Required |
| `category` | `VARCHAR(50)` | Required |
| `date` | `TIMESTAMPTZ` | Required; stores event date and time |
| `location` | `VARCHAR(200)` | Required |
| `total_seats` | `INTEGER` | Required, greater than zero |
| `available_seats` | `INTEGER` | Required, from zero to `total_seats` |
| `price` | `NUMERIC(10,2)` | Required, zero or greater |
| `organizer_id` | `INTEGER` | Required, foreign key referencing `users.id` |
| `created_at` | `TIMESTAMPTZ` | Required, default `CURRENT_TIMESTAMP` |
| `updated_at` | `TIMESTAMPTZ` | Required, default `CURRENT_TIMESTAMP`, refreshed on update |

**Important constraints and rules**

- Every event must have one valid organizer. The foreign key confirms that the user exists; an additional rule or trigger should verify that the referenced user's role is `organizer`.
- `total_seats > 0`.
- `available_seats` must be between `0` and `total_seats`, inclusive.
- A new event starts with `available_seats` equal to `total_seats`.
- `price >= 0`; zero-price events are allowed.
- Event titles are not unique. Two different events may share the same title.

### 3. Bookings Table

The `bookings` table stores each ticket booking. It connects a user to an event and records how many tickets were booked, the original booking total, and the booking status.

| Column | PostgreSQL type | Rules |
|---|---|---|
| `id` | `INTEGER` | Primary key, identity-generated, required |
| `event_id` | `INTEGER` | Required, foreign key referencing `events.id` |
| `attendee_id` | `INTEGER` | Required, foreign key referencing `users.id` |
| `tickets_booked` | `INTEGER` | Required, at least one |
| `total_price` | `NUMERIC(10,2)` | Required, zero or greater |
| `status` | `VARCHAR(20)` | Required, default `confirmed`, only `confirmed` or `cancelled` |
| `created_at` | `TIMESTAMPTZ` | Required, default `CURRENT_TIMESTAMP` |
| `updated_at` | `TIMESTAMPTZ` | Required, default `CURRENT_TIMESTAMP`, refreshed on update |

**Important constraints and rules**

- Each booking belongs to one existing user and one existing event.
- `tickets_booked >= 1`.
- `total_price >= 0`.
- The default booking status is `confirmed`.
- The only valid statuses are `confirmed` and `cancelled`.
- The same user may book the same event more than once, so `(attendee_id, event_id)` is not unique.
- A cancellation changes the status to `cancelled`; it does not delete the booking record.

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|---|---|---|
| User → Events | 1:N | N:1 | One user can organise zero or more events. Each event has exactly one organiser. |
| User → Bookings | 1:N | N:1 | One user can make zero or more bookings. Each booking belongs to one user. |
| Event → Bookings | 1:N | N:1 | One event can receive zero or more bookings. Each booking is for one event. |
| Users ↔ Events | M:N | M:N | A user can book many events, and an event can have many users. The `bookings` table represents this relationship. |

### Foreign Key Mapping

```text
events.organizer_id  → users.id
bookings.attendee_id → users.id
bookings.event_id    → events.id
```

### How the Many-to-Many Relationship Works

A user can make bookings for many events, and an event can receive bookings from many users. This is a many-to-many relationship between `users` and `events`.

Relational databases represent this relationship through an associative table. In this project, `bookings` is that table. It also stores relationship-specific information such as `tickets_booked`, `total_price`, and `status`.

The organizer relationship is separate: `events.organizer_id` identifies the user who organises the event.

---

## ERD — Entity Relationship Diagram

The ERD shows the three tables, their fields, primary keys, foreign keys, and relationships.

**DrawSQL diagram:** [Open the EventHive ERD](https://drawsql.app/teams/mdsohan/diagrams/eventhub)

---

## SQL Queries (`queries.sql`)

The `queries.sql` file contains four PostgreSQL queries in the same order as the assignment. Each query answers a different reporting requirement.

### Query 1 — Booking History (`INNER JOIN`)

**Requirement**

Show every booking with the booking ID, attendee's name, event ID, event title, ticket quantity, original booking total, and status. Include both confirmed and cancelled bookings. Sort by booking ID in ascending order.

**Explanation**

I use `bookings` as the main table and join it to `users` through `attendee_id`. I then join `events` through `event_id`. Both joins are `INNER JOIN` because each booking must reference an existing user and event.

I do not filter by booking status because the booking history must include cancelled bookings as well. I select `bookings.total_price` because it stores the original total paid or owed at the time of booking; using the event's current ticket price could give an incorrect historical amount. Finally, I sort by booking ID from lowest to highest.

**Required output columns**

`booking_id`, `attendee_name`, `event_id`, `event_title`, `tickets_booked`, `total_price`, `status`

### Query 2 — Events with No Booking History (`NOT EXISTS`)

**Requirement**

Find events that have never received a booking. Return the event ID, title, and category in ascending event ID order.

**Explanation**

I start from the `events` table. For each event, a subquery checks whether any row exists in `bookings` with the same event ID. `NOT EXISTS` keeps an event only when the subquery finds no matching booking.

I do not filter the subquery by status. A cancelled booking is still part of the booking history, so an event with only cancelled bookings must not be reported as an event with no booking history. The final result is sorted by event ID in ascending order.

**Required output columns**

`event_id`, `title`, `category`

### Query 3 — Available Tech Events (`WHERE`, `AND`, `ORDER BY`)

**Requirement**

Find events in the `tech` category that have at least one available seat and start on or after **1 February 2027 at 09:00 in Dhaka** (`2027-02-01 09:00:00+06`). Use this fixed cutoff date and time. Return the event ID, title, available seats, and price. Sort by event start time and then event ID, both ascending.

**Explanation**

I use `WHERE` to filter the events by category and available seats. The category must be `tech`, and `available_seats` must be greater than or equal to one.

I also compare the event's timestamp with the fixed cutoff `2027-02-01 09:00:00+06`. I use `>=` because an event starting exactly at the cutoff time must be included. The cutoff is written as a fixed timestamp rather than `NOW()` or `CURRENT_TIMESTAMP`, so the result does not change depending on the day the query is run.

I use `ORDER BY` first on the event date in ascending order and then on the event ID in ascending order.

**Required output columns**

`event_id`, `title`, `available_seats`, `price`

### Query 4 — Ticket Sales and Revenue (`WHERE`, `GROUP BY`, `HAVING`, `COUNT`, `SUM`)

**Requirement**

Show only events with more than two confirmed bookings. For each event, return its ID, title, number of confirmed bookings, total tickets sold, and revenue from confirmed bookings. Keep events with the same title separate. Sort by highest revenue first and, when revenue is equal, by the smaller event ID first.

**Explanation**

I join `bookings` to `events` so I can report each event together with its booking information. `WHERE` keeps only rows whose status is `confirmed`; cancelled bookings must not contribute to ticket sales or revenue.

I group the remaining rows by event ID and title. Grouping by the event ID is important because two different events may have the same title. `COUNT` calculates how many confirmed booking records each event has. `SUM(tickets_booked)` calculates the number of tickets sold, and `SUM(total_price)` calculates revenue using the original totals saved in the bookings table.

I use `HAVING COUNT(*) > 2` because the requirement is based on the number of bookings in each group. `HAVING` filters groups after the aggregate count has been calculated. Finally, I sort revenue in descending order and event ID in ascending order to handle equal revenue values.

**Required output columns**

`event_id`, `title`, `confirmed_bookings`, `tickets_sold`, `revenue`

---

## Business Rules That Need Transaction or Trigger Logic

Some business rules involve more than a simple column constraint. They need suitable database logic, such as a transaction, trigger, or function.

1. **Booking seats:** Before confirming a booking, the database must check that enough seats are available. A confirmed booking reduces `available_seats` by `tickets_booked`.
2. **Insufficient seats:** A booking must be rejected when the requested number of tickets is greater than the available seats.
3. **Cancellation:** When a confirmed booking is cancelled, its tickets are returned to the event's available seats. The booking record remains in the table.
4. **Prevent repeated restoration:** Cancelling an already-cancelled booking must not restore the same seats again.
5. **Original booking total:** `total_price` is stored at booking time and must not be recalculated from the event's current price later.
6. **Organizer validation and restriction:** An event's `organizer_id` must reference a user whose role is `organizer`. An organizer may book another organizer's event but must not book an event they organise. These role-based rules need additional validation or trigger logic; a foreign key alone only checks that the user exists.
7. **Updated timestamp:** A trigger refreshes `updated_at` whenever a row is updated.

These operations should be implemented consistently so that concurrent bookings cannot cause the event to exceed its seat capacity.

---

## Key Features

- Three-table relational database design.
- Primary keys and identity-generated IDs.
- Foreign keys for valid relationships between users, events, and bookings.
- Unique email addresses and validation constraints.
- Default user role and booking status.
- Seat capacity and non-negative price rules.
- Historical booking totals that do not change when event prices change.
- Cancelled bookings preserved as history.
- Timestamp columns for record creation and updates.
- Four reports using joins, existence checks, filtering, grouping, and aggregate functions.

---

# Viva Preparation

The following answers are provided in **Bangla and English** to help me understand the concepts and explain them in my own words during the viva. I will use the examples from the EventHive database when answering.

## 1. Primary Keys — 4 Marks

**Question:** What is a primary key? What properties must it have, and why do they matter when identifying a row?

### বাংলা উত্তর

Primary Key হলো একটি Table-এর এমন একটি Column অথবা একাধিক Column-এর সমষ্টি, যার মাধ্যমে Table-এর প্রতিটি Row-কে আলাদাভাবে শনাক্ত করা যায়।

সহজভাবে বললে, একটি Table-এ অনেকগুলো Record থাকতে পারে। প্রতিটি Record-কে আলাদা করে চেনার জন্য একটি Unique Identifier প্রয়োজন। Primary Key সেই কাজটি করে।

একটি Primary Key-এর প্রধান দুটি বৈশিষ্ট্য রয়েছে। প্রথমত, এর Value অবশ্যই Unique হতে হবে। অর্থাৎ একই Table-এ দুইটি Row-এর Primary Key একই হতে পারবে না। দ্বিতীয়ত, Primary Key কখনো NULL হতে পারবে না। কারণ প্রতিটি Row-কে শনাক্ত করার জন্য একটি Value থাকা বাধ্যতামূলক।

একটি Table-এ একটি Primary Key constraint থাকে। তবে সেটি একটি Column অথবা একাধিক Column নিয়ে তৈরি হতে পারে। একাধিক Column একসঙ্গে Primary Key হলে তাকে Composite Primary Key বলা হয়।

আমাদের EventHive Project-এ `users`, `events` এবং `bookings`—এই তিনটি Table-এর প্রত্যেকটির `id` হলো Primary Key। যেমন, `users.id` দিয়ে আমরা নির্দিষ্ট User খুঁজে বের করতে পারি। একইভাবে `events.id` দিয়ে নির্দিষ্ট Event এবং `bookings.id` দিয়ে নির্দিষ্ট Booking শনাক্ত করতে পারি।

Primary Key না থাকলে Duplicate Record বা একই রকম Record-এর মধ্যে সঠিক Row খুঁজে বের করা কঠিন হতে পারে। অন্য Table থেকে কোনো Row-কে Reference করার ক্ষেত্রেও Primary Key গুরুত্বপূর্ণ।

সুতরাং, Primary Key-এর মূল কাজ হলো প্রতিটি Row-কে Unique ও নির্ভরযোগ্যভাবে শনাক্ত করা এবং Database-এর Data Integrity বজায় রাখতে সাহায্য করা।

### English Answer

A primary key is a column, or a combination of columns, that uniquely identifies each row in a database table.

In simple words, a table can contain many records, and we need a reliable way to identify one specific record. A primary key provides that unique identity.

A primary key must have two main properties. First, its value must be unique, which means two rows in the same table cannot have the same primary-key value. Second, it cannot contain NULL values because every row must have an identifier.

A table can have only one primary-key constraint, but that key can contain more than one column. When multiple columns are used together as a primary key, it is called a composite primary key.

In my EventHive project, the `users`, `events`, and `bookings` tables each have an `id` column as their primary key. For example, `users.id` identifies a particular user, `events.id` identifies a particular event, and `bookings.id` identifies a particular booking.

Primary keys are important because they help us find, update, and delete the correct row. They also allow other tables to reference a specific record through foreign keys.

Without a primary key, it can be difficult to identify one record reliably, especially when a table contains many rows.

So, the main purpose of a primary key is to uniquely identify each row and support data integrity and relationships between tables.

---

## 2. Foreign Keys — 4 Marks

**Question:** What is a foreign key? How does it help maintain valid relationships between tables?

### বাংলা উত্তর

Foreign Key হলো একটি Table-এর এমন একটি Column অথবা একাধিক Column, যেগুলো অন্য একটি Table-এর Primary Key অথবা Unique Key-কে Reference করে।

সহজভাবে বললে, Relational Database-এ আমরা সাধারণত সব Data একটি Table-এ রাখি না। বরং বিভিন্ন ধরনের Data আলাদা আলাদা Table-এ রাখি। এই Table-গুলোর মধ্যে সম্পর্ক তৈরি করতে Foreign Key ব্যবহার করা হয়।

Foreign Key-এর সবচেয়ে গুরুত্বপূর্ণ কাজ হলো Referential Integrity বজায় রাখা। এর অর্থ হলো, কোনো Child Table-এ এমন একটি Reference Value দেওয়া যাবে না, যার সঙ্গে Parent Table-এ কোনো matching Record নেই।

আমাদের EventHive Project-এ তিনটি Foreign Key Relationship রয়েছে।

প্রথমটি হলো `events.organizer_id`, যা `users.id`-কে Reference করে। এর মাধ্যমে আমরা জানতে পারি কোন User একটি Event আয়োজন করেছে।

দ্বিতীয়টি হলো `bookings.attendee_id`, যা `users.id`-কে Reference করে। এর মাধ্যমে জানা যায় কোন User Booking করেছে।

তৃতীয়টি হলো `bookings.event_id`, যা `events.id`-কে Reference করে। এর মাধ্যমে জানা যায় Booking-টি কোন Event-এর জন্য করা হয়েছে।

ধরো, আমাদের `users` Table-এ ID 10-এর কোনো User নেই। এখন কেউ যদি `events.organizer_id` হিসেবে 10 দিয়ে Event তৈরি করতে চায়, তাহলে Foreign Key Constraint-এর কারণে Database সেটি Reject করবে।

এভাবে Foreign Key Invalid Relationship এবং Orphan Record তৈরি হওয়া প্রতিরোধ করে।

তবে Foreign Key শুধু Reference করা Record আছে কি না যাচাই করে। যেমন, কোনো User-এর Role সত্যিই `organizer` কি না, সেটি Foreign Key একা যাচাই করতে পারে না। এর জন্য আলাদা Business Rule প্রয়োজন।

সুতরাং, Foreign Key Table-গুলোর মধ্যে Valid Relationship তৈরি করে এবং Database-এর Referential Integrity বজায় রাখে।

### English Answer

A foreign key is a column, or a combination of columns, in one table that references a primary key or a unique key in another table.

In a relational database, we usually separate different types of information into different tables. A foreign key helps connect those tables and maintain valid relationships between them.

The main purpose of a foreign key is to maintain referential integrity. This means that a child table cannot contain a reference to a parent record that does not exist.

In my EventHive project, I have three foreign-key relationships.

First, `events.organizer_id` references `users.id`. It tells us which user organises an event.

Second, `bookings.attendee_id` references `users.id`. It tells us which user made a booking.

Third, `bookings.event_id` references `events.id`. It tells us which event the booking belongs to.

For example, suppose there is no user with ID 10 in the users table. If someone tries to create an event using `organizer_id = 10`, the database rejects that operation because the referenced user does not exist.

In this way, a foreign key prevents invalid references and orphan records.

However, a foreign key only checks whether the referenced record exists. It does not automatically check every business rule. For example, checking whether the user really has the organizer role needs additional validation.

So, a foreign key connects related tables and helps keep the relationships in a database valid and consistent.

---

## 3. Filtering: WHERE vs HAVING — 5 Marks

**Question:** How do WHERE and HAVING differ? Explain what each clause filters and when it applies in a grouped query.

### বাংলা উত্তর

`WHERE` এবং `HAVING`—দুটিই SQL-এর Filtering Clause। তবে এদের কাজের মধ্যে গুরুত্বপূর্ণ পার্থক্য রয়েছে।

`WHERE` ব্যবহার করা হয় Individual Row Filter করার জন্য। অর্থাৎ Group তৈরি হওয়ার আগে প্রতিটি Row-এর Condition পরীক্ষা করা হয়। যে Row Condition পূরণ করে না, সেটি পরবর্তী Query Processing থেকে বাদ পড়ে।

অন্যদিকে, `HAVING` ব্যবহার করা হয় Group Filter করার জন্য। যখন আমরা `GROUP BY` দিয়ে Data-কে বিভিন্ন Group-এ ভাগ করি এবং `COUNT`, `SUM` বা `AVG`-এর মতো Aggregate Function ব্যবহার করি, তখন Group-এর Result অনুযায়ী Filter করতে `HAVING` ব্যবহার করি।

আমাদের EventHive Project-এর Query 4-এ এই দুটি Clause একসঙ্গে ব্যবহার করেছি।

প্রশ্নে বলা হয়েছে, যেসব Event-এর Confirmed Booking সংখ্যা দুইটির বেশি, শুধু সেগুলো Report করতে হবে।

প্রথমে আমাদের Cancelled Booking বাদ দিতে হবে। এজন্য ব্যবহার করি:

`WHERE status = 'confirmed'`

এখানে WHERE Individual Booking Row Filter করছে।

এরপর `GROUP BY` ব্যবহার করে Event ID অনুযায়ী Booking-গুলো Group করি। তারপর `COUNT` দিয়ে প্রতিটি Event-এর Confirmed Booking সংখ্যা বের করি।

এখন যেসব Event-এর Booking সংখ্যা দুইটির বেশি, শুধু সেগুলো রাখার জন্য `HAVING COUNT(*) > 2` ব্যবহার করি।

এখানে HAVING Group-এর Aggregate Result Filter করছে।

যদি আমরা Aggregate Function-এর Result-এর ওপর Condition দিতে চাই, তাহলে সাধারণ grouped query-তে সেটি WHERE দিয়ে করা যায় না। কারণ WHERE Group তৈরি হওয়ার আগেই কাজ করে। এজন্য HAVING প্রয়োজন।

সুতরাং, WHERE Individual Row Filter করে এবং HAVING Grouped Result Filter করে। Grouped Query-তে এই পার্থক্যটি বোঝা খুবই গুরুত্বপূর্ণ।

### English Answer

`WHERE` and `HAVING` are both filtering clauses in SQL, but they are used at different stages of a grouped query.

The `WHERE` clause filters individual rows before grouping takes place. It checks a condition for each row, and only the rows that satisfy the condition are passed to the next stage of the query.

The `HAVING` clause filters groups after `GROUP BY` has created them. It is commonly used with aggregate functions such as `COUNT`, `SUM`, and `AVG`.

In my EventHive project, I use both clauses in Query 4.

The requirement is to report only events that have more than two confirmed bookings.

First, I need to remove cancelled bookings. I use:

`WHERE status = 'confirmed'`

This filters individual booking rows and keeps only confirmed bookings.

Then I use `GROUP BY` to group the bookings by event ID. After that, I use `COUNT` to calculate the number of confirmed bookings for each event.

Finally, I use:

`HAVING COUNT(*) > 2`

This keeps only the event groups that have more than two confirmed bookings.

We cannot normally use an aggregate condition like `COUNT(*) > 2` directly in the WHERE clause of a grouped query because WHERE is applied before the groups and their aggregate results are calculated.

So, the main difference is that WHERE filters individual rows before grouping, while HAVING filters groups after aggregation.

---

## 4. Joins: INNER JOIN vs LEFT JOIN — 5 Marks

**Question:** How do INNER JOIN and LEFT JOIN differ? Explain what each returns when a row in the left table has no match in the right table.

### বাংলা উত্তর

SQL-এ JOIN ব্যবহার করা হয় একাধিক Related Table থেকে Data একসঙ্গে পাওয়ার জন্য।

`INNER JOIN` এবং `LEFT JOIN` হলো SQL-এর দুটি গুরুত্বপূর্ণ JOIN Type। এদের মধ্যে মূল পার্থক্য হলো Matching এবং Non-matching Row কীভাবে Return করে।

প্রথমে INNER JOIN বুঝি।

INNER JOIN দুইটি Table-এর মধ্যে JOIN Condition অনুযায়ী যেসব Row Match করে, শুধু সেগুলো Return করে। যদি Left Table-এর কোনো Row-এর সঙ্গে Right Table-এ Matching Record না থাকে, তাহলে সেই Row Result-এ আসে না।

অন্যদিকে, LEFT JOIN সবসময় Left Table-এর সব Row Return করে। Right Table-এ Matching Record থাকলে তার Data দেখায়। কিন্তু কোনো Matching Record না থাকলে Right Table-এর Column-গুলোতে NULL দেখায়।

আমাদের EventHive Project দিয়ে উদাহরণ দিই।

ধরো, `events` Table-এ তিনটি Event আছে। কিন্তু `bookings` Table-এ শুধু প্রথম দুইটি Event-এর Booking রয়েছে।

এখন যদি INNER JOIN ব্যবহার করি, তাহলে শুধু Booking আছে এমন Event-গুলো পাওয়া যাবে। যে Event-এর কোনো Booking নেই, সেটি Result-এ আসবে না।

কিন্তু যদি LEFT JOIN ব্যবহার করি, তাহলে তিনটি Event-ই Result-এ আসবে। তৃতীয় Event-এর জন্য কোনো Booking না থাকায় Booking-এর Column-গুলোতে NULL দেখাবে।

আমাদের Assignment-এর Query 1-এ INNER JOIN ব্যবহার করেছি, কারণ প্রতিটি Booking-এর সঙ্গে সংশ্লিষ্ট User এবং Event-এর তথ্য দরকার।

আর যদি এমন Event খুঁজতে চাই যার কোনো Booking নেই, LEFT JOIN ব্যবহার করেও Unmatched Row শনাক্ত করা যায়। তবে Assignment-এর Query 2-তে নির্দিষ্টভাবে NOT EXISTS ব্যবহার করতে বলা হয়েছে।

সুতরাং, INNER JOIN শুধু Matching Row Return করে, আর LEFT JOIN Left Table-এর সব Row রাখে এবং Match না থাকলে Right Table-এর Value NULL দেখায়।

### English Answer

Joins are used in SQL to combine related data from two or more tables.

`INNER JOIN` and `LEFT JOIN` are two common types of joins. The main difference is how they handle rows that do not have a match in the other table.

First, an INNER JOIN returns only the rows that have matching values in both tables based on the join condition. If a row in the left table has no matching row in the right table, that row is excluded from the result.

A LEFT JOIN works differently. It returns every row from the left table. If a matching row exists in the right table, its data is included. If no match exists, the columns from the right table contain NULL values.

Let me explain this using my EventHive project.

Suppose the events table contains three events, but the bookings table contains bookings for only the first two events.

If I use INNER JOIN, I will get only the events that have matching bookings. The third event will not appear because it has no booking.

If I use LEFT JOIN, all three events will appear. For the third event, the booking-related columns will contain NULL because there is no matching booking record.

In my assignment, I use INNER JOIN in Query 1 because I need the user and event information related to each booking.

A LEFT JOIN could also be used to find events without bookings by identifying unmatched rows. However, the assignment specifically asks me to use NOT EXISTS for Query 2.

So, INNER JOIN returns only matching rows, while LEFT JOIN keeps all rows from the left table and fills the right-side columns with NULL when there is no match.

---

## Viva Practice Tips

- I will say the question number before starting each answer.
- I will explain the concept in my own words instead of memorising every sentence.
- I will use an EventHive example in each answer.
- I will keep each answer between 2 and 4 minutes.
- I will record a short test first to check my voice and timing.
- I will keep my face visible and will not share my screen during the viva.

---

## Viva Video

**Video submission link:** Add the publicly accessible Google Drive or unlisted YouTube link after recording the viva.

> The DrawSQL link above is the database ERD, not the viva recording.

---

## Conclusion

Through this EventHive project, I practised designing a relational database with three connected tables and applying PostgreSQL constraints to maintain valid data.

I also worked with joins, existence checks, filtering, grouping, and aggregate functions to answer practical event-booking questions. The project helped me understand how database relationships and business rules affect the results of SQL queries.

This assignment gave me practical experience with database design and helped me understand how to build reports from related tables using PostgreSQL.
