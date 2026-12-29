# Business recommendations

These recommendations connect what the analysis found to what a multi-specialty clinic chain in Ahmedabad could do next. The evidence comes from RAND HIE, a 1974–1982 US insurance experiment, so each recommendation is framed as something to test locally before committing to it. None of these is a measured effect of clinic consultation fees.

## What the evidence supports

- **Cost sharing reduces use on two margins.** Against free care, every cost-sharing arm had lower odds of any spending (odds ratios 0.28 to 0.53) and lower spending among those who spent (21.7% to 38.5% lower on the log scale). Physician visit rates were 23% to 42% lower (incidence rate ratios 0.77 to 0.58).
- **The smallest dip in visits came at the 25% cost-sharing arm** (IRR 0.768, about 23% fewer visits than free care). The steepest came at 100% plus deductible (0.580, about 42% fewer). The pattern is not neatly ordered: the 50% and 95% arms sit close together around 0.65, and the 50% arm's unadjusted mean was close to free care. The arms were not large enough to trace a clean dose-response curve, and the 100% plus deductible arm is small, single-site and imbalanced.
- **Free care maximised use** (mean spending $198 against $115 to $161 in the other arms; 13% zeros against 22% to 35%), but RAND HIE data cannot say it maximised clinic profit, because it has no clinic cost or fee data.
- **The predictive model can rank who is likely to spend something** (AUC about 0.73) but cannot predict how much any individual will spend (dollar R² around zero).

## Recommendations

1. **Test cost-sharing designs in a controlled pilot before repricing anything.** The analysis found that how much a patient pays changes how often they come, but it did not test clinic fees. A branch-level pilot with a clear primary measure (visits per patient per month, total revenue, retention) would produce the local evidence the Ahmedabad decision actually needs.

2. **If the clinic considers introducing or raising patient cost sharing, start at a modest level and watch volume.** In RAND HIE the 25% arm had the mildest visit drop among the cost-sharing groups. Given the uneven pattern across arms, this is a starting hypothesis for a pilot, not a guarantee that 25% is the sweet spot.

3. **Expect fewer first visits, and plan access for chronic patients.** Because the chance of any spending fell sharply with cost sharing (OR 0.28 to 0.53), cost-sharing schemes tend to hit low users and first-time attendance hardest. The clinic may want to pair any cost sharing with exemptions or lower caps for patients with chronic conditions, where skipped visits carry a health and continuity cost.

4. **Do not rely on a fee rise to plug the revenue gap.** If cost sharing cuts visits like the RAND arms did, the fee per visit would need to rise about 30% (25% arm) to 72% (100% plus deductible arm) to keep revenue flat, before accounting for any further fall in demand. That is unlikely to be sustainable. Alternative offsets worth testing are throughput improvements, raising the share of higher-value services per visit, or growing the patient panel.

5. **Weigh free care by margin, not by volume.** A free or near-free arrangement maximises visits, but it also comes with the highest spending and utilisation in the data. Under a capitation or package model the clinic would carry that cost; under fee-for-service the clinic would earn on volume. Identify which payment model the clinic is actually in before choosing a cost-sharing design.

6. **Use the predictive model for targeting, not for pricing individual bills.** At AUC around 0.73 for any spending, the model can help select patients for outreach, recall or care-management lists, and can flag groups with a high chance of spending. It should not be used to set an individual patient's price or predict a bill; its dollar predictions are far too low for the heavy tail (above $1,000 people have mean spending $2,180 against predicted $74 to $101).

7. **Replace the illustrative scenario bases with real clinic numbers.** Notebook 09 used 10,000 visits and ₹600 per visit only to show the arithmetic. Collecting actual visit volumes, revenue per visit, payer mix, marginal cost, no-show rate and panel retention would turn the scenario table into a live planning tool.

## How to run the pilot

- Randomise or stagger the cost-sharing change across branches or patient groups, with a baseline period and a clear follow-up window (three to six months).
- Fix the primary outcome and analysis plan in advance: visits per patient, repeat-visit rate, revenue per patient, and a patient-experience or access check.
- Analyse by person and by branch; cluster standard errors by branch.
- Tag the pilot with a clear end date and pre-agreed decision rules.
- Watch for equity effects: who stops coming, and whether high-need patients lose continuity.

## What the recommendations do not rest on

- The RAND HIE effects are US insurance findings from 1974 to 1982, not clinic pricing evidence.
- The revenue numbers are illustrative scenarios built on assumed volume and fee, with no cost or margin data.
- The predictive model is modest and skewed toward the zero-spending majority; it is a targeting aid only.
- The family-level clustering from the original trial could not be rebuilt because the file has no family identifier.

## Bottom line

If the clinic wants to change what patients pay, the credible path is a modest, monitored pilot with chronic-care protections and a clear revenue and access dashboard. The RAND HIE results make a strong case that cost sharing changes behaviour; they do not tell the clinic what fee to charge in Ahmedabad.
