-- 📌Q3. Using LEAD, find the next recharge date and number of days between consecutive recharges.


select msisdn,lead(recharge_date) over (
    partition by msisdn
    order by recharge_date
) as next_recharge_date,lead(recharge_date) over (
    partition by msisdn
    order by recharge_date
)-recharge_date as gap from recharges;


