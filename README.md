# Life on Land - SQL Database Project

![Project Banner](https://img.shields.io/badge/Life%20on%20Land-SQL%20Database-brightgreen)
![Status](https://img.shields.io/badge/Status-Active-brightblue)
![License](https://img.shields.io/badge/License-MIT-yellow)

## 🌍 Project Overview

**Life on Land** is a comprehensive SQL database project designed to monitor deforestation and land degradation, supporting sustainable land management practices. This database initiative tracks critical aspects of terrestrial ecosystems, specifically focusing on forests in Myanmar.

The project provides valuable insights into biodiversity and forest ecosystem changes, enabling data-driven decisions for conservation and sustainable resource management.

## 🎯 Project Objectives

| Objective | Description |
|-----------|-------------|
| **Forest Monitoring** | Track deforestation and reforestation trends annually (2022-2024) |
| **Carbon Accounting** | Calculate carbon sequestration rates and CO2 balance by forest type |
| **Biodiversity Tracking** | Monitor species populations and identify hotspots |
| **Climate Metrics** | Record temperature, precipitation, and drought severity data |
| **Sustainable Management** | Support evidence-based land use decisions |

## 📊 Database Schema

The project includes **6 main tables** with automated calculations:

### Tables

| Table | Key Features |
|-------|-------------|
| `forests` | Forest region metadata (name, type, area, location, coordinates) |
| `forest_cover_change` | Annual deforestation/reforestation tracking with percentage calculations |
| `carbon_sequestration` | Carbon stored vs CO2 emitted, net CO2 balance, sequestration rates |
| `biodiversity_hotspots` | Species populations, growth rates, conservation status, hotspot designation |
| `climate_metrics` | Temperature, precipitation, drought severity by location and year |
| `user_logins` | System access tracking and usage statistics |

### Generated Columns (Automatic Calculations)

- `net_change_hectares` - Reforested minus deforested area
- `carbon_sequestration_rate_tonnes_hectare` - Carbon per unit area
- `net_co2_balance_tonnes` - CO2 emitted minus carbon sequestered (converted)
- `percentage_increase` - Species population growth percentage
- `drought_severity` - Classified severity level

### Views

- `vw_forest_cover_summary` - Forest change analytics by year
- `vw_carbon_sequestration_summary` - Carbon metrics by forest type
- `vw_biodiversity_growth` - Designated hotspot species growth
- `vw_climate_summary` - Climate data by location

## 🌐 Live Website

Open `index.html` locally to view the project website and interactive sample-data explorer. No database or backend is needed for the frontend.

## 🚀 Quick Start

### Prerequisites
- MySQL 8.0+ (review schema before import)
- SQL client (MySQL Workbench, DBeaver, pgAdmin, etc.)

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/San-Yamin/Life-on-Land.git

# 2. Navigate to project directory
cd Life-on-Land

# 3. Import the schema into your database
mysql -u username -p < life_on_land_schema.sql

```

### Sample Queries

**Forest Cover Change by Year:**
```sql
SELECT year, 
       SUM(deforested_hectares) AS total_deforested,
       SUM(reforested_hectares) AS total_reforested,
       SUM(net_change_hectares) AS net_change
FROM forest_cover_change
GROUP BY year
ORDER BY year;
```

**Carbon Sequestration by Forest Type:**
```sql
SELECT f.forest_type, cs.year,
       SUM(total_carbon_sequestered_tonnes) AS total_carbon,
       SUM(total_co2_emitted_tonnes) AS total_co2,
       SUM(net_co2_balance_tonnes) AS net_balance
FROM carbon_sequestration cs
JOIN forests f ON cs.forest_id = f.forest_id
GROUP BY f.forest_type, cs.year
ORDER BY f.forest_type, cs.year;
```

**Biodiversity Species Growth:**
```sql
SELECT species_name, population_count, percentage_increase, conservation_status
FROM biodiversity_hotspots
WHERE percentage_increase > 10
ORDER BY percentage_increase DESC;
```

## 🛠️ Technology Stack

- **Database**: MySQL 8.0+ (schema requires validation before import)
- **SQL Features**: 
  - Generated columns (automatic calculations)
  - Stored functions (3 new: check_deforestation_alert, calculate_carbon_credits, biodiversity_health_index)
  - Stored procedure (generate_annual_report)
  - Views for ready-to-use analytics
- **Version Control**: Git + GitHub
- **Data Sources**: Myanmar Forest Department, World Rainforest

## 📁 Project Structure

```
/Life-on-Land/
│
├── life_on_land_schema.sql    # Main database schema
├── README.md                  # This documentation
├── index.html                 # Project website
└── .git/                      # Git repository
```

## 🌟 Features Summary

✅ **6 Database Tables** covering all project requirements  
✅ **Automated Calculations** via generated columns  
✅ **4 Ready-to-Use Views** for instant analytics  
✅ **Sample Data** included for 5 Myanmar forest regions  
✅ **2022-2024 Time Series** for trend analysis  
✅ **Full Query Examples** for immediate use  
✅ **GitHub Repository** for version control and collaboration  

## 🆕 New Functions & Procedures

### 1. `check_deforestation_alert(forest_id, year)`
- **Purpose**: Checks if deforestation exceeds thresholds for a given forest and year
- **Returns**: `'HIGH'` if > 2%, `'MODERATE'` if > 1%, `'LOW'` otherwise, or `'NO DATA'`
- **Usage**: `SELECT check_deforestation_alert(1, 2024);`
- **Example**: `SELECT forest_name, check_deforestation_alert(forest_id, 2024) AS alert FROM forests;`

### 2. `calculate_carbon_credits(forest_id, year)`
- **Purpose**: Calculates potential carbon credits based on net positive carbon sequestration
- **Rate**: $5 per tonne of CO2 (configurable in function)
- **Returns**: Total credits in USD; `0.00` if negative balance
- **Usage**: `SELECT calculate_carbon_credits(2, 2024);`
- **Example**: `SELECT forest_name, calculate_carbon_credits(forest_id, 2024) AS credits FROM forests;`

### 3. `biodiversity_health_index(forest_id, year)`
- **Purpose**: Calculates a biodiversity health index (0-100) for a forest
- **Components**: 
  - 40%: Percentage of species with positive growth
  - 60%: Conservation status weighting (Critically Endangered=0, Least Concern=100)
- **Returns**: Decimal score between 0 and 100
- **Usage**: `SELECT biodiversity_health_index(3, 2023);`
- **Example**: `SELECT forest_name, biodiversity_health_index(forest_id, 2023) AS health_index FROM forests ORDER BY health_index DESC;`

### 4. `generate_annual_report(year)`
- **Purpose**: Generates a comprehensive annual report for all forests
- **Includes**: Forest cover change, carbon sequestration, biodiversity health, climate metrics, and overall health scorecard
- **Usage**: `CALL generate_annual_report(2024);`
- **Example**: `CALL generate_annual_report(2023);`

## 📞 Contact & Support

- **GitHub**: https://github.com/San-Yamin/Life-on-Land
- **Project**: Life on Land - Sustainable Land Management
- **Purpose**: Environmental monitoring and conservation support

## 🙏 Acknowledgments

- Myanmar Forest Department (forestdepartmentgov.mm)
- World Rainforest information
- Conservation monitoring best practices
- Sustainable Development Goal 15: Life on Land

## Website — redesigned frontend

Open `index.html` in your browser to explore the project. The responsive interface includes a photographic hero, year and region filters, forest-cover comparison charts, a regional data table, database architecture, and copyable setup/query examples.

The data explorer reads `assets/data.js`, a static extract of the sample INSERT records in `life_on_land_schema.sql`. It does not connect to a live database. Sample values are not independently verified environmental measurements; biodiversity records are available for 2023 only. The forest hero is an AI-generated illustrative landscape, not an identified location.

**Schema note:** the original SQL is preserved unchanged. Before importing, review the SQL dialect and existing schema issues (including the reference to `total_area_hectares` inside a generated column in `carbon_sequestration`, the `source_observation` insert column missing from that table, and stored-function declaration syntax). Database installation and execution were not part of the frontend redesign.

