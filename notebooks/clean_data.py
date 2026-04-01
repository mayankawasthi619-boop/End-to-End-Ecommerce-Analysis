import pandas as pd
import numpy as np
import os

def clean_data():
    input_path = "../data/raw_superstore.csv"
    output_path = "../data/cleaned_superstore.csv"
    report_path = "../report/data_cleaning_report.txt"
    
    print("Loading data...")
    try:
        df = pd.read_csv(input_path, encoding='utf-8')
    except UnicodeDecodeError:
        print("UTF-8 failed. Dealing with special characters using 'windows-1252'...")
        df = pd.read_csv(input_path, encoding='windows-1252')
    
    report = ["Data Cleaning Report", "=" * 20, ""]
    report.append(f"Initial State: {df.shape[0]} rows, {df.shape[1]} columns.\n")
    
    # 1. Missing Values
    missing_initial = df.isnull().sum()
    missing_cols = missing_initial[missing_initial > 0]
    if not missing_cols.empty:
        report.append("Issue 1: Missing Values Found")
        for col, count in missing_cols.items():
            report.append(f"  - {col}: {count} missing values")
            
        # Fill missing postal codes instead of dropping rows
        if 'Postal Code' in df.columns:
            df['Postal Code'] = df['Postal Code'].fillna('Unknown')
            report.append("  * Fix: Filled missing 'Postal Code' values with 'Unknown'.")
        
        # Drop rows for other missing critical columns
        df.dropna(inplace=True)
        report.append("  * Fix: Dropped remaining rows with missing values.")
    else:
        report.append("Issue 1: No Missing Values Found.")
    
    # 2. Duplicates
    duplicates_count = df.duplicated().sum()
    if duplicates_count > 0:
        report.append(f"\nIssue 2: {duplicates_count} Duplicate Rows Found")
        df.drop_duplicates(inplace=True)
        report.append("  * Fix: Dropped duplicate rows to prevent over-counting revenue.")
    else:
        report.append("\nIssue 2: No Duplicate Rows Found.")
        
    # 3. Data Types and Date Standardization
    report.append("\nIssue 3: Incorrect Data Types (Dates as strings)")
    df['Order Date'] = pd.to_datetime(df['Order Date'], errors='coerce')
    df['Ship Date'] = pd.to_datetime(df['Ship Date'], errors='coerce')
    report.append("  * Fix: Converted 'Order Date' and 'Ship Date' from strings to datetime.")
    
    # 4. Derived Columns
    report.append("\nFeature Engineering: Added Derived Business Columns")
    df['Order Year'] = df['Order Date'].dt.year
    df['Order Month'] = df['Order Date'].dt.month
    df['Order Quarter'] = df['Order Date'].dt.quarter
    report.append("  * Added: 'Order Year', 'Order Month', 'Order Quarter'")
    
    df['Delivery Days'] = (df['Ship Date'] - df['Order Date']).dt.days
    report.append("  * Added: 'Delivery Days' (calculated as Ship Date minus Order Date)")
    
    df['Profit Margin %'] = np.where(df['Sales'] == 0, 0, (df['Profit'] / df['Sales']) * 100)
    # Round to 2 decimal places for neatness
    df['Profit Margin %'] = df['Profit Margin %'].round(2)
    report.append("  * Added: 'Profit Margin %' (Profit / Sales * 100)")
    
    # 5. Flag negative profit 
    report.append("\nFeature Engineering: Added Loss Orders Flag ")
    df['Loss Orders'] = np.where(df['Profit'] < 0, "Yes", "No")
    report.append("  * Added: 'Loss Orders' (Yes if Profit < 0, else No)")

    report.append("\nFinal State")
    report.append(f"Final Count: {df.shape[0]} rows, {df.shape[1]} columns.\n")
    report.append("Status: Data cleaning completed successfully.")

    # Save output
    df.to_csv(output_path, index=False)
    
    with open(report_path, 'w') as f:
        f.write('\n'.join(report))
        
    print(f"✅ Success! Cleaned data saved to {output_path}")
    print(f"✅ Success! Cleaning Report saved to {report_path}")

if __name__ == '__main__':
    clean_data()
