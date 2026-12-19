/*
SQL Query 09.1 — Black Friday Price Check

Мета запиту: аналіз фактичних цін продажу
та відхилень від базової вартості тарифних планів
у листопаді 2024 року в межах дослідження Black Friday.

Джерела даних:
- transactions — транзакції користувачів;
- subscription_plans — тарифні плани.

Ключові показники:
- List Price — базова вартість тарифного плану;
- Sale Price — фактична ціна продажу;
- Discount Amount — абсолютна різниця між цінами;
- Discount Percentage — відносна різниця між цінами (%).

Методи: LEFT JOIN, фільтрація за датами,
розрахунок абсолютних і відносних показників.

Особливості розрахунку:
- враховано лише позитивні платні транзакції;
- період аналізу — листопад 2024 року;
- враховано можливість регіонального ціноутворення
  під час інтерпретації результатів;
- захист від ділення на нуль.
*/

SELECT
    t.user_id,
    DATE(t.`date`) AS transaction_date,
    COALESCE(t.campaign, 'No campaign') AS campaign,
    sp.plan_id,
    sp.plan_name,
    sp.list_price_usd AS list_price_usd,

    ROUND(
        t.amount_usd,
        2
    ) AS sale_price_usd,

    ROUND(
        sp.list_price_usd - t.amount_usd,
        2
    ) AS discount_amount_usd,

    ROUND(
        (1 - t.amount_usd / NULLIF(sp.list_price_usd, 0)) * 100,
        2
    ) AS discount_pct

FROM transactions t
LEFT JOIN subscription_plans sp
    ON t.plan_id = sp.plan_id

WHERE t.`date` >= '2024-11-01'
  AND t.`date` < '2024-12-01'
  AND t.amount_usd > 0
  AND t.transaction_type IN (
      'first_payment', 'renewal', 'upgrade'
  )

ORDER BY
    discount_pct DESC,
    transaction_date,
    t.user_id;
