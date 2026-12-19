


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

