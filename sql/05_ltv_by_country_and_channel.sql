/*
SQL Query 05 — LTV by Country and Channel

Мета запиту: оцінка фактичної цінності користувачів
у розрізі країн і каналів залучення.

Джерела даних:
- users — характеристики користувачів;
- transactions — транзакції користувачів.

Ключові показники:
- Total Users — загальна кількість користувачів;
- Paying Users — кількість унікальних платних користувачів;
- Total Revenue — загальний дохід з урахуванням повернень;
- Historical LTV — накопичений дохід на одного користувача;
- Paid User Rate — частка платних користувачів (%).

Методи: LEFT JOIN, умовна агрегація, COUNT DISTINCT.

Особливості розрахунку:
- враховано всіх зареєстрованих користувачів;
- враховано повернення коштів;
- LTV розраховано за весь доступний період спостереження.
*/

SELECT
    u.country,
    u.acquisition_channel,

    COUNT(DISTINCT u.user_id) AS total_users,

    COUNT(DISTINCT CASE
        WHEN t.transaction_type IN ('first_payment', 'renewal', 'upgrade')
        THEN u.user_id
    END) AS paying_users,

    ROUND(
        SUM(COALESCE(t.amount_usd, 0)),
        2
    ) AS total_revenue_usd,

    ROUND(
        SUM(COALESCE(t.amount_usd, 0))
        / NULLIF(COUNT(DISTINCT u.user_id), 0),
        2
    ) AS ltv_usd,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN t.transaction_type IN ('first_payment', 'renewal', 'upgrade')
            THEN u.user_id
        END)
        / NULLIF(COUNT(DISTINCT u.user_id), 0) * 100,
        2
    ) AS paid_user_rate_pct

FROM users u
LEFT JOIN transactions t
    ON u.user_id = t.user_id

GROUP BY
    u.country,
    u.acquisition_channel

ORDER BY
    ltv_usd DESC;
