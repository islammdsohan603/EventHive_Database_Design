

CREATE TABLE users (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'attendee'
        CHECK (role IN ('attendee', 'organizer')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);


 CREATE TABLE events (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    category VARCHAR(50) NOT NULL,
    event_date TIMESTAMPTZ NOT NULL,
    location VARCHAR(200) NOT NULL,

    total_seats INTEGER NOT NULL
        CHECK (total_seats > 0),

    available_seats INTEGER NOT NULL
        CHECK (available_seats BETWEEN 0 AND total_seats),

    price NUMERIC(10, 2) NOT NULL
        CHECK (price >= 0),

    organizer_id INTEGER NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_users_organizer_id
        FOREIGN KEY (organizer_id)
        REFERENCES users(id)
);


CREATE TABLE bookings (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    event_id INTEGER NOT NULL,
    attendee_id INTEGER NOT NULL,

    tickets_booked INTEGER NOT NULL
        CHECK (tickets_booked >= 1),

    total_price NUMERIC(10, 2) NOT NULL
        CHECK (total_price >= 0),

    status VARCHAR(20) NOT NULL DEFAULT 'confirmed'
        CHECK (status IN ('confirmed', 'cancelled')),

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_event_id_bookings
        FOREIGN KEY (event_id)
        REFERENCES events(id),

    CONSTRAINT fk_attendee_id_bookings
        FOREIGN KEY (attendee_id)
        REFERENCES users(id)
);







INSERT INTO events (
    id,
    title,
    description,
    category,
    date,
    location,
    total_seats,
    available_seats,
    price,
    organizer_id
)
OVERRIDING SYSTEM VALUE
VALUES
(
    101,
    'SQL Bootcamp',
    'Learn SQL and PostgreSQL database fundamentals.',
    'tech',
    '2027-02-12 10:00:00+06',
    'Dhaka',
    12,
    6,
    500.00,
    1
),
(
    102,
    'Acoustic Night',
    'Enjoy a live acoustic music performance.',
    'music',
    '2027-02-08 18:00:00+06',
    'Dhaka',
    10,
    5,
    800.00,
    2
),
(
    103,
    'Git Workshop',
    'Learn Git and GitHub version control.',
    'tech',
    '2027-02-01 09:00:00+06',
    'Online',
    20,
    20,
    0.00,
    1
),
(
    104,
    'SQL Bootcamp',
    'Advanced SQL and database query workshop.',
    'tech',
    '2027-02-20 10:00:00+06',
    'Chattogram',
    6,
    0,
    350.00,
    2
),
(
    105,
    'Design Lab',
    'Creative design and practical design workshop.',
    'workshop',
    '2027-02-18 15:00:00+06',
    'Khulna',
    25,
    25,
    350.00,
    1
),
(
    106,
    'Cloud Basics',
    'Introduction to cloud computing fundamentals.',
    'tech',
    '2027-01-31 14:00:00+06',
    'Online',
    15,
    15,
    250.00,
    2
),
(
    107,
    'Photo Walk',
    'Explore photography through a guided photo walk.',
    'workshop',
    '2027-02-14 08:00:00+06',
    'Sylhet',
    10,
    5,
    600.00,
    2
);









INSERT INTO bookings (id, event_id, attendee_id, tickets_booked, total_price, status)
OVERRIDING SYSTEM VALUE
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



 