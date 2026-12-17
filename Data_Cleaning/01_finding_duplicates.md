# Concept 1: Finding Duplicates (MySQL 8.0)

**Topic:** Data cleaning > Deduplication
**Tables used:** `customers_raw`, `orders_raw` (see `setup.sql`)
**Goal:** Learn to *find* duplicates before removing them. Every dedupe starts here.

---

## 1. Why find duplicates first?

Removing data without understanding it is risky. Before deleting anything, answer:

1. Which keys repeat?
2. How many times?
3. What kind of duplicate is it (exact copy, or different versions of the same record)?

---

## 2. Core idea: GROUP BY (sorting into piles)

`GROUP BY` puts rows with the same value into one pile. `COUNT(*)` counts the rows in each pile.

```sql
SELECT cust_id, COUNT(*) AS cnt
FROM customers_raw
GROUP BY cust_id;
```

| pile (cust_id) | rows |
|---|---|
| 1 | 2 |
| 2 | 1 |
| 3 | 2 |
| 4 | 2 |
| 5 | 1 |
| 6 | 1 |
| NULL | 1 |

---

## 3. Keeping only duplicate piles: HAVING

A pile with more than 1 row means a duplicate.

```sql
SELECT cust_id, COUNT(*) AS duplicate_entry
FROM customers_raw
GROUP BY cust_id
HAVING COUNT(*) > 1;
```

**Result:** ids 1, 3, 4, each with count 2.

### The reusable pattern

```sql
SELECT <column that defines "same">, COUNT(*)
FROM <table>
GROUP BY <column that defines "same">
HAVING COUNT(*) > 1;
```

Only one thing changes between problems: **which column defines "same"**.

| Problem | Column(s) |
|---|---|
| Duplicate customers | `cust_id` |
| Duplicate orders | `order_id` |
| Shared phone numbers | `phone` |

---

## 4. WHERE vs HAVING

| | Runs | Filters |
|---|---|---|
| `WHERE` | before grouping | individual rows |
| `HAVING` | after grouping | groups (piles) |

`WHERE COUNT(*) > 1` is invalid because counting has not happened yet when WHERE runs.

---

## 5. Two kinds of duplicates

| Type | Example | Meaning |
|---|---|---|
| **Technical duplicate** | cust_id 4 appears twice, all columns identical | Same record loaded twice |
| **Business duplicate** | phone 9876543215 belongs to cust_id 5 and 6 | Different records that may be the same person; needs a rule or human decision |

`COUNT(*)` alone cannot tell them apart. Use `COUNT(DISTINCT ...)`.

---

## 6. COUNT(*) vs COUNT(column) vs COUNT(DISTINCT column)

| Function | Counts | On `cust_id` |
|---|---|---|
| `COUNT(*)` | every row, including NULLs | 10 |
| `COUNT(cust_id)` | rows where `cust_id` is **not NULL** | 9 |
| `COUNT(DISTINCT cust_id)` | different non-NULL values | 6 |

- 10 to 9: Gokul's `cust_id` is NULL and `COUNT(column)` skips NULLs.
- 9 to 6: ids 1, 3 and 4 each appear twice.

**Duplicate rows by key = `COUNT(key) - COUNT(DISTINCT key)`**
Here: `9 - 6 = 3`. Gokul is not included, because `COUNT(cust_id)` already excludes him.

**Quick health check before deduping:**

```sql
SELECT COUNT(*)                AS total_rows,
       COUNT(cust_id)          AS non_null_ids,
       COUNT(DISTINCT cust_id) AS unique_ids
FROM customers_raw;
```

If `non_null_ids = unique_ids`, the key is unique and there are no duplicates by that key.

---

## 7. Technical vs business duplicates in one query

```sql
SELECT phone,
       COUNT(*)                AS row_count,
       COUNT(DISTINCT cust_id) AS customer_count
FROM customers_raw
GROUP BY phone
HAVING COUNT(*) > 1;
```

| phone | row_count | customer_count | Meaning |
|---|---|---|---|
| 9876543210 | 2 | 1 | same customer repeated |
| +91 9876543212 | 2 | 1 | same customer repeated |
| 12345 | 2 | 1 | same customer repeated |
| 9876543215 | 2 | 2 | **different customers share a phone** |

To return **only** business duplicates, filter on the distinct count:

```sql
SELECT phone, COUNT(*) AS row_count, COUNT(DISTINCT cust_id) AS cust_count
FROM customers_raw
GROUP BY phone
HAVING COUNT(DISTINCT cust_id) > 1;
```

**Key lesson:** what you put in `HAVING` decides which kind of duplicate you find.

Note: `GROUP BY cust_id, phone` does **not** find shared phones. Each (cust_id, phone) pair becomes its own pile, so the sharing is hidden.

---

## 8. Case-insensitive duplicates

```sql
SELECT LOWER(email) AS email_lower,
       COUNT(*) AS row_count,
       COUNT(DISTINCT cust_id) AS cust_count
FROM customers_raw
GROUP BY LOWER(email)
HAVING COUNT(DISTINCT cust_id) > 1;
```

**Result:** `esha@mail.com` (cust_id 5 and 6).

---

## 9. NULL and empty string traps

- `GROUP BY` puts all NULLs into **one pile**. Two different customers with NULL emails would look like "sharing an email".
- An empty string `''` is **not** NULL. It is a real value and is counted by `COUNT(column)`.
- Safe pattern: filter them out before grouping.

```sql
SELECT LOWER(TRIM(email)) AS email_clean, COUNT(DISTINCT cust_id) AS cust_count
FROM customers_raw
WHERE email IS NOT NULL AND TRIM(email) <> ''
GROUP BY LOWER(TRIM(email))
HAVING COUNT(DISTINCT cust_id) > 1;
```

---

## 10. Collation affects what counts as "different"

MySQL's default collation is **case-insensitive**, so `ARUN@MAIL.COM` and `arun@mail.com` are treated as the same in `DISTINCT` and `GROUP BY`.

```sql
SELECT COUNT(DISTINCT email) FROM customers_raw;               -- 6 (case-insensitive default)
SELECT COUNT(DISTINCT LOWER(TRIM(email))) FROM customers_raw;  -- 6 in any collation
```

Always normalize with `LOWER(TRIM(...))` before comparing, so results do not depend on database settings.

---

## 11. Summary cheat sheet

| Goal | Query pattern |
|---|---|
| Which keys repeat? | `GROUP BY key HAVING COUNT(*) > 1` |
| Is a value shared by different entities? | `HAVING COUNT(DISTINCT entity_id) > 1` |
| How many duplicate rows exist? | `COUNT(key) - COUNT(DISTINCT key)` |
| Ignore case and spaces | `GROUP BY LOWER(TRIM(col))` |
| Avoid NULL/empty piles | `WHERE col IS NOT NULL AND TRIM(col) <> ''` |

## 12. Interview questions covered

1. How do you find duplicate records in a table?
2. What is the difference between `WHERE` and `HAVING`?
3. What is the difference between `COUNT(*)`, `COUNT(column)` and `COUNT(DISTINCT column)`?
4. How do you find values shared by different customers?
5. How does `GROUP BY` treat NULLs?

## 13. Practice completed

| Question | Topic | Status |
|---|---|---|
| Q1 | Duplicate `cust_id` | Done |
| Q2 | Duplicate `order_id` | Done |
| Q3 | Repeated phones | Done |
| Q5 | Phones shared by different customers (`HAVING COUNT(DISTINCT ...)`) | Reviewed |
| Q6 | Case-insensitive email duplicates | Done |
| Q9, Q10 | COUNT variations and duplicate row formula | Reviewed |

**Next:** Concept 2, Removing exact duplicates with `DISTINCT`.
