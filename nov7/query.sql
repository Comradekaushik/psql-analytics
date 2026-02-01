--📌Q1. Find top 10 subscribers with the highest number of distinct activity days across voice, data, SMS, recharge, and MFS.

-- Table "public.recharges"
    --  Column      |  Type   | 
--------------------+---------+
--  msisdn          | bigint  |
--  recharge_date   | date    |
--  recharge_amount | numeric |

select msisdn,
       recharge_date,
       lead(recharge_date) over (partition by msisdn) 
from recharges;


select msisdn,totaldays from (select msisdn,count(distinct event_date) as totaldays from voicein group by (msisdn)) as xyz order by totaldays desc limit 10;

select msisdn,totaldays from (select msisdn,count(distinct event_date) as totaldays from voiceout group by (msisdn)) as xyz order by totaldays desc limit 10;

select msisdn,totaldays from (select msisdn,count(distinct date) as totaldays from datause group by (msisdn)) as xyz order by totaldays desc limit 10;

select msisdn,totaldays from (select msisdn,count(distinct datelabel) as totaldays from sms group by (msisdn)) as xyz order by totaldays desc limit 10;

select msisdn,totaldays from (select msisdn,count(distinct pack_purchase_date) as totaldays from packs group by (msisdn)) as xyz order by totaldays desc limit 10;

select msisdn,totaldays from (select msisdn,count(distinct date) as totaldays from mfs group by (msisdn)) as xyz order by totaldays desc limit 10;

select msisdn,totaldays from (select msisdn,count(distinct recharge_date) as totaldays from recharges group by (msisdn)) as xyz order by totaldays desc limit 10;


--📌Q2. Find subscribers who used any service every day without a break of more than 2 days during the last 30 days.

-- (voice and data use service)



 select distinct msisdn from( 
        select msisdn 
        from analysis10k 
        where msisdn not in 
                (select distinct msisdn 
                from (select msisdn,
                        event_date,
                        lead(event_date) over (partition by msisdn order by event_date) as nextdate,
                        min(event_date)  over (partition by msisdn ) as firstdateofactivityinprev30days 
                from voicein 
                where event_date > '2025-07-01'
                ) as t1 where (nextdate - event_date) > 2 or firstdateofactivityinprev30days > '2025-07-04'
                )

union

        select msisdn 
        from analysis10k 
        where msisdn not in 
                (select distinct msisdn 
                from (select msisdn,
                             date,
                             lead(date) over (partition by msisdn order by date) as nextdate,
                             min(date)  over (partition by msisdn ) as firstdateofactivityinprev30days 
                from datause 
                where date > '2025-07-01'
                ) as t1 where (nextdate - date) > 2 or firstdateofactivityinprev30days > '2025-07-04'
                )
) as combined;


--📌Q3. For each subscriber, calculate cumulative recharge amount over time and find the month in which they first recharged.

select msisdn,
       recharge_date,
       recharge_amount,
       sum(recharge_amount) over (partition by msisdn order by recharge_date) as cumulativesum ,
       extract(month from (min(recharge_date) over (partition by msisdn))) as firstmonthofrecharge 
from recharges;


--📌Q4. Rank subscribers based on their data usage (GB) divided by total voice duration (minutes) ratio.
select xyz.msisdn,
       round(((totaldataused/1024)/totalduration),20) as ratio,
       rank() over (order by ((totaldataused/1024)/totalduration) desc)
from (
    select t1.msisdn,
           totaldataused,
           totalduration 
           from
                (select msisdn,
                        sum(total_volume_mb) as totaldataused 
                from datause
                group by msisdn) as t1
                join 
                (select msisdn,
                        sum(total_duration) as totalduration
                from voicein
                group by msisdn)as t2 
                on t1.msisdn = t2.msisdn
     )  as xyz;




--📌Q5. Identify Subscribers with Declining Recharge Pattern

-- over 3 recharges
select msisdn
from(
        select  msisdn, 
                recharge_amount,
                lead(recharge_amount) over (partition by msisdn order by recharge_date) as nextrecharge,
                lead(recharge_amount,2) over (partition by msisdn order by recharge_date) as next2ndrecharge,
                lead(recharge_amount,3) over (partition by msisdn order by recharge_date) as next3rdrecharge 
        from recharges
    ) as xyz
where recharge_amount is not null and recharge_amount > nextrecharge
and nextrecharge is not null and nextrecharge > next2ndrecharge
and next2ndrecharge is not null and next2ndrecharge > next3rdrecharge ;









--📌Q6. Find Subscribers with Unused Active Packs (No spent or usage in last 30 days).

select msisdn 
from analysis10k 
where msisdn not in 

        (select r1.msisdn 
        from(
                (select distinct msisdn 
                from(select msisdn,
                        max(recharge_date) over (partition by msisdn) as lastrechargedate 
                from recharges
                ) as t1
                where lastrechargedate < '2025-07-02'
                ) as r1

                join

                (select distinct msisdn 
                from(select msisdn,
                        max(event_date) over (partition by msisdn) as lastincomingdate 
                from voicein
                ) as t1
                where lastincomingdate < '2025-07-02' 
                ) as vi1

                on r1.msisdn = vi1.msisdn

                join

                (select distinct msisdn 
                from(select msisdn,
                        max(event_date) over (partition by msisdn) as lastoutgoingdate
                from voiceout
                ) as t1
                where lastoutgoingdate < '2025-07-02' 
                ) as vo1

                on vi1.msisdn = vo1.msisdn

                join



                (select distinct msisdn 
                from(select msisdn,
                        max(pack_purchase_date) over (partition by msisdn) as lastpackpurchasedate 
                from packs
                ) as t1
                where lastpackpurchasedate  < '2025-07-02' 
                ) as p1

                on vo1.msisdn = p1.msisdn

                join

                (select distinct msisdn 
                from(select msisdn,
                        max(datelabel) over (partition by msisdn) as lastsmsdate
                from sms
                ) as t1
                where lastsmsdate  < '2025-07-02' 
                ) as s1

                on p1.msisdn = s1.msisdn
                join

                (select distinct msisdn 
                from(select msisdn,
                        max(date) over (partition by msisdn) as lastdatausedate
                from datause
                ) as t1
                where lastdatausedate  < '2025-07-02' 
                ) as d1
                on s1.msisdn = d1.msisdn
           )
        );




--Q7. 📌Compute Monthly ARPU Trend (Average Revenue Per User)

select d1.revenuemonth,
       d1.average_datause_pu,
       r1.average_recharge_pu,
       s1.avergae_smscost_pu 
from
        -- datause arpu 

        (select revenuemonth,
                avg(revenuesum) as average_datause_pu
        from 
                (select msisdn,
                        extract(month from date) as revenuemonth,
                        sum(total_payg_cost) as revenuesum 
                from datause group by (msisdn,extract(month from date))
                ) as t1
                group by revenuemonth
        ) as d1 join

        --recharge arpu

        (select revenuemonth,
                avg(revenuesum) as average_recharge_pu
        from 
                (select msisdn,
                        extract(month from recharge_date) as revenuemonth,
                        sum(recharge_amount) as revenuesum 
                        from recharges group by (msisdn,extract(month from recharge_date))
                )as t1 
                group by revenuemonth
        ) as r1 on d1.revenuemonth = r1.revenuemonth join

        --sms arpu
        
        (select revenuemonth,
                avg(revenuesum) as avergae_smscost_pu
        from 
                (select msisdn,
                        extract(month from datelabel) as revenuemonth,
                        sum(total_payg_outgoing_cost) as revenuesum 
                        from sms group by (msisdn,extract(month from datelabel))
                ) as t1 
                group by revenuemonth
        )
        as s1 on r1.revenuemonth = s1.revenuemonth;
 


--📌Q8. Identify Subscribers Whose Data Usage Increased but Voice Usage Dropped

select d.msisdn 
from(
        (select msisdn 
        from (
                select msisdn,
                       total_volume_per_month AS month1,
                       lead(total_volume_per_month) over (partition by msisdn ) AS month2 ,
                       lead(total_volume_per_month,2) over (partition by msisdn ) AS month3,
                       lead(total_volume_per_month,3) over (partition by msisdn  ) AS month4
                from (
                        select msisdn,
                               extract(month from date) AS datamonth,
                               SUM(total_volume_mb) AS total_volume_per_month
                        from datause
                        GROUP BY msisdn, extract(month from date)
                ) as t1 
             ) as t2 where month1 is not null and
                month2 is not null and
                month3 is not null and
                month4 is not null and
                month1 < month2 and
                month2 < month3 and
                month3 < month4) as d

        join

        (select msisdn 
        from (
                select msisdn,
                       total_duration_per_month AS month1,
                       lead(total_duration_per_month) over (partition by msisdn ) AS month2 ,
                       lead(total_duration_per_month,2) over (partition by msisdn ) AS month3,
                       lead(total_duration_per_month,3) over (partition by msisdn  ) AS month4
                from (
                        select msisdn,
                                extract(month from event_date) AS voicemonth,
                                SUM(total_duration) AS total_duration_per_month
                        from voicein
                        GROUP BY msisdn, extract(month from event_date)
                ) as t1 
             ) as t2 where month1 is not null and 
                month2 is not null and 
                month3 is not null and 
                month4 is not null and 
                month1 > month2 and 
                month2 > month3 and 
                month3 > month4
        ) as v
        on d.msisdn = v.msisdn
);





      