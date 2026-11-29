-- =====================================================================
-- Lumena Home (student coursework project), MySQL 8.0
-- Schema + FICTIONAL sample data.
-- All names, emails, phone numbers, NRIC numbers and addresses are made up.
-- Sample logins: customer1@example.com, worker1@example.com, admin1@example.com
-- (password for every sample account: Password@123).
-- =====================================================================

CREATE DATABASE IF NOT EXISTS lumena;
USE lumena;

CREATE TABLE USER (
    user_ID VARCHAR(50) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    address VARCHAR(255),
    phone_num VARCHAR(20),
    NRIC VARCHAR(20) UNIQUE,
    user_DOB DATE,
    profile_picture VARCHAR (255) DEFAULT 'default_pic.png',
    user_category VARCHAR(50),
    PRIMARY KEY (user_ID)
);

CREATE TABLE CUSTOMER (
    customer_ID VARCHAR(50) NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    PRIMARY KEY (customer_ID),
    FOREIGN KEY (customer_ID) REFERENCES USER(user_ID) -- Links back to the parent USER table
);

CREATE TABLE COMPANY (
    company_ID VARCHAR(50) PRIMARY KEY,
    company_name VARCHAR(50) NOT NULL,
    company_logo VARCHAR(255),
    company_phone_num VARCHAR(20),
 ssm_path VARCHAR(255),
    license_path VARCHAR(255),
    company_registration_ID VARCHAR(50) UNIQUE,
    activation_status BOOLEAN DEFAULT TRUE
);

CREATE TABLE ADMINISTRATOR (
    admin_ID VARCHAR(50) NOT NULL,
    current_status VARCHAR(50),
    payment_token VARCHAR(255),
    onboarding_fee DECIMAL(10, 2), -- Use DECIMAL for currency/money
    company_ID VARCHAR(50),
    PRIMARY KEY (admin_ID),
    FOREIGN KEY (admin_ID) REFERENCES USER(user_ID), -- Links back to the parent USER table
    FOREIGN KEY (company_ID) REFERENCES COMPANY(company_ID) -- Links to COMPANY table
);

CREATE TABLE WORKER (
    worker_ID VARCHAR(50) NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    job_title VARCHAR(100),
    service_area VARCHAR(100),
    is_active BOOLEAN,  -- or TINYINT(1) for boolean
    date_joined DATE,
    company_ID VARCHAR(50),
    PRIMARY KEY (worker_ID),
    FOREIGN KEY (worker_ID) REFERENCES USER(user_ID), -- Links back to the parent USER table
    FOREIGN KEY (company_ID) REFERENCES COMPANY(company_ID) -- Links back to the parent COMPANY table
);

CREATE TABLE SERVICE (
    service_ID VARCHAR(50) PRIMARY KEY,
    service_type VARCHAR(100) NOT NULL,
    service_name VARCHAR(100) NOT NULL,
    fixed_rate DECIMAL(10, 2),
    price_unit VARCHAR(20),
    commission_rate DECIMAL(5, 4),
    company_ID VARCHAR(50),
    FOREIGN KEY (company_ID) REFERENCES COMPANY(company_ID)
);

CREATE TABLE BOOKING (
    booking_ID VARCHAR(50) NOT NULL,
    description VARCHAR(255) NOT NULL,
    status VARCHAR(50) NOT NULL,
    start_hour TIME,
    finish_hour TIME,
    booking_date DATE,
    declined_by VARCHAR(255) NOT NULL DEFAULT ',', -- Added comma here
    customer_ID VARCHAR(50) NOT NULL,
    worker_ID VARCHAR(50) NULL,
    service_ID VARCHAR(50) NOT NULL,
    PRIMARY KEY (booking_ID),
    FOREIGN KEY (customer_ID) REFERENCES CUSTOMER(customer_ID),
    FOREIGN KEY (worker_ID) REFERENCES WORKER(worker_ID),
    FOREIGN KEY (service_ID) REFERENCES SERVICE(service_ID)
);

CREATE TABLE RATING (
    rating_ID VARCHAR(50) NOT NULL,
    rating_value INT NULL,
    rating_comment VARCHAR(255),
    review_date DATETIME NULL,
    booking_ID VARCHAR(50) NOT NULL,
    PRIMARY KEY (rating_ID),
 -- Foreign Key referencing the BOOKING table
    FOREIGN KEY (booking_ID) REFERENCES BOOKING(booking_ID)
);

CREATE TABLE PAYMENT (
    payment_ID VARCHAR(50) PRIMARY KEY,
    total_amount DECIMAL(10, 2) NOT NULL,
    payment_method VARCHAR(50),
    transaction_status VARCHAR(50) NOT NULL,
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    booking_id VARCHAR(50) NOT NULL,
    FOREIGN KEY (booking_id) REFERENCES BOOKING (booking_id)
);

CREATE TABLE WORKERSERVICE (
    service_ID VARCHAR(50) NOT NULL,
    user_ID VARCHAR(50) NOT NULL,
    is_qualified BOOLEAN,
    schedule VARCHAR(255), 
    PRIMARY KEY (service_ID, user_ID),
    FOREIGN KEY (service_ID) REFERENCES SERVICE(service_ID),
    FOREIGN KEY (user_ID) REFERENCES USER(user_ID)
);

CREATE TABLE CERTIFICATES (
    cert_ID INT PRIMARY KEY AUTO_INCREMENT,
    worker_ID VARCHAR(50) NOT NULL,
    company_ID VARCHAR(50) NOT NULL,
    uploaded_by_admin_ID VARCHAR(50) NOT NULL, -- NEW: Tracks which admin uploaded it
    cert_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(255) NOT NULL,
    status VARCHAR(50) DEFAULT 'Verified',
    -- NOTE: Default is 'Verified' because Admin uploaded it!
    upload_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expiry_date DATE,
    FOREIGN KEY (worker_ID) REFERENCES WORKER(worker_ID),
    FOREIGN KEY (company_ID) REFERENCES COMPANY(company_ID),
    FOREIGN KEY (uploaded_by_admin_ID) REFERENCES ADMINISTRATOR(admin_id)
);

-- user --
INSERT INTO USER (user_ID, email, password, address, phone_num, NRIC, user_DOB, profile_picture, user_category) VALUES ('U01', 'customer1@example.com', 'Password@123', '1 Sample Street, Sample City', '012-0000001', '000000-00-0001', '1990-01-01', 'default_pic.png', 'Customer');
INSERT INTO USER (user_ID, email, password, address, phone_num, NRIC, user_DOB, profile_picture, user_category) VALUES ('U02', 'customer2@example.com', 'Password@123', '1 Sample Street, Sample City', '012-0000002', '000000-00-0002', '1990-01-01', 'default_pic.png', 'Customer');
INSERT INTO USER (user_ID, email, password, address, phone_num, NRIC, user_DOB, profile_picture, user_category) VALUES ('U03', 'customer3@example.com', 'Password@123', '1 Sample Street, Sample City', '012-0000003', '000000-00-0003', '1990-01-01', 'default_pic.png', 'Customer');
INSERT INTO USER (user_ID, email, password, address, phone_num, NRIC, user_DOB, profile_picture, user_category) VALUES ('U04', 'customer4@example.com', 'Password@123', '1 Sample Street, Sample City', '012-0000004', '000000-00-0004', '1990-01-01', 'default_pic.png', 'Customer');
INSERT INTO USER (user_ID, email, password, address, phone_num, NRIC, user_DOB, profile_picture, user_category) VALUES ('U05', 'customer5@example.com', 'Password@123', '1 Sample Street, Sample City', '012-0000005', '000000-00-0005', '1990-01-01', 'default_pic.png', 'Customer');
INSERT INTO USER (user_ID, email, password, address, phone_num, NRIC, user_DOB, profile_picture, user_category) VALUES ('U06', 'customer6@example.com', 'Password@123', '1 Sample Street, Sample City', '012-0000006', '000000-00-0006', '1990-01-01', 'default_pic.png', 'Customer');
INSERT INTO USER (user_ID, email, password, address, phone_num, NRIC, user_DOB, profile_picture, user_category) VALUES ('U07', 'customer7@example.com', 'Password@123', '1 Sample Street, Sample City', '012-0000007', '000000-00-0007', '1990-01-01', 'default_pic.png', 'Customer');
INSERT INTO USER (user_ID, email, password, address, phone_num, NRIC, user_DOB, profile_picture, user_category) VALUES ('U08', 'worker1@example.com', 'Password@123', '1 Sample Street, Sample City', '012-0000008', '000000-00-0008', '1990-01-01', 'default_pic.png', 'Worker');
INSERT INTO USER (user_ID, email, password, address, phone_num, NRIC, user_DOB, profile_picture, user_category) VALUES ('U09', 'worker2@example.com', 'Password@123', '1 Sample Street, Sample City', '012-0000009', '000000-00-0009', '1990-01-01', 'default_pic.png', 'Worker');
INSERT INTO USER (user_ID, email, password, address, phone_num, NRIC, user_DOB, profile_picture, user_category) VALUES ('U10', 'worker3@example.com', 'Password@123', '1 Sample Street, Sample City', '012-0000010', '000000-00-0010', '1990-01-01', 'default_pic.png', 'Worker');
INSERT INTO USER (user_ID, email, password, address, phone_num, NRIC, user_DOB, profile_picture, user_category) VALUES ('U11', 'worker4@example.com', 'Password@123', '1 Sample Street, Sample City', '012-0000011', '000000-00-0011', '1990-01-01', 'default_pic.png', 'Worker');
INSERT INTO USER (user_ID, email, password, address, phone_num, NRIC, user_DOB, profile_picture, user_category) VALUES ('U12', 'worker5@example.com', 'Password@123', '1 Sample Street, Sample City', '012-0000012', '000000-00-0012', '1990-01-01', 'default_pic.png', 'Worker');
INSERT INTO USER (user_ID, email, password, address, phone_num, NRIC, user_DOB, profile_picture, user_category) VALUES ('U13', 'admin1@example.com', 'Password@123', '1 Sample Street, Sample City', '012-0000013', '000000-00-0013', '1990-01-01', 'default_pic.png', 'Admin');
INSERT INTO USER (user_ID, email, password, address, phone_num, NRIC, user_DOB, profile_picture, user_category) VALUES ('U14', 'admin2@example.com', 'Password@123', '1 Sample Street, Sample City', '012-0000014', '000000-00-0014', '1990-01-01', 'default_pic.png', 'Admin');
INSERT INTO USER (user_ID, email, password, address, phone_num, NRIC, user_DOB, profile_picture, user_category) VALUES ('U15', 'admin3@example.com', 'Password@123', '1 Sample Street, Sample City', '012-0000015', '000000-00-0015', '1990-01-01', 'default_pic.png', 'Admin');

-- customer --
INSERT INTO CUSTOMER (customer_ID, first_name, last_name) VALUES ('U01', 'Sample', 'Customer 1');
INSERT INTO CUSTOMER (customer_ID, first_name, last_name) VALUES ('U02', 'Sample', 'Customer 2');
INSERT INTO CUSTOMER (customer_ID, first_name, last_name) VALUES ('U03', 'Sample', 'Customer 3');
INSERT INTO CUSTOMER (customer_ID, first_name, last_name) VALUES ('U04', 'Sample', 'Customer 4');
INSERT INTO CUSTOMER (customer_ID, first_name, last_name) VALUES ('U05', 'Sample', 'Customer 5');
INSERT INTO CUSTOMER (customer_ID, first_name, last_name) VALUES ('U06', 'Sample', 'Customer 6');
INSERT INTO CUSTOMER (customer_ID, first_name, last_name) VALUES ('U07', 'Sample', 'Customer 7');

-- company --
INSERT INTO COMPANY (company_ID, company_name, company_logo, company_phone_num, ssm_path, license_path, company_registration_ID, activation_status) VALUES 
('C01', 'Sample Clean Co.', 'company1_logo.png', '03-00000001', 'uploads/ssm/C01_ssm.pdf', 'uploads/licenses/C01_license.pdf', 'SAMPLE-0001', TRUE),
('C02', 'Sample Fix Co.', 'company2_logo.png', '03-00000002', 'uploads/ssm/C02_ssm.pdf', 'uploads/licenses/C02_license.pdf', 'SAMPLE-0002', TRUE);

-- administrator --
INSERT INTO ADMINISTRATOR (admin_ID, current_status, payment_token, onboarding_fee, company_ID) VALUES 
('U13', 'Active', 'TOKEN_SAMPLE_111', 5.00, 'C01'), -- Admin 1 (Sample Clean Co.)
('U14', 'Active', 'TOKEN_SAMPLE_222', 5.00, 'C02'), -- Admin 2 (Sample Fix Co.)
('U15', 'Active', 'TOKEN_SAMPLE_333', 5.00, 'C02'); -- Admin 3 (Sample Fix Co.)

-- worker --
INSERT INTO WORKER (worker_ID, first_name, last_name, job_title, service_area, is_active, date_joined, company_ID) VALUES 
('U08', 'Sample', 'Worker 1', 'Residential Cleaning Specialist', 'Sample Area A', TRUE, '2025-01-15', 'C01'),  -- Cleaning
('U09', 'Sample', 'Worker 2', 'General Handyman', 'Sample Area B', TRUE, '2025-01-15', 'C02'),                 -- Maintenance
('U10', 'Sample', 'Worker 3', 'Certified Plumber', 'Sample Area C', TRUE, '2025-01-15', 'C01'),               -- Plumbing
('U11', 'Sample', 'Worker 4', 'Certified Electrician', 'Sample Area D', TRUE, '2025-01-15', 'C02'),               -- Electrical
('U12', 'Sample', 'Worker 5', 'Deep Cleaning Technician', 'Sample Area A', TRUE, '2025-01-15', 'C01');   -- Cleaning

-- service --
INSERT INTO SERVICE (service_ID, service_type, service_name, fixed_rate, price_unit, commission_rate, company_ID) VALUES 
('S01', 'Cleaning', 'Basic Home Cleaning', 100.00, 'per session', 0.1000, 'C01'),
('S02', 'Cleaning', 'Deep Cleaning', 250.00, 'per session', 0.1500, 'C01'),
('S03', 'Cleaning', 'Kitchen Degreasing', 150.00, 'per session', 0.1000, 'C01'),
('S04', 'Plumbing', 'Pipe Leak Repair', 120.00, 'per job', 0.0500, 'C01'),
('S05', 'Plumbing', 'Sink Unclogging', 80.00, 'per job', 0.0500, 'C01'),
('S06', 'Plumbing', 'Toilet Clog Clearing', 100.00, 'per job', 0.0800, 'C02'),
('S07', 'Maintenance', 'Roof Gutter Cleaning', 180.00, 'per house', 0.1000, 'C02'),
('S08', 'Maintenance', 'Electrical Wiring Check', 200.00, 'per hour', 0.1500, 'C02'),
('S09', 'Maintenance', 'Garden Maintenance', 90.00, 'per hour', 0.0500, 'C02'),
('S10', 'Maintenance', 'Full House Painting', 1200.00, 'per house', 0.2000, 'C02');

-- booking --
INSERT INTO BOOKING (booking_ID, description, status, start_hour, finish_hour, booking_date, declined_by, customer_ID, worker_ID, service_ID) VALUES 
-- WORKER U08 (Worker 1) - Cleaning
('B001', 'Living room deep clean', 'Accepted', '09:00:00', '11:00:00', '2026-02-02', ',', 'U01', 'U08', 'S01'),
('B002', 'Kitchen scrubbing', 'Accepted', '14:00:00', '16:00:00', '2026-02-03', ',', 'U02', 'U08', 'S01'),
-- PENDING: No worker_ID assigned yet
('B003', 'Sofa sanitizing', 'Pending', '10:00:00', '12:00:00', '2026-02-04', ',', 'U03', NULL, 'S01'), 
('B004', 'Full condo clean', 'Completed', '08:00:00', '12:00:00', '2026-01-30', ',', 'U04', 'U08', 'S02'),
-- WORKER U09 (Worker 2) - Maintenance
('B005', 'Fan installation', 'En Route', '10:00:00', '11:30:00', '2026-02-02', ',', 'U05', 'U09', 'S03'),
('B006', 'Door repair', 'Accepted', '15:00:00', '16:00:00', '2026-02-02', ',', 'U01', 'U09', 'S03'),
('B007', 'Wall painting', 'Accepted', '09:00:00', '13:00:00', '2026-02-05', ',', 'U02', 'U09', 'S03'),
('B008', 'Shelf mounting', 'Completed', '14:00:00', '15:30:00', '2026-01-28', ',', 'U03', 'U09', 'S03'),

-- WORKER U10 (Worker 3) - Plumbing
('B009', 'Pipe leak repair', 'On Site', '11:00:00', '12:00:00', '2026-02-02', ',', 'U04', 'U10', 'S04'),
('B010', 'Sink replacement', 'Accepted', '09:30:00', '11:00:00', '2026-02-03', ',', 'U05', 'U10', 'S04'),
-- DECLINED: Worker U10 rejected, worker_ID is NULL, ID stored in declined_by
('B011', 'Water heater fix', 'Declined', '13:00:00', '14:00:00', '2026-02-02', ',U10,', 'U01', NULL, 'S04'), 
('B012', 'Drainage clearing', 'Completed', '16:00:00', '17:30:00', '2026-01-25', ',', 'U02', 'U10', 'S04'),

-- WORKER U11 (Worker 4) - Electrical
('B013', 'Lighting setup', 'Accepted', '11:00:00', '12:00:00', '2026-02-02', ',', 'U03', 'U11', 'S05'),
('B014', 'Rewiring hall', 'Accepted', '09:00:00', '15:00:00', '2026-02-04', ',', 'U04', 'U11', 'S05'),
-- CANCELLED: Customer U05 cancelled, worker_ID removed (or kept depending on your policy, usually NULL)
('B015', 'Socket repair', 'Cancelled', '14:00:00', '15:00:00', '2026-02-06', ',', 'U05', NULL, 'S05'),
('B016', 'DB box check', 'Completed', '10:00:00', '11:00:00', '2026-01-20', ',', 'U01', 'U11', 'S05'),

-- WORKER U12 (Worker 5) - Deep Cleaning
('B017', 'Move-in cleaning', 'On Site', '08:30:00', '15:30:00', '2026-02-02', ',', 'U02', 'U12', 'S02'),
('B018', 'Carpet shampoo', 'Accepted', '10:00:00', '12:00:00', '2026-02-03', ',', 'U03', 'U12', 'S02'),
-- PENDING: No worker_ID assigned yet
('B019', 'Curtain steam', 'Pending', '13:00:00', '14:30:00', '2026-02-02', ',', 'U04', NULL, 'S02'), 
('B020', 'Post-party clean', 'Completed', '09:00:00', '13:00:00', '2026-01-22', ',', 'U05', 'U12', 'S02');

-- workerservice --
INSERT INTO WORKERSERVICE (service_ID, user_ID, is_qualified, schedule) VALUES 
-- U08: Worker 1 (Cleaning)
('S02', 'U08', True, 'Mon-Fri 9-5'), -- Deep Cleaning
('S03', 'U08', True, 'Mon-Fri 9-5'), -- Kitchen Degreasing

-- U09: Worker 2 (Maintenance/Plumbing)
('S03', 'U09', True, 'Mon-Fri 9-5'), -- Kitchen Degreasing
('S04', 'U09', True, 'Mon-Fri 9-5'), -- Pipe Leak Repair

-- U10: Worker 3 (Plumbing/Cleaning)
('S01', 'U10', True, 'Mon-Fri 9-5'), -- Basic Home Cleaning
('S03', 'U10', True, 'Mon-Fri 9-5'), -- Kitchen Degreasing
('S04', 'U10', True, 'Mon-Fri 9-5'), -- Pipe Leak Repair

-- U11: Worker 4 (Electrical/Cleaning)
('S01', 'U11', True, 'Mon-Fri 9-5'), -- Basic Home Cleaning
('S02', 'U11', True, 'Mon-Fri 9-5'), -- Deep Cleaning
('S04', 'U11', True, 'Mon-Fri 9-5'), -- Pipe Leak Repair

-- U12: Worker 5 (Deep Cleaning Technician)
('S01', 'U12', True, 'Mon-Fri 9-5'), -- Basic Home Cleaning
('S02', 'U12', True, 'Mon-Fri 9-5'), -- Deep Cleaning
('S03', 'U12', True, 'Mon-Fri 9-5'); -- Kitchen Degreasing

-- payment --
INSERT INTO PAYMENT (payment_ID, total_amount, payment_method, transaction_status, payment_date, booking_id) VALUES 
('P001', 106.00, 'Credit/Debit Card', 'Pending', '2026-02-02', 'B001'), -- B001: Accepted
('P002', 106.00, 'Online Banking/FPX', 'Pending', '2026-02-03', 'B002'), -- B002: Accepted
('P003', 106.00, 'Credit/Debit Card', 'Pending', '2026-02-04', 'B003'), -- B003: Pending
('P004', 265.00, 'Online Banking/FPX', 'Paid', '2026-01-30', 'B004'),    -- B004: Completed

('P005', 159.00, 'Credit/Debit Card', 'Pending', '2026-02-02', 'B005'), -- B005: En Route
('P006', 159.00, 'Online Banking/FPX', 'Pending', '2026-02-02', 'B006'), -- B006: Accepted
('P007', 159.00, 'Credit/Debit Card', 'Pending', '2026-02-05', 'B007'), -- B007: Accepted
('P008', 159.00, 'Online Banking/FPX', 'Paid', '2026-01-28', 'B008'),    -- B008: Completed
('P009', 127.20, 'Credit/Debit Card', 'Pending', '2026-02-02', 'B009'), -- B009: On Site
('P010', 127.20,'Online Banking/FPX', 'Pending', '2026-02-03', 'B010'), -- B010: Accepted
('P011', 127.20, 'Credit/Debit Card', 'Refunded', '2026-02-02', 'B011'),-- B011: Declined
('P012', 127.20, 'Online Banking/FPX', 'Paid', '2026-01-25', 'B012'),    -- B012: Completed

('P013', 84.80, 'Credit/Debit Card', 'Pending', '2026-02-02', 'B013'),  -- B013: Accepted
('P014', 84.80, 'Online Banking/FPX', 'Pending', '2026-02-04', 'B014'),  -- B014: Accepted
('P015', 84.80, 'Credit/Debit Card', 'Refunded', '2026-02-06', 'B015'),      -- B015: Cancelled
('P016', 84.80, 'Online Banking/FPX', 'Paid', '2026-01-20', 'B016'),    -- B016: Completed

('P017', 265.00, 'Credit/Debit Card', 'Pending', '2026-02-02', 'B017'), -- B017: On Site
('P018', 265.00, 'Online Banking/FPX', 'Pending', '2026-02-03', 'B018'), -- B018: Accepted
('P019', 265.00, 'Credit/Debit Card', 'Pending', '2026-02-02', 'B019'), -- B019: Pending
('P020', 265.00, 'Online Banking/FPX', 'Paid', '2026-01-22', 'B020');    -- B020: Completed
-- rating --
INSERT INTO RATING (rating_ID, rating_value, rating_comment, review_date, booking_ID) VALUES 
('R001', 5, 'The condo was spotless! Highly recommend this cleaner.', '2026-01-31', 'B004'),
('R002', 4, 'Good job on the mounting, very sturdy.', '2026-01-28', 'B008'),
('R003', 5, 'Quick fix for the drain, very professional.', '2026-01-26', 'B012'),
('R004', 3, 'Electrical check was fine, but worker arrived a bit late.', '2026-01-20', 'B016'),
('R005', 5, 'Excellent post-party cleanup, saved me so much time!', '2026-01-23', 'B020');

-- certificates --
INSERT INTO CERTIFICATES (worker_ID, company_ID, uploaded_by_admin_ID, cert_name, file_path, expiry_date) VALUES 
('U08', 'C01', 'U13', 'Professional Cleaning Certification', 'certs/worker1_cleaning.pdf', '2026-12-31'),
('U09', 'C02', 'U14', 'General Handyman License', 'certs/worker2_handyman.png', '2027-05-15'),
('U10', 'C01', 'U13', 'Master Plumbing License', 'certs/worker3_plumbing.pdf', '2026-08-20'),
('U11', 'C02', 'U15', 'Vocational Plumbing Grade A', 'certs/worker4_plumbing.jpg', '2028-01-10'),
('U12', 'C01', 'U13', 'Deep Cleaning Technical Cert', 'certs/worker5_deepclean.pdf', '2026-11-11');
