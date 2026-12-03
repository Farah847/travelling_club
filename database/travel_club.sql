-- =====================================================
-- Travelling Club Management System
-- Database script for MySQL 8.0
-- Run this whole file in MySQL Workbench
-- =====================================================

-- STEP 1: Database banana (agar pehle se hai to dobara nahi banega)
CREATE DATABASE IF NOT EXISTS travel_club
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

-- STEP 2: Is database ko use karne ka hukm
USE travel_club;

-- Agar script dobara chalani ho to purani tables pehle delete hoti hain
-- (order ulta hai kyunke child tables pehle delete hoti hain)
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS achievements, expenses, payments, messages,
                     invitations, trip_members, destinations, trips,
                     membership_fees, users, members;
SET FOREIGN_KEY_CHECKS = 1;

-- =====================================================
-- TABLE 1: members  (FR-1)
-- Club ke members ki basic details
-- =====================================================
CREATE TABLE members (
  id          INT AUTO_INCREMENT PRIMARY KEY,     -- har member ka unique number
  name        VARCHAR(100) NOT NULL,
  cnic        VARCHAR(15)  NOT NULL UNIQUE,       -- UNIQUE: do members ka CNIC same nahi ho sakta
  phone       VARCHAR(20)  NOT NULL,
  email       VARCHAR(100) UNIQUE,
  address     VARCHAR(255),
  join_date   DATE NOT NULL
);

-- =====================================================
-- TABLE 2: users  (FR-14, FR-15)
-- Login ke liye. Admin ka member hona zaroori nahi, is liye member_id NULL ho sakta hai
-- =====================================================
CREATE TABLE users (
  id             INT AUTO_INCREMENT PRIMARY KEY,
  username       VARCHAR(50)  NOT NULL UNIQUE,
  password_hash  VARCHAR(255) NOT NULL,           -- asli password nahi, hash save hoga
  role           ENUM('Admin','Member') NOT NULL DEFAULT 'Member',
  member_id      INT NULL UNIQUE,
  FOREIGN KEY (member_id) REFERENCES members(id) ON DELETE SET NULL
);

-- =====================================================
-- TABLE 3: membership_fees  (FR-2, FR-3)
-- Har member ki har saal ki annual fee
-- =====================================================
CREATE TABLE membership_fees (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  member_id   INT NOT NULL,
  year        INT NOT NULL,
  amount      DECIMAL(10,2) NOT NULL,
  paid_date   DATE NOT NULL,
  UNIQUE (member_id, year),                       -- ek member ki ek saal ki ek hi fee
  FOREIGN KEY (member_id) REFERENCES members(id) ON DELETE CASCADE
);

-- =====================================================
-- TABLE 4: trips  (FR-4, FR-7)
-- Trips aur suggested trips (status se pata chalta hai)
-- =====================================================
CREATE TABLE trips (
  id               INT AUTO_INCREMENT PRIMARY KEY,
  title            VARCHAR(150) NOT NULL,
  description      TEXT,
  start_datetime   DATETIME NOT NULL,
  end_datetime     DATETIME NOT NULL,
  status           ENUM('Suggested','Planned','Ongoing','Completed','Cancelled')
                   NOT NULL DEFAULT 'Suggested',
  cost_per_member  DECIMAL(10,2) NOT NULL DEFAULT 0,
  created_by       INT NOT NULL,                  -- kis user ne trip banayi/suggest ki
  FOREIGN KEY (created_by) REFERENCES users(id),
  CHECK (end_datetime >= start_datetime)          -- end date start se pehle nahi ho sakti
);

-- =====================================================
-- TABLE 5: destinations  (FR-5)
-- Ek trip ki multiple destinations aur km
-- =====================================================
CREATE TABLE destinations (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  trip_id      INT NOT NULL,
  name         VARCHAR(100) NOT NULL,
  distance_km  DECIMAL(8,2) NOT NULL DEFAULT 0,
  stop_order   INT NOT NULL,                      -- 1 = pehli destination, 2 = doosri ...
  FOREIGN KEY (trip_id) REFERENCES trips(id) ON DELETE CASCADE
);

-- =====================================================
-- TABLE 6: trip_members  (FR-6)
-- Junction table: kaun sa member kis trip mein gaya (many-to-many)
-- =====================================================
CREATE TABLE trip_members (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  trip_id     INT NOT NULL,
  member_id   INT NOT NULL,
  UNIQUE (trip_id, member_id),                    -- ek member ek trip mein ek hi baar
  FOREIGN KEY (trip_id)   REFERENCES trips(id)   ON DELETE CASCADE,
  FOREIGN KEY (member_id) REFERENCES members(id) ON DELETE CASCADE
);

-- =====================================================
-- TABLE 7: invitations  (FR-7)
-- Trip suggest hone par har member ko invitation
-- =====================================================
CREATE TABLE invitations (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  trip_id     INT NOT NULL,
  member_id   INT NOT NULL,
  response    ENUM('Pending','Accepted','Declined') NOT NULL DEFAULT 'Pending',
  UNIQUE (trip_id, member_id),
  FOREIGN KEY (trip_id)   REFERENCES trips(id)   ON DELETE CASCADE,
  FOREIGN KEY (member_id) REFERENCES members(id) ON DELETE CASCADE
);

-- =====================================================
-- TABLE 8: messages  (FR-8)
-- Trip ki chat
-- =====================================================
CREATE TABLE messages (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  trip_id       INT NOT NULL,
  member_id     INT NOT NULL,
  message_text  TEXT NOT NULL,
  sent_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,   -- time khud save hoga
  FOREIGN KEY (trip_id)   REFERENCES trips(id)   ON DELETE CASCADE,
  FOREIGN KEY (member_id) REFERENCES members(id) ON DELETE CASCADE
);

-- =====================================================
-- TABLE 9: payments  (FR-9, FR-10)
-- Fee ki payment ya trip ki payment
-- trip_id NULL hoga jab payment membership fee ki ho
-- Paid/Partial/Pending yahan save nahi hota, cost_per_member aur payments se calculate hota hai
-- =====================================================
CREATE TABLE payments (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  member_id     INT NOT NULL,
  trip_id       INT NULL,
  payment_type  ENUM('Fee','Trip') NOT NULL,
  amount        DECIMAL(10,2) NOT NULL,
  payment_date  DATE NOT NULL,
  FOREIGN KEY (member_id) REFERENCES members(id),  -- payment record wale member ko delete nahi kar sakte
  FOREIGN KEY (trip_id)   REFERENCES trips(id)
);

-- =====================================================
-- TABLE 10: expenses  (FR-11)
-- Trip ke kharche (petrol, khana, guide, board hire ...)
-- =====================================================
CREATE TABLE expenses (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  trip_id       INT NOT NULL,
  category      VARCHAR(50) NOT NULL,
  amount        DECIMAL(10,2) NOT NULL,
  expense_date  DATE NOT NULL,
  description   VARCHAR(255),
  FOREIGN KEY (trip_id) REFERENCES trips(id) ON DELETE CASCADE
);

-- =====================================================
-- TABLE 11: achievements  (FR-12)
-- Members ki special achievements
-- =====================================================
CREATE TABLE achievements (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  member_id     INT NOT NULL,
  title         VARCHAR(100) NOT NULL,
  description   VARCHAR(255),
  date_awarded  DATE NOT NULL,
  FOREIGN KEY (member_id) REFERENCES members(id) ON DELETE CASCADE
);

-- =====================================================
-- SAMPLE DATA (sirf testing ke liye)
-- =====================================================

INSERT INTO members (name, cnic, phone, email, address, join_date) VALUES
('Ali Khan',    '33100-1111111-1', '0300-1111111', 'ali@example.com',   'Faisalabad', '2026-01-10'),
('Sara Ahmed',  '33100-2222222-2', '0301-2222222', 'sara@example.com',  'Faisalabad', '2026-02-15'),
('Usman Raza',  '33100-3333333-3', '0302-3333333', 'usman@example.com', 'Lahore',     '2026-03-05');

-- Password hash abhi dummy hai. API banane ke baad asli bcrypt hash se badal denge.
INSERT INTO users (username, password_hash, role, member_id) VALUES
('admin', 'TEMP_HASH_CHANGE_LATER', 'Admin',  NULL),
('ali',   'TEMP_HASH_CHANGE_LATER', 'Member', 1);

INSERT INTO membership_fees (member_id, year, amount, paid_date) VALUES
(1, 2026, 5000.00, '2026-01-12'),
(2, 2026, 5000.00, '2026-02-16');

INSERT INTO trips (title, description, start_datetime, end_datetime, status, cost_per_member, created_by) VALUES
('Murree Trip', 'Weekend trip to Murree', '2026-12-05 06:00:00', '2026-12-07 20:00:00', 'Planned', 8000.00, 1),
('Hunza Tour',  'Northern areas tour',    '2027-03-10 05:00:00', '2027-03-16 22:00:00', 'Suggested', 25000.00, 2);

INSERT INTO destinations (trip_id, name, distance_km, stop_order) VALUES
(1, 'Islamabad', 350.00, 1),
(1, 'Murree',     60.00, 2),
(1, 'Nathia Gali', 35.00, 3);

INSERT INTO trip_members (trip_id, member_id) VALUES (1, 1), (1, 2);

INSERT INTO invitations (trip_id, member_id, response) VALUES
(2, 1, 'Accepted'), (2, 2, 'Pending'), (2, 3, 'Pending');

INSERT INTO messages (trip_id, member_id, message_text) VALUES
(1, 1, 'Sab log subah 6 baje tayar rehna.'),
(1, 2, 'Theek hai, main time par pohanch jaungi.');

INSERT INTO payments (member_id, trip_id, payment_type, amount, payment_date) VALUES
(1, NULL, 'Fee',  5000.00, '2026-01-12'),
(1, 1,    'Trip', 8000.00, '2026-11-20'),
(2, 1,    'Trip', 4000.00, '2026-11-21');

INSERT INTO expenses (trip_id, category, amount, expense_date, description) VALUES
(1, 'Petrol',         12000.00, '2026-12-05', 'Van fuel'),
(1, 'Food',            9000.00, '2026-12-06', 'Lunch and dinner'),
(1, 'Activity Guide',  3000.00, '2026-12-06', 'Guide fee');

INSERT INTO achievements (member_id, title, description, date_awarded) VALUES
(1, 'Most Kilometres', 'Highest distance travelled this year', '2026-12-31');

-- =====================================================
-- TEST QUERIES (ek ek karke chala kar dekhein)
-- =====================================================
-- SHOW TABLES;
-- SELECT * FROM members;
-- SELECT t.title, SUM(d.distance_km) AS total_km
--   FROM trips t JOIN destinations d ON d.trip_id = t.id GROUP BY t.id;
