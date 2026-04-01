# End-to-End E-commerce Sales Analysis

Welcome to my End-to-End E-commerce Sales Analysis portfolio project! This repository showcases a complete, real-world data analytics workflow—taking massive, messy corporate data and turning it into actionable business intelligence.

## 🛠️ Tools Used
- **Python (Pandas, Numpy):** Data cleaning, feature engineering, missing value imputation.
- **Python (Matplotlib, Seaborn):** Exploratory Data Analysis (EDA) and static complex visualizations (correlation matrices, heatmaps).
- **SQL (PostgreSQL):** Advanced data manipulation utilizing window functions (`LAG`, `OVER`) and Common Table Expressions (CTEs) for cohort analysis and Month-over-Month (MoM) growth calculations.
- **Jupyter Notebooks:** Executable, reproducible research.
- **BI Tools:** (Dashboard to be linked here).

## 📊 Key Findings
1. **The Profit Margin Trap:** The data mathematically proves that discounting over 20% on the Furniture category does not drive volume but actively bleeds corporate profit margins. (See Phase 3 EDA).
2. **Q4 Revenue Dependency:** Over 35% of all annual revenue is driven entirely by the Q4 holiday and corporate-budgeting period.
3. **Logistics Performance:** Our "Same Day" shipping consistently beats SLAs, but "Standard Class" ranges wildly up to 7 days, risking severe customer churn.

## 📂 Repository Structure
- `data/` - Holds raw data and the engineered `cleaned_superstore.csv`.
- `sql/` - Contains our complex `analysis.sql` script (8 business queries).
- `notebooks/` - Contains the Python cleaning bot (`clean_data.py`) and the interactive `eda_notebook.ipynb`.
- `dashboard/` - Final BI .pbix or Tableau artifacts.
- `report/` - The written PDF Business Summary for non-technical executives.

> *Created as a simulated Business Analytics portfolio project.*
