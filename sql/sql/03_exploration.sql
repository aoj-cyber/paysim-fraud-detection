-- Drain rule: sender had money, ends at zero (TRANSFER and CASH_OUT)
  SELECT type, COUNT(*) AS flagged, SUM(is_fraud) AS fraud_caught, COUNT(*) - SUM(is_fraud) AS false_positives, ROUND(100.0 * SUM(is_fraud) / COUNT(*), 2) AS precision_pct FROM transactions WHERE type IN ('TRANSFER', 'CASH_OUT') AND old_balance_orig > 0 AND new_balance_orig = 0 GROUP BY type;

-- Fraud by simulated hour of day  
  SELECT step % 24 AS hour_of_day, COUNT(*) AS txns, SUM(is_fraud) AS fraud_txns, ROUND(100.0 * SUM(is_fraud) / COUNT(*), 3) AS fraud_pct FROM transactions WHERE type IN ('TRANSFER', 'CASH_OUT') GROUP BY step % 24 ORDER BY hour_of_day;

-- Fraud vs genuine amounts 
  SELECT type, is_fraud, COUNT(*) AS txns, ROUND(AVG(amount), 2) AS avg_amount, MIN(amount) AS min_amount, MAX(amount) AS max_amount FROM transactions WHERE type IN ('TRANSFER', 'CASH_OUT') GROUP BY type, is_fraud ORDER BY type, is_fraud;

-- Tighter drain rule: amount equals the whole old balance
  SELECT type, COUNT(*) AS flagged, SUM(is_fraud) AS fraud_caught, COUNT(*) - SUM(is_fraud) AS false_positives, ROUND(100.0 * SUM(is_fraud) / COUNT(*), 2) AS precision_pct FROM transactions WHERE type IN ('TRANSFER', 'CASH_OUT') AND old_balance_orig > 0 AND amount = old_balance_orig AND new_balance_orig = 0 GROUP BY type;

-- Drain rule limited to simulated hours 0-8
  SELECT type, COUNT(*) AS flagged, SUM(is_fraud) AS fraud_caught, COUNT(*) - SUM(is_fraud) AS false_positives, ROUND(100.0 * SUM(is_fraud) / COUNT(*), 2) AS precision_pct FROM transactions WHERE type IN ('TRANSFER', 'CASH_OUT') AND old_balance_orig > 0 AND new_balance_orig = 0 AND step % 24 < 9 GROUP BY type;

-- Drain rule by amount band
  SELECT CASE WHEN amount < 100000 THEN '1: under 100k' WHEN amount < 500000 THEN '2: 100k-500k' WHEN amount < 1000000 THEN '3: 500k-1M' WHEN amount < 2000000 THEN '4: 1M-2M' ELSE '5: 2M+' END AS amount_band, COUNT(*) AS txns, SUM(is_fraud) AS fraud_txns, ROUND(100.0 * SUM(is_fraud) / COUNT(*), 2) AS fraud_pct FROM transactions WHERE type IN ('TRANSFER', 'CASH_OUT') AND old_balance_orig > 0 AND new_balance_orig = 0 GROUP BY 1 ORDER BY 1;
