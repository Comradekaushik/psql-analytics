
-- 📌 Find top 5 of subscribers by recharge frequency done in a month

select distinct msisdn,
       rechargemonth,
       rank
 from(
       select msisdn,
              rechargemonth,
              monthrechargefrequency,
              dense_rank() over (partition by rechargemonth order by monthrechargefrequency desc) as rank
       from (
              select msisdn,
                     extract(month from recharge_date ) as rechargemonth,
                     count(*) over(partition by msisdn, extract(month from recharge_date)) as monthrechargefrequency
              from recharges       
       )as abc
 ) as t3 where rank <= 5 order by rechargemonth,rank;



-- 📌 Find subscribers whose last recharge amount was lowest of all

select msisdn
from (
        select msisdn,
               recharge_date,
               recharge_amount,
               min(recharge_amount) over(partition by msisdn ) as minrecharge,
               rank() over (partition by msisdn  order by recharge_date desc) as daynumreverse
        from recharges
     ) as xyz 
where daynumreverse = 1 and recharge_amount=minrecharge ;



--**newAttempt**--

select msisdn from
       (select
              msisdn,
              recharge_date,
              recharge_amount,
              min(recharge_amount)  over (partition by msisdn ) as least_amt,
              max(recharge_date) over (partition by msisdn) as last_date
       from recharges) as xyz 
where xyz.recharge_date = xyz.last_date and xyz.recharge_amount = xyz.least_amt ;
       



-- 📌 Find recharges made within 1 day of a call
 
 
 ---*---

 

 select t1.msisdn,
        t1.event_date,
        t2.recharge_date,
        t2.recharge_amount 
 from
       (select a.msisdn,
               v.event_date 
       from analysis10k as a left join
       voiceinsmall as v on a.msisdn = v.msisdn 
       where v.msisdn is not null
       )  as t1 join
       (select a.msisdn,
               r.recharge_date,
               r.recharge_amount 
       from analysis10k as a left join
       rechargessmall as r on a.msisdn = r.msisdn 
       where r.msisdn is not null
       ) as t2 on (t1.msisdn = t2.msisdn) and (t2.recharge_date-t1.event_date) <= 1;



