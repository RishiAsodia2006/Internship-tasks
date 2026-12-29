# Cohort and retention analysis

## What "retention" means in this data

Notebook 05 looks at how long people stay in the panel of `data/processed/rand_hie_clean.csv`. The file has one row per person-year, so retention here means continued appearance across study years. It is not a patient returning to a clinic. There are no visit records in the dataset, and RAND HIE varied insurance cost sharing rather than running a clinic loyalty programme.

The panel covers 5,912 people and 20,190 person-years across five study years. People appear between 1 and 5 times.

## Cohort structure

Sorting each person's years gives a clear pattern:

| Pattern | People |
|---|---|
| Years 1, 2, 3 | 3,710 |
| Years 1, 2, 3, 4, 5 | 1,584 |
| Other, partial or with a gap | 618 |

Twelve people have non-consecutive years. The two large groups look like planned enrolments: a 3-year term and a 5-year term. Most of the 618 in "other" are late entrants, people who joined for a year or two, or people with a missing middle year.

That reading matches the year totals. Years 1 to 3 hold 5,638, 5,575 and 5,548 person-years. Years 4 and 5 hold 1,715 and 1,714. The drop is close to a third of the file, concentrated between years 3 and 4.

## Year-to-year continuation

Continuation from one year to the next, overall and by arm:

| Transition | Overall rate |
|---|---|
| Year 1 to 2 | 97.1% |
| Year 2 to 3 | 97.3% |
| Year 3 to 4 | 30.4% |
| Year 4 to 5 | 98.3% |

By arm at the year 3 to 4 step: 95% arm 24.2%, 0% + deductible 24.7%, Free (plan 11) 30.4%, 25% arm 33.6%, 50% arm 39.3%, 100% + deductible 46.5%. The other three transitions stay between 94% and 99.5% in every arm.

The year 3 to 4 drop is the planned end of the 3-year enrolments, not people quitting. What stands out is that the share continuing differs sharply by arm: from about one in four to nearly one in two.

## Cohort composition by arm

The share of people in the 5-year cohort varies by arm:

| Arm | 3-year cohort | 5-year cohort | Other |
|---|---|---|---|
| Free (plan 11) | 63.5% | 27.2% | 9.2% |
| 0% + deductible | 66.8% | 21.1% | 12.1% |
| 25% | 60.3% | 30.2% | 9.5% |
| 50% | 56.1% | 35.8% | 8.1% |
| 95% | 65.5% | 20.5% | 14.0% |
| 100% + deductible | 50.0% | 41.3% | 8.7% |

A chi-square test on this table gives 102.34 with 10 degrees of freedom, p < 0.001. Enrollment length was not spread evenly across the arms. The 100% + deductible arm has the largest 5-year share (41.3%) and the 95% arm the smallest (20.5%). Site 1 also carries far more 5-year records (49.6% of its people) than the other sites, which sit between 23% and 26%.

Among people present in year 1 only, the share still present in year 5 runs from 21.6% in the 95% arm to 43.6% in the 100% + deductible arm, so restricting to year-1 starters does not remove the gap.

## Who stayed the full five years?

Among the clean 3-year and 5-year cohorts, their year-1 characteristics differ a little:

| Year-1 measure | 3-year cohort | 5-year cohort | Mann-Whitney p |
|---|---|---|---|
| Mean spending (`meddol`) | 136.39 | 164.76 | 0.017 |
| Share with any spending | 0.78 | 0.83 | — |
| Mean physician visits | 2.82 | 3.10 | — |
| Age | 25.23 | 24.65 | 0.347 |
| Income | 7,881.87 | 8,415.78 | < 0.001 |
| Education (years) | 11.92 | 12.10 | — |
| Family size | 3.87 | 3.94 | — |
| General health index | 73.41 | 73.12 | 0.170 |
| Chronic disease score | 11.07 | 11.45 | — |

The 5-year group was slightly richer and spent more in year 1, and was a touch more likely to have any spending. Health and age look alike. The gaps are small in size but systematic.

## What this means for the rest of the project

- The panel is unbalanced by design. Years 4 and 5 are much smaller because most people had 3-year terms.
- Enrollment length is tied to arm and to site. The 95% arm has the fewest 5-year people, the 100% + deductible arm the most. Any arm difference for the full five years partly reflects who was around to be observed.
- The 5-year cohort looks slightly better off and spent a little more at baseline. Leaving the year 4 and 5 rows out of a comparison therefore tilts the remaining sample a little, and Notebook 04's arm comparisons inherit that tilt.
- Notebooks 06 to 08 should split by person and should not treat person-years as independent. Year or cohort controls are worth checking when the model uses all five years.

## Limits

- Enrollment length is inferred from observed years, not read from a field. People with gaps or partial years make the cohort labels approximate.
- The file has no family id, so household clustering and household-level retention cannot be checked.
- "Retention" here is study continuation. It says nothing about patients returning to the Ahmedabad clinic in the assignment brief.
- RAND HIE ran in the United States from 1974 to 1982. The enrolment terms belong to that trial.
