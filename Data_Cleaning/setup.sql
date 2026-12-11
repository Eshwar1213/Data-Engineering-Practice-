DROP TABLE IF EXISTS customers_raw;
DROP TABLE IF EXISTS orders_raw;

CREATE TABLE customers_raw (
    cust_id     INT,
    name        VARCHAR(50),
    email       VARCHAR(60),
    phone       VARCHAR(20),
    city        VARCHAR(30),
    signup_date VARCHAR(20),
    updated_at  TIMESTAMP
);

INSERT INTO customers_raw VALUES
(1,    '  arun kumar ', 'ARUN@MAIL.COM',   '9876543210',     'chennai',    '2023-01-10', '2024-01-01 10:00:00'),
(1,    'Arun Kumar',    'arun@mail.com',   '9876543210',     'Chennai',    '2023-01-10', '2024-02-01 10:00:00'),
(2,    'BALA',          'bala@mail',       '98765-43211',    'Erode',      '10/02/2023', '2024-01-01 10:00:00'),
(3,    'Chitra',        NULL,              '+91 9876543212', 'Coimbatore', '2023-03-15', '2024-01-01 10:00:00'),
(3,    'Chitra',        '',                '+91 9876543212', 'Coimbatore', '2023-03-15', '2024-01-01 10:00:00'),
(4,    'Divya',         'divya@mail.com',  '12345',          'Madurai',    '2023-04-20', '2024-01-05 09:00:00'),
(4,    'Divya',         'divya@mail.com',  '12345',          'Madurai',    '2023-04-20', '2024-01-05 09:00:00'),
(5,    'Esha',          'esha@mail.com',   '9876543215',     'Tiruchi',    '2023-05-25', '2024-01-05 09:00:00'),
(6,    'esha',          'ESHA@mail.com',   '9876543215',     'Trichy',     '2023-05-25', '2024-01-06 09:00:00'),
(NULL, 'Gokul',         'gokul@mail.com',  '9876543217',     'Salem',      '2023-07-01', '2024-01-06 09:00:00');

CREATE TABLE orders_raw (
    order_id   INT,
    cust_id    INT,
    order_date VARCHAR(20),
    amount     INT,
    status     VARCHAR(20)
);

INSERT INTO orders_raw VALUES
(1001, 1,  '2024-01-10', 5000, 'completed'),
(1001, 1,  '2024-01-10', 5000, 'completed'),
(1002, 2,  '2024-01-11', -200, 'COMPLETED'),
(1003, 3,  '2024-01-12', NULL, 'Completed'),
(1004, 99, '2024-01-13', 3000, 'pending'),
(1005, 4,  '2024-13-45', 4500, 'completed'),
(1006, 5,  '2024-01-15', 7000, ' cancelled ');