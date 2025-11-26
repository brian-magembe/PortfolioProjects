-- selecting database to use

USE Portfolio_Fixed_D;



-- selecting the data we are going to use from covid deaths
SELECT location, date, population, new_cases, total_cases,total_deaths
FROM dbo.CovidDeaths
ORDER BY 1,2;

-- looking at total deaths vs total cases (percentage chance/likelihood of dying if you contract covid)
SELECT location, date, population, total_cases,total_deaths, (total_deaths/total_cases) * 100 as death_percentage
FROM dbo.CovidDeaths
ORDER BY 1,2;

-- looking at total deaths vs total cases at United states
SELECT location, date, population, total_cases,total_deaths, (total_deaths/total_cases) * 100 as death_percentage
FROM dbo.CovidDeaths
-- where location = "United States"
WHERE location like '%states%'
ORDER BY 1,2;

-- looking at the total cases vs the population
-- shows what percentage of population that got covid in china
SELECT location, date, population, total_cases, ROUND((total_cases/population) * 100,2) as PercentPopulationInfected
FROM dbo.CovidDeaths
WHERE location = 'china'
ORDER BY 1,2;

-- looking at countries with highest infection rates compared to the population
SELECT 
	location, 
	date, 
	population, 
	MAX(total_cases) as highestinfection_count, 
	ROUND(MAX((total_cases/population)) * 100, 2) as PercentPopulationInfected
FROM dbo.CovidDeaths
GROUP BY 
	location, 
	population,
	date
ORDER BY PercentPopulationInfected desc;

-- showing countries with higher death count per population
SELECT 
	location, 
	MAX(cast(total_deaths as int)) as Totaldeath_count -- changed data type into integers
FROM dbo.CovidDeaths
WHERE continent is not null -- removing missing values
GROUP BY location
ORDER BY Totaldeath_count desc;

-- Breaking down into continent wise
SELECT 
	continent,
	MAX(cast(total_deaths as int)) as Totaldeath_count -- changed data type into integers
FROM dbo.CovidDeaths
WHERE continent is not null 
GROUP BY continent
ORDER BY Totaldeath_count desc;

-- showing continent with highest death count per population
SELECT 
	continent, 
	MAX(cast(total_deaths as int)) as Totaldeath_count -- changed data type into integers
FROM dbo.CovidDeaths
WHERE continent is not null -- removing missing values
GROUP BY continent
ORDER BY Totaldeath_count desc;

-- Global numbers total cases, death cases and new cases
SELECT 
	SUM(cast(new_cases as int)) as total_cases, 
	SUM(cast(new_deaths as int)) as total_deaths,
	SUM(cast(new_cases as int)) / SUM(cast(new_deaths as int))  * 100 as death_percentage
FROM dbo.CovidDeaths
WHERE continent is not null; -- removing missing values

-- Using the covid vaccination data
-- Exploration

-- perfoming joins
SELECT * 
FROM dbo.CovidVaccinations vac_data
-- performing join with covid deaths data
JOIN dbo.CovidDeaths deaths_data
	ON vac_data.location = deaths_data.location
	AND vac_data.date = deaths_data.date

-- looking at the population and vaccinated 
SELECT vac_data.continent,deaths_data.location,SUM(cast(population as BIGINT)) AS total_pop,SUM(cast(total_vaccinations as BIGINT)) as sum_total_vaccinated
FROM dbo.CovidVaccinations vac_data

-- performing join with covid deaths data
JOIN dbo.CovidDeaths deaths_data
	ON vac_data.location = deaths_data.location
	AND vac_data.date = deaths_data.date

WHERE deaths_data.continent IS NOT NULL
GROUP BY 
	vac_data.continent, 
	deaths_data.location
ORDER BY 2 DESC;

-- looking at population and vaccinated using window functions
SELECT deaths_data.continent, deaths_data.location, deaths_data.date, deaths_data.population,
ISNULL(vac_data.new_vaccinations, 0) AS new_vaccination, SUM(CONVERT( BIGINT, ISNULL(vac_data.new_vaccinations, 0)))  OVER (PARTITION BY deaths_data.location ORDER BY deaths_data.date  
) as RollingPeopleVaccinated
FROM dbo.CovidVaccinations vac_data
JOIN dbo.CovidDeaths deaths_data
    ON vac_data.location = deaths_data.location
    AND vac_data.date = deaths_data.date
WHERE deaths_data.continent IS NOT NULL
ORDER BY deaths_data.location, deaths_data.date;

-- USING CTE
-- Converted to CTE
WITH PopvsVac AS (SELECT deaths_data.continent, deaths_data.location, deaths_data.date, deaths_data.population, ISNULL(vac_data.new_vaccinations, 0) AS new_vaccination, SUM(CONVERT( BIGINT, ISNULL(vac_data.new_vaccinations, 0)))  OVER ( PARTITION BY deaths_data.location ORDER BY deaths_data.date  ) as RollingPeopleVaccinated
FROM dbo.CovidVaccinations vac_data
JOIN dbo.CovidDeaths deaths_data
    ON vac_data.location = deaths_data.location
    AND vac_data.date = deaths_data.date
WHERE deaths_data.continent IS NOT NULL
)
SELECT *, (RollingPeopleVaccinated/population) * 100 as PercentPopulationVaccinated
FROM PopvsVac

-- TEMP table 
DROP TABLE IF EXISTS #PercentPopulationVaccinated;

CREATE TABLE #PercentPopulationVaccinated (
    continent NVARCHAR(255),
    location NVARCHAR(255),
    date DATETIME,
    population BIGINT,
    new_vaccinations BIGINT,
    RollingPeopleVaccinated BIGINT
);

INSERT INTO #PercentPopulationVaccinated
SELECT 
    deaths_data.continent, 
    deaths_data.location, 
    deaths_data.date, 
    CONVERT(BIGINT, deaths_data.population) AS population, 
    CONVERT(BIGINT, ISNULL(vac_data.new_vaccinations, 0)) AS new_vaccinations,
    SUM(CONVERT(BIGINT, ISNULL(vac_data.new_vaccinations, 0))) 
        OVER (PARTITION BY deaths_data.location ORDER BY deaths_data.date) AS RollingPeopleVaccinated
FROM dbo.CovidVaccinations vac_data
JOIN dbo.CovidDeaths deaths_data
    ON vac_data.location = deaths_data.location
    AND vac_data.date = deaths_data.date
WHERE deaths_data.continent IS NOT NULL;

SELECT *,
       CAST(ROUND((RollingPeopleVaccinated * 100.0 / population), 2) AS DECIMAL(10,2)) AS PercentPopulationVaccinated
FROM #PercentPopulationVaccinated
ORDER BY location, date;

 -- creating view to store data for later visualizations
CREATE VIEW PercentPopulationVaccinated AS
SELECT 
    deaths_data.continent,
    deaths_data.location,
    deaths_data.date,
    CONVERT(BIGINT, deaths_data.population) AS population,
    CONVERT(BIGINT, ISNULL(vac_data.new_vaccinations, 0)) AS new_vaccinations,
    SUM(CONVERT(BIGINT, ISNULL(vac_data.new_vaccinations, 0))) 
        OVER (PARTITION BY deaths_data.location ORDER BY deaths_data.date) 
        AS RollingPeopleVaccinated
FROM dbo.CovidVaccinations AS vac_data
JOIN dbo.CovidDeaths AS deaths_data
    ON vac_data.location = deaths_data.location
   AND vac_data.date = deaths_data.date
WHERE deaths_data.continent IS NOT NULL;

-- viewing our PercentPopulationVaccinated data
SELECT * 
FROM dbo.PercentPopulationVaccinated


-- END OF DATA EXPLORATION
-- NEXT ON TABLEAU

