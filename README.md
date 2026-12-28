# Life on Land - SQL Database Project

## Project Overview
A comprehensive SQL database project to monitor deforestation and land degradation, supporting sustainable land management practices. This project tracks key environmental metrics for forests in Myanmar.

## Project Objectives
- Monitor forest cover change (deforestation/reforestation) annually
- Calculate carbon sequestration rates by forest type
- Identify and track biodiversity hotspots
- Record climate metrics (temperature, precipitation, drought severity)
- Support data-driven sustainable land management decisions

## Database Features

### Tables
- **forests** - Forest region information and metadata
- **forest_cover_change** - Annual deforestation/reforestation tracking (2022-2024)
- **carbon_sequestration** - Carbon storage and CO2 balance calculations
- **biodiversity_hotspots** - Species population monitoring and growth rates
- **climate_metrics** - Temperature, precipitation, and drought data
- **user_logins** - System access tracking

### Calculations & Views
- Net forest area change per year
- CO2 emission vs sequestration balance
- Species population growth percentages
- Designated biodiversity hotspots
- Average temperature and precipitation by location

## Data Source
- Myanmar Forest Department (forestdepartmentgov.org)
- World Rainforest information
- Satellite imagery observations

## Setup

### Prerequisites
- MySQL or PostgreSQL database
- SQL client (MySQL Workbench, DBeaver, etc.)

### Installation
1. Clone the repository
2. Import `life_on_land_schema.sql` into your database
3. The schema includes sample data for demonstration

## License
This project is for educational and conservation monitoring purposes.