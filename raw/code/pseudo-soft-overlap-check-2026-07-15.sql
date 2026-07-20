-- Source: Aeolus Query Editor (region=va, queue=root.macaw_adhoc)
-- Imported at: 2026-07-15 16:40:00 +0800
-- Reason: verify whether pseudo ads and soft ads are the same set on an
-- accessible upstream aggregate table.
-- Checked partition: p_date='20260714', zone='row'
-- Result summary:
-- total_rows=7589595611
-- pseudo_rows=158720809
-- soft_rows=89324678
-- both_rows=49712542
-- pseudo_only_rows=109008267
-- soft_only_rows=39612136

SELECT
    count(*) AS total_rows,
    sum(CASE WHEN coalesce(pseudo_ads_show_count, 0) > 0 THEN 1 ELSE 0 END) AS pseudo_rows,
    sum(CASE WHEN coalesce(shop_soft_ads_show_count, 0) > 0 THEN 1 ELSE 0 END) AS soft_rows,
    sum(CASE WHEN coalesce(pseudo_ads_show_count, 0) > 0 AND coalesce(shop_soft_ads_show_count, 0) > 0 THEN 1 ELSE 0 END) AS both_rows,
    sum(CASE WHEN coalesce(pseudo_ads_show_count, 0) > 0 AND coalesce(shop_soft_ads_show_count, 0) = 0 THEN 1 ELSE 0 END) AS pseudo_only_rows,
    sum(CASE WHEN coalesce(pseudo_ads_show_count, 0) = 0 AND coalesce(shop_soft_ads_show_count, 0) > 0 THEN 1 ELSE 0 END) AS soft_only_rows
FROM ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0
WHERE p_date = '20260714'
  AND zone = 'row';

-- Sample rows proving pseudo-only cases exist.
SELECT
    search_id,
    pseudo_ads_show_count,
    shop_soft_ads_show_count,
    roi2_ads_show_count,
    search_tab,
    search_new_source
FROM ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0
WHERE p_date = '20260714'
  AND zone = 'row'
  AND coalesce(pseudo_ads_show_count, 0) > 0
  AND coalesce(shop_soft_ads_show_count, 0) = 0
LIMIT 10;

-- Sample rows proving soft-only cases exist.
SELECT
    search_id,
    pseudo_ads_show_count,
    shop_soft_ads_show_count,
    roi2_ads_show_count,
    search_tab,
    search_new_source
FROM ad_dwd.dwd_search_traffic_user_metrics_detail_di_utc0
WHERE p_date = '20260714'
  AND zone = 'row'
  AND coalesce(pseudo_ads_show_count, 0) = 0
  AND coalesce(shop_soft_ads_show_count, 0) > 0
LIMIT 10;
