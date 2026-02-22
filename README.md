# Data Cleaning and EDA Using MySQL
Kaggle Dataset: https://www.kaggle.com/datasets/swaptr/layoffs-2022

## 📌 Project Overview

This project analyzes **global company layoffs from 2020 to 2023** to uncover trends, patterns, and insights related to:

- COVID-19 impact  
- Tech industry corrections  
- Economic slowdown  
- Workforce restructuring  

The objective is to perform **data cleaning, exploratory data analysis (EDA)** using MYSQL to understand how layoffs evolved across **time, industries, companies, and countries**.

---

## 🎯 Objectives

- Clean and preprocess raw layoff data  
- Perform exploratory data analysis (EDA)  
- Identify key trends and patterns  
- Understand impact by **year, industry, company, and country**  

---

## 📂 Dataset Description

The dataset contains company-wise layoff information including:

- Company name  
- Location (City, Country)  
- Industry  
- Total layoffs  
- Percentage laid off  
- Date  
- Funding stage  

**Time Period:** 2020 – 2023  

---

## 🧹 Data Cleaning Steps

The following preprocessing steps were applied:

1. **Handling Missing Values**
   - Removed or imputed missing values in:
     - Industry  
     - Percentage laid off    

2. **Removing Duplicates**
   - Dropped duplicate company entries to avoid double counting.

3. **Date Formatting**
   - Converted date column into **datetime format**.
   - Extracted **Year & Month** for time-based analysis.

4. **Standardizing Text Columns**
   - Cleaned company names, industries, and country names.
   - Fixed inconsistent naming formats.

---

## 📊 Exploratory Data Analysis (EDA) Steps

The following analyses were performed:

### 1️⃣ Overall Layoff Trend
- Total layoffs per year  
- Monthly layoff trend  

### 2️⃣ Year-wise Analysis
- Comparison of layoffs from **2020 to 2023**  
- Identification of peak layoff years  

### 3️⃣ Month-wise Company Analysis
- Companies with **highest layoffs**  
- Startups vs big tech comparison  

### 4️⃣ Industry-wise Analysis
- Layoffs by sector (Tech, Retail, Media, Education, etc.)  
- Identification of most affected industries    
- Layoffs across:  
  - Post-IPO companies  
 
