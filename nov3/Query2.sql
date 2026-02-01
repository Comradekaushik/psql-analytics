-- 📌Q2. Find the month-over-month revenue difference and growth percentage for each subscriber using LAG.



select msisdn,rechargemonth,totalmonthrecharge,
    lag(totalmonthrecharge)  over (partition by msisdn) as previousmonthrecharge ,
    (((totalmonthrecharge-previousmonthrecharge)*100)/previousmonthrecharge) as growth
    from (
        select msisdn,
            sum(recharge_amount) as totalmonthrecharge,
            extract(month from recharge_date) as rechargemonth 
            from recharges 
            group by (extract(month from recharge_date),msisdn)
        ) as xyz ;