# Management Presentation: Lending Overview and Conclusion

**Author:** Rishi Asodia  
**Date:** 23 December 2026  
**Project:** End-to-End Business Intelligence Solution – FinTech, MaMo TechnoLabs  
**Full details:** [insight_report.md](insight_report.md)  
**Dashboard:** [FinTech_BI.pbix](../dashboard/FinTech_BI.pbix)

## In short

- About **8 in every 100 finished loans were charged off** (8.31%).
- Risk is not the same everywhere. It changes by **business age, industry and state**.
- **Recent years cannot be judged yet**, because most of those loans have no final result.

## Overview of the data

The startup has not shared its own loan records, so this project uses public US SBA 7(a) loan data as a substitute.

| Item | Value |
|---|---:|
| Period | FY2010 to FY2026 |
| Total loans | 947,863 |
| Total approved amount | $418.4bn |
| Average loan | $441,404 |
| Finished loans (paid in full or charged off) | 514,742 |
| Amount charged off | $6.47bn |

What happened to the loans:

| Result | Loans | Share |
|---|---:|---:|
| Paid in full | 471,986 | 49.79% |
| No final result available | 293,025 | 30.91% |
| Cancelled | 118,579 | 12.51% |
| Charged off | 42,756 | 4.51% |
| Approved but not paid out | 21,517 | 2.27% |

All charge-off rates below use finished loans only.

## What the data shows

### Lending has grown

Approved amount rose from $12.34bn in FY2010 to $37.28bn in FY2025. FY2026 may be incomplete.

### Risk differs between groups

| Group | Lower charge-off rate | Higher charge-off rate |
|---|---|---|
| Business age | 5 or more years: 6.28% | Up to 2 years: 14.72% |
| Industry | Hotels and motels: 2.58% | Full-service restaurants: 10.14% |
| State | California: 8.30% | Florida: 13.06% |

The link between business age and charge-off was confirmed with a statistical test (p < 0.001). The effect is small, so business age alone should not decide a loan.

### Short loans need a closer check

Loans under 36 months show a 41.68% charge-off rate, compared with 2.00% for loans of 120 months or more. Some loan terms may have been changed after charge-off, so this gap should be checked before anyone acts on it.

## Conclusion

Most finished loans were paid back: 91.69% were paid in full and 8.31% were charged off. By amount, the loss is smaller, at 3.39% of the money approved for finished loans.

Charge-off rates are higher in some groups, such as young businesses and certain industries and states. This supports a closer review of those groups instead of stricter rules for everyone.

The results show patterns, not causes. They describe US loans, so they should be checked against the startup's own loans before any lending rule is changed.

## What management should do

1. **Review young businesses more closely**, but do not reject them automatically.
2. **Record business age for every loan.** Loans with unknown age had a 43.51% charge-off rate.
3. **Track FY2022 to FY2024 separately**, because final losses for these years are not known yet.
4. **Look at both charge-off rates**, by number of loans and by amount.
5. **Collect the startup's own loan data** and run it through this project, using the [setup guide](../documentation/how_to_setup.md).
