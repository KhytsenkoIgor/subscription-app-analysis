/*
SQL Query 09.2 — Black Friday Cohort Base Dataset

Мета запиту: формування базового набору даних
для порівняльного аналізу утримання та LTV
користувачів у межах дослідження Black Friday.

Джерела даних:
- users — характеристики користувачів;
- transactions — транзакції користувачів;
- subscription_plans — тарифні плани.

Критерії формування когорти Black Friday:
- період покупки — листопад 2024 року;
- тарифний план — Annual;
- маркетингова кампанія — Discount;
- сума транзакції більша за нуль.

Сегментація користувачів:
- Black Friday — користувачі, які відповідають критеріям акції;
- Other users — решта платних користувачів.

Методи: вкладений запит, CASE WHEN, JOIN,
LEFT JOIN, фільтрація та робота з датами.

Особливості вибірки:
- сегментація здійснюється на рівні користувача;
- враховано позитивні платежі за весь доступний період;
- повернення коштів виключено;
- подальший розрахунок Retention та LTV
  виконується в Google Sheets.
*/

SELECT
    u.user_id,
    u.signup_date,
    DATE_FORMAT(u.signup_date, '%Y-%m') AS signup_month,
    u.country,
    u.platform,
    u.acquisition_channel,
    u.age_group,

    CASE
        WHEN u.user_id IN (
            SELECT DISTINCT
                t2.user_id

            FROM transactions t2
            JOIN subscription_plans sp2
                ON t2.plan_id = sp2.plan_id

            WHERE t2.campaign = 'Discount'
              AND sp2.plan_name = 'Annual'
              AND t2.amount_usd > 0
              AND t2.`date` >= '2024-11-01'
              AND t2.`date` < '2024-12-01'
        )
        THEN 'Black Friday'
        ELSE 'Other users'
    END AS user_group,

    t.transaction_id,
    t.`date` AS transaction_datetime,
    DATE(t.`date`) AS transaction_date,
    DATE_FORMAT(t.`date`, '%Y-%m') AS transaction_month,
    t.transaction_type,
    t.amount_usd,
    t.campaign,

    sp.plan_id,
    sp.plan_name,
    sp.list_price_usd

FROM users u
LEFT JOIN transactions t
    ON u.user_id = t.user_id
LEFT JOIN subscription_plans sp
    ON t.plan_id = sp.plan_id

WHERE t.transaction_type IN (
    'first_payment', 'renewal', 'upgrade'
)
  AND t.amount_usd > 0

ORDER BY
    user_group,
    u.user_id,
    t.`date`;
