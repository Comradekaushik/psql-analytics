-- 📌Q1. Using ranking functions, identify the first and last 
-- call for each subscriber.

SELECT msisdn,event_date from  (
    SELECT
        msisdn,
        event_date,
        total_cost,
    RANK() OVER (
        PARTITION BY msisdn
        ORDER BY event_date 
    ) AS dayrank 
    FROM
        voicein
) as xyz where xyz.dayrank = 1 
union all 
SELECT 
    t1.msisdn,
    t2.event_date 
FROM 
(SELECT
    xyz.msisdn,
    MAX(xyz.dayrank) AS lastcall   
FROM
(
    SELECT
        msisdn,
        RANK() OVER (
            PARTITION BY msisdn
            ORDER BY event_date
        ) AS dayrank
    FROM
        voicein
) AS xyz 
GROUP BY
    xyz.msisdn
) as t1
join
(SELECT
    msisdn,
    event_date,
    total_cost,
    RANK() OVER (
        PARTITION BY msisdn
        ORDER BY event_date 
    ) AS dayrank 
FROM
    voicein
) as t2 on t1.msisdn = t2.msisdn and t1.lastcall = t2.dayrank 
  order by msisdn, event_date
;

-- 📌Q3. Using LEAD, find the next recharge date and number of 
-- days between consecutive recharges.
-- List subscribers who recharged again within 3 days.

Select distinct msisdn,recharge_date,(nextrecharge - recharge_date) as gap from (SELECT
    *,
    LEAD(recharge_date) OVER (
        PARTITION BY msisdn
        ORDER BY recharge_date
    ) as nextrecharge
FROM
    recharges) as xyz  ;






    ----/\***/\----

    -- I have looked into it and now only fetching the distinct msisdns and handled the not null as well

    Select distinct msisdn,difference as gapbetweennextrecharge from (SELECT
    *,
    (LEAD(recharge_date) OVER (
        PARTITION BY msisdn
        ORDER BY recharge_date
    ) - recharge_date) AS difference 
FROM
    recharges) as xyz where xyz.difference <= 3 and difference is not null;




