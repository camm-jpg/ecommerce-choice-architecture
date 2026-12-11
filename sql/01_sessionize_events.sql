-- question: how do raw events split into sessions for each visitor?
-- input table: events, with visitorid, timestamp in milliseconds, event, itemid.
-- output grain: one row per event.
-- one row equals: one event, with a session_number for that visitor.
-- session rule: a new session starts after more than 30 minutes of inactivity.
-- 30 minutes is 1800000 milliseconds. one minute is 60000 milliseconds.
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
  )
select visitorid, session_number, timestamp, event, itemid
from sessionized
order by visitorid, session_number, timestamp;
