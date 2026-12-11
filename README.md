# ecommerce choice architecture

how does choice change what people actually do, and where do they drop off?

![segment summary chart](assets/dashboard.png)

interactive version: [view the dashboard on tableau public](https://public.tableau.com/views/E-CommerceConvertingConsumerBehavior/newdash?:language=en-US&publish=yes&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)

hi, i'm cameron. this is a sql and tableau project on the [retailrocket ecommerce dataset from kaggle](https://www.kaggle.com/datasets/retailrocket/ecommerce-dataset). i sessionised 1,761,675 sessions and split them into rule-based behavioural segments to look at browsing, drop-off, and buying.

the headline for me is the skew. about 93.6% of sessions are short casual browsing sessions. most people window-shop without buying. that is not a defect in the data, that is the behaviour. the interesting question is what the small minority who stay, compare, add to cart, and buy are doing differently, and where everyone else leaves.

## the segments

these are rule-based behavioural segments, not research personas. i chose the thresholds, so read them as a sorting rule, not as four real types of people.

| segment | rule | sessions | share | avg minutes | avg distinct items touched | converted | 95% ci | did not convert |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| casual browser | 1 to 5 items, under 8 minutes | 1,649,410 | 93.63% | 0.37 | 1.2 | 0.33% | 0.32% to 0.34% | 99.67% |
| indecisive navigator | 6 to 11 items, at least 10 minutes | 12,103 | 0.69% | 30.67 | 7.7 | 9.08% | 8.58% to 9.61% | 90.92% |
| other | everyone who does not fit the three rules above | 95,376 | 5.41% | 17.81 | 2.6 | 6.82% | 6.66% to 6.98% | 93.18% |
| power shopper | 12 or more items, at least 10 minutes | 4,786 | 0.27% | 84.26 | 23.5 | 25.03% | 23.82% to 26.28% | 74.97% |
| site wide | all sessions | 1,761,675 | 100.00% | 1.75 | 1.3 | 0.81% | 0.80% to 0.82% | 99.19% |

conversion here means a session with at least one transaction event, divided by all sessions in that segment. did not convert means the rest of those sessions. it is not cart abandonment, even though the old version used the word abandonment. confidence intervals are wilson 95% intervals. segment converting counts were implied from the rounded rates in the original summary, so those intervals are approximate. full numbers are in [data/processed/segment_totals.csv](data/processed/segment_totals.csv) and [data/processed/site_wide_metrics.csv](data/processed/site_wide_metrics.csv).

## drop-off by segment

event counts below are events, not unique people and not unique sessions. one session can have many view events and more than one transaction event, which is why transaction events can be higher than converting sessions.

| segment | sessions | view events | addtocart events | transaction events | addtocart per 100 views | transactions per 100 addtocarts |
|---|---:|---:|---:|---:|---:|---:|
| casual browser | 1,649,410 | 4,094,380 | 61,320 | 12,468 | 1.50 | 20.33 |
| indecisive navigator | 12,103 | 239,970 | 15,988 | 4,922 | 6.66 | 30.79 |
| other | 95,376 | 716,156 | 39,096 | 16,806 | 5.46 | 42.99 |
| power shopper | 4,786 | 278,118 | 22,260 | 10,718 | 8.00 | 48.15 |

casual browsers mostly look and leave. that is the centrepiece, because they are almost all of the traffic. indecisive navigators look much more before adding to cart, and they still convert at 9.08%, which is over 11 times the 0.81% site rate. so if they hesitate, it is hesitation relative to power shoppers, not absolute failure. other is the awkward one. it is 5.41% of sessions, converts at 6.82%, and does not fit my tidy rules. i am keeping it visible instead of hiding it, because a segment system that leaves a behaviourally important group in a bucket called other is not finished.

source table: [data/processed/funnel_by_segment.csv](data/processed/funnel_by_segment.csv)

## a separate cut, at visitor level

this table is not session level. it is visitor level, over the whole dataset window, grouped by how many distinct items a visitor touched across all event types. do not mix these denominators with the session table above.

| distinct items touched | visitors | share of visitors | visitors with a purchase | converted | 95% ci |
|---|---:|---:|---:|---:|---:|
| 1 to 5 | 1,380,595 | 98.08% | 9,166 | 0.66% | 0.65% to 0.68% |
| 6 to 10 | 19,199 | 1.36% | 1,284 | 6.69% | 6.34% to 7.05% |
| 11 to 20 | 5,659 | 0.40% | 710 | 12.55% | 11.71% to 13.43% |
| 21 or more | 2,127 | 0.15% | 559 | 26.28% | 24.45% to 28.19% |

more items touched goes with much higher conversion. that does not prove that more choice helps. people who already want to buy probably look at more, stay longer, and touch more items. selection is doing a lot of work here.

source table: [data/processed/variety_bins.csv](data/processed/variety_bins.csv)

## what i think is going on, carefully

- most sessions are window-shopping. designing as if every session is a failed purchase misses the point.
- a tiny group of long, deep sessions converts at a very high rate. they can handle a lot of browsing, or they were already determined to buy. this data cannot separate those two stories.
- the middle group looks a lot, adds to cart at a higher rate than casual browsers, and converts well above site average. comparison help might matter for them. that is a hypothesis to test, not a finding.
- intent was not measured before browsing. i inferred it from browsing depth and duration, then used it to explain conversion. that is circular if i am not careful, so i am saying it out loud here.

## what this cannot prove

- products viewed is not the same as choice set size offered. nobody was randomly assigned to see fewer or more options.
- this is observational data. no experiment, no causal claim about limiting choice, comparison tools, or checkout changes.
- session duration may partly follow a purchase instead of only predicting it. long sessions need suspicion, not celebration.
- thresholds were chosen by me. sensitivity to other cut-offs has not been tested yet.
- bots, duplicate visitors, and shared accounts are unknown in this extract.

more detail in [docs/methods_and_limits.md](docs/methods_and_limits.md). definitions are in [docs/data_dictionary.md](docs/data_dictionary.md).

## what i would test next

an intent-aware choice test, with intent measured before treatment instead of inferred from browsing after the fact. full plan, guardrails, sample size maths, and decision rule are in [docs/experiment_plan.md](docs/experiment_plan.md).

## how i made it

- source data: [retailrocket ecommerce dataset on kaggle](https://www.kaggle.com/datasets/retailrocket/ecommerce-dataset), events table with visitorid, timestamp in milliseconds, event, and itemid.
- sessions: a new session starts after more than 30 minutes of inactivity for the same visitor. that is 1,800,000 milliseconds.
- distinct items touched: count of distinct itemid values in a session across all event types, preserved from the original run so the summary tables match. it is not view-only, and i label it that way on purpose.
- tools: sql in sqlite, tableau public for the interactive dashboard, python with pandas and matplotlib for the notebook.
- notebook: [notebooks/01_segment_analysis.ipynb](notebooks/01_segment_analysis.ipynb) redoes the segment maths from the processed tables, so anyone can check the numbers above.

## files in this repo

- `README.md` is this page.
- `sql/01_sessionize_events.sql` assigns session numbers to events.
- `sql/02_segment_metrics.sql` builds segment totals and conversion.
- `sql/03_variety_bins.sql` builds the visitor level variety bins.
- `sql/04_funnel_by_segment.sql` builds view, addtocart, and transaction event counts by segment.
- `data/processed/segment_totals.csv` has session level segment metrics with confidence intervals.
- `data/processed/variety_bins.csv` has visitor level variety bin metrics with confidence intervals.
- `data/processed/funnel_by_segment.csv` has event counts by segment.
- `data/processed/site_wide_metrics.csv` has site wide session metrics.
- `assets/dashboard.png` is the summary chart at the top of this page.
- `docs/methods_and_limits.md` explains method choices and limits.
- `docs/data_dictionary.md` defines every metric and field.
- `docs/experiment_plan.md` is the test i would run next.
- `notebooks/01_segment_analysis.ipynb` redoes the segment maths in python from the processed tables.
- `requirements.txt` lists the python packages the notebook needs.
- `.gitignore` keeps raw data and local files out of git.

raw event data is not in this repo. download it from kaggle, load the events table into sqlite, then run the sql files in order. each sql file states its question, input, and output grain at the top.

## say hi

cameron.hill@city.ac.uk · [linkedin](https://www.linkedin.com/in/cameronh2601/)

🦈
