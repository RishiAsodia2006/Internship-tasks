# Data dictionary

This dictionary covers all 46 columns of `data/raw/RandHIE.csv`. Descriptions come from the Rdatasets documentation for `sampleSelection::RandHIE`, which cites Cameron and Trivedi (2005), Table 20.4, and Newhouse (1999), ICPSR 6439. I checked every derived column against the actual CSV on 29 December 2026; the Notes column records what the file shows and flags the three places where the published description does not match the data.

## Design, identifiers and cost-sharing variables

| Variable | Type | Description | Notes |
|---|---|---|---|
| `rownames` | int | Row number from the R data frame | Runs 1 to 20,190 with no gaps. Index only; not a variable. |
| `plan` | int | HIE plan number | 18 values: 1 to 11 and 13 to 19. Plan 12 does not appear. Constant within person. |
| `site` | int | Place of residence at initial enrolment | 6 codes. Constant within person. |
| `coins` | int | Coinsurance rate | Values 0, 25, 50, 95, 100. Constant within person. |
| `tookphys` | int | 1 if the person took the baseline physical | 0: 8,128 rows; 1: 12,062 rows. |
| `year` | int | Study year | 1 to 5. Years 4 and 5 are much smaller (1,715 and 1,714 rows). |
| `zper` | int | Person identifier | 5,912 distinct people, each seen 1 to 5 times. |
| `idp` | int | 1 if the person is on an individual deductible plan | 1 for plans 1, 2, 3, 4 and 13. |
| `mdeoff` | float | Maximum expenditure offer | 0 on all rows of free-care plan 11. Missing on 5 rows. |
| `pioff` | float | Participation incentive payment | 0 on 4,762 rows. Missing on 5 rows. |
| `time` | float | Time eligible during the year | Almost always 1 (min 0.077, mean 0.999). |

## People, families and demographics

| Variable | Type | Description | Notes |
|---|---|---|---|
| `black` | float | 1 if the race of the household head is Black | Stored as float, but no missing values. |
| `income` | float | Family income | 0 on 176 rows; maximum 29,237.54. |
| `xage` | float | Age in years | Continuous (for example 42.88). `child` equals `xage < 18` on every row. |
| `female` | int | 1 if the person is female | Binary. |
| `educdec` | float | Education of the household head, in years | Missing on 4 rows. |
| `num` | int | Family size | Used to build `lfam` and `lnum`. |
| `child` | int | 1 if age is under 18 | Matches `xage < 18` for all 20,190 rows. |
| `fchild` | int | `female * child` | Matches the product on all 20,190 rows. |

## Spending, utilisation and health indicators

| Variable | Type | Description | Notes |
|---|---|---|---|
| `outpdol` | float | Outpatient expenses, excluding dental, psychotherapy, drugs and supplies | Never negative. |
| `drugdol` | float | Outpatient and dental drug expenses | Never negative. |
| `suppdol` | float | Outpatient and dental supply expenses | Never negative. |
| `mentdol` | float | Outpatient psychotherapy expenses | Never negative. |
| `inpdol` | float | Inpatient expenses (hospital, mental hospital, nursing home) | Never negative. |
| `meddol` | float | Total covered medical expenses: inpatient and outpatient, including drugs and supplies | Mean 171.57, median 35.38, maximum 39,182.02. 22.06% of rows are zero. Equals the sum of the four components above to within a fraction of a cent except rownames 6173 and 19896 (gaps of 7.75 and 10.29 dollars). |
| `totadm` | int | Annual number of covered hospital admissions | Count. |
| `inpmis` | int | Incomplete hospital records flag | 0 or 1. |
| `mentvis` | int | Annual outpatient psychotherapy visits | Capped at 52 covered visits per year in the study design. |
| `mdvis` | int | Annual face-to-face physician visits | Excludes dental, psychotherapy and radiology-only visits. |
| `notmdvis` | int | Annual face-to-face non-physician visits | Covers therapists, chiropractors, podiatrists and similar providers. |
| `mhi` | float | Mental health index | Score, 12.2 to 100. |
| `disea` | float | Number of chronic diseases | Stored as float with values from 0 to 58.6, so the file does not hold integer counts here. |
| `physlm` | float | Physical limitations | Score, not a 0/1 indicator. 11 distinct values between 0 and 1. |
| `ghindx` | float | General health index | Missing on 5,223 rows (2,913 adults, 2,310 children). |
| `xghindx` | float | General health index with missing values imputed | No missing values. Equals `ghindx` on all 14,967 rows where `ghindx` is observed. |
| `hlthg` | int | 1 if self-rated health is good (baseline: excellent) | Binary. |
| `hlthf` | int | 1 if self-rated health is fair (baseline: excellent) | Binary. |
| `hlthp` | int | 1 if self-rated health is poor (baseline: excellent) | Binary. |

## Derived and transformed columns

| Variable | Type | Description | Notes |
|---|---|---|---|
| `lfam` | float | log(family size) | Equals log(`num`) on every row. Identical to `lnum`. |
| `lnum` | float | log(family size) | Duplicate of `lfam`, not a second measure. |
| `lpi` | float | log(participation incentive payment) | Equals log(`pioff`) where `pioff > 0`; is 0 where `pioff = 0` (4,762 rows). |
| `logc` | float | Documented as log(coins + 1) | Holds for coins 25, 50 and 95, and for plan 11 (0). Equals 0 at coins 100 (plans 2 to 4) and ln(96) = 4.5643 for plan 13. Do not recompute. |
| `fmde` | float | Documented as 0 when `idp = 1`, otherwise the log of a function of `mdeoff` and `coins` | 0 for all free-care rows and for plans 2 to 4. Plan 13 has 4 non-zero values that track `mdeoff` at an implied 95% coinsurance rate. Use as supplied. |
| `linc` | float | Documented as log(income) | Actually ln(income + 1) on all 20,190 rows (max difference 4.8e-7); 0 when income is 0. |
| `lnmeddol` | float | log(`meddol`) | Missing on exactly the 4,453 rows where `meddol = 0`. |
| `binexp` | int | 1 if `meddol > 0` | Matches on all 20,190 rows. |

## Rules that follow from the checks

- Drop `rownames` before analysis. It is an index, not data.
- Do not recompute `linc`, `logc` or `fmde`. Use them as supplied, because they encode how the source authors handled the special insurance plans. If you derive your own versions in Notebook 06, give them new names.
- `lnmeddol` is missing by construction when spending is zero. Do not impute it with zero; decide in Notebook 02 how to handle zeros (for example, model `meddol` directly or use a two-part model).
- `lfam` and `lnum` are the same variable. Keep only one in models to avoid duplicate features.
- `xghindx` is an imputed copy of `ghindx`. Using both as predictors would duplicate information, and using `xghindx` means accepting the source's imputation.
- Spending total: `meddol` matches `outpdol + drugdol + suppdol + inpdol` except on five rows. Use `meddol` as provided and inspect those five rows in Notebook 02.
- The 46 columns include 9 pairs or groups of variables that are transforms of others. A model should pick one version from each group: `income`/`linc`, `num`/`lfam`/`lnum`, `ghindx`/`xghindx`, `meddol`/`lnmeddol`/`binexp`, `coins`/`logc`/`fmde`/`idp`, `female`/`child`/`fchild`.

## Sources

- Rdatasets documentation: https://vincentarelbundock.github.io/Rdatasets/doc/sampleSelection/RandHIE.html
- Cameron, A. C. and Trivedi, P. K. (2005). *Microeconometrics: Methods and Applications*. Cambridge University Press, Table 20.4.
- Newhouse, J. P. (1999). ICPSR study 6439 codebook: https://www.icpsr.umich.edu/web/NACDA/studies/6439
- Verification script output against `data/raw/RandHIE.csv`, 29 December 2026.
