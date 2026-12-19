/*
SQL Query 08 — Refund Analysis by Month and Campaign

Мета запиту: аналіз динаміки повернення коштів
у розрізі місяців і маркетингових кампаній
та оцінка їхнього впливу на дохід.

Джерело даних:
- transactions — транзакції користувачів.

Ключові показники:
- Refund Transactions — кількість транзакцій повернення коштів;
- Refund Amount — сума повернень із від'ємним знаком;
- Refund Loss — абсолютна сума повернених коштів.

Методи: фільтрація, агрегація, ABS,
групування за календарними місяцями та кампаніями.

Особливості розрахунку:
- враховано лише транзакції типу refund;
- кампанія визначається на момент повернення коштів;
- суми повернень представлено у двох форматах
  для фінансового аналізу та візуалізації.
*/

SELECT
    DATE_FORMAT(t.`date`, '%Y-%m') AS transaction_month,
    t.campaign,

    COUNT(*) AS refund_transactions,

    ROUND(
        SUM(t.amount_usd),
        2
    ) AS refund_amount_usd,

    ROUND(
        ABS(SUM(t.amount_usd)),
        2
    ) AS refund_loss_usd

FROM transactions t

WHERE t.transaction_type = 'refund'

GROUP BY
    DATE_FORMAT(t.`date`, '%Y-%m'),
    t.campaign

ORDER BY
    transaction_month,
    refund_loss_usd DESC;
