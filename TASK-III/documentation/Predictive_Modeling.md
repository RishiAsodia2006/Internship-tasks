# Predictive modelling

## What Notebook 07 does

Notebook 07 fits models that predict annual medical spending from the modelling table in `data/processed/rand_hie_model.csv` (20,186 person-years, 5,908 people). It uses 16 predictors: age, sex, race, income in thousands, education, family size, the six baseline health measures, `site` and the six-arm cost-sharing group `arm`. `year` is left out so predictions do not lean on the study year a row happens to come from. Targets are `meddol` and `log1p_meddol` for spending, `binexp` for any spending.

## Train/test split

The split is by person (`GroupShuffleSplit`, 20% test, seed 42), not by row, because the same person appears up to five times. The test set has 4,079 rows and 1,182 people; the training set has 16,107 rows and 4,726 people. No person is in both.

Numeric predictors are standardised and `site`/`arm` are one-hot encoded inside a scikit-learn pipeline, so the same steps apply at fit and predict time. The fitted pipelines are saved to `model/`.

## Models compared

1. **Baseline**: predict the training mean of `log1p(meddol)` for everyone.
2. **Ridge on `log1p(meddol)`** (alpha 1.0). Predictions are transformed back to dollars with `expm1`.
3. **Two-part model**: a logistic regression for the chance of any spending, multiplied by a Ridge model of log spending among people who spent something.
4. **Random forest on `log1p(meddol)`**: 300 trees, minimum 5 rows per leaf.

## Results on the holdout

| Model | MAE ($) | RMSE ($) | R² ($) | RMSE (log) |
|---|---|---|---|---|
| Two-part (logistic x ridge) | 150.97 | 593.80 | -0.01 | not computed |
| Ridge log1p | 150.57 | 598.21 | -0.03 | 1.95 |
| Random forest log1p | 151.71 | 599.48 | -0.03 | 1.94 |
| Baseline: mean log1p | 157.50 | 607.53 | -0.06 | 2.14 |

The scoring rule is simple: lower is better for MAE and RMSE, higher for R². On the log scale the random forest (1.94) and Ridge (1.95) land almost together, ahead of the baseline (2.14). On dollars, the two-part model has the lowest RMSE, Ridge the lowest MAE, and the gap between all three is small. Every model has a non-positive dollar R², so none explains the dollar-level variation in spending; a handful of very large bills dominate the variance and no model captures them.

The any-spending classifier works better on the binary question: AUC 0.728, accuracy 0.784, mean predicted probability 0.777 against an observed share of 0.782. It ranks who is likely to spend reasonably well and its average level is on target. It is not good enough to pin down individual amounts.

## What this means

- The predictors carry a modest signal about **whether** a person-year has any spending at all (AUC 0.73), but very little about **how much** is spent once the heavy tail is in play.
- Simple models (Ridge, two-part) do as well as or slightly better than a random forest. Complexity is not buying accuracy here.
- The nearest useful reading is risk ranking or broad targeting, not individual bill prediction.
- The two-part model is easier to read because it splits the two margins. Its MAE is a fraction higher than Ridge's and its dollar RMSE a fraction lower; no real gap.
- The holdout is a single split. Whether these rankings hold across folds is the job of Notebook 08.

## Caveats

- This is predictive, not causal. Coefficients reflect associations in RAND HIE (United States, 1974 to 1982) and say nothing about clinic consultation fees in Ahmedabad.
- Converting log-space predictions with `expm1` gives something nearer the median than the mean; the two-part model uses the median spending among spenders multiplied by the predicted probability, with no smearing correction. That is part of why the dollar metrics are what they are.
- The random forest artefact is 69 MB; the linear models are a few kilobytes. Since accuracy is similar, the smaller models are the easier ones to ship.
- The dataset has no family id, so person is the only grouping available.

## Files written

- Models: `model/ridge_log1p.joblib`, `model/logistic_any.joblib`, `model/ridge_spenders.joblib`, `model/rf_log1p.joblib`.
- Metrics: `outputs/metrics/model_comparison_07.csv`, `outputs/metrics/classification_metrics_07.csv`.
- Predictions: `outputs/predictions/test_predictions_07.csv` (one row per test person-year with actuals, model predictions and predicted probability of any spending).
