-- question: where do sessions in each segment drop off, by event type?
-- input table: events, with visitorid, timestamp in milliseconds, event, itemid.
-- output grain: one row per segment.
-- one row equals: all sessions in that segment, with event counts summed across them.
-- note: view, addtocart, and transaction columns are event counts.
-- they are not unique people and not unique sessions.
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
  ),
  segment_sessions as (
    select segment, count(*) as total_sessions
    from segmented_sessions
    group by segment
  ),
  segment_events as (
    select seg.segment,
      sum(case when e.event = 'view' then 1 else 0 end) as view_events,
      sum(case when e.event = 'addtocart' then 1 else 0 end) as addtocart_events,
      sum(case when e.event = 'transaction' then 1 else 0 end) as transaction_events
    from sessionized e
    join segmented_sessions seg
      on seg.visitorid = e.visitorid
     and seg.session_number = e.session_number
    group by seg.segment
  )
select
  s.segment,
  s.total_sessions,
  e.view_events,
  e.addtocart_events,
  e.transaction_events,
  round(100.0 * e.addtocart_events / nullif(e.view_events, 0), 2) as addtocart_events_per_100_view_events,
  round(100.0 * e.transaction_events / nullif(e.addtocart_events, 0), 2) as transaction_events_per_100_addtocart_events
from segment_sessions s
join segment_events e on e.segment = s.segment
order by s.total_sessions desc;
