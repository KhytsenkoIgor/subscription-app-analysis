/*
SQL Query 04 — Trial-to-Paid Conversion by Country and Channel

Мета запиту: оцінка конверсії з пробного періоду
в першу оплату в розрізі країн і каналів залучення.

Джерела даних:
- users — характеристики користувачів;
- transactions — транзакції користувачів.

Ключові показники:
- Trial Users — кількість користувачів, які розпочали пробний період;
- Converted to Paid Users — кількість користувачів, які перейшли до оплати;
- Trial-to-Paid Conversion Rate — конверсія з пробного періоду в оплату (%).

Методи: CTE, LEFT JOIN, умовна агрегація, COUNT DISTINCT.

Особливості розрахунку:
- визначення дати першого пробного періоду та першої оплати;
- перевірка хронологічної послідовності подій;
- виключення прямих оплат без пробного періоду з розрахунку конверсії.
*/

WITH user_dates AS (
    SELECT
        user_id,

        MIN(CASE
            WHEN transaction_type = 'trial_start'
            THEN `date`
        END) AS first_trial_date,

        MIN(CASE
            WHEN transaction_type = 'first_payment'
            THEN `date`
        END) AS first_payment_date

    FROM transactions
    GROUP BY user_id
)

SELECT
    u.country,
    u.acquisition_channel,

    COUNT(DISTINCT CASE
        WHEN ud.first_trial_date IS NOT NULL
        THEN u.user_id
    END) AS trial_users,

    COUNT(DISTINCT CASE
        WHEN ud.first_trial_date IS NOT NULL
         AND ud.first_payment_date IS NOT NULL
         AND ud.first_payment_date >= ud.first_trial_date
        THEN u.user_id
    END) AS converted_to_paid_users,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN ud.first_trial_date IS NOT NULL
             AND ud.first_payment_date IS NOT NULL
             AND ud.first_payment_date >= ud.first_trial_date
            THEN u.user_id
        END)
        / NULLIF(
            COUNT(DISTINCT CASE
                WHEN ud.first_trial_date IS NOT NULL
                THEN u.user_id
            END),
            0
        ) * 100,
        2
    ) AS trial_to_paid_conversion_pct

FROM users u
LEFT JOIN user_dates ud
    ON u.user_id = ud.user_id

GROUP BY
    u.country,
    u.acquisition_channel

ORDER BY
    trial_to_paid_conversion_pct DESC,
    trial_users DESC;
