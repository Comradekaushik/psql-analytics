-- 📌 Rank subscribers by total voice duration



select distinct msisdn,
                totalvoiceduration,
                dense_rank() over (order by totalvoiceduration ) as rankvoice
from (select msisdn,
             sum(total_duration) over (partition by msisdn) as totalvoiceduration 
             from voicein
     ) as xyz order by totalvoiceduration ;



-- 📌 Identify subscribers whose current recharge > prev

select distinct msisdn 
    from(
        select msisdn,
               recharge_date,
               recharge_amount,
               lag(recharge_amount) over (partition by msisdn order by recharge_date) as previousrechargeamount
        from recharges
    ) as xyz where xyz.recharge_amount > xyz.previousrechargeamount;

👻-- 📌 Find subscribers whose first recharge was the maximum

select msisdn
       from (
             select *,
                    max(recharge_amount) over(partition by msisdn ) as maxrecharge,
                    rank() over (partition by msisdn  order by recharge_date) as daynum
             from recharges
            ) as xyz 
            where daynum = 1 and recharge_amount=maxrecharge ;


-- new better---

select msisdn
       from (
             select *,
                    max(recharge_amount) over(partition by msisdn ) as maxrecharge,
                    min(recharge_date) over (partition by msisdn) as dayfirst
             from recharges
            ) as xyz 
            where recharge_date = dayfirst and recharge_amount=maxrecharge ;



-- 📌 Find the difference between each call duration and subscriber's average

select msisdn,
       event_date,
       total_duration,
       (total_duration - avgcallduration) as difference 
       from (select *,
                    avg(total_duration) over (partition by msisdn) as avgcallduration 
            from voicein) as xyz;
-- 📌 Find percentage contribution of each call duration per subscriber

select msisdn,
       event_date,
       total_duration,
       totalcallduration ,  
       round(((total_duration/totalcallduration)*100),2) as percentageoftotal 
       from ( select msisdn,
                     event_date,
                     total_duration,
                     sum(total_duration) over(partition by msisdn) as totalcallduration 
              from voicein) as xyz;

     
