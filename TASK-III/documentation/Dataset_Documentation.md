# Dataset documentation: RAND Health Insurance Experiment

## What this file is

The RAND Health Insurance Experiment (RAND HIE) was a randomised study of health insurance in the United States that ran from 1974 to 1982. Families were assigned to insurance plans that differed in the coinsurance rate, which is the share of a medical bill the patient pays, and in one arm by a deductible. The study recorded what each enrolled person spent and used in each year.

The working copy is `data/raw/RandHIE.csv`. It has 20,190 rows and 46 columns. All columns are numeric: 21 are stored as integers and 25 as floats. Missing values are empty fields, not sentinel codes.

## Where the file came from

- Local path: `data/raw/RandHIE.csv` (6,105,888 bytes). The file is read-only in this project and is never edited or overwritten.
- Download URL: https://vincentarelbundock.github.io/Rdatasets/csv/sampleSelection/RandHIE.csv
- R documentation page: https://vincentarelbundock.github.io/Rdatasets/doc/sampleSelection/RandHIE.html
- The Rdatasets page describes the dataset as `sampleSelection::RandHIE` and credits Cameron and Trivedi (2005), *Microeconometrics: Methods and Applications*, Table 20.4, and Newhouse (1999), ICPSR study 6439.
- Official codebook: https://www.icpsr.umich.edu/web/NACDA/studies/6439 (Newhouse, 1999, *RAND HIE: Codebook for Fee-for-Service Annual Expenditures and Visit Counts*).

This copy is an analysis-ready extract. Several columns are transforms built by the authors of the source package (logs, interactions, an imputed health index, a spending indicator), so the file is not the archival ICPSR extract. Column-level definitions are in `Data_Dictionary.md`.

## What one row means

A row is one person-year: one person in one study year. Key counts, checked on 29 December 2026:

| Property | Value |
|---|---|
| Rows | 20,190 |
| Columns | 46 |
| Unique persons (`zper`) | 5,912 |
| Study years (`year`) | 1 to 5 |
| Sites (`site`) | 6 |
| Observations per person | 1 to 5, mean 3.42, median 3 |

The panel is unbalanced. Years 1 to 3 hold between 5,548 and 5,638 rows each, while years 4 and 5 hold 1,715 and 1,714 rows. Some people were enrolled for three years only. There is no family identifier column. Family-level variables such as `income` and `num` repeat for every member, and the smallest family-level unit the file supports is the person.

## Treatment arms as recorded

`plan` has 18 distinct values: 1 through 11 and 13 through 19. Plan code 12 does not appear. Coinsurance (`coins`) takes five values, and the plans line up with them cleanly:

| `coins` | Plan codes | Rows | `idp` |
|---|---|---|---|
| 0 | 1, 11, 13 | 10,997 | 1 for plans 1 and 13; 0 for plan 11 |
| 25 | 5, 6, 7, 17, 18, 19 | 4,065 | 0 |
| 50 | 8, 9, 10 | 1,401 | 0 |
| 95 | 14, 15, 16 | 2,653 | 0 |
| 100 | 2, 3, 4 | 1,074 | 1 |

For every person, `plan`, `coins`, `site` and `idp` take a single value across all their rows. No person switches plan.

Two caveats for later notebooks. First, the dataset records assigned plans, not the randomisation itself, so Notebook 03 can test covariate balance across arms but cannot re-prove random assignment from this file alone. Second, the plan numbering looks arbitrary, so always group by the `coins`/`idp` columns or use the mapping above rather than assuming that consecutive plan numbers form one arm.

## Spending and use

`meddol` is total covered medical spending (inpatient plus outpatient, including drugs and supplies). It has a mean of 171.57, a median of 35.38, a maximum of 39,182.02, and no negative values. 22.06% of person-years have `meddol` equal to zero. `lnmeddol` is blank in exactly those 4,453 rows, so the missingness is structural: the log of zero is undefined. `binexp` is 1 when spending is positive and 0 otherwise, with no exceptions.

Zero-spending shares by coinsurance arm, unadjusted:

| `coins` | Share of rows with `meddol = 0` |
|---|---|
| 0 | 18.8% |
| 25 | 21.3% |
| 50 | 22.8% |
| 95 | 34.8% |
| 100 | 26.3% |

These are raw shares, not causal estimates, and the arms differ in size and composition. They are listed only to flag the zero-inflation that any model or test has to handle.

Utilisation columns are `mdvis`, `notmdvis`, `mentvis` and `totadm`. `inpmis` flags incomplete hospital records.

## Missing values

| Column | Missing rows | Share | Pattern |
|---|---|---|---|
| `ghindx` | 5,223 | 25.9% | 2,913 adults and 2,310 children |
| `lnmeddol` | 4,453 | 22.1% | Every row with `meddol = 0` |
| `mdeoff` | 5 | 0.02% | Small number of rows |
| `pioff` | 5 | 0.02% | Small number of rows |
| `educdec` | 4 | 0.02% | Small number of rows |

Every other column is complete. `xghindx` has no missing values and equals `ghindx` wherever `ghindx` is present (14,967 rows), so it is an imputed version of the health index. It is not a second measurement.

## Where the documented definitions and the data disagree

The Rdatasets documentation describes four derived columns with simple formulas. Three of those formulas do not hold across the whole file:

- **`linc`**: documented as log(income), but it equals ln(income + 1) for all 20,190 rows (largest difference 4.8e-7). At `income = 0` (176 rows) it is 0 rather than undefined. Treat `linc` as the source's own derived column.
- **`logc`**: documented as log(coins + 1). That holds for the 25%, 50% and 95% arms and for the free-care plan 11 (where it is 0). It does not hold for plans 2 to 4 (`coins = 100`, `logc = 0`) or for plan 13 (`coins = 0`, `idp = 1`, `logc = ln(96) = 4.5643`).
- **`fmde`**: documented as 0 when `idp = 1`. That is true for plans 2 to 4, but plan 13 has four non-zero `fmde` values that move with `mdeoff`, consistent with an implied 95% coinsurance rate (for example, `mdeoff = 300` gives 5.755 and `mdeoff = 450` gives 6.161). All free-care rows (plan 11) have `mdeoff = 0` and `fmde = 0`.
- **`meddol`**: equals `outpdol + drugdol + suppdol + inpdol` to within a fraction of a cent on 20,188 rows. The other two rows, rownames 6173 and 19896, differ by 7.75 and 10.29 dollars. Keep `meddol` as supplied and check those two rows in cleaning rather than recomputing the total.

`idp` behaves as documented: it marks plans 1, 2, 3, 4 and 13. `logc` and `fmde` encode how the original authors treated the individual-deductible and 100% arms, so they should be used as given and not recalculated.

Other checks that passed exactly: `child` equals `xage < 18`; `fchild` equals `female * child`; `lfam` and `lnum` both equal log(`num`) (in fact they are identical to each other); `binexp` equals `meddol > 0`; `lpi` equals log(`pioff`) when `pioff > 0` and is 0 on the 4,762 rows where `pioff = 0`.

## What the data can and cannot answer

The file supports comparisons of spending and utilisation across cost-sharing arms, adjusted regression, predictive models of annual spending, and longitudinal descriptions of people over their study years. The repeated person rows also matter for any inference: 20,190 rows are not 20,190 independent people.

The file cannot answer a question about clinic consultation fees in Ahmedabad. RAND HIE varied insurance cost-sharing, not the price a clinic sets for a visit, and it measured outcomes in the United States between 1974 and 1982. Any Ahmedabad pricing scenario in Notebook 09 has to be labelled as a hypothetical translation built on stated assumptions. It is not a result observed in this dataset.

## Sources

1. Rdatasets, `sampleSelection::RandHIE` documentation: https://vincentarelbundock.github.io/Rdatasets/doc/sampleSelection/RandHIE.html
2. Cameron, A. C. and Trivedi, P. K. (2005). *Microeconometrics: Methods and Applications*. Cambridge University Press, Table 20.4.
3. Newhouse, J. P. (1999). *RAND Health Insurance Experiment [in Metropolitan and Non-Metropolitan Areas of the United States], 1974-1982*, ICPSR 6439. https://www.icpsr.umich.edu/web/NACDA/studies/6439
4. Variable checks against `data/raw/RandHIE.csv`, run on 29 December 2026 (see `Data_Dictionary.md` for per-column notes).
