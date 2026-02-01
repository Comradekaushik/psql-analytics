📌Q1. Using ranking functions, identify the first and last call for each subscriber.


--      Column     |          Type          | 
-- ----------------+------------------------+
--  msisdn         | bigint                 |   
--  event_date     | date                   |  
--  call_direction | character varying(100) | 
--  call_type      | character varying(100) |
--  total_cost     | numeric                | 
--  total_duration | numeric                |



select msisdn,event_date from (select msisdn, event_date,rank() over(
    partition by msisdn
    order by event_date
) as callnumber,
rank() over(
    partition by msisdn
    order by event_date desc
) as reversecallnumber

from voicein) as xyz where xyz.callnumber = 1 or xyz.reversecallnumber = 1  ;