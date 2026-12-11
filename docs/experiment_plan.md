# experiment plan: intent-aware choice

this is the test i would run next. the observational project cannot prove that changing choice helps or hurts, so this plan is written to earn that claim properly, or kill the idea cleanly.

## question

does an intent-aware browsing layout improve purchase conversion compared with the current layout, without hurting people who arrive ready to buy?

## hypothesis

visitors with weak pre-treatment intent signals will convert more, or drop off less, with a calmer layout that surfaces fewer, better organised options first. visitors with strong pre-treatment intent signals will do at least as well with the current dense layout, and may do worse if options are hidden.

## pre-treatment intent signal

intent must be measured before treatment, not inferred from browsing depth after treatment. candidate signals, recorded before assignment or at landing:

- arrival source and campaign intent, for example branded search, category search, social browse, or direct.
- landing page type, for example product page, category page, search results, or home page.
- search query specificity on arrival, for example exact product terms versus broad category terms.
- returning visitor with a prior addtocart or purchase, using history from before the experiment window.

pick one primary intent definition before launch, write it down, and stratify randomisation by it. browsing depth during the session is an outcome, not the intent measure.

## design

- randomisation unit: visitor, so a person does not flip layouts between sessions. analyse conversion per visitor first, then session conversion as a secondary view.
- arms: control is the current layout. treatment is intent-aware layout, calmer first view for weak intent, current density preserved for strong intent.
- duration: run full weeks to cover weekday and weekend behaviour. no peeking for a ship decision before the planned sample or a pre-agreed sequential rule.
- eligibility: exclude bots, internal traffic, and visitors with missing assignment keys. log exclusions by arm.

## metrics

primary metric:
- purchase conversion per visitor, visitors with at least one transaction divided by randomised visitors.

secondary metrics:
- addtocart rate per visitor.
- distinct items touched per session.
- time to first addtocart, for visitors who add to cart.
- session conversion, reported separately from visitor conversion.
- repeat visit rate within 7 days.

guardrails:
- revenue per visitor, if revenue is available and trustworthy.
- bounce or immediate exit rate.
- search usage rate, in case hiding options pushes people to search in frustration.
- complaints, returns, or cancellation rate if the business can measure them in the window.
- strong intent segment conversion, with a non-inferiority margin agreed before launch.

## sample size, illustrative maths

baseline session conversion in the observational data is near 0.81%, or 0.0081. visitor conversion will differ, so treat this as an illustration of scale, not a launch-ready power calculation. using a two-sided alpha of 0.05 and 80% power for a two proportion test:

| relative lift to detect | treatment rate from 0.81% baseline | visitors needed per arm | total visitors |
|---:|---:|---:|---:|
| 10% | 0.891% | about 201,758 | about 403,516 |
| 20% | 0.972% | about 52,819 | about 105,638 |
| 50% | 1.215% | about 9,591 | about 19,182 |

small lifts on a low baseline need a lot of traffic. if the site cannot reach the sample for a 10% relative lift in a sensible window, do not run an underpowered test and call noise a result. either pick a higher traffic surface, accept a larger minimum detectable effect, or use a more sensitive primary metric with a clear link to purchase.

before launch, redo this maths with the real visitor level baseline, expected traffic by intent stratum, and the smallest lift the business would act on.

## analysis plan

- primary analysis: difference in visitor conversion between arms, with a 95% confidence interval, overall and by pre-treatment intent stratum.
- check randomisation balance on intent stratum, arrival source, device, and new versus returning visitor.
- report absolute percentage point difference and relative lift. relative lift alone makes tiny baselines sound huge.
- guardrails get the same interval treatment. a primary win with a guardrail loss is not a clean win.
- no segment fishing. intent strata are defined before launch. any extra cut is exploratory and labelled that way.

## decision rule

ship if visitor conversion improves with a confidence interval that clears the pre-agreed minimum worthwhile effect, guardrails stay within agreed margins, and strong intent visitors are not harmed beyond the non-inferiority margin.

iterate if weak intent visitors improve but strong intent visitors get worse, because that points to a targeting fix, not a layout failure.

kill if the interval rules out a worthwhile lift, or guardrails breach, or the only positive cuts are post hoc segments nobody agreed to before launch.

## ethics

no dark patterns. no fake scarcity, no hidden costs, no pressure timers, no making the calm layout a trap that hides prices or delivery terms. the treatment should make options easier to compare, not make people feel rushed. if a design only works by confusing people, it does not ship, whatever conversion does.
