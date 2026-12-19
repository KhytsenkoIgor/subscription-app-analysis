/*
SQL Query 06 — CAC, LTV and ROAS by Country and Channel

Мета запиту: аналіз юніт-економіки продукту та ефективності
маркетингових витрат у розрізі країн і каналів залучення.

Джерела даних:
- users — характеристики користувачів;
- transactions — транзакції користувачів;
- marketing_spend — маркетингові витрати.

Ключові показники:
- Total Users — загальна кількість користувачів;
- Total Revenue — дохід з урахуванням повернень;
- Marketing Spend — маркетингові витрати;
- CAC — вартість залучення одного користувача;
- Historical LTV — накопичений дохід на одного користувача;
- ROAS — окупність рекламних витрат;
- LTV/CAC — співвідношення цінності користувача
  та вартості його залучення.

Методи: CTE, LEFT JOIN, багаторівнева агрегація,
когортний аналіз за місяцем реєстрації.

Особливості розрахунку:
- попередня агрегація доходів і маркетингових витрат;
- виключення загальних витрат категорії Global;
- розрахунок CAC та LTV на всіх зареєстрованих користувачів;
- захист від ділення на нуль.

Обмеження розрахунку:
- не враховано маркетингові витрати за місяці,
  у яких відсутні реєстрації за відповідною
  країною та каналом залучення (178 USD).
*/

WITH user_revenue AS (
SELECT
u.user_id,
DATE_FORMAT(u.signup_date, '%Y-%m') AS signup_month,
u.country,
u.acquisition_channel,

    SUM(COALESCE(t.amount_usd, 0)) AS user_revenue_usd

FROM users u
LEFT JOIN transactions t
    ON u.user_id = t.user_id

GROUP BY
    u.user_id,
    DATE_FORMAT(u.signup_date, '%Y-%m'),
    u.country,
    u.acquisition_channel

),

cohort_agg AS (
SELECT
signup_month,
country,
acquisition_channel,

    COUNT(DISTINCT user_id) AS users_count,
    SUM(user_revenue_usd) AS revenue_usd

FROM user_revenue

GROUP BY
    signup_month,
    country,
    acquisition_channel

),

spend_agg AS (
SELECT
`month` AS spend_month,
country,
channel,
SUM(spend_usd) AS spend_usd

FROM marketing_spend

WHERE country <> 'Global'

GROUP BY
    `month`,
    country,
    channel

),

unit_economics_monthly AS (
SELECT
ca.signup_month,
ca.country,
ca.acquisition_channel,
ca.users_count,
ca.revenue_usd,
COALESCE(sa.spend_usd, 0) AS spend_usd

FROM cohort_agg ca
LEFT JOIN spend_agg sa
    ON ca.signup_month = sa.spend_month
   AND ca.country = sa.country
   AND ca.acquisition_channel = sa.channel

)

SELECT
country,
acquisition_channel,

SUM(users_count) AS total_users,

ROUND(SUM(revenue_usd), 2) AS total_revenue_usd,

ROUND(SUM(spend_usd), 2) AS marketing_spend_usd,

ROUND(
    SUM(spend_usd) / NULLIF(SUM(users_count), 0),
    2
) AS cac_usd,

ROUND(
    SUM(revenue_usd) / NULLIF(SUM(users_count), 0),
    2
) AS ltv_usd,

ROUND(
    SUM(revenue_usd) / NULLIF(SUM(spend_usd), 0),
    2
) AS roas,

ROUND(
    (
        SUM(revenue_usd) / NULLIF(SUM(users_count), 0)
    )
    /
    NULLIF(
        SUM(spend_usd) / NULLIF(SUM(users_count), 0),
        0
    ),
    2
) AS ltv_cac_ratio

FROM unit_economics_monthly

GROUP BY
country,
acquisition_channel

ORDER BY
ltv_cac_ratio DESC;
