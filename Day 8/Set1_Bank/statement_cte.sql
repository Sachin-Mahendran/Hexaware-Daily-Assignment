-- Set 1, Task 4: Monthly statement using a CTE (run transfer.sql first)
USE bank_db;

-- LAG is calculated on all transactions first, then we filter the month.
-- This way the first row of October still shows September's closing balance.
WITH all_txns AS (
    SELECT
        account_id,
        txn_id,
        txn_date,
        description,
        amount,
        LAG(balance_after) OVER (PARTITION BY account_id ORDER BY txn_date, txn_id) AS previous_balance,
        balance_after
    FROM account_txns
)
SELECT
    account_id,
    ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY txn_date, txn_id) AS sl_no,
    txn_date,
    description,
    amount,
    COALESCE(previous_balance, 0) AS previous_balance,
    balance_after
FROM all_txns
WHERE txn_date >= '2026-10-01' AND txn_date < '2026-11-01'
ORDER BY account_id, sl_no;
