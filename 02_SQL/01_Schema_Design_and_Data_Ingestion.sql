-- CREATE table for covid_death data with appropriate data types and constraints (Went with NUMERIC over FLOAT to keep things precise)
-- Created locations,date as composite primary key as no other suitble column for primary key
CREATE TABLE covid_deaths (
    iso_code TEXT,
    continent TEXT,
    location TEXT NOT NULL,
    date DATE NOT NULL,

    population BIGINT,

    total_cases NUMERIC,
    new_cases NUMERIC,
    new_cases_smoothed NUMERIC,

    total_deaths NUMERIC,
    new_deaths NUMERIC,
    new_deaths_smoothed NUMERIC,

    total_cases_per_million NUMERIC,
    new_cases_per_million NUMERIC,
    new_cases_smoothed_per_million NUMERIC,

    total_deaths_per_million NUMERIC,
    new_deaths_per_million NUMERIC,
    new_deaths_smoothed_per_million NUMERIC,

    reproduction_rate NUMERIC,

    icu_patients NUMERIC,
    icu_patients_per_million NUMERIC,

    hosp_patients NUMERIC,
    hosp_patients_per_million NUMERIC,

    weekly_icu_admissions NUMERIC,
    weekly_icu_admissions_per_million NUMERIC,

    weekly_hosp_admissions NUMERIC,
    weekly_hosp_admissions_per_million NUMERIC,

    CONSTRAINT pk_covid_deaths PRIMARY KEY (location, date)
);

-- CREATE table for covid_vaccinations data with appropriate data types and constraints
-- Created locations,date as composite primary key as no other suitble column for primary key
CREATE TABLE covid_vaccinations (
    iso_code TEXT,
    continent TEXT,
    location TEXT NOT NULL,
    date DATE NOT NULL,

    new_tests NUMERIC,
    total_tests NUMERIC,
    total_tests_per_thousand NUMERIC,
    new_tests_per_thousand NUMERIC,
    new_tests_smoothed NUMERIC,
    new_tests_smoothed_per_thousand NUMERIC,

    positive_rate NUMERIC,
    tests_per_case NUMERIC,
    tests_units TEXT,

    total_vaccinations NUMERIC,
    people_vaccinated NUMERIC,
    people_fully_vaccinated NUMERIC,
    new_vaccinations NUMERIC,
    new_vaccinations_smoothed NUMERIC,

    total_vaccinations_per_hundred NUMERIC,
    people_vaccinated_per_hundred NUMERIC,
    people_fully_vaccinated_per_hundred NUMERIC,
    new_vaccinations_smoothed_per_million NUMERIC,

    stringency_index NUMERIC,

    population_density NUMERIC,
    median_age NUMERIC,
    aged_65_older NUMERIC,
    aged_70_older NUMERIC,
    gdp_per_capita NUMERIC,
    extreme_poverty NUMERIC,
    cardiovasc_death_rate NUMERIC,
    diabetes_prevalence NUMERIC,
    female_smokers NUMERIC,
    male_smokers NUMERIC,
    handwashing_facilities NUMERIC,
    hospital_beds_per_thousand NUMERIC,
    life_expectancy NUMERIC,
    human_development_index NUMERIC,

    CONSTRAINT pk_covid_vaccinations PRIMARY KEY (location, date)
);

-- Create location,date columns as foregin key for covid_vaccinations table 
ALTER TABLE covid_vaccinations
ADD CONSTRAINT fk_location_date
FOREIGN KEY (location, date)
REFERENCES covid_deaths(location, date);

-- Indexing (location, date) to speed up queries that filter on these columns
CREATE INDEX idx_location_date_deaths ON covid_deaths(location, date);
CREATE INDEX idx_location_date_vacc ON covid_vaccinations(location, date);

--Copy data from 'CovidDeaths csv to covid_deaths Table created'
COPY covid_deaths (
    iso_code, continent, location, date, population,
    total_cases, new_cases, new_cases_smoothed,
    total_deaths, new_deaths, new_deaths_smoothed,
    total_cases_per_million, new_cases_per_million,
    new_cases_smoothed_per_million, total_deaths_per_million,
    new_deaths_per_million, new_deaths_smoothed_per_million,
    reproduction_rate, icu_patients, icu_patients_per_million,
    hosp_patients, hosp_patients_per_million,
    weekly_icu_admissions, weekly_icu_admissions_per_million,
    weekly_hosp_admissions, weekly_hosp_admissions_per_million
)
FROM 'D:/DataAnalytics/CovidDeaths.csv'
DELIMITER ','
CSV HEADER
NULL '';

--Copy data from 'CovidVaccinatons csv to covid_vaccinations Table created'
COPY covid_vaccinations (
    iso_code,
    continent,
    location,
    date,
    new_tests,
    total_tests,
    total_tests_per_thousand,
    new_tests_per_thousand,
    new_tests_smoothed,
    new_tests_smoothed_per_thousand,
    positive_rate,
    tests_per_case,
    tests_units,
    total_vaccinations,
    people_vaccinated,
    people_fully_vaccinated,
    new_vaccinations,
    new_vaccinations_smoothed,
    total_vaccinations_per_hundred,
    people_vaccinated_per_hundred,
    people_fully_vaccinated_per_hundred,
    new_vaccinations_smoothed_per_million,
    stringency_index,
    population_density,
    median_age,
    aged_65_older,
    aged_70_older,
    gdp_per_capita,
    extreme_poverty,
    cardiovasc_death_rate,
    diabetes_prevalence,
    female_smokers,
    male_smokers,
    handwashing_facilities,
    hospital_beds_per_thousand,
    life_expectancy,
    human_development_index
)
FROM 'D:/DataAnalytics/CovidVaccinations.csv'
DELIMITER ','
CSV HEADER
NULL '';
