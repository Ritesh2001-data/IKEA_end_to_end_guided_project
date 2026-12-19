# End-to-End Online Retail & RFM Customer Segmentation Project

An end-to-end data analytics guided project covering **SQL data validation and type conversion**, **Python RFM (Recency, Frequency, Monetary) customer segmentation**, and **Power BI dashboarding** on online retail transaction data.

> **Guided Project Credit:** Instructed by **Mansi Goel**.

---

## Project Overview
### Business Overview
![Business Overview](Business_overview.png)

### RFM Analysis
![RFM Analysis](rfm_analysis.png)

This project transforms raw online retail transaction records into segmented customer insights through a three-stage pipeline:
1. **SQL (`mansig_end_to_end_data_analytics_IKEA.sql`)**: Audits data quality, safely parses date and price types, and tags records by fiscal/period sheet (`2009-2010` vs. `2010-2011`).
2. **Python (`Google Colab / pandas`)**: Ingests the cleaned dataset (`retail_cleaned.csv`), computes customer-level RFM metrics, assigns business segments and churn flags, merges metrics back onto valid transactions, and exports `rfm_transactions_final.xlsx`.
3. **Power BI**: Uses the final dataset to build an overview dashboard styled with a custom **Scandi Blue Yellow** theme (`Scandi_Blue_Yellow9802491184715396.json`) and background layout (`IKEA_Overview_Page27705679398579275.png`).

---

## Repository Contents

* **`mansig_end_to_end_data_analytics_IKEA.sql`** — PostgreSQL script for timestamp conversion, regex-based type validation, period tagging, and data quality checks on `gold.online_retail`.
* **RFM Segmentation Notebook (`.ipynb`)** — Python/Colab notebook performing exploratory inspection, RFM scoring, customer segmentation, churn flagging, and Excel export.
* **Power BI Report (`.pbix`)** — Interactive dashboard built on the exported dataset with custom theme and layout assets.

---

## Stage 1: SQL Data Validation & Preparation

Executed against `gold.online_retail` (and `online_retail`) in PostgreSQL:
* **Date Conversion:** Casts `invoice_date` to `TIMESTAMP` using `TO_TIMESTAMP(invoice_date, 'DD-MM-YYYY HH24:MI')`.
* **Period Filtering & Tagging:** Separates and counts transactions across `2009-12-01` to `2010-12-01` (`rows_2009_2010`) and `2010-12-01` to `2011-12-31` (`rows_2010_2011`), and creates a `SourceSheet` column (`'2009-2010'` for dates `<= '2010-12-09'`, else `'2010-2011'`).
* **Safe Type Casting (Regex):**
  * Parses `invoice_date` handling both `YYYY-MM-DD HH24:MI:SS` and `DD-MM-YYYY HH24:MI:SS` formats.
  * Validates numeric `price` strings (`^-?\d+(\.\d+)?$`) before casting to `numeric(10,2)`.
* **Data Quality Audits:** Checks for failed date/price conversions, missing `customer_id`, negative or zero `quantity` (`<= 0`), missing `description`, and exact duplicate rows across all 8 columns.

---

## Stage 2: Python RFM Segmentation

### Input Dataset (`retail_cleaned.csv`)
* **Shape:** `1,033,036` rows × `8` columns (`63.1+ MB` memory usage)
* **Columns & Non-Null Counts:**
  * `invoice` (`object`, `1,033,036` non-null) — loaded as `str` via `dtype={0: str}`
  * `stock_code` (`object`, `1,033,036` non-null)
  * `description` (`object`, `1,028,761` non-null)
  * `quantity` (`int64`, `1,033,036` non-null)
  * `invoice_date` (`datetime64[ns]`, `1,033,036` non-null)
  * `price` (`float64`, `1,033,036` non-null)
  * `customer_id` (`float64`, `797,885` non-null)
  * `country` (`object`, `1,033,036` non-null)

### RFM Metric Calculation
Aggregated at the `customer_id` level after computing `total_spend = quantity * price`:
* **`recency`**: `(snapshot_date - x.max()).days`
* **`frequency`**: `nunique` of `invoice`
* **`monetary`**: `sum` of `total_spend`

### RFM Scoring (Quintiles 1–5)
* **`R_Score`**: `pd.qcut(rfm['recency'], 5, labels=[5, 4, 3, 2, 1]).astype(int)`
* **`F_Score`**: `pd.qcut(rfm['frequency'].rank(method='first'), 5, labels=[1, 2, 3, 4, 5]).astype(int)`
* **`M_Score`**: `pd.qcut(rfm['monetary'], 5, labels=[1, 2, 3, 4, 5]).astype(int)`

### Customer Segmentation Rules & Churn Flag
Applied via `segment_customer(row)`:

| Segment | Rule Condition |
| :--- | :--- |
| **Champions** | `R_Score >= 4` and `F_Score >= 4` and `M_Score >= 4` |
| **Loyal** | `R_Score >= 3` and `F_Score >= 3` |
| **At Risk** | `R_Score <= 2` and `F_Score >= 3` |
| **New** | `R_Score >= 4` and `F_Score <= 2` |
| **Needs Attention** | `R_Score == 3` and `F_Score <= 2` |
| **Lost** | All other combinations |

* **Churn Flag:** `ISChurned = rfm['recency'] > 90`

### Merge & Export
* Filters `df` to valid transactions where `customer_id` is not null and `quantity > 0`.
* Adds `InvoiceMonth` (start of invoice month) and `Revenue` (`quantity * price`).
* Left-joins RFM metrics (`recency`, `frequency`, `monetary`, `R_Score`, `F_Score`, `M_Score`, `segment`, `ISChurned`) back onto transactions on `customer_id`.
* Exports the final table to **`rfm_transactions_final.xlsx`** (`index=False`).

---

## Stage 3: Power BI Dashboard

* Built in **Power BI Desktop** using the `Fluent2-CY26SU11` base theme and a custom **Scandi Blue Yellow** JSON theme (`Scandi_Blue_Yellow9802491184715396.json`).
* Features an **Overview Page** background asset (`IKEA_Overview_Page27705679398579275.png`) organized to visualize customer segments, revenue, and churn metrics from the exported Excel model.

---


## Acknowledgments

* **Instructor:** Mansi Goel — Thank you for the guided project walkthrough and structure.
```[cite: 1, 2, 3]

