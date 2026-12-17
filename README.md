# Olist customer and delivery

Customer and delivery analysis of Olist Brazilian e-commerce data, using MySQL, Python and Looker Studio.

[One-page case study (PDF)](case_study/Olist_Case_Study.pdf)

# Key findings

## Business question
Which customers should Olist keep, and how does late delivery hurt them?

## Insight 1: Late delivery lowers review scores
- Finding: Late orders score 2.57 on average. On-time orders score 4.29. Late orders get a bad review 54% of the time. On-time orders get 9.2% of the time

- Why it mater: Unhappy customers will write a  bad review, and bad review hurt trust in the platform and will make the future customer confuse

- Recommendation: Reduce late delivery first, because late order are impact to much lower scores.

## Insingt 2: the Northeast has the worst delivery problem
- Finding: The Northeast late rate is 14.33%. The rest of Brazil is 7.47%. Al has the highest late rate of all states.

- Why it matter: Many customers in these states get their orders late.

- Recommendation: work with carriers in the Northeast and set more realistic delivery date to help customer exact their order delivered

## Insight 3: Few customers come back, but they spend more
- Finding: Only 3.04% of customers are come back to buy again. These customer spend 259.95 BRL on average. A one-time customer spend 138.38 BRL.

- Why it matters: Repeat customers are worth about 2 times more each, but they bring only 5.56% of revenue

- Recommendation: Offer a reason to but again, such as a coupon and discount for the next time buy after the fist delivery to make customer comeback again

## Insight 4: Big spenders who stopped buying
- Finding: the group "Big spenders, long ago" has 14,010 customers and 389,5042 BRL revenue.

- Why it matters: These customers spent alot before, but they did not buy our product again.

- Recommendation: Send this gorup a win-back offer first or use these problem take it as a lesson, then make corrections to make customer recently comeback

## Limits
- Late delivery and bad reviews are linked. This does not prove that late deliverly causes a bad review.
- Revenue uses item price only. It does not include freight.
- The data covers year 2017 to 2018 august

# Dashboard, tools and project steps

## Dashboard 
Build in Looker Studio (2 pages)

[Open the live dashboard](https://datastudio.google.com/s/koSp0gvddtY)

Page 1: Delivery performance
<img width="1204" height="794" alt="Screenshot 2569-12-09 at 14 48 54" src="https://github.com/user-attachments/assets/2f7545a6-00a0-4f98-a713-df2a2bfa6fa3" />

page 2: Which customer should Olist keep?
<img width="898" height="670" alt="Screenshot 2569-12-09 at 14 50 19" src="https://github.com/user-attachments/assets/345a4f2c-6c12-4fd2-8f7d-3cd82a39d450" />

## Excel workbook

File: [Olist_KPI_Workbook.xlsx](Excel/Olist_KPI_Workbook.xlsx)
Report (PDF): [Olist_KPI_Workbook.pdf](Excel/Olist_KPI_Workbook.pdf)

- Monthly Sales: orders, revenue, AOV, growth %, target status
- Customer Segments: customers, revenue, share %, lookup table
- Pivot: orders and revenue by month
- Report: KPIs, charts, key insights

Note: The workbook uses Jan 2017 – Aug 2018 (97,905 orders). The full data has 98,199 orders. The difference is 2016 and Sep 2018 becasue it has less order.

## Tools used- MySQL and DBeaver: 

- loaded the clean data, answered 6 business questions, and scored customers with RFM.
- Python (pandas, matplotlib): cleaned the raw data, made exploration charts, and calculated 6 KPIs and 3 comparisons.
- Looker Studio: built a 2-page dashboard from 10 result files.

## Project steps
1. Business problem: wrote 1 main question and 6 smaller questions for a customer and operations team.
2. Data collection: downloaded the Olist dataset from Kaggle and loaded 8 tables (I skipped the geolocation table).
3. Cleaning in Python: changed date columns to real dates and added delivery_days, days_late and is_late. Kept the newest review per order, fixed 2 column name typos, filled 610 missing categories with "unknown" and added 3 missing category translations. Checked data quality and saved 8 clean files.
4. Analysis in MySQL: loaded the 8 clean files with DBeaver, answered Q1 to Q6 and grouped customers into 4 groups with RFM scoring.
5. Exploration in Python: drew a chart for each of the 6 questions. Checked outliers with box plots and kept them, because they are real values.
6. Analysis: calculated 6 KPIs and 3 group comparisons. Checked the Python results against the SQL results and exported 10 result files.
7. Dashboard in Looker Studio: built 2 pages, one for delivery and one for customers.
8. Insights and recommendations: wrote 4 insights, each with one action, and listed the limits.


## Folder structure
olist-customer-delivery-analysis/
- dashboard/ : dashboard screenshots and a PDF copy.
- data/processed/ : the 10 result files used by the dashboard.
- doc/ : business question, data dictionary, cleaning log and insights.
- notebooks/ : cleaning.ipynb, exploration.ipynb and analysis.ipynb.
- sql/ : 00_setup.sql (database setup) and 01_analysis_queries.sql (Q1 to Q6).

## How to reproduce
1. Download the data from Kaggle (link below). Put the CSV files in a folder called data/.
2. Run notebooks/cleaning.ipynb. It saves 8 clean files in data/clean/.
3. Load the 8 clean files into MySQL with the DBeaver import tool. Then run sql/00_setup.sql and sql/01_analysis_queries.sql.
4. Run notebooks/exploration.ipynb and notebooks/analysis.ipynb. The analysis notebook saves the result files in data/processed/.

## Data source
Olist Brazilian E-Commerce dataset on Kaggle: [link](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
The raw data is not in this repository.

## Limits
- Late delivery and bad reviews are linked. This does not prove that late delivery causes bad reviews.
- Revenue uses item price only. It does not include freight.
- The data has orders from September 2016 to August 2018. The monthly charts and the dashboard use January 2017 to August 2018.

## About me
I am a student at Assumption University. I built this project to apply for internships.
