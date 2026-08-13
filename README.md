# COVID-19 Analytics

An end-to-end data analytics project analyzing COVID-19 cases, deaths, vaccination patterns, country-level differences, and global case trends using **PostgreSQL and Tableau**.

The project follows the complete analytics workflow from raw public data and database design through SQL analysis, reporting-layer views, and an interactive Tableau dashboard.

---

## 📊 Live Dashboard

![COVID-19 Analytics Dashboard](03_Tableau/Screenshots/Covid-Dashboard.png)
**[View the Interactive Tableau Dashboard](https://public.tableau.com/views/covid_analysis_dashboard_Public/CovidDashboard?:language=en-US&publish=yes&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)**

The dashboard brings together:

- Total cases
- Total deaths
- Vaccination percentage
- Death percentage
- Global COVID-19 trends
- Country-level comparisons
- Infection percentage vs vaccination percentage
- Top-N country analysis
- Interactive country selection and dashboard actions

---

## 🎯 Project Objectives

The analysis was developed around a set of progressively difficult questions covering descriptive statistics, country comparisons, time-series analysis, vaccination patterns, and COVID-19 wave identification.

The completed analysis focuses on:

1. **Total COVID-19 impact by country**
   - Total cases and deaths by country.

2. **Death rate by country**
   - Total deaths as a percentage of total reported cases.

3. **Daily new cases**
   - Country-level daily case trends ordered chronologically.

4. **Cases relative to population**
   - Identification and comparison of countries with high cases per million.

5. **High-case countries with comparatively low death rates**
   - Ranking countries by total cases and examining their death rates.

6. **Cases before and after vaccination rollout**
   - Comparison of average daily reported cases during the 180 days before and after the start of recorded vaccination.

7. **COVID-19 wave identification**
   - Identification and refinement of meaningful case peaks using historical daily case data.

These analyses form the analytical foundation for the final Tableau dashboard.

---

## 💡 Key Insights

> [!NOTE]
> Figures below reflect data through 30 April 2021 (pre-Delta, pre-Omicron). Global case fatality rate over that window: 150,574,977 cases, 3,180,206 deaths — 2.11%.

- **Case and death peaks didn't align.** Daily cases peaked at 905,992 on 28 April 2021; daily deaths peaked earlier, at 17,906 on 20 January 2021. The death rate ran higher on the deaths-peak day (2.58%) than on the cases-peak day (1.74%) — by the time case counts hit their high point, a smaller share of the people catching it were dying from it.
- **Highest infection rate and highest death toll per capita weren't the same country.** Andorra led on share of population infected (17.1%); Hungary led on population-adjusted deaths (0.29%). Andorra doesn't even reach the top 10 on deaths per capita (0.16%) — getting hit hardest and losing the most people, per capita, were two different outcomes.
- **Death rates varied widely even among countries with similar case counts.** Within the 20 countries with the most total cases, death rates ranged from 0.83% in Turkey to 9.25% in Mexico — an 11× spread inside a group chosen specifically for comparable outbreak size.
- **Major case waves peaked at different points across countries.** The largest single-day peaks included 300,310 cases in the United States (2 January 2021), 117,900 in France (11 April 2021), 100,158 in Brazil (25 March 2021), and 97,894 in India (16 September 2020) — no two of the hardest-hit countries peaked at the same time.
- **Vaccination rollout mostly coincided with rising cases, not falling ones.** Only 55 of 191 countries saw average daily cases fall in the 180 days after rollout started; the typical country rose 34%. The extremes — Lesotho at -96.6%, Cambodia at +14,377% — are outliers, not the pattern. These are observed changes around rollout, not evidence that vaccination caused or prevented them.
- **Vaccine doses administered outpaced population in several countries.** Gibraltar had administered the equivalent of 182 doses per 100 residents, Israel 121, and the UAE 96 — this counts total doses given, not the share of people who'd received at least one shot, so multi-dose regimens push it past 100%.

---

## 🗂️ Data

The project uses two related COVID-19 datasets:

- **COVID deaths/cases data**
- **COVID vaccination data**

The data was loaded into PostgreSQL as:

```text
covid_deaths
covid_vaccinations
```

The primary analytical grain is **country + date**, allowing observations from the two datasets to be combined where required.

### Data considerations

During preparation and analysis, particular attention was given to:

- Country-date grain and uniqueness
- Country-level versus aggregate/global records
- Missing values
- Zero denominators in percentage calculations
- Population-relative metrics
- Consistent aggregation across countries and dates

Aggregate records were excluded from country-level calculations where their inclusion could result in double counting.

---

## 🧮 SQL Analysis

PostgreSQL was used for database design, data ingestion, exploratory analysis, metric calculation, and creation of reporting views.

### SQL concepts used

- `JOIN`
- `GROUP BY`
- `HAVING`
- `CASE`
- `COALESCE`
- `NULLIF`
- `FILTER`
- CTEs
- Window functions
- `LAG()` and `LEAD()`
- Date functions and interval calculations
- Aggregations
- Ranking and top-N analysis
- Percentage calculations
- SQL views

---

## 🧱 Semantic / Reporting Layer

Rather than placing all analytical calculations directly inside Tableau, purpose-built PostgreSQL reporting views were created for the visualization layer.

### `vw_country_statistics`

Provides one row per country with the country-level measures required by the dashboard, including:

- Population
- Total cases
- Total deaths
- Infection percentage
- Death percentage
- Vaccination measures

### `vw_global_daily_trends`

Provides the daily data required for global COVID-19 trend analysis, including:

- Global daily cases
- Global daily deaths
- Daily death percentage

This creates a clear flow between the analytical database and the visualization layer:

```text
Raw Data
   ↓
PostgreSQL Tables
   ↓
SQL Analysis
   ↓
Reporting / Semantic Views
   ↓
Tableau Dashboard
```

---

## 📈 Tableau Dashboard

The final dashboard was developed as an interactive analytical product rather than a collection of independent charts.

It combines:

- KPI cards
- Global COVID-19 trend analysis
- Country-level map
- Vaccination and infection analysis
- Country comparisons
- Top-N analysis
- Interactive filters
- Dashboard actions
- Dynamic KPI values based on country selection

The dashboard was designed around the analytical grain of each view rather than forcing every filter or interaction onto every visualization.

---

## 🔍 Analytical Interpretation & Limitations

This project uses **observational data**, so the analysis surfaces patterns and associations rather than causal relationships — a distinction that matters most for the vaccination rollout comparison: a drop in cases afterward doesn't prove vaccination caused it, and a rise doesn't prove it didn't work.

Reported case and death figures are also shaped by testing and reporting practices, variant emergence, public restrictions and behavior, seasonality, natural immunity, healthcare capacity, and differences in vaccination rollout timing and coverage — all factored into how the results above are framed.

---

## 📚 Additional Documentation

The repository also contains a **Data & Analysis Decision Log** documenting the important analytical problems, decisions, assumptions, and refinements made during the project.

**[Read the Data & Analysis Decision Log](Data%20Analysis%20Decision%20Log.md)**
