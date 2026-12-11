# data dictionary

all definitions below match the sql in this repo and the summary tables in data/processed.

## source fields, events table

| field | meaning |
|---|---|
| visitorid | visitor identifier in the retailrocket extract. treat it as a cookie or device level id, not a verified person. |
| timestamp | event time in milliseconds. |
| event | event type. values used here are view, addtocart, and transaction. |
| itemid | product or item identifier touched by the event. |

## derived fields

| field | definition |
|---|---|
| session_number | session index within a visitor. a new session starts after more than 30 minutes, or 1,800,000 milliseconds, since that visitor's previous event. |
| session_duration_minutes | last event timestamp minus first event timestamp in a session, divided by 60,000 milliseconds per minute. single event sessions are 0. |
| distinct_items_touched | count of distinct itemid values across all event types, in a session or for a visitor depending on the table. not view-only. preserved from the original run and labelled honestly. |
| segment | rule-based behavioural segment from distinct items touched and session duration. labels are casual browser, indecisive navigator, power shopper, and other. |
| transaction_events | count of transaction events. one session can have more than one. |
| converting session | a session with at least one transaction event. |
| conversion_rate_percent | converting sessions divided by total sessions, times 100, at session level. in variety_bins.csv it is visitors with a purchase divided by total visitors, times 100, at visitor level. check the table before quoting a rate. |
| non_converting_sessions_percent | 100 minus session conversion rate. this is not cart abandonment. |
| view_events | count of view events in a segment. events, not unique sessions. |
| addtocart_events | count of addtocart events in a segment. events, not unique sessions. |
| addtocart_events_per_100_view_events | addtocart events divided by view events, times 100. a rough funnel ratio, not a session conversion rate. |
| transaction_events_per_100_addtocart_events | transaction events divided by addtocart events, times 100. a rough funnel ratio, not a session conversion rate. |
| share_of_sessions_percent | segment sessions divided by 1,761,675 total sessions, times 100. |
| share_of_visitors_percent | bin visitors divided by 1,407,580 total visitors in the variety bin table, times 100. |
| conversion_wilson_95ci_low_percent | lower bound of the wilson 95% confidence interval for conversion. |
| conversion_wilson_95ci_high_percent | upper bound of the wilson 95% confidence interval for conversion. |
| converting_sessions_implied_from_rounded_rate | converting session count implied by multiplying sessions by the rounded published conversion rate. used only to approximate segment confidence intervals. |
| visitors_with_purchase | visitors with at least one transaction event in the variety bin table. exact count from the original summary. |

## units, read this before quoting numbers

segment tables are session level. variety bins are visitor level over the whole dataset window. funnel tables mix a session denominator with event numerators, and the column names say events on purpose. do not compare a visitor conversion rate to a session conversion rate as if they were the same metric.
