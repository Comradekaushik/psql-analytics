-- 📌For each recharge, show the previous and next recharge dates of the same subscriber.

select msisdn,
    lag(recharge_date) over (partition by msisdn order by recharge_date) as previousrecharge,
    lead(recharge_date) over (partition by msisdn order by recharge_date) as nextrecharge
from recharges;

-- 📌Get the latest data usage entry for each subscriber.


select distinct msisdn,
                total_volume_mb ,
                total_payg_volume_mb,
                total_payg_cost,
                first_value(date) over (partition by msisdn order by date desc) as latestdatause
from datause;


--alternatemethod--

select * from
        (select msisdn,
                total_volume_mb ,
                total_payg_volume_mb,
                total_payg_cost,
                date,
                rank() over (partition by msisdn order by date desc) as latestdatause
from datause) as xyz where latestdatause = 1;



-- 📌Get the top 3 subscribers by total outgoing SMS count.

--           Column           |  Type   |
-- ---------------------------+---------+
--  msisdn                    | bigint  | 
--  datelabel                 | date    | 
--  total_outgoing_count      | numeric |     
--  total_payg_outgoing_count | numeric |   
--  total_payg_outgoing_cost  | numeric |

select msisdn,
       totalsmscount
       from (select msisdn,
                    sum(total_outgoing_count) as totalsmscount 
            from sms group by msisdn
       ) as xyz
order by totalsmscount desc limit 3;



--**using partition by**--

select msisdn,
       totalsmscount
       from (select distinct msisdn,
                    sum(total_outgoing_count) over (partition by msisdn) as totalsmscount
            from sms 
       ) as xyz
order by totalsmscount desc limit 3;


---new**----

select msisdn,
       totalsmscount,
       dense_rank() over (order by totalsmscount desc) 
from (select distinct msisdn,
                      sum(total_outgoing_count) over (partition by msisdn) as totalsmscount 
      from sms) as xyz limit 3;




        

    
    
    




--📌List subscribers who recharged the same amount in two consecutive transactions.


    --  Column      |  Type   | 
--------------------+---------+
--  msisdn          | bigint  |         
--  recharge_date   | date    |    
--  recharge_amount | numeric |

select distinct msisdn 
    from(
        select msisdn,
               recharge_date,
               recharge_amount,
               lead(recharge_amount) over (partition by msisdn order by recharge_date) as nextrechargeamount
        from recharges
    ) as xyz where xyz.recharge_amount = xyz.nextrechargeamount;
    
            
