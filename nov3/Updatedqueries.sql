-- 📌Q1. Using ranking functions, identify the first and last call for each subscriber.

select msisdn,event_date from (select a.msisdn, event_date,rank() over(
    partition by msisdn
    order by event_date
) as callnumber,
rank() over(
    partition by msisdn
    order by event_date desc
) as reversecallnumber

from analysis10k as a join voicein as v on a.msisdn = v.msisdn) as xyz where xyz.callnumber = 1 or xyz.reversecallnumber = 1  ;


-- 📌Q3. Using LEAD, find the next recharge date and number of days between consecutive recharges.


select msisdn,lead(recharge_date) over (
    partition by msisdn
    order by recharge_date
) as next_recharge_date,lead(recharge_date) over (
    partition by msisdn
    order by recharge_date
)-recharge_date as gap from recharges;



--q1 updated
select 
    msisdn,
    min(event_date) AS firstcall,
    max(event_date) AS lastcall
from
(select msisdn,event_date 
from  (select msisdn, event_date,
        rank() over(partition by msisdn order by event_date ) as callnumber,
        rank() over(partition by msisdn order by event_date desc ) as reversecallnumber
        from  voicein
      ) as xyz 
where xyz.callnumber = 1 or xyz.reversecallnumber = 1  
) as calldates
group by msisdn;
