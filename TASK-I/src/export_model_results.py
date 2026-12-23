"""Write the summary tables behind the Predictive Analytics page.

Same recipe as models/model.ipynb: logistic regression, train on FY2010-FY2017,
test on FY2018-FY2019, resolved loans only. Only aggregated counts are saved.

Run from TASK-I:  python src/export_model_results.py
"""
from pathlib import Path

import numpy as np
import pandas as pd
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import confusion_matrix, roc_auc_score

ROOT = Path(__file__).resolve().parents[1]
CSV = ROOT / "data" / "processed" / "loans_clean.csv"
OUT = ROOT / "models" / "results"

num_cols = ["GrossApproval", "SBAGuaranteedApproval", "InitialInterestRate", "TermInMonths", "JobsSupported"]
cat_cols = ["BusinessType", "BusinessAge", "FixedorVariableInterestInd", "ProcessingMethod", "CollateralInd"]
labels = {
    "GrossApproval": "Loan amount",
    "SBAGuaranteedApproval": "SBA guaranteed amount",
    "InitialInterestRate": "Initial interest rate",
    "TermInMonths": "Loan term",
    "JobsSupported": "Jobs supported",
    "BusinessType": "Business type",
    "BusinessAge": "Business age",
    "FixedorVariableInterestInd": "Fixed or variable rate",
    "ProcessingMethod": "Processing method",
    "CollateralInd": "Collateral",
}


def load():
    # Read in chunks and keep only the rows the model uses.
    parts = []
    for chunk in pd.read_csv(CSV, usecols=num_cols + cat_cols + ["ApprovalFY", "LoanStatus"], chunksize=100_000):
        keep = chunk["LoanStatus"].isin(["PIF", "CHGOFF"]) & (chunk["ApprovalFY"] <= 2019)
        parts.append(chunk[keep])
    df = pd.concat(parts, ignore_index=True)
    df["is_chargeoff"] = (df["LoanStatus"] == "CHGOFF").astype(int)
    return df[df["ApprovalFY"] <= 2017].copy(), df[df["ApprovalFY"] >= 2018].copy()


def main():
    train, test = load()
    medians = train[num_cols].median()

    def make_features(df):
        X = df[num_cols].fillna(medians).copy()
        return pd.concat([X, pd.get_dummies(df[cat_cols].fillna("Unknown"))], axis=1)

    X_train = make_features(train)
    X_test = make_features(test).reindex(columns=X_train.columns, fill_value=0)
    y_train, y = train["is_chargeoff"], test["is_chargeoff"].to_numpy()

    model = LogisticRegression(max_iter=1000, class_weight="balanced")
    model.fit(X_train, y_train)
    score = model.predict_proba(X_test)[:, 1]
    auc = roc_auc_score(y, score)
    print("iterations", model.n_iter_, "of", model.max_iter)
    print(confusion_matrix(y, model.predict(X_test)))
    print(f"roc_auc {auc:.6f}  train {len(train)}  test {len(test)}  features {X_train.shape[1]}")

    # Leakage check: recorded terms look revised after charge-off, so refit without the term.
    term_cols = [c for c in X_train.columns if c != "TermInMonths"]
    no_term = LogisticRegression(max_iter=1000, class_weight="balanced").fit(X_train[term_cols], y_train)
    auc_no_term = roc_auc_score(y, no_term.predict_proba(X_test[term_cols])[:, 1])
    both = pd.concat([train, test])
    whole_years = (both["TermInMonths"] % 12 == 0).groupby(both["LoanStatus"]).mean()
    print(f"roc_auc without term {auc_no_term:.6f}")
    print("share of whole-year terms", whole_years.round(3).to_dict())

    OUT.mkdir(parents=True, exist_ok=True)

    pd.DataFrame([{
        "roc_auc": auc, "train_loans": len(train), "test_loans": len(test),
        "train_chargeoffs": int(y_train.sum()), "test_chargeoffs": int(y.sum()),
        "features": X_train.shape[1], "roc_auc_no_term": auc_no_term,
        "whole_year_terms_pif": whole_years["PIF"], "whole_year_terms_chgoff": whole_years["CHGOFF"],
    }]).to_csv(OUT / "model_summary.csv", index=False)

    # Ten equal groups by score, 1 = highest score.
    rank = pd.Series(-score).rank(method="first")
    group = np.ceil(rank / len(score) * 10).astype(int)
    d = pd.DataFrame({"risk_group": group, "score": score, "y": y}).groupby("risk_group")
    d.agg(loans=("y", "size"), chargeoffs=("y", "sum"), min_score=("score", "min"), max_score=("score", "max")) \
        .reset_index().to_csv(OUT / "model_risk_groups.csv", index=False)

    # Outcome counts at each cut-off, split by loan term.
    term = pd.cut(test["TermInMonths"], [-1, 35.999, 59.999, 119.999, np.inf],
                  labels=["Under 36 months", "36-59 months", "60-119 months", "120 months or more"]).astype(str).to_numpy()
    rows = []
    for cut in np.round(np.arange(0.05, 0.96, 0.05), 2):
        flagged = score > cut
        t = pd.DataFrame({"term_band": term, "y": y, "flagged": flagged}).groupby(["term_band", "y", "flagged"]).size()
        for (band, actual, flag), n in t.items():
            rows.append([cut, band, "Charged off" if actual else "Paid in full", "Flagged" if flag else "Not flagged", n])
    pd.DataFrame(rows, columns=["cutoff", "term_band", "actual", "predicted", "loans"]) \
        .to_csv(OUT / "model_cutoffs.csv", index=False)

    # ROC curve on a 0.01 grid of cut-offs.
    cuts = np.r_[-0.01, np.round(np.arange(0.01, 1.0, 0.01), 2), 1.0]
    roc = [[max(c, 0), (score[y == 0] > c).mean(), (score[y == 1] > c).mean()] for c in cuts]
    pd.DataFrame(roc, columns=["cutoff", "false_positive_rate", "true_positive_rate"]) \
        .to_csv(OUT / "model_roc.csv", index=False)

    # How much ROC-AUC falls when one input is shuffled (mean of 5 shuffles).
    rng = np.random.default_rng(42)
    base = X_test.to_numpy(dtype=float)
    drops = []
    for f in num_cols + cat_cols:
        idx = [i for i, c in enumerate(X_train.columns) if c == f or (f in cat_cols and c.startswith(f + "_"))]
        res = []
        for _ in range(5):
            X = base.copy()
            X[:, idx] = base[rng.permutation(len(base))][:, idx]
            z = X @ model.coef_[0] + model.intercept_[0]
            res.append(auc - roc_auc_score(y, z))
        drops.append([labels[f], float(np.mean(res)), float(np.std(res))])
    pd.DataFrame(drops, columns=["input", "auc_drop", "auc_drop_sd"]) \
        .sort_values("auc_drop", ascending=False).to_csv(OUT / "model_inputs.csv", index=False)


if __name__ == "__main__":
    main()
