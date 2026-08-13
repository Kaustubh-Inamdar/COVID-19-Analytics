-- Selct the data to use for most of the analysis
SELECT
	location,
	date,
	total_cases,
	new_cases,
	total_deaths,
	population
FROM covid_deaths
ORDER BY 1,2;

-- Daily death rate per country
Select
	location,
	date,
	total_cases,
	total_deaths,
	ROUND(total_deaths/total_cases*100,2)AS death_per
FROM covid_deaths
ORDER BY 1,2

-- Percentage of population infected over time per country
SELECT 
	location, 
	date, 
	total_cases, 
	population, 
	ROUND((total_cases/population)*100,3) AS infected_population_per 
FROM covid_deaths 
ORDER BY 1,2;

-- Highest percentage of population infected per country
SELECT 
	location,  
	MAX(total_cases) total_cases, 
	population, 
	ROUND(MAX((total_cases/population))*100,3) AS max_infected
FROM covid_deaths 
WHERE continent IS NOT NULL
GROUP BY location,population
ORDER BY max_infected DESC NULLS LAST,location;

-- Total deaths and death rate relative to population for each country
SELECT
	location,
	MAX(total_deaths) AS max_deaths,
	MAX(population) AS population,
	ROUND(MAX(total_deaths)/MAX(population)*100,2)AS death_pct_population
FROM covid_deaths
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY max_deaths DESC NULLS LAST;	

-- Total deaths for continents and other global aggregate regions
SELECT
	location,
	MAX(total_deaths) AS total_deaths
FROM covid_deaths
WHERE continent IS NULL
GROUP BY location
ORDER BY total_deaths DESC;

-- Global daily new cases, deaths, and deaths as a percentage of same-day cases 
SELECT 
	date,
	COALESCE(SUM(new_cases),0) AS total_cases,
	COALESCE(SUM(new_deaths),0) AS total_deaths,
	ROUND(SUM(new_deaths)/SUM(new_cases)*100,2) AS death_case_pct
FROM covid_deaths
WHERE continent IS NOT NULL
GROUP BY date
ORDER BY 1;

-- Overall global death-to-case % during pandemic
SELECT 
	COALESCE(SUM(new_cases),0) AS total_cases,
	COALESCE(SUM(new_deaths),0) AS total_deaths,
	ROUND(SUM(new_deaths)/SUM(new_cases)*100,2) AS death_case_pct
FROM covid_deaths
WHERE continent IS NOT NULL;

-- percentage of people vaccinated over population across each country
WITH pop_vaccine_cte AS
	(SELECT
		cd.continent,
		cd.location,
		cd.date,
		cd.population,
		cv.new_vaccinations,
		SUM(cv.new_vaccinations) OVER(PARTITION BY cd.location
									  ORDER BY cd.date)AS rolling_vacc_numbers 
	FROM covid_vaccinations cv
		INNER JOIN covid_deaths cd
	 		ON cv.location=cd.location
			 AND cv.date=cd.date
	WHERE cd.continent IS NOT NULL 
	ORDER BY 2,3) -- calculating the rolling sum daily for each country

SELECT
	continent,
	location,
	MAX(population) AS population,
	MAX(rolling_vacc_numbers) AS total_vaccinated_people,
	ROUND(MAX(rolling_vacc_numbers)*100/MAX(population),3) AS vaccinated_over_population
FROM pop_vaccine_cte
GROUP BY continent,location
ORDER BY 1,2;

-- Most affected countries (by total cases) with the lowest percentage of deaths relative to cases
-- Considering first 20 countries with most total_cases as most affected.
WITH most_affected_stats AS
(SELECT
	location,
	MAX(total_cases) AS total_cases,
	MAX(total_deaths)AS total_deaths,
	ROUND(MAX(total_deaths)/MAX(total_cases)*100,2) AS death_rate
FROM covid_deaths
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY 2 DESC NULLS LAST LIMIT 20)

SELECT *
FROM most_affected_stats
ORDER BY death_rate ASC

-- Impact of vaccination rollout on average daily COVID-19 cases across countries
-- This analysis highlights correlations in case patterns following vaccination but does not establish causation.
WITH vaccine_start_date AS
(SELECT
	location,
	MIN(date) as start_date
FROM covid_vaccinations
WHERE continent IS NOT NULL
	AND total_vaccinations>0
GROUP BY location),
avg_cases AS
(SELECT
	cd.location,
	ROUND(AVG(cd.new_cases) FILTER(WHERE cd.date<vs.start_date),2)AS before_vaccination_avg,
	ROUND(AVG(cd.new_cases) FILTER(WHERE cd.date>vs.start_date),2)AS after_vaccination_avg
FROM covid_deaths cd
	INNER JOIN vaccine_start_date vs
		ON cd.location=vs.location
WHERE cd.date BETWEEN start_date - INTERVAL '180 days' AND start_date + INTERVAL '180 days'
GROUP BY cd.location
ORDER BY cd.location)

SELECT
	*,
	ROUND((after_vaccination_avg-before_vaccination_avg)/NULLIF(before_vaccination_avg,0)*100,2)AS cases_change_percentage
FROM avg_cases

-- Identify local COVID-19 case peaks using adjacent-day comparison
-- Initial approach: Detect local COVID-19 case peaks
WITH lead_lag_cases AS
(SELECT
	location,
	date,
	new_cases,
	LAG(new_cases) OVER(PARTITION BY location
						ORDER BY date)AS pre_day_cases,
	LEAD(new_cases) OVER(PARTITION BY location
						ORDER BY date)AS post_day_cases					
FROM covid_deaths
WHERE continent IS NOT NULL)

SELECT
	location,
	date,
	new_cases
FROM lead_lag_cases
WHERE new_cases>pre_day_cases AND new_cases>post_day_cases

-- Identify major COVID-19 waves using a rolling 15-day peak detection window
-- Refined approach: Identify major COVID-19 waves by filtering out daily fluctuations 
WITH rolling_max_cases AS
(SELECT
	location,
	date,
	new_cases,
	MAX(new_cases) OVER(PARTITION BY location
						ORDER BY date
						ROWS BETWEEN 7 PRECEDING AND 7 FOLLOWING)AS max_in_window,
	LAG(new_cases) OVER(PARTITION BY location
						ORDER BY date)AS prev_day_cases,
	LEAD(new_cases) OVER(PARTITION BY location
						ORDER BY date)AS post_day_cases,
	ROW_NUMBER() OVER(PARTITION BY location
				       ORDER BY date)AS row_num
FROM covid_deaths
WHERE continent IS NOT NULL)

SELECT
	location,
	date AS peak_date,
	new_cases
FROM rolling_max_cases
WHERE new_cases = max_in_window
	AND new_cases>prev_day_cases AND new_cases>post_day_cases
		AND row_num>7
ORDER BY location,peak_date