# Loan data analysis with Python, SQL and Tableau

This project uses a public LendingClub dataset of 2.9 million consumer loans (June 2007 to September 2020) to show how I work with data in three tools. Credit risk is the example topic.

| Step | Tool | What it does | Status |
|---|---|---|---|
| 1. [Clean and load](01_clean_load.ipynb) | Python (pandas) | Cleans the raw file, checks it and loads it into a DuckDB database | Done |
| 2. [Analyze](sql) | SQL (DuckDB) | Answers six business questions about losses and returns | Done |
| 3. [Export](02_export.ipynb) | Python | Runs the queries and saves the [results](results) as CSV files for Tableau | Done |
| 4. [Visualize](https://public.tableau.com/app/profile/harrko/viz/CreditRiskDashboard_16803749420120/CreditRiskDashboard) | Tableau | Two dashboards: the loan portfolio, and returns and losses built from the SQL results | Live |
| 5. [Predict](03_model.ipynb) | Python (scikit-learn) | Compares logistic regression and random forest for predicting loan defaults | Done |

The "Returns and Losses" dashboard covers finished loans issued through 2015, the same scope as the findings below.

## Main finding: higher risk only paid off up to grade C

LendingClub gives each loan a grade from A (lowest risk) to G (highest risk). Interest covered the losses in every grade, but after grade C the losses grew faster than the income. Net return peaked at 10.7% of the amount lent and fell to 7.0% for grade G.

| Grade | A | B | C | D | E | F | G |
|---|---|---|---|---|---|---|---|
| Loans charged off | 5.6% | 11.9% | 19.8% | 27.1% | 34.8% | 40.6% | 44.4% |
| Interest and fees | 9.9% | 15.8% | 21.9% | 27.2% | 32.2% | 36.8% | 38.3% |
| Net loss | 2.4% | 6.0% | 11.2% | 16.7% | 22.9% | 28.5% | 31.3% |
| **Net return** | **7.4%** | **9.8%** | **10.7%** | **10.4%** | **9.4%** | **8.3%** | **7.0%** |

*Finished loans issued through 2015. The first row is a share of the number of loans. The others are a share of the amount lent, over the whole life of the loans, before LendingClub's fees and funding costs.*

## Second finding: loan purpose against budget

Using each grade's charge-off rate as the budget, I compared each loan purpose with what its grades predicted. Small business loans did worst, at 2.2 points above budget, and wedding loans did best, at 7.0 points below. Debt consolidation was only 0.4 points above, but it is 59% of all loans, so its excess matters most in total.

| Purpose | Loans | Actual | Expected | Variance (points) |
|---|---|---|---|---|
| Small business | 10,261 | 26.9% | 24.7% | +2.2 |
| Debt consolidation | 513,298 | 19.3% | 18.8% | +0.4 |
| Credit card | 201,189 | 15.2% | 15.0% | +0.2 |
| Home improvement | 50,777 | 16.3% | 17.8% | −1.5 |
| Wedding | 2,347 | 12.4% | 19.4% | −7.0 |

*Charge-off rates of finished loans issued through 2015. Selected purposes; [the query](sql/05_variance_vs_grade.sql) returns all 12 with at least 1,000 loans.*

## Third finding: a higher minimum credit score would have cut losses, but also total return

LendingClub lent to borrowers with a FICO score of 660 or more. I tested what a higher minimum would have done. Raising it to 680 would have turned away 35% of the loans and lowered the charge-off rate from 18.1% to 15.6%. The return on the remaining loans rose only slightly, from 9.6% to 10.0%, so the total return fell by 28%, from $1,226 million to $879 million. Above 720 even the return rate fell below the 660 level: the safest borrowers paid such low interest rates that the losses avoided did not make up for the income given up.

| Minimum FICO score | 660 | 680 | 700 | 720 | 740 |
|---|---|---|---|---|---|
| Loans kept | 100% | 65.4% | 37.7% | 19.2% | 9.6% |
| Charge-off rate | 18.1% | 15.6% | 12.9% | 10.4% | 8.5% |
| Net return (% of amount lent) | 9.6% | 10.0% | 10.1% | 9.5% | 8.8% |
| **Net return ($ millions)** | **1,226** | **879** | **527** | **253** | **115** |

*Finished loans issued through 2015, using the FICO score when the borrower applied. The data has approved loans only, so it shows what a higher minimum would have done, not a lower one. [The query](sql/06_fico_cutoff.sql) also shows each 20-point band on its own.*

## Predicting defaults

Both models learned from loans issued through 2014 and were tested on 2015 loans, using only what was known when each loan was made.

| Model | AUC on 2015 loans |
|---|---|
| Logistic regression | 0.708 |
| Random forest | 0.710 |

The two models rank risk almost equally well, so the simpler logistic regression, which is easier to explain, would be my choice. Its coefficients repeat the SQL findings: grade is the strongest signal, small business loans are riskier, and wedding and car loans are safer.

## All SQL questions

1. [What share of loans was charged off, by grade?](sql/01_chargeoff_by_grade.sql)
2. [How does the charge-off rate change by issue year?](sql/02_chargeoff_by_year.sql) It rose from 13.7% for 2009 loans to 19.8% for 2015 loans. Later years are too unfinished to judge.
3. [How much money was lost after recoveries, by grade?](sql/03_net_loss_by_grade.sql)
4. [Did the interest cover the losses in each grade?](sql/04_interest_vs_losses.sql)
5. [Which loan purposes did worse than their grades predict?](sql/05_variance_vs_grade.sql)
6. [What would a higher minimum FICO score have done to losses and returns?](sql/06_fico_cutoff.sql)

The full results of all six queries are in [results/](results).

## Run it

1. Save the LendingClub loan file (2007 to Q3 2020) as `data/Loan_status_2007-2020Q3.csv`. The data is not included here.
2. Install the Python packages: `pip install pandas duckdb scikit-learn matplotlib`
3. Run `01_clean_load.ipynb` to create `loans.duckdb`.
4. Run `02_export.ipynb` to run all six queries and save the results.
5. Run `03_model.ipynb` to train and compare the two models.

To run a single query, use the [DuckDB command line](https://duckdb.org): `duckdb loans.duckdb -f sql/01_chargeoff_by_grade.sql`
