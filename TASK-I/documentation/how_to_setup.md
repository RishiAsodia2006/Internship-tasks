# How to Set Up and Use Your Own Data

**Author:** Rishi Asodia  
**Date:** 23 December 2026  
**Project:** End-to-End Business Intelligence Solution – FinTech  
**Related documents:** `dataset_documentation.md`, `data_cleaning_log.md`, `star_schema.md`, `kpi_definitions.md`

This guide is for anyone who wants to run this project with their own loan data. Name two CSV files correctly, put them in one folder, run the steps below, and the Power BI dashboard shows your numbers.

## 1. Who can use this and what data it needs

### Who can use it

- **Lenders:** micro-lenders, banks, NBFCs and credit unions that want to track their loans and charge-offs.
- **Analysts and students** who work with loan data. SBA 7(a) files with the same 42 columns work without changes.

It is **not** made for sales, customer or other data that is not about loans, or for monthly totals without single loans.

### What data it needs

You need a list of **approved business loans, with one row per loan**. Each loan should have:

| Information | Why it is needed |
|---|---|
| Loan status | To calculate paid-in-full and charge-off rates |
| Approval date | For all yearly charts |
| Approved amount | For lending totals and averages |
| Charged-off amount | For the charge-off rate by amount |
| Industry, state, business type, business age and loan term | For the lending and credit risk pages |
| Interest rate, guaranteed amount, jobs supported, collateral and processing method | Only for page 5 |

Some loans must already be finished (paid in full or charged off). If all loans are still running, the charge-off charts stay empty.

### If your loans are not from the US

The numbers still work, but these parts follow US rules:

- **Currency:** amounts are shown with `$`.
- **Year:** a financial year runs from October to September. To change it, edit the `sba_fiscal_year` rule in `sql/03_dimensions.sql`.
- **Industry:** sector names come from the first two digits of the US NAICS code. Other codes show as `Unknown`.
- **State:** any state or region name works. The Credit Risk page shows only states with 100 or more finished loans.

### Does Power BI work by itself?

| Question | Y/N | Note |
|---|:---:|---|
| Does the dashboard work? | **Y** | All five pages work in Power BI Desktop |
| Does it open by itself? | **N** | You must open `dashboard/FinTech_BI.pbix` in Power BI Desktop yourself |
| Does it open without PostgreSQL? | **Y** | It shows the original SBA results saved in the file |
| Does it load your data by itself? | **N** | Follow section 5, then click **Refresh** |
| Does it update when the data changes? | **N** | Follow section 6, then click **Refresh** |

## 2. How it works

```
data/raw/train.csv + test.csv      you put your files here
        ↓  notebook/data_cleaning.ipynb
data/processed/loans_clean.csv     created for you
        ↓  sql/01 to 06
PostgreSQL database task_i_bi      tables and KPI views
        ↓  Refresh
dashboard/FinTech_BI.pbix          pages 1 to 4

data/processed/loans_clean.csv
        ↓  src/export_model_results.py
models/results/*.csv
        ↓  Refresh
dashboard/FinTech_BI.pbix          page 5
```

Each step finds its input by file name, so you never have to select a file. The steps do not start by themselves: after you change the data, run them again (section 6).

## 3. What to install

- **PostgreSQL**, with the password you choose for the `postgres` user. Tested on version 19.
- **Power BI Desktop** (Windows only).
- **Python**, tested on version 3.12, with these packages:

```powershell
pip install pandas numpy matplotlib seaborn scipy scikit-learn openpyxl jupyter
```

## 4. Prepare your data

### File names and location

| File | Put it here | What goes in it |
|---|---|---|
| `train.csv` | `TASK-I/data/raw/` | Your loans. In this project: approvals from FY2020 to FY2026 |
| `test.csv` | `TASK-I/data/raw/` | More loans. In this project: approvals from FY2010 to FY2019 |

Use exactly these names. The two files are joined together, so it does not matter which loan is in which file.

**Only one file?** Name it `train.csv`. Then create a `test.csv` that contains only the header line below.

### Columns

Both files need these 42 columns, with the same names and **in the same order**. This is the header line:

```
AsOfDate,Program,LocationID,BorrName,BorrStreet,BorrCity,BorrState,BorrZip,BankName,BankFDICNumber,BankNCUANumber,BankStreet,BankCity,BankState,BankZip,GrossApproval,SBAGuaranteedApproval,ApprovalDate,ApprovalFY,FirstDisbursementDate,ProcessingMethod,InitialInterestRate,FixedorVariableInterestInd,TermInMonths,NaicsCode,NaicsDescription,FranchiseCode,FranchiseName,ProjectCounty,ProjectState,SBADistrictOffice,CongressionalDistrict,BusinessType,BusinessAge,LoanStatus,PaidInFullDate,ChargeOffDate,GrossChargeOffAmount,RevolverStatus,JobsSupported,CollateralInd,SoldSecMrktInd
```

If your data uses other names, rename your columns to match. If you do not have a column, keep it in the file and leave it empty.

### Rules for the values

| Column | Rule | If you get it wrong |
|---|---|---|
| `LoanStatus` | Required. Only `PIF` (paid in full), `CHGOFF` (charged off), `EXEMPT`, `CANCLD` or `COMMIT` | The database load stops with an error |
| `ApprovalFY` | Required on every row. A whole number such as `2024` | The database load stops with an error |
| `ApprovalDate` and all other dates | Written as `2024-03-31` | Other formats become empty **without any error** |
| `GrossApproval` and other amounts | Plain numbers such as `150000`, with no `$` or commas | The database load stops with an error |
| Column order | Same as the header line above | Values land in the wrong columns **without any error** |

### Columns each page needs

| Page | Columns |
|---|---|
| Executive Overview | `LoanStatus`, `ApprovalDate`, `GrossApproval` |
| Lending Analysis | `NaicsCode`, `NaicsDescription`, `ProjectState`, `GrossApproval`, `LoanStatus` |
| Loan Performance | `LoanStatus`, `ApprovalDate`, `GrossApproval`, `GrossChargeOffAmount` |
| Credit Risk | `BusinessAge`, `BusinessType`, `TermInMonths`, `ProjectState`, `LoanStatus` |
| Predictive Analytics | `ApprovalFY`, `LoanStatus`, `GrossApproval`, `SBAGuaranteedApproval`, `InitialInterestRate`, `TermInMonths`, `JobsSupported`, `BusinessType`, `BusinessAge`, `FixedorVariableInterestInd`, `ProcessingMethod`, `CollateralInd` |

The meaning of every column is in `data/raw/data_dictionary.xlsx`.

## 5. First-time setup

Open PowerShell in the `TASK-I` folder and stay there for every command.

### Step 1: Create the output folder

Data files are not stored in Git, so this folder is missing in a new copy of the project.

```powershell
mkdir data/processed -Force
```

### Step 2: Clean the data

```powershell
python -m nbconvert --to notebook --execute --inplace notebook/data_cleaning.ipynb
```

You can also open the notebook and click **Run All**. It joins your two files, removes exact duplicate rows and saves `data/processed/loans_clean.csv`. The notebook prints `final rows`. Note that number for step 5.

### Step 3: Create the load script

`sql/02_load.sql` tells PostgreSQL where your clean data is. It is not stored in Git, because each person can have their own path in it. Create it once:

1. Open Notepad and paste the full script below.
2. Save it in the `sql` folder with the name `02_load.sql`. Under **Save as type**, choose **All files**, so it is not saved as `02_load.sql.txt`.

You do not need to change anything if you run all commands from the `TASK-I` folder. If your clean file is somewhere else, change only the path in the `\copy` line, and use `/` instead of `\`.

```sql
-- Load the cleaned CSV into staging.loans_clean.
-- Run from the TASK-I folder, after 01_schema.sql.

CREATE TEMP TABLE loans_csv (
    AsOfDate                  TEXT,
    Program                   TEXT,
    LocationID                TEXT,
    BorrName                  TEXT,
    BorrStreet                TEXT,
    BorrCity                  TEXT,
    BorrState                 TEXT,
    BorrZip                   TEXT,
    BankName                  TEXT,
    BankFDICNumber            TEXT,
    BankNCUANumber            TEXT,
    BankStreet                TEXT,
    BankCity                  TEXT,
    BankState                 TEXT,
    BankZip                   TEXT,
    GrossApproval             TEXT,
    SBAGuaranteedApproval     TEXT,
    ApprovalDate              TEXT,
    ApprovalFY                TEXT,
    FirstDisbursementDate     TEXT,
    ProcessingMethod          TEXT,
    InitialInterestRate       TEXT,
    FixedorVariableInterestInd TEXT,
    TermInMonths              TEXT,
    NaicsCode                 TEXT,
    NaicsDescription          TEXT,
    FranchiseCode             TEXT,
    FranchiseName             TEXT,
    ProjectCounty             TEXT,
    ProjectState              TEXT,
    SBADistrictOffice         TEXT,
    CongressionalDistrict    TEXT,
    BusinessType              TEXT,
    BusinessAge               TEXT,
    LoanStatus                TEXT,
    PaidInFullDate            TEXT,
    ChargeOffDate             TEXT,
    GrossChargeOffAmount      TEXT,
    RevolverStatus            TEXT,
    JobsSupported             TEXT,
    CollateralInd             TEXT,
    SoldSecMrktInd            TEXT,
    source_file               TEXT
);

\copy loans_csv FROM 'data/processed/loans_clean.csv' WITH (FORMAT csv, HEADER true, NULL '');

INSERT INTO staging.loans_clean (
    AsOfDate, Program, LocationID, BorrName, BorrStreet, BorrCity,
    BorrState, BorrZip, BankName, BankFDICNumber, BankNCUANumber,
    BankStreet, BankCity, BankState, BankZip, GrossApproval,
    SBAGuaranteedApproval, ApprovalDate, ApprovalFY,
    FirstDisbursementDate, ProcessingMethod, InitialInterestRate,
    FixedorVariableInterestInd, TermInMonths, NaicsCode,
    NaicsDescription, FranchiseCode, FranchiseName, ProjectCounty,
    ProjectState, SBADistrictOffice, CongressionalDistrict,
    BusinessType, BusinessAge, LoanStatus, PaidInFullDate,
    ChargeOffDate, GrossChargeOffAmount, RevolverStatus,
    JobsSupported, CollateralInd, SoldSecMrktInd, source_file
)
SELECT
    AsOfDate::date,
    Program,
    LocationID,
    BorrName,
    BorrStreet,
    BorrCity,
    BorrState,
    BorrZip,
    BankName,
    BankFDICNumber,
    BankNCUANumber,
    BankStreet,
    BankCity,
    BankState,
    BankZip,
    GrossApproval::numeric(18, 2),
    SBAGuaranteedApproval::numeric(18, 2),
    ApprovalDate::date,
    ApprovalFY::integer,
    FirstDisbursementDate::date,
    ProcessingMethod,
    InitialInterestRate::numeric(6, 3),
    FixedorVariableInterestInd,
    TermInMonths::numeric(7, 2),
    NaicsCode,
    NaicsDescription,
    FranchiseCode,
    FranchiseName,
    ProjectCounty,
    ProjectState,
    SBADistrictOffice,
    CongressionalDistrict,
    BusinessType,
    BusinessAge,
    LoanStatus,
    PaidInFullDate::date,
    ChargeOffDate::date,
    GrossChargeOffAmount::numeric(18, 2),
    RevolverStatus,
    ROUND(JobsSupported::numeric)::integer,
    CollateralInd,
    SoldSecMrktInd,
    source_file
FROM loans_csv;

DROP TABLE loans_csv;

-- Load checks: loaded_rows must equal "final rows" from the cleaning notebook.
SELECT count(*) AS loaded_rows FROM staging.loans_clean;

SELECT LoanStatus, count(*) AS rows
FROM staging.loans_clean
GROUP BY LoanStatus
ORDER BY LoanStatus;

SELECT source_file, count(*) AS rows
FROM staging.loans_clean
GROUP BY source_file
ORDER BY source_file;
```

What the script does:

- Creates a temporary table where every column is text.
- Copies `loans_clean.csv` into it.
- Changes the values to the right types (dates, numbers) and adds them to `staging.loans_clean`.
- Shows how many rows were loaded, by status and by source file.

### Step 4: Create the database

```powershell
$env:Path += ';C:\Program Files\PostgreSQL\19\bin'
createdb -U postgres -E UTF8 -T template0 task_i_bi
```

Change `19` if you have another PostgreSQL version. Keep the name `task_i_bi`, because the dashboard looks for it. Type your password when asked. Do not save it in any project file.

### Step 5: Load the data into PostgreSQL

```powershell
$env:PGCLIENTENCODING = 'UTF8'
psql -U postgres -d task_i_bi -v ON_ERROR_STOP=1 -f sql/01_schema.sql -f sql/02_load.sql -f sql/03_dimensions.sql -f sql/04_fact.sql -f sql/05_quality_checks.sql -f sql/06_kpi_views.sql
```

The first line keeps accented letters correct.

Check the result:

- `loaded_rows` and `fact_rows` must both equal the `final rows` number from step 2.
- `status_mismatch_staging_vs_fact` and `fact_unknown_approval_date` must show `t`.
- Other checks compare against the original SBA data, so `f` is normal for your own data.

### Step 6: Create the results for page 5

```powershell
python src/export_model_results.py
```

This trains the model on loans from FY2017 and earlier, and tests it on FY2018 and FY2019. Both periods need some `PIF` and some `CHGOFF` loans. If your data covers other years, change `2017`, `2018` and `2019` in the `load()` function of that script.

If this step is skipped or stops with an error, page 5 keeps showing the old results. Pages 1 to 4 are not affected.

### Step 7: Connect Power BI

1. Open `dashboard/FinTech_BI.pbix`.
2. Go to **Home**, click the arrow under **Transform data**, and choose **Edit parameters**.
3. Set `ResultsFolder` to the full path of your `models\results` folder, with no `\` at the end. Example: `C:\Projects\TASK-I\models\results`
4. Click **OK**, then **Apply changes** if it appears.
5. Click **Home > Refresh**.
6. If Power BI asks for a login, choose **Database**, then enter `postgres` and your password. If it warns about an encrypted connection, click **OK**; the database is on your own computer.
7. Save the file.

If PostgreSQL is not on the same computer, go to **Transform data > Data source settings > Change Source** and replace `localhost`.

### Step 8: Update the fixed text

Numbers and charts update on refresh. These texts do not, so edit them by hand:

| Where | Text to change |
|---|---|
| Page 1, under the title | Years and `AsOfDate` |
| Page 2, under the title | Years |
| Pages 1 and 3, bottom note | `FY2026 may be incomplete` |
| Page 5, under the title | Training and testing years |
| Page 5, bottom right | The loan term note and its percentages |
| Year labels on charts | `2026*` comes from the `Labelled` step of the `v_kpi_by_fy` query in **Transform data** |

## 6. When your data changes

Replace `train.csv` and `test.csv` in `data/raw/`, keep the same names, and run this in PowerShell from `TASK-I`:

```powershell
$env:Path += ';C:\Program Files\PostgreSQL\19\bin'
$env:PGCLIENTENCODING = 'UTF8'
python -m nbconvert --to notebook --execute --inplace notebook/data_cleaning.ipynb
psql -U postgres -d task_i_bi -c "TRUNCATE staging.loans_clean, analytics.fact_loan, analytics.dim_business, analytics.dim_location, analytics.dim_lender, analytics.dim_program, analytics.dim_date RESTART IDENTITY;"
psql -U postgres -d task_i_bi -v ON_ERROR_STOP=1 -f sql/01_schema.sql -f sql/02_load.sql -f sql/03_dimensions.sql -f sql/04_fact.sql -f sql/05_quality_checks.sql -f sql/06_kpi_views.sql
python src/export_model_results.py
```

Then open the dashboard and click **Refresh**.

Do not skip the `TRUNCATE` line. It empties the old rows from the database (your CSV files are not touched). Without it, the new loans are added to the old ones and every total is wrong.

## 7. Common problems

| Problem | Cause | Fix |
|---|---|---|
| `Cannot save file into a non-existent directory` | `data/processed` is missing | Do step 1 |
| `sql/02_load.sql: No such file or directory` | The load script was not created, or it was saved as `02_load.sql.txt` | Do step 3 |
| `data/processed/loans_clean.csv: No such file or directory` | PowerShell is not in `TASK-I`, or step 2 was skipped | Go to `TASK-I` and do step 2 |
| `violates check constraint "chk_stg_loan_status"` | A loan has a status that is not allowed | Fix `LoanStatus` in your CSV |
| `psql` or `createdb` is not recognized | PostgreSQL is not on the path | Run the `$env:Path` line from step 4 |
| Totals are double what you expect | Data was loaded twice | Run section 6 again, including `TRUNCATE` |
| Letters such as `é` look broken | The encoding line was skipped | Run section 6 again, including the `PGCLIENTENCODING` line |
| Yearly charts are empty | Dates are in another format | Change them to `2024-03-31` format |
| `Found array with 0 sample(s)` in the page 5 script | Your data has no resolved loans in the training or testing years | Change the years as described in step 6 |
| Dashboard still shows old numbers | Power BI was not refreshed | Click **Home > Refresh** |
| Power BI cannot find `model_summary.csv` | `ResultsFolder` is wrong | Do step 7, points 2 to 5 |

## 8. Keep the data private

The loan files contain borrower names and addresses. The CSV files in `data/raw/` and everything in `data/processed/` are ignored by Git, so do not force-add them. Do not publish the dashboard or upload the data to an online service unless you are allowed to share it.
