DROP TABLE IF EXISTS transactions;

CREATE TABLE transactions (
    txn_id            BIGSERIAL PRIMARY KEY,
    step              INTEGER       NOT NULL CHECK (step > 0),          -- 1 step = 1 hour
    type              VARCHAR(20)   NOT NULL,                           -- CASH_IN, CASH_OUT, DEBIT, PAYMENT, TRANSFER
    amount            NUMERIC(14,2) NOT NULL CHECK (amount >= 0),
    name_orig         VARCHAR(20)   NOT NULL,                           -- sender
    old_balance_orig  NUMERIC(14,2) NOT NULL,
    new_balance_orig  NUMERIC(14,2) NOT NULL,
    name_dest         VARCHAR(20)   NOT NULL,                           -- receiver
    old_balance_dest  NUMERIC(14,2) NOT NULL,
    new_balance_dest  NUMERIC(14,2) NOT NULL,
    is_fraud          SMALLINT      NOT NULL CHECK (is_fraud IN (0, 1)),
    is_flagged_fraud  SMALLINT      NOT NULL CHECK (is_flagged_fraud IN (0, 1))

\copy transactions (step, type, amount, name_orig, old_balance_orig, new_balance_orig, name_dest, old_balance_dest, new_balance_dest, is_fraud, is_flagged_fraud) FROM 'C:/paysim/paysim.csv' WITH (FORMAT csv, HEADER true)

  SELECT COUNT(*)                                   AS total_rows,
       SUM(is_fraud)                              AS fraud_rows,
       ROUND(100.0 * SUM(is_fraud) / COUNT(*), 3) AS fraud_pct,
       MIN(step)                                  AS first_step,
       MAX(step)                                  AS last_step
FROM transactions;

-- Fraud should appear only in TRANSFER and CASH_OUT
SELECT type,
       COUNT(*)      AS txn_count,
       SUM(is_fraud) AS fraud_count
FROM transactions
GROUP BY type
ORDER BY txn_count DESC;
