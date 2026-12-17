DROP DATABASE IF EXISTS hotel_db;
CREATE DATABASE hotel_db;
USE hotel_db;


CREATE TABLE customers (
    customer_id  INT AUTO_INCREMENT PRIMARY KEY,   
    first_name   VARCHAR(50)  NOT NULL,
    last_name    VARCHAR(50)  NOT NULL,
    email        VARCHAR(100) NOT NULL UNIQUE,
    phone        VARCHAR(30),                      
    country      VARCHAR(50)
);


CREATE TABLE room_types (
    type_id         INT AUTO_INCREMENT PRIMARY KEY,
    type_name       VARCHAR(30)   NOT NULL UNIQUE,   
    capacity        INT           NOT NULL CHECK (capacity > 0),
    price_per_night DECIMAL(8,2)  NOT NULL CHECK (price_per_night > 0)
);


CREATE TABLE rooms (
    room_id     INT AUTO_INCREMENT PRIMARY KEY,
    room_number VARCHAR(10) NOT NULL UNIQUE,       
    floor       INT         NOT NULL,
    type_id     INT         NOT NULL,
    FOREIGN KEY (type_id) REFERENCES room_types(type_id)
);


CREATE TABLE bookings (
    booking_id   INT AUTO_INCREMENT PRIMARY KEY,
    customer_id  INT  NOT NULL,
    room_id      INT  NOT NULL,
    check_in     DATE NOT NULL,
    check_out    DATE NOT NULL,
    status       VARCHAR(15) NOT NULL DEFAULT 'confirmed',
    created_at   TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,   -- filled in automatically
    CHECK (check_out > check_in),
    CHECK (status IN ('confirmed', 'cancelled', 'completed')),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (room_id)     REFERENCES rooms(room_id)
);


CREATE TABLE payments (
    payment_id   INT AUTO_INCREMENT PRIMARY KEY,
    booking_id   INT           NOT NULL,
    amount       DECIMAL(8,2)  NOT NULL CHECK (amount > 0),
    method       VARCHAR(20)   NOT NULL,            -- 'card', 'cash', 'paypal'
    payment_date DATE          NOT NULL,
    CHECK (method IN ('card', 'cash', 'paypal')),
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);


CREATE INDEX idx_bookings_room_dates ON bookings (room_id, check_in, check_out);




INSERT INTO room_types (type_name, capacity, price_per_night) VALUES
    ('Single', 1,  59.00),
    ('Double', 2,  89.00),
    ('Family', 4, 129.00),
    ('Suite',  2, 199.00);

INSERT INTO rooms (room_number, floor, type_id) VALUES
    ('101', 1, 1),
    ('102', 1, 1),
    ('103', 1, 2),
    ('201', 2, 2),
    ('202', 2, 2),
    ('203', 2, 3),
    ('301', 3, 3),
    ('302', 3, 4),
    ('303', 3, 1);   

INSERT INTO customers (first_name, last_name, email, phone, country) VALUES
    ('Anna',   'Schmidt',  'anna.schmidt@mail.de',   '+49 30 111111',  'Germany'),
    ('Murat',  'Yilmaz',   'murat.yilmaz@mail.com',  '+49 30 222222',  'Germany'),
    ('Sophie', 'Martin',   'sophie.martin@mail.fr',  '+33 1 333333',   'France'),
    ('John',   'Walker',   'john.walker@mail.co.uk', '+44 20 444444',  'UK'),
    ('Elena',  'Rossi',    'elena.rossi@mail.it',    NULL,             'Italy'),
    ('Lars',   'Nilsson',  'lars.nilsson@mail.se',   '+46 8 555555',   'Sweden');


INSERT INTO bookings (customer_id, room_id, check_in, check_out, status) VALUES
    (1, 1, '2026-11-01', '2026-11-04', 'completed'),   -- 1
    (2, 3, '2026-11-10', '2026-11-12', 'completed'),   -- 2
    (3, 8, '2026-11-20', '2026-11-25', 'completed'),   -- 3
    (4, 4, '2026-12-05', '2026-12-08', 'cancelled'),   -- 4
    (1, 6, '2026-12-20', '2026-12-27', 'confirmed'),   -- 5
    (5, 2, '2026-12-15', '2026-12-18', 'confirmed'),   -- 6
    (2, 7, '2027-01-03', '2027-01-06', 'confirmed'),   -- 7
    (6, 5, '2026-12-14', '2026-12-16', 'confirmed');   -- 8

INSERT INTO payments (booking_id, amount, method, payment_date) VALUES
    (1, 177.00, 'card',   '2026-11-04'),   
    (2, 178.00, 'cash',   '2026-11-12'),   
    (3, 500.00, 'card',   '2026-11-20'),   
    (3, 495.00, 'card',   '2026-11-25'),   
    (5, 300.00, 'paypal', '2026-12-01'),   
    (6, 177.00, 'card',   '2026-12-10');




-- 3.1 Simple SELECT with WHERE and ORDER BY:

SELECT booking_id, customer_id, room_id, check_in, check_out
FROM bookings
WHERE status = 'confirmed'
ORDER BY check_in;

-- 3.2 JOIN over 4 tables:

SELECT b.booking_id,
       CONCAT(c.first_name, ' ', c.last_name) AS customer,
       r.room_number,
       t.type_name,
       b.check_in,
       b.check_out,
       b.status
FROM bookings b
JOIN customers  c ON b.customer_id = c.customer_id
JOIN rooms      r ON b.room_id     = r.room_id
JOIN room_types t ON r.type_id     = t.type_id
ORDER BY b.check_in;

-- 3.3 Calculated column:

SELECT b.booking_id,
       DATEDIFF(b.check_out, b.check_in)                   AS nights,
       t.price_per_night,
       DATEDIFF(b.check_out, b.check_in) * t.price_per_night AS total_price
FROM bookings b
JOIN rooms      r ON b.room_id = r.room_id
JOIN room_types t ON r.type_id = t.type_id
WHERE b.status <> 'cancelled';

-- 3.4 Availability search:
SELECT r.room_number, t.type_name, t.price_per_night
FROM rooms r
JOIN room_types t ON r.type_id = t.type_id
WHERE r.room_id NOT IN (
        SELECT room_id
        FROM bookings
        WHERE status <> 'cancelled'
          AND check_in  < '2026-12-18'
          AND check_out > '2026-12-15'
      );

-- 3.5 Aggregation with GROUP BY:

SELECT c.customer_id,
       c.first_name,
       c.last_name,
       COUNT(b.booking_id) AS number_of_bookings
FROM customers c
LEFT JOIN bookings b ON c.customer_id = b.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY number_of_bookings DESC;

-- 3.6 Revenue per room type (only money that was really paid)
SELECT t.type_name,
       SUM(p.amount) AS revenue
FROM payments p
JOIN bookings   b ON p.booking_id = b.booking_id
JOIN rooms      r ON b.room_id    = r.room_id
JOIN room_types t ON r.type_id    = t.type_id
GROUP BY t.type_name
ORDER BY revenue DESC;

-- 3.7 GROUP BY with HAVING:
--     customers who paid more than 400 EUR in total
SELECT c.first_name, c.last_name, SUM(p.amount) AS total_paid
FROM customers c
JOIN bookings b ON c.customer_id = b.customer_id
JOIN payments p ON b.booking_id  = p.booking_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING SUM(p.amount) > 400;

-- 3.8 Open balance per booking (price - paid so far):

SELECT b.booking_id,
       DATEDIFF(b.check_out, b.check_in) * t.price_per_night AS total_price,
       COALESCE(paid.total_paid, 0)                          AS paid,
       DATEDIFF(b.check_out, b.check_in) * t.price_per_night
         - COALESCE(paid.total_paid, 0)                      AS still_open
FROM bookings b
JOIN rooms      r ON b.room_id = r.room_id
JOIN room_types t ON r.type_id = t.type_id
LEFT JOIN (
        SELECT booking_id, SUM(amount) AS total_paid
        FROM payments
        GROUP BY booking_id
     ) paid ON b.booking_id = paid.booking_id
WHERE b.status <> 'cancelled';

-- 3.9 Rooms that were never booked (LEFT JOIN + IS NULL)
SELECT r.room_number
FROM rooms r
LEFT JOIN bookings b ON r.room_id = b.room_id
WHERE b.booking_id IS NULL;


-- ---------------------------------------------------------------------
-- 4. INSERT / UPDATE / DELETE
-- ---------------------------------------------------------------------

-- 4.1 INSERT: new customer and a new booking for them
INSERT INTO customers (first_name, last_name, email, country)
VALUES ('Mia', 'Keller', 'mia.keller@mail.de', 'Germany');

-- LAST_INSERT_ID() returns the id that was just created,

INSERT INTO bookings (customer_id, room_id, check_in, check_out)
VALUES (LAST_INSERT_ID(), 1, '2027-02-01', '2027-02-03');

-- 4.2 UPDATE: raise the Suite price by 10 %
UPDATE room_types
SET price_per_night = price_per_night * 1.10
WHERE type_name = 'Suite';

-- 4.3 UPDATE: cancel booking 7
UPDATE bookings
SET status = 'cancelled'
WHERE booking_id = 7;

-- 4.4 DELETE: remove the new booking again.
DELETE FROM bookings
WHERE customer_id = (SELECT customer_id FROM customers WHERE email = 'mia.keller@mail.de');

-- 4.5 Test of the foreign key: this should FAIL with an error
--DELETE FROM bookings WHERE booking_id = 1;


-- ---------------------------------------------------------------------
-- 5. VIEW AND TRIGGER
-- ---------------------------------------------------------------------


CREATE VIEW booking_overview AS
SELECT b.booking_id,
       CONCAT(c.first_name, ' ', c.last_name)                AS customer,
       r.room_number,
       t.type_name,
       b.check_in,
       b.check_out,
       b.status,
       DATEDIFF(b.check_out, b.check_in) * t.price_per_night AS total_price
FROM bookings b
JOIN customers  c ON b.customer_id = c.customer_id
JOIN rooms      r ON b.room_id     = r.room_id
JOIN room_types t ON r.type_id     = t.type_id;

SELECT * FROM booking_overview WHERE status = 'confirmed';


CREATE TRIGGER prevent_double_booking
BEFORE INSERT ON bookings
FOR EACH ROW
BEGIN
    DECLARE overlapping INT;

    SELECT COUNT(*) INTO overlapping
    FROM bookings
    WHERE room_id = NEW.room_id
      AND status <> 'cancelled'
      AND check_in  < NEW.check_out
      AND check_out > NEW.check_in;

    IF overlapping > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Room is already booked in this period';
    END IF;
END; 

B103 Databases & Big Data
    
  