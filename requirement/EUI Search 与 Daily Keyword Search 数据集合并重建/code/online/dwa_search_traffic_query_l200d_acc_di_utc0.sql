-- ********************************************************************
-- Author: gezhipeng
-- CreateTime: 2025-07-09 08:11:21
-- Description:
-- Update: Task Update Description
-- ********************************************************************
set bytequery.sql.global.staging.path.enabled=true;
set bytequery.sql.global.query.direct.transfer.enabled = true;
SET hive.exec.dynamic.partition.mode=nonstrict;

INSERT OVERWRITE table ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0 partition (p_date, zone)
SELECT  
*
FROM    EU2.ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0
WHERE   `p_date` IN ('${date}')
AND     `zone` IN ('eu')
union all 
SELECT  
*
FROM    US.ad_dwa.dwa_search_traffic_query_l200d_acc_di_utc0
WHERE   `p_date` IN ('${date}')
AND     `zone` IN ('us')