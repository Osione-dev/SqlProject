Select * 
From PortfolioProjects..CovidDeaths$ 
Where continent is not null
Order By 3,4

-- Select Data that we are going to be using

SELECT Location,Date,total_cases, new_cases,total_deaths,population
FROM PortfolioProjects .. CovidDeaths$
Order By 1,2

-- Total Cases vs Total Deaths
-- Likelihood of dying if you contract covid in your country

SELECT Location,Date,total_cases,total_deaths, (total_deaths / total_cases) * 100 AS DeathPercentage
FROM PortfolioProjects .. CovidDeaths$
WHERE location like '%Kingdom%'
Order By 1,2 


--Total Case vs Population
-- Shows what percentage of population had covid

SELECT Location,Date,population,total_cases, (total_cases / population) * 100 AS PercentPopulationInfected
FROM PortfolioProjects .. CovidDeaths$
--WHERE location like '%United Kingdom%'
Order By 1,2 


-- Country with the highest infection rate

SELECT Location,population,MAX(total_cases) AS HighestInfectionCount, MAX((total_cases / population)) * 100 
AS PercentPopulationInfected
FROM PortfolioProjects .. CovidDeaths$
--WHERE location like '%states%'
Group by population,location
Order By PercentPopulationInfected DESC

-- Select Countries with Highest Death count per population

--Break By CONTINENT
SELECT location, MAX(cast(total_deaths as int)) AS TotalDeathCount
FROM PortfolioProjects .. CovidDeaths$
--WHERE location like '%states%'
Where continent is null
Group by location
Order By TotalDeathCount DESC

-- showing the continent with highest death continent

SELECT continent, MAX(cast(total_deaths as int)) AS TotalDeathCount
FROM PortfolioProjects .. CovidDeaths$
--WHERE location like '%states%'
Where continent is not null
Group by continent
Order By TotalDeathCount DESC


-- GLOBAL NUMBERS
SELECT SUM(new_cases) as total_cases,SUM(cast(new_deaths as int)) as total_deaths, SUM(cast(
new_deaths AS int))/SUM(new_cases) * 100 AS DeathPercentage
FROM PortfolioProjects .. CovidDeaths$
--WHERE location like '%Kingdom%'
Where continent is not NUll
--Group by date
Order By 1,2

select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
SUM(convert(int,vac.new_vaccinations)) Over(PARTITION by dea.location Order by dea.location,dea.date)as  RollingPeopleVaccinated
from PortfolioProjects..CovidDeaths$ dea
join PortfolioProjects..CovidVaccinations$ vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
order by 2,3

--Use CTE

With PopvsVac (continent, location,date,population,New_Vaccination,RollingPeopleVaccinated) 
as (
select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
SUM(convert(int,vac.new_vaccinations)) Over(PARTITION by dea.location Order by dea.location,
dea.date)as  RollingPeopleVaccinated
from PortfolioProjects..CovidDeaths$ dea
join PortfolioProjects..CovidVaccinations$ vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--order by 2,3
)
Select *, (RollingPeopleVaccinated/population)*100 From PopvsVac