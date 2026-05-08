SELECT *
FROM PortfolioProjects..CovidDeaths
Where continent is not null
order by 3,4

--select *
--from PortfolioProjects.dbo.CovidVaccinations
--order by 3,4

Select Location, date, total_cases, new_cases, total_deaths, population
from PortfolioProjects..CovidDeaths
Where continent is not null
order by 1,2


-- Looking at Total Cases vs Total Deaths
-- Shows the likelihood of dieing if you contract covid in your country
Select Location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
from PortfolioProjects..CovidDeaths
where location like '%Nigeria%'
and continent is not null
order by 1,2


--Looking at the Total Cases vs Population
--Shows what Percentage of population got Covid

Select Location, date, population, total_cases, (total_cases/population)*100 as InfectedPercentage
From PortfolioProjects..CovidDeaths
Where continent is not null
--Where location like '%Nigeria%'
order by 1,2


--Looking at Countries with Highest Infection Rate Compared to Population

Select Location, population, MAX(total_cases) as HighestInfectionCount, MAX((total_cases/population))*100 as InfectedPercentage
From PortfolioProjects..CovidDeaths
--Where location like '%Nigeria%'
Where continent is not null
Group by Location, Population
order by InfectedPercentage desc


--Looking at Countries with Highest Deaths Count per Population
Select Location, MAX(total_deaths) as TotalDeathCount
From PortfolioProjects..CovidDeaths
--Where location like '%Nigeria%'
Where continent is not null
Group by Location
order by TotalDeathCount desc


--LET'S BREAK THINGS DOWN BY CONTINENT

Select location, continent, MAX(total_deaths) as TotalDeathCount
From PortfolioProjects..CovidDeaths
--Where location like '%Nigeria%'
Where continent is not null
Group by continent
order by TotalDeathCount desc


--Showing continents with the highest death count


Select location, continent, MAX(total_deaths) as TotalDeathCount
From PortfolioProjects..CovidDeaths
--Where location like '%Nigeria%'
Where continent is not null
Group by continent
order by TotalDeathCount desc



--GLOBAL NUMBERS


--Daily Death Percentage Globally
Select date, SUM(new_cases) as total_cases, SUM(new_deaths) as total_deaths, SUM(new_deaths)/SUM(new_cases)*100 as DeathPercentage
From PortfolioProjects..CovidDeaths
--Where location like '%Nigeria%'
Where continent is not null
Group by date
order by 1,2


--Total Death Percentage Globally
Select SUM(new_cases) as total_cases, SUM(new_deaths) as total_deaths, SUM(new_deaths)/SUM(new_cases)*100 as DeathPercentage
From PortfolioProjects..CovidDeaths
--Where location like '%Nigeria%'
Where continent is not null
--Group by date
order by 1,2


--Looking at Total Population vs Vaccinations

Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(Cast(vac.new_vaccinations as int)) OVER (Partition by dea.Location Order by dea.location, dea.date) as RollingPeopleVaccinated
From PortfolioProjects..CovidDeaths dea
Join PortfolioProjects..CovidVaccinations vac
     On dea.location = vac.location
     and dea.date = vac.date
     Where dea.continent is not null
     Order by 2,3


     --To Look at The Total Population vs Vaccinations
     -- We Use a CTE or a Temp Table Because We Can't Use The RPVcolumn  Because it Was a Column Just Created
     
     
     --Using CTE

     With PopvsVac (Continent, Location, Date, Population, New_Vaccinations, RollingPeopleVaccinated)
     as 
     (
     Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(Cast(vac.new_vaccinations as int)) OVER (Partition by dea.Location Order by dea.location, dea.date) as RollingPeopleVaccinated
From PortfolioProjects..CovidDeaths dea
Join PortfolioProjects..CovidVaccinations vac
     On dea.location = vac.location
     and dea.date = vac.date
     Where dea.continent is not null
     --Order by 2,3
     )
     Select *, (RollingPeopleVaccinated/Population)
     From PopvsVac



     --TEMP TABLE
DROP Table if exists #PercentPopulationVaccinated
Create Table #PercentPopulationVaccinated
 (
 Continent nvarchar(255),
 Location nvarchar(255),
 Date datetime, 
 Population numeric,
 New_vaccinations numeric,
 RollingPeopleVaccinated numeric    
 )

Insert into #PercentPopulationVaccinated
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(Cast(vac.new_vaccinations as int)) OVER (Partition by dea.Location Order by dea.location, dea.date) as RollingPeopleVaccinated
From PortfolioProjects..CovidDeaths dea
Join PortfolioProjects..CovidVaccinations vac
     On dea.location = vac.location
     and dea.date = vac.date
     --Where dea.continent is not null
     --Order by 2,3

     Select *, (RollingPeopleVaccinated/Population)*100
     From #PercentPopulationVaccinated


     --Creating View to Store Data for Later Visualizations
     
     Create view PercentPopulationVaccinated as
     Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(Cast(vac.new_vaccinations as int)) OVER (Partition by dea.Location Order by dea.location, dea.date) as RollingPeopleVaccinated
From PortfolioProjects..CovidDeaths dea
Join PortfolioProjects..CovidVaccinations vac
     On dea.location = vac.location
     and dea.date = vac.date
     Where dea.continent is not null
     --Order by 2,3

     Select *
     From PercentPopulationVaccinated


     --View for Total Death Percentage Globally
Create view GlobalDeathPercentage as
Select SUM(new_cases) as total_cases, SUM(new_deaths) as total_deaths, SUM(new_deaths)/SUM(new_cases)*100 as DeathPercentage
From PortfolioProjects..CovidDeaths
--Where location like '%Nigeria%'
Where continent is not null
--Group by date
--order by 1,2

Select *
 From GlobalDeathPercentage