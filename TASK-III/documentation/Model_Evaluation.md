# Model evaluation

## What Notebook 08 checks

Notebook 08 puts the models from Notebook 07 under a closer look: cross-validation grouped by person, error patterns by cost-sharing arm and spending band, calibration of the any-spending classifier, the size and direction of the Ridge coefficients, and a reload check on the saved model files. It works from `data/processed/rand_hie_model.csv` with the same 16 predictors and the same preprocessing. `year` stays out.

## Five-fold cross-validation

Folds are grouped by `zper` (`GroupKFold`, 5 folds), so no person appears in both training and validation within a fold. Each fold holds out roughly 4,037 to 4,038 rows and 1,181 to 1,182 people, and the same Ridge and logistic pipelines are refitted inside each fold.

| Fold | MAE ($) | RMSE ($) | R² ($) | RMSE (log) | AUC | Brier |
|---|---|---|---|---|---|---|
| 1 | 144.77 | 616.55 | -0.026 | 1.903 | 0.747 | 0.146 |
| 2 | 160.39 | 828.41 | -0.014 | 1.975 | 0.731 | 0.152 |
| 3 | 165.12 | 812.58 | -0.016 | 1.962 | 0.729 | 0.152 |
| 4 | 153.99 | 616.07 | 0.019 | 1.894 | 0.746 | 0.149 |
| 5 | 151.62 | 601.67 | -0.025 | 1.929 | 0.730 | 0.147 |
| Mean (sd) | 155.18 (7.88) | 695.06 (114.80) | -0.012 (0.018) | 1.933 (0.036) | 0.737 (0.009) | 0.149 (0.003) |

Pooled out-of-fold scores: MAE $155.18, RMSE $702.60, R² -0.012, RMSE (log) 1.933, AUC 0.737, Brier 0.149. These match the fold means. The holdout numbers from Notebook 07 (Ridge RMSE log 1.947, AUC 0.728) sit close to the cross-validated ones, so the holdout split was not unusually kind or harsh. The spread is wider on dollar metrics than on log or AUC: fold RMSE ranges from $602 to $828 because a few very large bills happen to fall in particular folds. R² is never meaningfully positive.

## Error by arm on the holdout

The table reads `bias` as predicted mean minus actual mean, so negative values mean under-prediction.

| Arm | Rows | Actual mean | Ridge pred | Two-part pred | MAE Ridge | MAE two-part | MAE RF | Bias Ridge | Bias two-part |
|---|---|---|---|---|---|---|---|---|---|
| Free (plan 11) | 1,432 | 198.54 | 63.97 | 76.13 | 174.86 | 172.96 | 175.24 | -134.58 | -122.42 |
| 0% + deductible | 797 | 161.32 | 27.24 | 54.71 | 150.36 | 151.25 | 152.70 | -134.08 | -106.61 |
| 25% | 871 | 156.78 | 35.71 | 53.10 | 140.45 | 142.71 | 143.53 | -121.07 | -103.68 |
| 50% | 244 | 106.08 | 28.66 | 48.57 | 95.82 | 97.63 | 95.46 | -77.42 | -57.50 |
| 95% | 457 | 114.93 | 19.23 | 37.36 | 110.68 | 113.29 | 110.00 | -95.70 | -77.57 |
| 100% + deductible | 278 | 177.97 | 21.90 | 42.89 | 171.38 | 171.58 | 171.29 | -156.07 | -135.09 |

Every arm is under-predicted in dollars, by $77 to $156 on the Ridge predictions. The pattern follows the actual arm means: the model compresses everyone toward the middle and cannot produce arm means of $150 to $200. Because the log-scale model is converted with `expm1` and has no smearing adjustment, it lands near a conditional median, not a conditional mean. The three model families track each other closely in MAE within each arm, with the two-part model usually a little less negative in bias because it multiplies probability by a positive-spender estimate.

## Error by spending band

| Actual band | Rows | Actual mean | Ridge pred | Two-part pred | RF pred | Bias Ridge | Bias two-part | Bias RF |
|---|---|---|---|---|---|---|---|---|
| 0 | 890 | 0.00 | 20.38 | 39.21 | 21.07 | +20.38 | +39.21 | +21.07 |
| (0, 50] | 1,521 | 22.67 | 29.52 | 46.95 | 32.11 | +6.84 | +24.28 | +9.44 |
| (50, 200] | 1,053 | 99.67 | 52.99 | 72.09 | 55.89 | -46.68 | -27.58 | -43.78 |
| (200, 1,000] | 462 | 442.39 | 73.18 | 91.09 | 65.61 | -369.21 | -351.30 | -376.78 |
| > 1,000 | 153 | 2,179.72 | 89.15 | 100.74 | 74.39 | -2,090.57 | -2,078.98 | -2,105.33 |

This is the clearest result of the evaluation. The models shrink hard toward the centre: they predict $20 to $39 for people who spend nothing, and about $74 to $101 for the top band whose actual mean is $2,179.72. Even the modest band of $50 to $200 is under-predicted. Three hundred and fifteen rows out of 4,079 account for the blow-up in dollar RMSE. That matches the negative R²: on the dollar scale, predicting the overall mean (baseline R² -0.06) is nearly as good as the models, and in cross-validation the models only barely beat it.

## Classifier calibration

The logistic model for any spending was checked in ten probability deciles on the holdout. Brier score is 0.152 and AUC is 0.728, against 0.149 in cross-validation. Within each decile the observed share tracks the mean predicted probability closely: gaps are mostly under 0.03, the largest is +0.086 in the lowest decile (predicted 0.431, observed 0.517) and -0.077 in the fourth decile (predicted 0.758, observed 0.681). Mean predicted probability is 0.777 against an observed share of 0.782. For a yes/no question, the classifier is reasonably calibrated and useful for ranking, even though the dollar amount is not.

## Ridge coefficients

The Ridge model is standardised numeric inputs plus one-hot categoricals with `drop="first"`. The reference categories are the first alphabetically: the `arm` reference is **0% + deductible** and the `site` reference is **site 1**. So coefficients compare against those, not against free care.

The fifteen largest coefficients in absolute size:

| Feature | Coefficient (log1p spending) |
|---|---|
| arm = Free (plan 11) | +0.755 |
| site = 5 | -0.360 |
| Black | -0.332 |
| arm = 100% + deductible | -0.310 |
| arm = 95% | -0.277 |
| arm = 25% | +0.248 |
| Chronic disease score (`disea`) | +0.241 |
| Female | +0.221 |
| Age | +0.215 |
| site = 6 | -0.203 |
| Income (thousands) | +0.155 |
| Physical limitations (`physlm`) | +0.150 |
| General health index (`xghindx`) | -0.138 |
| site = 3 | +0.133 |
| Family size (`num`) | -0.121 |

Smaller ones include poor self-rated health +0.102, site 4 -0.085, education +0.080, site 2 -0.079, fair health +0.070, took baseline physical +0.031, mental health index -0.028, arm 50% +0.005 and good self-rated health -0.001. These are associations in a predictive model, not causal effects, and several repeat the patterns from Notebook 04: free care sits highest, the higher coinsurance arms sit lower than the 0% + deductible reference, and poorer health and more chronic conditions go with higher spending.

## Reload check

All four saved pipelines (`ridge_log1p`, `logistic_any`, `ridge_spenders`, `rf_log1p`) load from `model/`. The reloaded Ridge predicts $8.57 to $9.07 for the first five rows and the logistic reload returns probabilities around 0.536 to 0.538. That is a low sample spend, and it confirms the artefacts are usable as saved.

## Verdict

- The cross-validation confirms the holdout ranking. The models are stable across folds, with AUC around 0.73 to 0.74 and log-scale RMSE around 1.93.
- On dollars, none of the models has real skill. The errors are systematic: under-prediction of high spenders, over-prediction of zero spenders, and a compressed set of predicted dollar values ($20 to $100 across the whole test set). This is a property of predicting a heavy-tailed outcome and converting from logs without smearing.
- The any-spending classifier is the useful piece. It ranks and is calibrated. The dollar amount is not.
- Between the Ridge log1p and the two-part model, the difference is small. The two-part model is easier to explain and slightly better on dollar RMSE and arm bias; the Ridge is slightly better on MAE and on log RMSE and far simpler. The random forest adds nothing over them.
- If this model is carried into Notebook 09, it should be used for ranking or for the probability of any spending, not as a dollar forecast.

## Limits

- The evaluation is on one dataset with no family identifier, so household clustering cannot be checked. Grouping is at person level only.
- `year` is excluded from predictors by design; the evaluation therefore says nothing about performance in a new study year.
- Predictive performance is not a causal estimate. The cost-sharing differences in the coefficients repeat Notebook 04's findings but are not adjusted in the same way.
- RAND HIE is a US insurance experiment from 1974 to 1982. Nothing here validates a model for clinic spending in Ahmedabad.

## Files written

- Metrics: `outputs/metrics/cv_fold_metrics_08.csv`, `cv_oof_metrics_08.csv`, `final_metrics_08.csv`.
- Tables: `outputs/tables/error_by_arm_08.csv`, `error_by_spending_band_08.csv`, `calibration_08.csv`, `ridge_coefficients_08.csv`.
- Figures: `outputs/figures/predicted_vs_actual_08.png`, `classification_calibration_08.png`.
