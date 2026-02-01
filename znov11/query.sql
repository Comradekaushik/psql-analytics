-- 📌Find subscribers who have recharged in the last 60 days but have no activity (no data, SMS, or voice) in the same period.




select distinct msisdn from recharges where recharge_date >'2025-06-01'
and msisdn in 
    (
    select t1.msisdn 
    from
            (
                select msisdn from (
                        select distinct msisdn ,
                            max(date) as lastdatausedate 
                        from datause group by msisdn
                )as sss where lastdatausedate < '2025-06-02'
            ) as t1

            join

            (
                select msisdn from (
                        select distinct msisdn ,
                            max(datelabel) as lastsmsdate
                        from sms group by msisdn
                )as sss where lastsmsdate < '2025-06-02' 
            ) as t2
            on t1.msisdn = t2.msisdn

            join

            (
                select msisdn from (
                        select distinct msisdn ,
                            max(event_date) as lastcall 
                        from voicein group by msisdn
                )as sss where lastcall < '2025-06-02' 
            ) as t3
            on t1.msisdn = t3.msisdn
    ) ;


--*---

select distinct msisdn 
from recharges 
where recharge_date >'2025-06-01' and msisdn in 
    (
    select t1.msisdn 
    from
            (
                select msisdn 
                from datause 
                group by msisdn
                having max(date) < '2025-06-02'     
            ) as t1
            join
            (
                select msisdn 
                from sms 
                group by msisdn
                having max(datelabel) < '2025-06-02'
            ) as t2
            on t1.msisdn = t2.msisdn
            join 
            (
                select msisdn 
                from voicein 
                group by msisdn
                having max(event_date) < '2025-06-02'
            ) as t3
            on t1.msisdn = t3.msisdn
    ) ;



-- 📌Identify subscribers whose daily data usage increased by more than 300% compared to the previous day.


select distinct msisdn
from (select msisdn,
             total_volume_mb,
             lag(total_volume_mb) over (partition by msisdn order by date) as previousdatause 
     from datause
) as t1 where (t1.total_volume_mb/t1.previousdatause) > 3;


-- 📌Find subscribers who ranked in the top 10% of recharge amount for three consecutive months.

select msisdn,sum(recharge_amount),extract(month from recharge_date) as rechargemonth from recharges group by (msisdn,extract(month from recharge_date));







-- 📌For each subscriber, calculate the average number of days between two consecutive recharges.


 select msisdn,
        avg(recharge_date-previousrecharge) as avggap 
 from (select msisdn,
              recharge_date,
              lag(recharge_date) over(partition by msisdn order by recharge_date)as previousrecharge 
      from recharges)as xyz
      where previousrecharge is not null 
      group by msisdn;



-- 📌Find subscribers whose increase in data usage was immediately followed (next day) by an increase in recharge amount.


select distinct x1.msisdn
from 
    (select msisdn,
            date from (select msisdn,
                              date,
                              total_volume_mb ,
                              lag(total_volume_mb) over (partition by msisdn order by date) as previousdaydatause 
                       from datause ) as t1 
                       where total_volume_mb > previousdaydatause and 
                       previousdaydatause is not null
    ) as x1 

join


    (select msisdn,
            recharge_date from (select msisdn ,
                                       recharge_date,
                                       recharge_amount,
                                       lag(recharge_amount) over (partition by msisdn order by recharge_date) as previousrechargeamount 
                                from recharges ) as t1 
                                where recharge_amount > previousrechargeamount and 
                                previousrechargeamount is not null
    ) as x2
on x1.msisdn = x2.msisdn and (x2.recharge_date - x1.date = 1); 
    