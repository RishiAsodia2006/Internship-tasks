# Limitations

This file gathers the limits that recur across the notebooks so they are not scattered or forgotten. They set what the project can claim.

## The data is not from an Ahmedabad clinic

- The dataset is the RAND Health Insurance Experiment, a randomised insurance study in the United States from 1974 to 1982. It varied how much of a medical bill an insured person paid (coinsurance 0, 25, 50, 95, 100 percent, with individual deductibles on some plans). It did not vary the consultation fee a clinic charges.
- Every finding about spending, visits and revenue belongs to RAND HIE. The Ahmedabad translation in Notebook 09 is a scenario built on assumptions and is labelled that way.
- Prices, clinical practice, insurance markets and patient behaviour in 1970s America differ from a 2026 Indian clinic chain. External validity is the main open question.

## Design limits

- Randomisation happened at family level in the original trial, but the file has no family id. Clustering is possible at person level only, so standard errors are probably slightly too small because people from the same household are treated as independent.
- The file records assigned plans, not the assignment mechanism. Covariate balance in Notebook 03 is evidence, not proof, of random assignment.
- The panel is unbalanced. Enrollment ran about three or five years depending on plan, so years 4 and 5 have about a third of the rows of years 1 to 3. Enrollment length is tied to arm and site (for example 41% of the 100% plus deductible arm and 21% of the 95% arm have five-year records).
- Arm sizes are uneven: the free-care arm has 6,822 rows and the 100% plus deductible arm 1,074. Precision differs a lot.
- The 100% plus deductible arm is small (286 people) and sits entirely at site 1. It also differs from free care on chronic disease (SMD 0.34), baseline physical (-0.30), race (-0.25), education (0.23), physical limitations (-0.20) and income (0.19). Its results need a caveat.
- Site and arm overlap: the 50% arm is half site 1, and the 95% arm has no site-1 rows. Adjustment helps, but site effects are estimated from overlapping groups.
- There is no spending before year 1, so baseline use cannot be differenced out.

## Measurement and data quality

- Spending is zero-heavy and skewed: 22.06% of rows are zero, mean 171.57 against median 35.38, maximum 39,182.02. Means in small groups depend on a few large spenders.
- `meddol` does not equal the sum of its components on two rows (gaps of 7.75 and 10.29 dollars). The supplied total was kept.
- The health index `xghindx` is the source authors' imputation of `ghindx`, which is missing on 5,223 rows. Models accept that imputation.
- `educdec` is missing on 4 rows, `mdeoff` and `pioff` on 5 rows. The modelling table drops the 4 rows missing `educdec` (20,186 rows, 5,908 people).
- `lnmeddol` is missing wherever spending is zero; that is structural. `log1p_meddol` was built instead.
- Several supplied transforms behave oddly on special plans: `logc` equals 0 at 100% coinsurance and ln(96) for plan 13, `fmde` is non-zero for plan 13 only, `linc` is ln(income + 1). They were left as supplied and not used in the models.
- `lfam` duplicates `lnum`; `child` is `xage < 18`; `fchild` is `female * child`. One version per group was kept in modelling.
- `time` (eligibility during the year) is 1 on all but 45 rows and was left out of the modelling table.
- The file is a single CSV with no family identifier and no visit-level dates.

## Analysis limits

- Many statistical tests were run. Some small p-values would appear by chance; the conclusions rest on consistent direction and effect size across outcomes.
- The unadjusted row-level tests in Notebook 04 treat correlated person-years as independent and overstate evidence. The person-level tests are the fairer summary.
- The adjusted effects in Notebook 04 are associations under a model, controlled for measured covariates. Unmeasured confounding is possible, especially for the single-site arm.
- The 50% arm's unadjusted mean matches free care while its median and adjusted estimate do not. A few large spenders drive that gap, and it is a reminder that scale choice matters.
- The year-1-only sensitivity gives smaller adjusted effects than the full panel, though in the same order and direction.

## Modelling limits

- The spending models show modest signal. The any-spending classifier reaches AUC about 0.73 to 0.74 in cross-validation and on the holdout; that is useful for ranking, not for individual decisions.
- Dollar metrics are poor: R² is around zero or slightly negative on holdout and CV. The heavy tail is not captured.
- Converting log predictions with `expm1` produces values closer to conditional medians than means. No smearing correction was applied, so predicted dollar means fall well below actual means (losses of $77 to $156 per arm).
- Errors grow with spending: the above-$1,000 band has an actual mean of $2,179.72 against predicted means of $74 to $101.
- Cross-validation by person is stable on log and AUC metrics, but dollar RMSE moves between $602 and $828 across folds because a few spenders land in different folds.
- The holdout is a single 20% split (seed 42). Different splits would move dollar metrics further.
- The random forest artefact is 69 MB with no accuracy gain over the linear models.
- Predictive models are not causal. Their coefficients say which variables go with spending, not what happens if a clinic changes a price.

## Revenue scenario limits

- The scenario inputs of 10,000 visits and ₹600 per visit are illustrative, not clinic data. Only relative changes are meaningful; any real use needs the clinic's own volumes, fees, payer mix and costs.
- The visit effect is a RAND HIE insurance cost-sharing result from the United States, 1974 to 1982. It is applied to Ahmedabad clinic revenue as an assumption, not a measured relationship.
- The breakeven fee uplift assumes patients do not reduce visits further when fees rise. Real demand would likely respond.
- The scenario ignores costs, margins, capacity, waiting times and case mix. Revenue is not profit.
- Confidence intervals reflect sampling uncertainty in the RAND estimates only. They say nothing about assumption or translation uncertainty.
- The spending lens (Model A) and visit lens (Model D) give different magnitudes (for example -52.9% vs -29.9% for 0% plus deductible). They measure different things and should not be blended.

## What remains unfinished

- The `outputs/figures/classification_calibration_08.png` figure is blank until Notebook 08 is re-run with the save call before `plt.show()`.
- The illustrative assumptions in Notebook 09 sit in code cells without a caveat cell in the notebook itself.
- The project has no family-level identifier, so that part of the original design cannot be checked.
