SELECT
    msisdn,
    event_date,
    total_cost,
    RANK() OVER (
        PARTITION BY msisdn
        ORDER BY event_date 
    ) AS dayrank 
FROM
    voicein;

-- -*-----
SELECT
    xyz.msisdn,
    -- MIN(xyz.dayrank) AS firstcall, 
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
    xyz.msisdn; 

--*-- giving the first day calls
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
) as xyz where xyz.dayrank = 1;

---------*----------



--**--last day calls
select 
    t1.msisdn,
    t2.event_date 
from 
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
    xyz.msisdn) as t1

inner join

(SELECT
    msisdn,
    event_date,
    total_cost,
    RANK() OVER (
        PARTITION BY msisdn
        ORDER BY event_date 
    ) AS dayrank 
FROM
    voicein) as t2 on t1.msisdn = t2.msisdn and t1.lastcall = t2.dayrank;


-- final query:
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

inner join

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

