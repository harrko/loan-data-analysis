# Loan data analysis with Python, SQL and Tableau

This project uses a public LendingClub dataset of 2.9 million consumer loans (June 2007 to September 2020) to show how I work with data in three tools. Credit risk is the example topic.

**Work in progress:** the parts marked below are still being added.

| Step | Tool | What it does | Status |
|---|---|---|---|
| 1. [Clean and load](01_clean_load.ipynb) | Python (pandas) | Cleans the raw file, checks it and loads it into a DuckDB database | Done |
| 2. [Analyze](sql) | SQL (DuckDB) | Answers business questions about losses and returns | In progress |
| 3. [Visualize](https://public.tableau.com/app/profile/harrko/viz/CreditRiskDashboard_16803749420120/CreditRiskDashboard) | Tableau | Interactive dashboard of the loan portfolio | Live |
| 4. Predict | Python (scikit-learn) | Compares logistic regression and random forest for predicting loan defaults | In progress |

## Main finding: higher risk only paid off up to grade C

LendingClub gives each loan a grade from A (lowest risk) to G (highest risk). Interest covered the losses in every grade, but after grade C the losses grew faster than the income. Net return peaked at 10.7% of the amount lent and fell to 7.0% for grade G.

| Grade | A | B | C | D | E | F | G |
|---|---|---|---|---|---|---|---|
| Loans charged off | 5.6% | 11.9% | 19.8% | 27.1% | 34.8% | 40.6% | 44.4% |
| Interest and fees | 9.9% | 15.8% | 21.9% | 27.2% | 32.2% | 36.8% | 38.3% |
| Net loss | 2.4% | 6.0% | 11.2% | 16.7% | 22.9% | 28.5% | 31.3% |
| **Net return** | **7.4%** | **9.8%** | **10.7%** | **10.4%** | **9.4%** | **8.3%** | **7.0%** |

*Finished loans issued through 2015. The first row is a share of the number of loans. The others are a share of the amount lent, over the whole life of the loans, before LendingClub's fees and funding costs.*

Queries: [charge-off rate](sql/01_chargeoff_by_grade.sql), [net loss](sql/03_net_loss_by_grade.sql), [interest against losses](sql/04_interest_vs_losses.sql)

## Run it

1. Save the LendingClub loan file (2007 to Q3 2020) as `data/Loan_status_2007-2020Q3.csv`. The data is not included here.
2. Install the Python packages: `pip install pandas duckdb`
3. Run `01_clean_load.ipynb` to create `loans.duckdb`.
4. Run a query with the [DuckDB command line](https://duckdb.org): `duckdb loans.duckdb -f sql/01_chargeoff_by_grade.sql`

`default-prediction.ipynb` is my original 2023 notebook. Step 4 will replace it.
