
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
        select *,
                min(recharge_amount) over(partition by msisdn ) as minrecharge,
                rank() over (partition by msisdn  order by recharge_date desc) as daynumreverse
        from recharges
     ) as xyz 
where daynumreverse = 1 and recharge_amount=minrecharge ;


-- 📌 Find recharges made within 1 day of a call

-------------------+------------------------
--  msisdn         | bigint                 
--  event_date     | date                   
--  call_direction | character varying(100) 
--  call_type      | character varying(100) 
--  total_cost     | numeric                
--  total_duration | numeric


--------------------+---------+
--  msisdn          | bigint  
--  recharge_date   | date    
--  recharge_amount | numeric 





 
 --**DEADLOCK💀FREEZE**--
 
 select t1.msisdn,t1.event_date,t2.recharge_date from

 (select a.msisdn,v.event_date from analysis10k as a left join
 voicein as v on a.msisdn = v.msisdn where v.msisdn is not null)  as t1 join
 (select a.msisdn,r.recharge_date from analysis10k as a left join
 recharges as r on a.msisdn = r.msisdn where r.msisdn is not null) as t2 on (t1.msisdn = t2.msisdn) and (t1.event_date- t2.recharge_date) <= 1;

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
       ) as t2 on (t1.msisdn = t2.msisdn) and (t1.event_date- t2.recharge_date) <= 1;



--**better**--

select 
       v.msisdn,
       v.event_date,
       r.recharge_date
from 
       voicein v
       join 
       recharges r 
       on v.msisdn = r.msisdn
where
       (v.event_date - r.recharge_date) <= 1
       and v.msisdn in (select msisdn from analysis10k);



        select distinct msisdn , sum(pack_amount) over(partition by msisdn) as revenue from packs;

        