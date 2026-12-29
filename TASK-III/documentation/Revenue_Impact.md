# Revenue impact analysis

## What Notebook 09 does

Notebook 09 turns the estimated cost-sharing effects from Notebook 04 into a revenue scenario table for a clinic. It is a worked example with stated assumptions, not a forecast and not a measurement of any Ahmedabad clinic.

The inputs come from `outputs/tables/adjusted_arm_effects.csv`:

- Physician-visit effects: Poisson incidence rate ratios against free care, clustered by person (Model D). The Negative Binomial check in Notebook 04 gave similar ratios (0.67, 0.74, 0.65, 0.63, 0.59).
- Spending effects: the log1p percentage changes against free care (Model A), shown beside the visit numbers as a second lens.

## Illustrative assumptions

The notebook uses two illustrative numbers: a base of 10,000 physician visits a year and average revenue of ₹600 per visit, giving ₹60,00,000 of baseline revenue under free care. Neither number comes from the RAND HIE data or from any real clinic. They are there so the percentage changes can be shown in rupees; the relative changes are what matter, and revenue scales linearly with either assumption.

The scenario reads as: what happens to visit volume and revenue if the clinic moves from a free-care arrangement to one of the cost-sharing designs, with the fee per visit unchanged.

## Scenario results

| Cost-sharing design | Visit IRR vs free care | Visits (base 10,000) | Revenue (₹) | Revenue change vs free care | Fee uplift needed to break even | Spending lens (Model A) |
|---|---|---|---|---|---|---|
| 0% + deductible | 0.701 (0.642–0.765) | 7,009 | 42,05,361 | -29.9% (-35.8 to -23.5) | +42.7% | -52.9% |
| 25% | 0.768 (0.704–0.838) | 7,681 | 46,08,676 | -23.2% (-29.6 to -16.2) | +30.2% | -40.9% |
| 50% | 0.657 (0.578–0.747) | 6,570 | 39,42,021 | -34.3% (-42.2 to -25.3) | +52.2% | -53.1% |
| 95% | 0.654 (0.582–0.735) | 6,542 | 39,25,462 | -34.6% (-41.8 to -26.5) | +52.9% | -64.8% |
| 100% + deductible | 0.580 (0.492–0.684) | 5,803 | 34,81,545 | -42.0% (-50.8 to -31.6) | +72.3% | -64.2% |

The free-care column is the reference: 10,000 visits and ₹60 lakh. Every cost-sharing design lowers visits and revenue when the fee stays the same. The mildest drop is in the 25% design (about 23% fewer visits, needing a 30% fee rise to hold revenue). The steepest is the 100% plus deductible design (42% fewer visits, needing a 72% fee rise). The breakeven column is simple arithmetic: if visits fall by a fraction f, the fee per visit has to rise by 1/(1 - f) - 1 to keep revenue flat. It assumes patients do not respond to the higher fee, which is generous.

## Reading the two lenses

The visit lens and the spending lens disagree by a wide margin: a 29.9% revenue drop for the 0% plus deductible design against a 52.9% spending drop. They answer different questions. The visit IRR counts physician visits per person-year; the spending model looks at total medical spending on a log scale, which also covers intensity, inpatient care, drugs and higher-cost episodes. For a clinic whose revenue is fee times visits, the visit IRR is the closer match. Neither is a price elasticity for clinic fees.

## What is missing from the scenario

- The assumptions are invented for illustration: 10,000 visits and ₹600 per visit need replacing with the clinic's real volumes, fees and payer mix before any decision uses these numbers.
- RAND HIE ran in the United States between 1974 and 1982. Its cost-sharing levels were insurance design parameters, not consultation fees at an Indian clinic. The transfer assumes the same proportional visit response would hold here, which is untested.
- The scenario covers revenue only. It leaves out cost per visit, margins, capacity, waiting times, case mix and any knock-on effect on repeat visits or retention.
- The intervals come from statistical uncertainty in the RAND HIE estimates. They do not cover uncertainty in the assumptions, the translation, or future demand.
- The 100% plus deductible estimate comes from a small, single-site, imbalanced arm (Notebook 03), so its scenario is the least reliable of the five.
- The effects are adjusted for observables in RAND HIE. Unmeasured differences between clinics or patient groups in Ahmedabad could change the picture.

## What a real version needs from the clinic

Actual annual visit counts, average consultation fee and revenue per visit, payer and insurance mix, marginal cost per visit, no-show and churn rates, and a way to pilot a cost-sharing change at branch level. With those, the same table can be rebuilt with real numbers and the assumptions checked against a trial.

## Files

- `outputs/tables/revenue_scenarios_09.csv`
- `outputs/figures/revenue_scenarios_09.png`
