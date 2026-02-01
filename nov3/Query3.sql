
Select * from (SELECT
    *,
    (LEAD(recharge_date) OVER (
        PARTITION BY msisdn
        ORDER BY recharge_date
    ) - recharge_date) AS difference 
FROM
    recharges) as xyz where xyz.difference > 3;

