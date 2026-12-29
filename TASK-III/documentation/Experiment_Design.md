# Experiment design check

## What this check covers

Notebook 03 asked whether the cost-sharing arms in the cleaned RAND HIE file are well defined and comparable enough to compare outcomes later. It reads `data/processed/rand_hie_clean.csv`, leaves hypothesis tests to Notebook 04, and saves its tables in `outputs/tables` and one heatmap in `outputs/figures`.

## How the arms were defined

`coins` on its own hides the individual-deductible plans. Rows with `coins` equal to 0 split into free-care plan 11 (no deductible) and plans 1 and 13 (deductible, flag `idp = 1`), while every `coins = 100` row also carries `idp = 1`. The check therefore uses six arms:

| Arm | Plans | Rows | People |
|---|---|---|---|
| Free (plan 11) | 11 | 6,822 | 1,980 |
| 0% + deductible | 1, 13 | 4,175 | 1,275 |
| 25% | 5, 6, 7, 17, 18, 19 | 4,065 | 1,162 |
| 50% | 8, 9, 10 | 1,401 | 385 |
| 95% | 14, 15, 16 | 2,653 | 824 |
| 100% + deductible | 2, 3, 4 | 1,074 | 286 |

No person appears in more than one arm, and `plan`, `coins`, `site` and `idp` never change within a person. Every arm is present in all five study years. The year-by-year counts fall by roughly two thirds at year 4 in every arm, the same enrollment pattern noted in Notebook 01, so the drop is not concentrated in one arm.

## Covariate balance at year 1

The balance check uses the year-1 cross-section (5,638 rows, one per person) and compares each arm with the free-care arm using standardised mean differences (SMD). As a rule of thumb, an absolute SMD above 0.1 is worth a look and above 0.2 is a real imbalance.

| Covariate | 0% + deductible | 25% | 50% | 95% | 100% + deductible |
|---|---|---|---|---|---|
| Age | 0.03 | -0.01 | 0.00 | -0.05 | 0.07 |
| Female | 0.04 | 0.02 | 0.02 | 0.03 | 0.06 |
| Black | 0.05 | 0.02 | -0.18 | 0.18 | -0.25 |
| Income | -0.08 | -0.05 | 0.12 | -0.17 | 0.19 |
| Education (years) | 0.05 | 0.09 | 0.09 | 0.02 | 0.23 |
| Family size | -0.19 | -0.08 | -0.13 | -0.03 | -0.11 |
| General health index (`xghindx`) | -0.02 | 0.07 | 0.11 | 0.02 | 0.01 |
| Chronic diseases (`disea`) | -0.05 | 0.07 | 0.05 | -0.05 | 0.34 |
| Physical limitations | -0.02 | 0.00 | -0.13 | 0.02 | -0.20 |
| Self-rated good health | 0.05 | 0.04 | -0.01 | 0.02 | 0.15 |
| Self-rated fair health | -0.02 | 0.00 | -0.03 | -0.04 | -0.04 |
| Self-rated poor health | 0.00 | -0.10 | -0.01 | -0.04 | -0.11 |
| Took baseline physical | -0.05 | -0.09 | -0.10 | -0.01 | -0.30 |

The 0% + deductible and 25% arms are closest to free care, with family size the only gap above 0.1 in the first arm. The 50% and 95% arms have moderate gaps in race and income. The 100% + deductible arm is the problem child: chronic diseases (0.34), taking the baseline physical (-0.30), race (-0.25), education (0.23), physical limitations (-0.20) and income (0.19) all move by more than the usual threshold, on only 273 people in year 1.

## Site is tied to the arm

Arm membership and study site overlap in a way that matters for any adjusted comparison:

| Arm | Site 1 | Site 2 | Site 3 | Site 4 | Site 5 | Site 6 |
|---|---|---|---|---|---|---|
| Free (plan 11) | 19% | 22% | 12% | 15% | 14% | 18% |
| 0% + deductible | 9% | 22% | 14% | 18% | 14% | 23% |
| 25% | 25% | 21% | 11% | 13% | 13% | 17% |
| 50% | 51% | 0% | 14% | 16% | 7% | 12% |
| 95% | 0% | 29% | 14% | 20% | 18% | 19% |
| 100% + deductible | 100% | 0% | 0% | 0% | 0% | 0% |

The 100% + deductible arm sits entirely at site 1, the 50% arm is half site 1, and the 95% arm has no site-1 rows at all. Any arm difference in spending could partly reflect where the people were enrolled. Notebook 04 should include site as a control, and should say plainly that the 100% + deductible arm is a single-site group.

## Unadjusted outcomes by arm

These are raw summaries from the cleaned data. They are shown to set context and are not tests.

| Arm | Rows | Mean spending | Median spending | Share with zero spending | Mean physician visits |
|---|---|---|---|---|---|
| Free (plan 11) | 6,822 | 198.04 | 53.29 | 13% | 3.55 |
| 0% + deductible | 4,175 | 160.87 | 25.91 | 28% | 2.42 |
| 25% | 4,065 | 167.59 | 33.80 | 21% | 2.79 |
| 50% | 1,401 | 178.19 | 32.54 | 23% | 2.56 |
| 95% | 2,653 | 129.86 | 15.99 | 35% | 2.11 |
| 100% + deductible | 1,074 | 154.45 | 24.48 | 26% | 2.68 |

The free-care arm has the highest mean and median spending and the lowest zero share. The 95% arm sits at the other end, with the lowest mean and median and the highest zero share. The pattern lines up with cost sharing reducing use, but these figures are unadjusted and the arms differ on covariates and site, so Notebook 04 has to test it properly.

## Design limits to keep in view

- Randomisation was at family level in the original study, and the file has no family id. Clustering is possible at person level only.
- The file records assigned plans, not the assignment mechanism. Balance checks are evidence, not proof, of random assignment.
- No spending before year 1, so baseline use cannot be differenced out.
- The panel is unbalanced: 1 to 5 rows per person, with years 4 and 5 much smaller than the first three.
- The 100% + deductible arm is small (1,074 rows, 286 people) and confined to one site, on top of its covariate imbalance.
- The outcome is zero-heavy and skewed (overall 22% zeros, mean 171.57 vs median 35.38), so means alone can mislead.

## What follows for Notebook 04

Use the six arms with the free-care arm as the reference. Compare unadjusted and adjusted estimates, adjust for site along with age, sex, race, income, education, family size and the health variables, and cluster standard errors by `zper`. Report effect sizes with confidence intervals, not just p-values. Treat the 100% + deductible arm as a small, single-site group and check how much the results depend on including it. All of this describes cost-sharing effects in RAND HIE; it is not a clinic pricing result for Ahmedabad.
