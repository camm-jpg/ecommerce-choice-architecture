-- question: at visitor level, how does conversion vary by distinct items touched?
-- input table: events, with visitorid, timestamp in milliseconds, event, itemid.
-- output grain: one row per distinct items touched bin.
-- one row equals: all visitors in that bin over the whole dataset window.
-- note: this is visitor level, not session level. do not mix denominators.
-- distinct_items_touched counts distinct itemid across all event types,
-- preserved from the original run so outputs match the summary tables.
with visitor_summary as (
  select visitorid,
    count(distinct itemid) as distinct_items_touched,
    sum(case when event = 'transaction' then 1 else 0 end) as transaction_events
  from events
  group by visitorid
),
binned as (
  select
    case
      when distinct_items_touched between 1 and 5 then '1-5'
      when distinct_items_touched between 6 and 10 then '6-10'
      when distinct_items_touched between 11 and 20 then '11-20'
      else '21+'
    end as distinct_items_touched_bin,
    case
      when distinct_items_touched between 1 and 5 then 1
      when distinct_items_touched between 6 and 10 then 2
      when distinct_items_touched between 11 and 20 then 3
      else 4
    end as bin_sort_order,
    transaction_events
  from visitor_summary
)
select
  distinct_items_touched_bin,
  count(*) as total_visitors,
  sum(case when transaction_events > 0 then 1 else 0 end) as visitors_with_purchase,
  round(100.0 * avg(case when transaction_events > 0 then 1 else 0 end), 2) as conversion_rate_percent
from binned
group by distinct_items_touched_bin, bin_sort_order
order by bin_sort_order;
