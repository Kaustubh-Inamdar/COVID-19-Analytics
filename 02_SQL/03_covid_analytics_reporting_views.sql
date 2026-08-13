-- Create reporting views to serve as the data source for Tableau dashboards

-- Country-level KPIs for comparative analysis
CREATE VIEW vw_country_statistics AS
SELECT
	cd.continent,
	cd.location,
	MAX(cd.population)AS population,
	MAX(cd.total_cases) AS total_cases,
	MAX(cd.total_deaths)AS total_deaths,
	ROUND((MAX(cd.total_cases)*100)/NULLIF(MAX(cd.population),0),2)AS infection_percentage,
	ROUND((MAX(cd.total_deaths)*100)/NULLIF(MAX(cd.population),0),2)AS death_percentage,
	MAX(cv.total_vaccinations)AS total_vaccinations,
	ROUND((MAX(cv.total_vaccinations)*100)/NULLIF(MAX(cd.population),0),2)AS vaccinations_percentage
FROM covid_deaths cd
	INNER JOIN covid_vaccinations cv
		ON cd.location=cv.location AND cd.date=cv.date
WHERE cd.continent IS NOT NULL
GROUP BY cd.continent,cd.location;

-- Daily global trends for time-series visualizations
CREATE VIEW vw_global_daily_trends AS
SELECT
	date,
	COALESCE(SUM(new_cases),0)AS daily_global_cases,
	COALESCE(SUM(new_deaths),0)AS daily_global_deaths,
	ROUND(SUM(new_deaths)*100/NULLIF(SUM(new_cases),0),2)AS daily_death_percentage
FROM covid_deaths
WHERE continent IS NOT NULL
GROUP BY date;

-- Continent-level aggregated KPIs for regional analysis
CREATE VIEW vw_continent_statistics AS
SELECT
	continent,
	SUM(total_cases)AS continent_total_cases,
	SUM(total_deaths)AS continent_total_deaths,
	SUM(population)AS continent_population,
	SUM(total_vaccinations)AS continent_total_vacciantion,
	ROUND((SUM(total_cases)*100)/NULLIF(SUM(population),0),2)AS continent_infection_percentage,
	ROUND((SUM(total_deaths)*100)/NULLIF(SUM(population),0),2)AS continent_death_percentage,
	ROUND((SUM(total_vaccinations)*100)/NULLIF(SUM(population),0),2)AS continent_vaccinations_percentage
FROM vw_country_statistics
GROUP BY continent;
