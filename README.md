# hotel_reservation.sql
This is my database project for B103 Databases & Big Data at Gisma University of Applied Sciences. I built a small database for a hotel with SQL. It stores customers, rooms, bookings and payments.

Name: Murtaza Sabri

## What the database does

- keeps a list of customers
- keeps the rooms of the hotel and their types (Single, Double, Family, Suite) with the price per night
- saves which customer booked which room and for which dates
- saves the payments for each booking (a booking can be paid in parts)

## Tables

| Table | What it stores |
|---|---|
| `customers` | name, email, phone, country |
| `room_types` | type name, capacity, price per night |
| `rooms` | room number, floor, room type |
| `bookings` | customer, room, check-in, check-out, status |
| `payments` | booking, amount, method, date |

IMG_8028.png

## What is in the SQL file

`hotel_reservation.sql` has everything in this order:

1. creating the database and the tables (with primary keys, foreign keys and constraints)
2. sample data
3. queries: joins, availability search, totals per customer, open balance per booking and more
4. insert, update and delete examples
5. a view (`booking_overview`) and a trigger that stops double bookings

I wrote comments above most of the commands to explain what they do.

## How to run it

1. Install MySQL or MariaDB (I used MariaDB) and a program like DBeaver or MySQL Workbench.
2. Connect to your local server.
3. Open `hotel_reservation.sql` and run the whole script. In DBeaver you can use Alt+X for this.
4. The script creates a database called `hotel_db`. It deletes an old `hotel_db` first, so you can run it again.


## Tests

- deleting a booking that already has a payment gives a foreign key error
- booking a room that is already booked gives the error "Room is already booked in this period"

Both errors are expected, because they show that the protection works.

## Other files

- `screenshots/` has screenshots of the results


## Links

- Video demonstration: https://youtu.be/8Myu1GjFXRY

