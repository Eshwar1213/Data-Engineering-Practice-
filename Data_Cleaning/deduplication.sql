-- (cust_id, name,          email,             phone,           city,         signup_date,  updated_at)
-- (1,    '  arun kumar ', 'ARUN@MAIL.COM',   '9876543210',     'chennai',    '2023-01-10', '2024-01-01 10:00:00'),
-- (1,    'Arun Kumar',    'arun@mail.com',   '9876543210',     'Chennai',    '2023-01-10', '2024-02-01 10:00:00'),
-- (2,    'BALA',          'bala@mail',       '98765-43211',    'Erode',      '10/02/2023', '2024-01-01 10:00:00'),
-- (3,    'Chitra',        NULL,              '+91 9876543212', 'Coimbatore', '2023-03-15', '2024-01-01 10:00:00'),
-- (3,    'Chitra',        '',                '+91 9876543212', 'Coimbatore', '2023-03-15', '2024-01-01 10:00:00'),
-- (4,    'Divya',         'divya@mail.com',  '12345',          'Madurai',    '2023-04-20', '2024-01-05 09:00:00'),
-- (4,    'Divya',         'divya@mail.com',  '12345',          'Madurai',    '2023-04-20', '2024-01-05 09:00:00'),
-- (5,    'Esha',          'esha@mail.com',   '9876543215',     'Tiruchi',    '2023-05-25', '2024-01-05 09:00:00'),
-- (6,    'esha',          'ESHA@mail.com',   '9876543215',     'Trichy',     '2023-05-25', '2024-01-06 09:00:00'),
-- (NULL, 'Gokul',         'gokul@mail.com',  '9876543217',     'Salem',      '2023-07-01', '2024-01-06 09:00:00');


-- duplicates are of two different kinds:

-- cust_id 4: every column is identical (exact duplicate)
-- cust_id 1 and 3: same id, but some columns differ (versions of a record)

-- Way 1: DISTINCT (exact duplicates only)
SELECT DISTINCT * FROM customers_raw;

-- This removes cust_id 4's duplicate, but cust_id 1 and 3 stay twice because their rows differ slightly. It's simple but limited.


-- Way 2: ROW_NUMBER() (keep the latest per key)

SELECT *
FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY cust_id ORDER BY updated_at DESC) AS rn
    FROM customers_raw
) t
WHERE rn = 1;

-- Run the inner query alone first and look at the rn column. Once you see it, the logic becomes obvious.


-- Way 3: NOT EXISTS (keep a row only if no newer row exists)

SELECT *
FROM customers_raw a
WHERE NOT EXISTS (
    SELECT 1
    FROM customers_raw b
    WHERE b.cust_id = a.cust_id
      AND b.updated_at > a.updated_at
);

-- Read it as: "give me rows where no other row with the same id is newer." Be careful: if two rows tie on updated_at, both survive. That is why Way 2 is safer.



-- Q1. From customers_raw, list the cust_id values that appear more than once, with their counts.
-- Expected: 3 rows (ids 1, 3, 4, each count 2).
SELECT cust_id, COUNT(*) as duplicate_entry
FROM customers_raw
GROUP BY cust_id
HAVING COUNT(*) > 1;


-- Q2. From orders_raw, find which order_id appears more than once.
-- Expected: 1 row (1001, count 2).
SELECT order_id, COUNT(*) as duplicate_entry 
FROM orders_raw
GROUP BY order_id
HAVING COUNT(*) > 1;


-- Q3. From customers_raw, find the phone values that appear more than once.
-- Expected: 4 rows. Look at which phones they are. Does every one of them belong to a duplicate customer record?
SELECT phone, COUNT(*) as same_phone
FROM customers_raw
GROUP BY phone
HAVING COUNT(*) > 1;


-- Q5. Write a query that returns only the phones used by more than one different cust_id. Use COUNT(DISTINCT cust_id) in the HAVING.
-- Expected: 1 row (9876543215).
SELECT phone, COUNT(*) as row_count, COUNT(DISTINCT cust_id) as cust_count
FROM customers_raw
GROUP BY phone
HAVING COUNT(DISTINCT cust_id) > 1;


-- Q6. Do the same for email, ignoring upper and lower case. Use LOWER(email) in the GROUP BY.
-- Expected: 1 row (esha@mail.com). Before you run it, predict whether the NULL and empty-string emails will show up, and why.
SELECT LOWER(email), COUNT(*) as row_count, COUNT(DISTINCT cust_id) as cust_count
FROM customers_raw
WHERE email IS NOT NULL AND email <> ''
GROUP BY LOWER(email)
HAVING COUNT(DISTINCT cust_id) > 1;

