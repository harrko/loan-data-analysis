# Loan data analysis with Python, SQL and Tableau

This project uses a public LendingClub dataset of 2.9 million consumer loans (June 2007 to September 2020) to show how I work with data in three tools. Credit risk is the example topic.

**Work in progress:** the parts marked below are still being added.

| Step | Tool | What it does | Status |
|---|---|---|---|
| 1. [Clean and load](01_clean_load.ipynb) | Python (pandas) | Cleans the raw file, checks it and loads it into a DuckDB database | Done |
| 2. [Analyze](sql) | SQL (DuckDB) | Answers business questions about losses and returns | In progress |
| 3. [Visualize](https://public.tableau.com/app/profile/harrko/viz/CreditRiskDashboard_16803749420120/CreditRiskDashboard) | Tableau | Interactive dashboard of the loan portfolio | Live |
| 4. Predict | Python (scikit-learn) | Compares logistic regression and random forest for predicting loan defaults | In progress |

## First result: charge-offs by grade

LendingClub gives each loan a grade from A (lowest risk) to G (highest risk). The share of loans that were charged off rises with every grade.

| Grade | A | B | C | D | E | F | G |
|---|---|---|---|---|---|---|---|
| Charged off | 5.6% | 11.9% | 19.8% | 27.1% | 34.8% | 40.6% | 44.4% |

*Finished loans issued through 2015. Query: [01_chargeoff_by_grade.sql](sql/01_chargeoff_by_grade.sql)*

## Run it

1. Save the LendingClub loan file (2007 to Q3 2020) as `data/Loan_status_2007-2020Q3.csv`. The data is not included here.
2. Install the Python packages: `pip install pandas duckdb`
3. Run `01_clean_load.ipynb` to create `loans.duckdb`.
4. Run a query with the [DuckDB command line](https://duckdb.org): `duckdb loans.duckdb -f sql/01_chargeoff_by_grade.sql`

`default-prediction.ipynb` is my original 2023 notebook. Step 4 will replace it.
