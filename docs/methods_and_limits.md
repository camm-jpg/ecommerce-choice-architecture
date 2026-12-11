# methods and limits

this page is me being honest about what i did and what it cannot prove. i would rather say the awkward parts myself than have a hiring manager find them.

## data

source is the retailrocket ecommerce dataset on kaggle: https://www.kaggle.com/datasets/retailrocket/ecommerce-dataset

i used the events table: visitorid, timestamp in milliseconds, event, itemid. event values used here are view, addtocart, and transaction. raw data is not stored in this repo.

## sessionisation

events are ordered by visitor and timestamp. a new session starts when the gap since the same visitor's previous event is more than 30 minutes, which is 1,800,000 milliseconds. session duration is last timestamp minus first timestamp, divided by 60,000 milliseconds per minute. a single event session therefore has duration 0 minutes, which pulls averages down, especially for casual browsers at 0.37 minutes on average.

## distinct items touched, the definition decision

the original session summary counted distinct itemid across all event types. i preserved that definition in the sql and summary tables so the numbers match the original run, and i renamed the field to distinct items touched so the label is honest. it is not view-only products viewed. a view-only definition would be cleaner conceptually, and rerunning with that definition may shift segment counts. i did not silently change the definition while presenting the old numbers as reproduced.

the visitor level variety bins use the same distinct items touched definition over the whole dataset window. that is a different unit from sessions, with different denominators.

## segments

segments are rule-based thresholds i chose. there was no clustering step in the sql that produced these tables.

| segment | distinct items touched | session duration |
|---|---:|---:|
| casual browser | 1 to 5 | under 8 minutes |
| indecisive navigator | 6 to 11 | at least 10 minutes |
| power shopper | 12 or more | at least 10 minutes |
| other | does not fit the rules above | does not fit the rules above |

the skew is the finding, not a defect. casual browsers are 1,649,410 of 1,761,675 sessions, 93.63%. most people window-shop without buying. other is 95,376 sessions, 5.41%, converting at 6.82%. keeping other visible matters, because it shows the rules miss a real chunk of behaviour, for example short sessions with a purchase, or long sessions with few items.

## conversion and drop-off

session conversion is sessions with at least one transaction event, divided by all sessions in the segment. non-converting share is the rest. that is not cart abandonment. cart behaviour is only visible in the funnel event counts, and those are events, not unique sessions, so transaction events can exceed converting sessions.

indecisive navigators convert at 9.08% against a site rate of 0.81%. that is over 11 times the site rate. hesitation language only makes sense relative to power shoppers at 25.03%, not as absolute failure.

confidence intervals in the summary tables are wilson 95% intervals. variety bin intervals use exact visitor and purchaser counts. segment intervals use converting counts implied from rounded published rates, so they are approximate and labelled that way in the csv.

## limits i am not hiding

- circularity: segments are defined by browsing depth and duration, then described as browsing more and staying longer. intent is inferred from the same behaviour used to explain conversion.
- selection effects: people who already plan to buy probably browse more and stay longer. more items touched going with higher conversion does not prove that more choice helps.
- observational data: choice set size was not measured and nobody was assigned to a smaller or larger choice set. limiting choice, comparison tools, and checkout changes are hypotheses to test, not findings.
- duration may partly follow purchase: checkout and transaction steps take time, so long duration can be a consequence as well as a predictor.
- threshold sensitivity has not been tested. different cut-offs could move sessions between segments, especially into and out of other.
- bots, duplicate visitors, shared accounts, and identity stitching are unknown in this extract.
- no revenue, margin, returns, or repeat purchase outcome is used here, so conversion is the only success metric and it is a narrow one.
- sessionisation at 30 minutes is a convention. a different gap rule would change session counts and durations.

## what i would do next

run the experiment in experiment_plan.md, test threshold sensitivity, and add a python notebook that reproduces the tables with uncertainty plots. until then, treat this as a descriptive segmentation with a clear centrepiece, casual window-shopping at scale, and honest limits around causality.
