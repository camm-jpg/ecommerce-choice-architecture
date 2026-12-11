-- question: how many sessions fall in each rule-based segment, and how often do they convert?
-- input table: events, with visitorid, timestamp in milliseconds, event, itemid.
-- output grain: one row per segment.
-- one row equals: all sessions assigned to that segment.
-- note: distinct_items_touched counts distinct itemid across all event types.
-- that definition is preserved from the original run so outputs match the summary tables.
with
  ordered_events as (
    select visitorid, timestamp, event, itemid,
      lag(timestamp) over (partition by visitorid order by timestamp) as prev_timestamp
    from events
  ),
  session_marked as (
    select visitorid, timestamp, event, itemid,
      case
        when prev_timestamp is null then 0
        when timestamp - prev_timestamp > 1800000 then 1
        else 0
      end as session_break_flag
    from ordered_events
  ),
  sessionized as (
    select visitorid, timestamp, event, itemid,
      sum(session_break_flag) over (partition by visitorid order by timestamp) as session_number
    from session_marked
  ),
  session_summary as (
    select visitorid, session_number,
      (max(timestamp) - min(timestamp)) / 60000.0 as session_duration_minutes,
      count(distinct itemid) as distinct_items_touched,
      sum(case when event = 'transaction' then 1 else 0 end) as transaction_events
    from sessionized
    group by visitorid, session_number
  ),
  segmented_sessions as (
    select visitorid, session_number, session_duration_minutes,
      distinct_items_touched, transaction_events,
      case
        when distinct_items_touched between 1 and 5 and session_duration_minutes < 8 then 'casual browser'
        when distinct_items_touched between 6 and 11 and session_duration_minutes >= 10 then 'indecisive navigator'
        when distinct_items_touched >= 12 and session_duration_minutes >= 10 then 'power shopper'
        else 'other'
      end as segment
    from session_summary
  )
select
  segment,
  count(*) as total_sessions,
  round(100.0 * count(*) / sum(count(*)) over (), 2) as share_of_sessions_percent,
  round(avg(session_duration_minutes), 2) as avg_session_duration_minutes,
  round(avg(distinct_items_touched), 1) as avg_distinct_items_touched,
  sum(case when transaction_events > 0 then 1 else 0 end) as converting_sessions,
  round(100.0 * avg(case when transaction_events > 0 then 1 else 0 end), 2) as conversion_rate_percent,
  round(100.0 * (1 - avg(case when transaction_events > 0 then 1 else 0 end)), 2) as non_converting_sessions_percent
from segmented_sessions
group by segment
order by total_sessions desc;
