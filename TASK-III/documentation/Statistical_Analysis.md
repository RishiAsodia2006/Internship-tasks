# Statistical analysis

## What was tested

Notebook 04 asks whether medical spending and use differ across the six cost-sharing arms set up in Notebook 03, using `data/processed/rand_hie_clean.csv`. The free-care arm (plan 11) is the reference throughout. Tests run at two levels: a person-level collapse (mean spending, share of years with any spending, mean visits) for the unadjusted picture, and clustered regressions on the full 20,186-row model frame for the adjusted one. Four rows drop out of the models because `educdec` is missing; 5,908 people remain.

## Unadjusted results

At person level every outcome differs across arms:

| Outcome | Kruskal-Wallis H | df | p |
|---|---|---|---|
| Mean annual spending | 219.95 | 5 | < 0.001 |
| Share of years with any spending | 317.73 | 5 | < 0.001 |
| Mean physician visits | 304.26 | 5 | < 0.001 |
| Mean non-physician visits | 151.95 | 5 | < 0.001 |
| Mean hospital admissions | 20.42 | 5 | 0.001 |

The row-level versions are larger (734.56 for `meddol`, chi-square 649.61 for any spending) because they treat repeated person-years as independent rows, which they are not. The person-level numbers are the fairer summary.

Against free care, mean spending per person is lower in four arms and level in one:

| Arm | Mean difference vs free | Bootstrap 95% CI | Holm p |
|---|---|---|---|
| 0% + deductible | -34.09 | -65.38 to -2.50 | < 0.001 |
| 25% | -33.30 | -66.38 to -0.45 | < 0.001 |
| 50% | +0.83 | -87.15 to 139.61 | < 0.001 |
| 95% | -80.61 | -110.70 to -50.30 | < 0.001 |
| 100% + deductible | -48.14 | -86.89 to -3.92 | < 0.001 |

The 50% arm is the odd one. Its mean is almost identical to free care and its bootstrap interval straddles zero, yet the rank test rejects and its median (43.70) is far below free care (72.94). A few high spenders lift that mean. The bootstrap intervals are wide for the smaller arms.

## Adjusted models

All four models include age, sex, race, income (in thousands), education, family size, the general health index, chronic disease score, physical limitations and site dummies, with standard errors clustered by `zper`.

**Model A: OLS on `log1p(meddol)`** (n = 20,186, R² = 0.184). Output is shown as the approximate percent change in spending against free care:

| Arm | Percent change | 95% CI |
|---|---|---|
| 0% + deductible | -52.9 | -57.5 to -47.7 |
| 25% | -40.9 | -46.6 to -34.7 |
| 50% | -53.1 | -60.1 to -44.9 |
| 95% | -64.8 | -69.0 to -60.0 |
| 100% + deductible | -64.2 | -71.1 to -55.8 |

All p-values are below 0.001. These are percentages on a log1p scale, not dollar gaps.

**Model B: binomial GLM for any spending.** Odds ratios against free care are 0.368 for 0% + deductible, 0.532 for 25%, 0.411 for 50%, 0.280 for 95% and 0.317 for 100% + deductible. Every interval excludes 1.

**Model C: OLS on log spending among people with positive spending** (n = 15,733, 5,453 people). Among spenders, spending sits 21.7% lower in the 0% + deductible arm, 22.5% at 25%, 28.9% at 50%, 32.2% at 95% and 38.5% at 100% + deductible.

**Model D: Poisson for physician visits.** Incidence rate ratios are 0.70 at 0% + deductible, 0.77 at 25%, 0.66 at 50%, 0.65 at 95% and 0.58 at 100% + deductible, all with intervals below 1. The Poisson model is overdispersed (Pearson chi-square / df = 5.79; `mdvis` mean 2.86, variance 20.29), so a Negative Binomial model was fitted as a check (alpha = 1.17). Its rate ratios are 0.67, 0.74, 0.65, 0.63 and 0.59 in the same order, still with intervals below 1. The clustered Poisson estimates read as quasi-Poisson results; the Negative Binomial version moves them only slightly toward 1.

So cost sharing shows on both margins: less chance of spending anything, and less spending among those who do spend. Once covariates and site are held fixed, the 50% arm no longer looks close to free care.

## Sensitivity checks

The main model was re-run three ways. The percent effects against free care barely move:

| Arm | Main (with site) | Without site | Excluding 100% + deductible | Year 1 only |
|---|---|---|---|---|
| 0% + deductible | -52.9 | -53.0 | -52.7 | -45.7 |
| 25% | -40.9 | -40.7 | -40.9 | -38.9 |
| 50% | -53.1 | -51.4 | -52.9 | -51.0 |
| 95% | -64.8 | -65.0 | -64.7 | -63.2 |
| 100% + deductible | -64.2 | -62.1 | — | -62.8 |

Site matters little. The 100% + deductible arm does not drive the other estimates. The year-1 cross-section gives smaller effects, as expected from a single row per person, but the same direction and ordering.

## Limits

- RAND HIE varied insurance cost sharing in the United States from 1974 to 1982. It did not vary clinic consultation fees in Ahmedabad, and this analysis does not estimate those.
- Family ids are missing, so clustering is at person level. People in the same household are treated as independent, which probably makes the standard errors slightly too small.
- The 100% + deductible arm has 286 people, all at one site. Its estimate survives the checks, but it rests on a narrow base.
- Percentages from the log models are not dollar amounts. Any revenue or budget figure needs the levels and explicit assumptions, which belong to Notebook 09.
- Many tests were run. The case rests on consistent direction across outcomes and the adjusted estimates, not on any single p-value.

## Files

Tables: `unadjusted_tests.csv`, `person_summary_by_arm.csv`, `pairwise_vs_free.csv`, `adjusted_arm_effects.csv`, `sensitivity_arm_effects.csv`, `model_a_full_coefficients.csv` in `outputs/tables`. Figure: `adjusted_arm_effects.png` in `outputs/figures`.
