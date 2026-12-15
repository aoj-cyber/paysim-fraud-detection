-- Amounts by transaction type
  SELECT type, COUNT(*) AS txn_count, MIN(amount) AS min_amount, ROUND(AVG(amount), 2) AS avg_amount, MAX(amount) AS max_amount, SUM(CASE WHEN amount = 0 THEN 1 ELSE 0 END) AS zero_amount_txns FROM transactions GROUP BY type ORDER BY txn_count DESC;

 -- Distinct accounts
  SELECT COUNT(DISTINCT name_orig) AS distinct_senders, COUNT(DISTINCT name_dest) AS distinct_receivers FROM transactions;

-- Exact duplicate rows
  SELECT COUNT(*) AS duplicate_row_groups FROM (SELECT 1 FROM transactions GROUP BY step, type, amount, name_orig, name_dest, old_balance_orig, new_balance_orig, old_balance_dest, new_balance_dest HAVING COUNT(*) > 1) d;

 -- Sender balance mismatches
  SELECT type, COUNT(*) AS txns, SUM(CASE WHEN old_balance_orig - amount <> new_balance_orig THEN 1 ELSE 0 END) AS sender_balance_mismatch FROM transactions WHERE type <> 'CASH_IN' GROUP BY type ORDER BY txns DESC;

 -- Built-in fraud flag vs actual fraud
  SELECT is_fraud, is_flagged_fraud, COUNT(*) AS txns FROM transactions GROUP BY is_fraud, is_flagged_fraud ORDER BY is_fraud, is_flagged_fraud;

-- Zero-amount transactions
  SELECT is_fraud, COUNT(*) AS txns FROM transactions WHERE amount = 0 GROUP BY is_fraud;

-- Sender zero balances
  SELECT type, is_fraud, COUNT(*) AS txns, SUM(CASE WHEN old_balance_orig = 0 THEN 1 ELSE 0 END) AS sender_old_balance_zero, SUM(CASE WHEN new_balance_orig = 0 THEN 1 ELSE 0 END) AS sender_new_balance_zero FROM transactions WHERE type IN ('TRANSFER', 'CASH_OUT') GROUP BY type, is_fraud ORDER BY type, is_fraud;
