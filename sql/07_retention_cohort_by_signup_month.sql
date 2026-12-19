/*
SQL Query 07 — Retention Cohort by Signup Month

Мета запиту: аналіз утримання користувачів
за когортами місяця реєстрації на основі платної активності.

Джерела даних:
- users — характеристики користувачів;
- transactions — транзакції користувачів.

Ключові показники:
- Cohort Month — місяць реєстрації користувачів;
- Month Number — порядковий номер місяця відносно реєстрації;
- Cohort Users — загальна кількість користувачів когорти;
- Retained Users — кількість користувачів із платною активністю;
- Retention Rate — частка користувачів когорти
  із платною активністю у відповідному місяці (%).

Методи: CTE, INNER JOIN, LEFT JOIN, COUNT DISTINCT,
когортний аналіз, робота з датами.

Особливості розрахунку:
- формування когорт за місяцем реєстрації;
- визначення платної активності за типами транзакцій
  first_payment, renewal та upgrade;
- розрахунок утримання відносно початкового розміру когорти;
- виключення повторного підрахунку користувачів
  у межах одного календарного місяця.
*/

WITH paid_activity AS (
    SELECT DISTINCT
        t.user_id,
        DATE_FORMAT(u.signup_date, '%Y-%m') AS cohort_month,
        DATE_FORMAT(t.`date`, '%Y-%m') AS activity_month,

        (
            YEAR(t.`date`) * 12 + MONTH(t.`date`)
        )
        -
        (
            YEAR(u.signup_date) * 12 + MONTH(u.signup_date)
        ) AS month_number

    FROM transactions t
    INNER JOIN users u
        ON t.user_id = u.user_id

    WHERE t.transaction_type IN (
        'first_payment', 'renewal', 'upgrade'
    )
),

cohort_size AS (
    SELECT
        DATE_FORMAT(signup_date, '%Y-%m') AS cohort_month,
        COUNT(DISTINCT user_id) AS cohort_users

    FROM users

    GROUP BY DATE_FORMAT(signup_date, '%Y-%m')
),

retention AS (
    SELECT
        cohort_month,
        month_number,
        COUNT(DISTINCT user_id) AS retained_users

    FROM paid_activity

    WHERE month_number >= 0

    GROUP BY
        cohort_month,
        month_number
)

SELECT
    r.cohort_month,
    r.month_number,
    cs.cohort_users,
    r.retained_users,

    ROUND(
        r.retained_users / NULLIF(cs.cohort_users, 0) * 100,
        2
    ) AS retention_pct

FROM retention r
LEFT JOIN cohort_size cs
    ON r.cohort_month = cs.cohort_month

ORDER BY
    r.cohort_month,
    r.month_number;
