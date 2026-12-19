/*
SQL Query 03 — Revenue by Month

Мета запиту: аналіз щомісячної динаміки доходів,
платіжної активності користувачів та повернень коштів.

Джерело даних:
- transactions — транзакції користувачів.

Ключові показники:
- Net Revenue — дохід з урахуванням повернень;
- Gross Revenue — загальна сума позитивних платежів;
- Refunds — сума повернених коштів;
- Paying Users — кількість унікальних платних користувачів;
- Transactions Count — загальна кількість транзакцій.

Методи: умовна агрегація, COUNT DISTINCT,
групування за календарними місяцями.
*/

SELECT
    DATE_FORMAT(t.`date`, '%Y-%m') AS transaction_month,

    ROUND(SUM(t.amount_usd), 2) AS net_revenue_usd,

    ROUND(
        SUM(CASE 
            WHEN t.amount_usd > 0 
            THEN t.amount_usd 
            ELSE 0 
        END),
        2
    ) AS gross_revenue_usd,

    ROUND(
        SUM(CASE 
            WHEN t.transaction_type = 'refund' 
            THEN t.amount_usd 
            ELSE 0 
        END),
        2
    ) AS refund_usd,

    COUNT(DISTINCT CASE 
        WHEN t.transaction_type IN ('first_payment', 'renewal', 'upgrade')
        THEN t.user_id
    END) AS paying_users,

    COUNT(*) AS transactions_count

FROM transactions t
GROUP BY DATE_FORMAT(t.`date`, '%Y-%m')
ORDER BY transaction_month;
