/*
SQL Query 02 — Subscription Funnel by Country

Мета запиту: побудова воронки підписки та розрахунок
конверсій між основними етапами в розрізі країн.

Етапи воронки:
Signup → Trial → First Payment → Renewal → Upgrade.

Джерела даних:
- users — характеристики користувачів;
- transactions — транзакції користувачів.

Методи: CTE, LEFT JOIN, умовна агрегація.

Особливості розрахунку:
- агрегація на рівні унікального користувача;
- окремий облік оплат без пробного періоду;
- визначення етапів за наявністю відповідних подій.
*/

WITH user_flags AS (
    SELECT
        user_id,
        MAX(CASE WHEN transaction_type = 'trial_start' THEN 1 ELSE 0 END) AS has_trial,
        MAX(CASE WHEN transaction_type = 'first_payment' THEN 1 ELSE 0 END) AS has_first_payment,
        MAX(CASE WHEN transaction_type = 'renewal' THEN 1 ELSE 0 END) AS has_renewal,
        MAX(CASE WHEN transaction_type = 'upgrade' THEN 1 ELSE 0 END) AS has_upgrade
    FROM transactions
    GROUP BY user_id
)

SELECT
    u.country,

    COUNT(DISTINCT u.user_id) AS signup_users,

    SUM(COALESCE(f.has_trial, 0)) AS trial_users,
    SUM(COALESCE(f.has_first_payment, 0)) AS first_payment_users,
    SUM(COALESCE(f.has_renewal, 0)) AS renewal_users,
    SUM(COALESCE(f.has_upgrade, 0)) AS upgrade_users,

    SUM(
        CASE 
            WHEN COALESCE(f.has_trial, 0) = 1
             AND COALESCE(f.has_first_payment, 0) = 1
            THEN 1 ELSE 0
        END
    ) AS trial_converted_to_paid_users,

    SUM(
        CASE 
            WHEN COALESCE(f.has_first_payment, 0) = 1
             AND COALESCE(f.has_trial, 0) = 0
            THEN 1 ELSE 0
        END
    ) AS paid_without_trial_users,

    ROUND(
        SUM(COALESCE(f.has_trial, 0)) 
        / COUNT(DISTINCT u.user_id) * 100,
        2
    ) AS signup_to_trial_pct,

    ROUND(
        SUM(
            CASE 
                WHEN COALESCE(f.has_trial, 0) = 1
                 AND COALESCE(f.has_first_payment, 0) = 1
                THEN 1 ELSE 0
            END
        ) / NULLIF(SUM(COALESCE(f.has_trial, 0)), 0) * 100,
        2
    ) AS trial_to_paid_pct,

    ROUND(
        SUM(
            CASE 
                WHEN COALESCE(f.has_first_payment, 0) = 1
                 AND COALESCE(f.has_renewal, 0) = 1
                THEN 1 ELSE 0
            END
        ) / NULLIF(SUM(COALESCE(f.has_first_payment, 0)), 0) * 100,
        2
    ) AS first_payment_to_renewal_pct,

    ROUND(
        SUM(
            CASE 
                WHEN COALESCE(f.has_renewal, 0) = 1
                 AND COALESCE(f.has_upgrade, 0) = 1
                THEN 1 ELSE 0
            END
        ) / NULLIF(SUM(COALESCE(f.has_renewal, 0)), 0) * 100,
        2
    ) AS renewal_to_upgrade_pct

FROM users u
LEFT JOIN user_flags f
    ON u.user_id = f.user_id
GROUP BY u.country
ORDER BY signup_users DESC;
