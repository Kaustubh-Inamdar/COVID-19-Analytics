# Data & Analysis Decision Log

This document records the main data, database, and analytical decisions made while developing the COVID-19 Analytics project.

The purpose is not to document every iteration, but to capture the problems that required investigation, the decisions taken to resolve them, and the reasoning behind the final analytical approach.

---

## 1. Source Data Structure

### Problem

The source COVID-19 data contained a large number of fields covering cases, deaths, testing, vaccination, demographics, and other indicators. The information required for the analysis was distributed across two related datasets.

### Decision

The project was structured around two primary analytical tables:

- `covid_deaths`
- `covid_vaccinations`

### Reason

Separating the datasets according to their analytical subject made the data model easier to understand and allowed case/death metrics and vaccination metrics to be analyzed independently before being combined where required.

### Outcome

The resulting model provided a clear foundation for country-level analysis and later joins between deaths and vaccination data.

---

## 2. Choosing the Table Grain

### Problem

The datasets contain repeated observations for the same country because measurements are recorded by date. Using an unsuitable key could therefore create duplicate or ambiguous records.

### Decision

`location` and `date` were used together as the composite primary key for both tables.

### Reason

Neither `location` nor `date` is unique on its own. Together they identify a country-date observation in the source data.

### Outcome

The tables have an explicit grain and can be joined using:

```text
location + date
```

This also provided an appropriate basis for indexing and later analytical queries.

---

## 3. Choosing PostgreSQL Data Types

### Problem

Several numerical source columns could potentially be represented using floating-point types, but many analytical metrics involve ratios and percentages where precision matters.

### Decision

`NUMERIC` was used for analytical numeric fields rather than `FLOAT`.

### Reason

The analysis includes percentage calculations such as infection rate, death percentage, and vaccination percentage. Using `NUMERIC` provides controlled decimal precision and avoids unnecessary floating-point representation issues.

### Outcome

The database calculations remain suitable for reporting and comparison without introducing avoidable floating-point precision concerns.

---

## 4. Referential Integrity Between the Two Datasets

### Problem

Vaccination observations needed to correspond to the appropriate country-date records in the deaths dataset when the datasets were combined.

### Decision

A composite foreign key was created in `covid_vaccinations` referencing `(location, date)` in `covid_deaths`.

### Reason

This enforces the expected relationship between the two datasets at their defined grain.

### Outcome

The model has an explicit relationship between country-date observations rather than relying only on an implicit join assumption.

---

## 5. Handling Global / Aggregate Rows

### Problem

The source data contains rows where `continent` is `NULL`. These represent aggregate entities such as global or regional totals rather than individual countries.

Including these rows in country-level calculations can result in double counting.

### Decision

Country-level analysis generally uses:

```sql
WHERE continent IS NOT NULL
```

### Reason

The dashboard's country-level metrics should be calculated from individual country observations, not from rows that already contain aggregated totals.

### Outcome

Country comparisons and global totals derived by aggregating countries remain conceptually consistent.

This was particularly important for calculations involving:

- total cases
- total deaths
- infection percentage
- death percentage
- global daily trends

---

## 6. Global Totals vs Country-Level Totals

### Problem

Global metrics and country metrics require different aggregation logic.

For example, a country KPI can use the latest country-level total, while a global daily trend needs to aggregate daily country observations.

### Decision

The analysis treats the two levels separately:

- Country-level metrics are grouped by country.
- Global daily metrics are calculated by date after excluding aggregate rows.

### Reason

Using the same aggregation approach for both levels could produce misleading results.

### Outcome

The resulting analysis distinguishes between:

- **country-level comparison**
- **global time-series analysis**

This distinction later became important when designing dashboard interactions.

---

## 7. Calculating Infection Percentage

### Problem

Total case counts alone do not provide a fair comparison between countries with very different populations.

### Decision

A population-relative infection metric was calculated:

```text
total cases / population × 100
```

### Reason

A country's raw case count can be high simply because its population is large. Relating cases to population provides an additional measure for cross-country comparison.

### Outcome

`infection_percentage` became one of the core country-level analytical measures used in the Tableau dashboard.

---

## 8. Calculating Death Percentage

### Problem

A raw death count does not describe the same thing as the proportion of the population affected by deaths, and the relationship between deaths and cases provides another useful metric.

### Decision

The project calculated death percentage relative to population for country-level analysis and death-to-case percentage for relevant global/country analyses.

### Reason

These measures answer different questions and should not be treated as interchangeable.

### Outcome

The analysis could distinguish between:

- deaths as a count
- deaths relative to population
- deaths relative to reported cases

---

## 9. Avoiding Division-by-Zero / Invalid Percentage Calculations

### Problem

Percentage calculations can encounter zero or missing denominators.

### Decision

`NULLIF(..., 0)` was used in percentage calculations where the denominator could be zero.

For example:

```sql
NULLIF(MAX(population), 0)
```

### Reason

This prevents a division-by-zero error while preserving the fact that a percentage could not be calculated for that observation.

### Outcome

The analytical queries and reporting views are more robust against problematic denominator values.

---

## 10. Handling Missing Values in Global Daily Trends

### Problem

Daily case/death data can contain missing values, and aggregation should not accidentally turn an absent value into an unusable result for reporting.

### Decision

`COALESCE()` was used for aggregated case and death totals.

### Reason

The reporting layer needs explicit numeric values where an aggregate has no contributing value.

### Outcome

Global daily trend data is cleaner and more predictable for downstream visualization.

---

## 11. Identifying COVID-19 Peaks

### Initial Approach

The first peak-detection approach compared each day's cases with the immediately preceding and following day using `LAG()` and `LEAD()`.

### Problem

Daily COVID-19 reporting can fluctuate substantially. A method based only on adjacent days can identify short-lived daily fluctuations as peaks.

### Decision

The approach was refined to use a rolling 15-day window:

```text
7 days before
+
current day
+
7 days after
```

and identify a day as a peak when it represented the maximum within that window while also exceeding the adjacent days.

### Reason

The rolling window reduces sensitivity to isolated day-to-day fluctuations and produces a more meaningful representation of major waves.

### Outcome

The analysis moved from detecting local daily peaks to identifying more meaningful wave peaks.

This is a good example of refining an analytical method after evaluating whether the first implementation actually answered the intended question.

---

## 12. Comparing Cases Before and After Vaccination Rollout

### Problem

A full-period comparison of cases before and after vaccination would not provide a consistent basis for comparing countries because vaccination rollout occurred at different points in the pandemic and under different conditions.

### Decision

For each country, the first date with a positive cumulative vaccination total was used as the rollout reference point. Average daily reported cases were compared across the 180 days before and after that date.

### Reason

Using equal 180-day windows provides a consistent before-vs-after comparison around the rollout period.

The analysis was intended to identify an **observed association** between the rollout period and changes in reported cases, rather than determine whether vaccination caused those changes.

### Important Limitation

Case patterns could also be influenced by factors such as:

- new variants
- restrictions and public behaviour
- seasonality
- testing and reporting changes
- natural immunity
- differences in healthcare systems, rollout timing, and coverage

Therefore, a negative change does not demonstrate that vaccination caused cases to fall, and a positive change does not demonstrate that vaccination was ineffective.

### Outcome

The analysis is treated as an **observational before-vs-after comparison**. It identifies how reported case patterns changed around vaccination rollout but does not establish causation or attempt to measure vaccine effectiveness.

---

## 13. Defining "Most Affected" Countries

### Problem

"Most affected" can mean several things: total cases, cases relative to population, deaths, or another metric.

### Decision

For one analysis, the top 20 countries by total cases were treated as the most affected group, and their death rates were then compared.

### Reason

This creates a clearly defined population for the question rather than using an ambiguous label.

### Outcome

The analysis could identify high-case countries with comparatively lower or higher death-to-case rates.

---

## 14. Interpreting Total Vaccinations vs Population

### Problem

The vaccination dataset contains `total_vaccinations`, which represents cumulative vaccination activity rather than a count of unique people vaccinated. As a result, dividing this value by population can produce values above 100% in some countries.

### Decision

`total_vaccinations` was retained for the analysis because cumulative vaccination activity answers a different question from the number of unique people vaccinated.

The resulting metric is interpreted as **vaccination doses administered per 100 people**, rather than the percentage of the population that received at least one dose.

### Reason

Multiple doses administered to the same person can cause cumulative doses to exceed the population. Replacing the field solely to force the percentage below 100% would change the meaning of the metric and remove a useful measure of vaccination activity.

### Outcome

Values above 100% are treated as valid for a cumulative-dose-based measure rather than automatically classified as data errors.

The terminology is kept distinct from **population vaccination coverage**, which would require a unique-person measure such as `people_vaccinated`.

---

## 15. Low-Case Countries and COVID-19 Wave Detection

### Problem

The refined 15-day rolling-window method improved peak detection by reducing sensitivity to isolated daily fluctuations. However, when applied across countries with very low reported case volumes, small fluctuations can still qualify as local peaks.

This was particularly visible in countries such as Taiwan, where the number of detected peaks was high even though the underlying daily case counts were relatively small.

### Decision

The existing peak-detection logic was retained rather than introducing an arbitrary minimum-case threshold solely to improve the final ranking.

The limitation was documented instead of treating the number of detected peaks as a direct measure of outbreak frequency across all countries.

### Reason

A minimum-case threshold would introduce an additional analytical assumption that was not part of the original peak definition. Such a threshold should only be introduced if the analytical question is explicitly changed to identify **meaningful outbreaks** rather than local case peaks.

### Outcome

The rolling-window method remains part of the project, but the resulting wave count is not used as a standalone measure of which countries experienced the most outbreaks.

This highlights an important limitation of applying the same peak-detection rule to countries with substantially different case volumes.

---

## 16. Building a Semantic / Reporting Layer

### Problem

Connecting Tableau directly to raw tables would place too much analytical logic inside the visualization layer and make individual worksheets responsible for repeating business calculations.

### Decision

Reporting views were created in PostgreSQL:

- `vw_country_statistics`
- `vw_global_daily_trends`

### Reason

The views centralize reusable calculations before Tableau consumes the data.

The country-level view provides metrics such as:

- population
- total cases
- total deaths
- infection percentage
- death percentage
- total vaccinations
- vaccination percentage

The global trends view provides daily:

- global cases
- global deaths
- death percentage

### Outcome

Tableau receives cleaner, purpose-built datasets and the core analytical definitions remain in the database layer.

---

## 17. Deciding Which Reporting Views Were Actually Needed

### Problem

A continent-level reporting view was initially created during development.

### Decision

`vw_continent_statistics` was not included in the final Tableau data package.

### Reason

The final dashboard focuses primarily on:

- global trends
- country-level KPIs
- country comparisons
- infection/vaccination relationships

The continent-level view was therefore not required for the final visualization layer.

### Outcome

The final semantic-layer export contains only the views required by the completed dashboard:

- `vw_country_statistics`
- `vw_global_daily_trends`

This keeps the final project package focused rather than including every intermediate artifact.

---

## 18. Country-Level KPI Grain

### Problem

Tableau aggregations need to be interpreted according to the grain of the source data.

### Decision

The country statistics reporting view was designed so that one row represents one country.

### Reason

This makes country-level KPI aggregation predictable. Metrics such as total cases and total deaths can be aggregated across the selected country rows without introducing duplicate country-date observations.

### Outcome

The Tableau KPI layer could use aggregation such as `SUM()` for country-level filtering and global totals while maintaining a clear semantic definition of the underlying data.

---
