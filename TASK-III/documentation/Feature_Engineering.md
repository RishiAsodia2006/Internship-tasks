# Feature engineering

## What Notebook 06 does

Notebook 06 turns `data/processed/rand_hie_clean.csv` into a modelling table for Notebooks 07 and 08. It rebuilds the six-level `arm` column, chooses the predictors, checks for leakage and collinearity, and writes `data/processed/rand_hie_model.csv` plus a feature catalogue in `outputs/tables/feature_catalog.csv`.

The table keeps one row per person-year: 20,186 rows covering 5,908 people. Four rows were dropped because `educdec` is missing; every other column in the modelling set is complete.

## Targets

Three target columns travel with the modelling table:

- `meddol`: annual covered medical spending in dollars. This is the main target and the one a two-part model rebuilds from the next two.
- `log1p_meddol`: `log(1 + meddol)`. It keeps the 22% zero rows in the outcome instead of dropping them.
- `binexp`: 1 if spending is positive, 0 otherwise. It feeds the "any spending" classifier and the first part of a two-part model.

`lnmeddol` is left out of the table. It exists only for spenders and would force the zero-spending rows out of any model that uses it.

## Predictors

Seventeen predictors go in. They fall into four groups:

| Group | Columns |
|---|---|
| Demographics | `xage`, `female`, `black`, `income_k` (income in thousands), `educdec`, `num` (family size) |
| Health at baseline | `xghindx`, `disea`, `physlm`, `hlthg`, `hlthf`, `hlthp`, `tookphys`, `mhi` |
| Context | `site`, `year` |
| Insurance design | `arm` (the six cost-sharing arms from Notebook 03) |

`arm` replaces `plan`, `coins` and `idp`: those three carry the same plan assignment in three different codes, and the six-arm version is the one the analysis uses.

## What was kept out, and why

Two kinds of column were excluded.

**Leakage and outcome-side columns.** None of these are known before the year is over, or they are built from the spending figures being predicted:

- The spending components: `outpdol`, `drugdol`, `suppdol`, `mentdol`, `inpdol`.
- Other versions of the target: `meddol`, `lnmeddol`, `log1p_meddol`, `binexp`.
- Same-year utilisation counts: `totadm`, `mentvis`, `mdvis`, `notmdvis`.
- `inpmis`, a flag about incomplete hospital records, and `time`, the share of the year the person was eligible.

An assertion in the notebook fails if any of these names appear in the predictor list.

**Duplicates and derived columns.** Several columns restate another column, so only one version of each was kept:

- `child` equals `xage < 18`; `fchild` equals `female * child`. `xage`, `female` and `num` already cover them.
- `lfam` is `log(num)`; `linc` is `log(income + 1)`. Income is kept on the dollar scale (`income_k`) because tree models and linear models both handle it, and the log version was not needed.
- `logc` and `fmde` are supplied plan-cost variables whose documented formulas break on plans 2 to 4 and 13 (see `Data_Dictionary.md`). Leaving them out avoids building a model on an odd coding.
- `mdeoff`, `pioff` and `lpi` describe the plan-offer and payment design; they overlap with `arm` and `pioff` is missing on 5 rows.
- `plan`, `coins` and `idp` are folded into `arm`.

## Correlation check

A correlation matrix of the numeric predictors (saved as `outputs/figures/feature_correlation.png`) found no pair above |r| = 0.7. The strongest relationship is `mhi` with `xghindx` at 0.41, which is moderate and not a duplicate. No numeric feature had to be dropped on collinearity grounds.

## Things to know before modelling

- CSV does not store pandas category types. `site`, `year` and `arm` come back as strings or integers in Notebook 07 and should be turned back into categories there, with the arm order fixed to Free, 0% + deductible, 25%, 50%, 95%, 100% + deductible.
- `year` is in the model table and was used as a predictor in the correlation check. If the model is meant to predict a new, unseen year, `year` should come out; for an in-sample split across the existing five years it can stay. Notebook 07 should state which choice it makes.
- The 4 dropped rows all had missing `educdec`; no other missing values were imputed.
- The feature catalogue lists the 17 predictors only. Targets and the `zper` identifier are not rows in it.
- Rows are person-years, and the same person appears up to five times. Any split or cross-validation in 07 and 08 has to group by `zper`, or the same person ends up on both sides of the evaluation.

## Files written

- `data/processed/rand_hie_model.csv`: 20,186 rows, 21 columns (`zper`, `year`, `arm`, the three targets, the 14 numeric predictors and `site`).
- `outputs/tables/feature_catalog.csv`: predictor, dtype and role for the 17 predictors.
- `outputs/figures/feature_correlation.png`: numeric predictor correlation heatmap.
