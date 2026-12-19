/*
SQL Query 01 — Base Dataset

Мета запиту: формування базового набору даних
для подальшого продуктового та маркетингового аналізу.

Джерела даних:
- transactions — транзакції користувачів;
- users — характеристики користувачів;
- subscription_plans — тарифні плани.

Метод об'єднання таблиць: LEFT JOIN.
*/

SELECT
    t.transaction_id,
    t.user_id,
    t.`date` AS transaction_datetime,
    DATE(t.`date`) AS transaction_date,
    DATE_FORMAT(t.`date`, '%Y-%m') AS transaction_month,
    t.transaction_type,
    t.plan_id,
    sp.plan_name,
    sp.duration_days,
    sp.list_price_usd,
    t.amount_usd,
    t.campaign,

    u.signup_date,
    DATE_FORMAT(u.signup_date, '%Y-%m') AS signup_month,
    u.country,
    u.platform,
    u.acquisition_channel,
    u.age_group

FROM transactions t
LEFT JOIN users u
    ON t.user_id = u.user_id
LEFT JOIN subscription_plans sp
    ON t.plan_id = sp.plan_id;
