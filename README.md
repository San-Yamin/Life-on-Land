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

I've created a simple project website for your Life on Land database. You can view it at `index.html` or I can help you host it.

## 🚀 Quick Start

### Prerequisites
- MySQL 8.0+ or PostgreSQL 13+
- SQL client (MySQL Workbench, DBeaver, pgAdmin, etc.)

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/San-Yamin/Life-on-Land.git

# 2. Navigate to project directory
cd Life-on-Land

# 3. Import the schema into your database
mysql -u username -p life_on_land < life_on_land_schema.sql

# OR for PostgreSQL
psql -U username -d life_on_land -f life_on_land_schema.sql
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

- **Database**: MySQL / PostgreSQL
- **SQL**: Standard SQL with generated columns and views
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

## 📞 Contact & Support

- **GitHub**: https://github.com/San-Yamin/Life-on-Land
- **Project**: Life on Land - Sustainable Land Management
- **Purpose**: Environmental monitoring and conservation support

## 🙏 Acknowledgments

- Myanmar Forest Department (forestdepartmentgov.mm)
- World Rainforest information
- Conservation monitoring best practices
- Sustainable Development Goal 15: Life on Land