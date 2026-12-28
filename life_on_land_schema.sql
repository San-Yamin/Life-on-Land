-- Life on Land SQL Database Project
-- Monitor deforestation and land degradation for sustainable land management
-- Based on previous version reference from presentation slides

-- ============================================
-- DATABASE CREATION
-- ============================================
CREATE DATABASE IF NOT EXISTS life_on_land;
USE life_on_land;

-- ============================================
-- TABLE: forests
-- ============================================
-- Stores information about forest regions in Myanmar
-- ============================================
CREATE TABLE forests (
    forest_id INT PRIMARY KEY AUTO_INCREMENT,
    forest_name VARCHAR(100) NOT NULL,
    forest_type VARCHAR(50), -- e.g., ' mangrove', 'deciduous', 'evergreen', 'mixed'
    total_area_hectares DECIMAL(10, 2) NOT NULL,
    location VARCHAR(100), -- region/state in Myanmar
    coordinates VARCHAR(100),
    established_year YEAR,
    source_url VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ============================================
-- TABLE: forest_cover_change
-- ============================================
-- Tracks deforestation and reforestation annually (2022-2024)
-- ============================================
CREATE TABLE forest_cover_change (
    change_id INT PRIMARY KEY AUTO_INCREMENT,
    forest_id INT NOT NULL,
    year YEAR NOT NULL,
    deforested_hectares DECIMAL(10, 2) DEFAULT 0,
    reforested_hectares DECIMAL(10, 2) DEFAULT 0,
    total_forest_area_hectares DECIMAL(10, 2) NOT NULL,
    deforestation_percentage DECIMAL(5, 2) DEFAULT 0,
    reforestation_percentage DECIMAL(5, 2) DEFAULT 0,
    net_change_hectares DECIMAL(10, 2) GENERATED ALWAYS AS (reforested_hectares - deforested_hectares) STORED,
    source_observation VARCHAR(100),
    recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (forest_id) REFERENCES forests(forest_id),
    UNIQUE KEY unique_forest_year (forest_id, year)
);

-- ============================================
-- TABLE: carbon_sequestration
-- ============================================
-- Calculates carbon sequestered by forest type and CO2 balance
-- ============================================
CREATE TABLE carbon_sequestration (
    sequestration_id INT PRIMARY KEY AUTO_INCREMENT,
    forest_id INT NOT NULL,
    year YEAR NOT NULL,
    total_carbon_sequestered_tonnes DECIMAL(12, 2) NOT NULL,
    total_co2_emitted_tonnes DECIMAL(12, 2) NOT NULL,
    net_co2_balance_tonnes DECIMAL(12, 2) GENERATED ALWAYS AS (total_co2_emitted_tonnes - total_carbon_sequestered_tonnes * 3.667) STORED, -- Convert carbon to CO2 equivalent
    carbon_sequestration_rate_tonnes_hectare DECIMAL(10, 2) GENERATED ALWAYS AS (total_carbon_sequestered_tonnes / total_area_hectares) STORED,
    calculated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (forest_id) REFERENCES forests(forest_id),
    UNIQUE KEY unique_forest_year_type (forest_id, year)
);

-- ============================================
-- TABLE: biodiversity_hotspots
-- ============================================
-- Monitors species diversity and growth rates in hotspot areas
-- ============================================
CREATE TABLE biodiversity_hotspots (
    hotspot_id INT PRIMARY KEY AUTO_INCREMENT,
    forest_id INT NOT NULL,
    species_name VARCHAR(100) NOT NULL,
    habitat_type VARCHAR(50), -- e.g., 'canopy', 'understory', 'floor'
    population_count INT NOT NULL,
    population_last_year INT,
    percentage_increase DECIMAL(5, 2) GENERATED ALWAYS AS ((population_count - IFNULL(population_last_year, population_count)) / IFNULL(population_last_year, 1) * 100) STORED,
    growth_rate_annual DECIMAL(5, 2), -- Annual growth rate percentage
    conservation_status VARCHAR(20), -- 'Critically Endangered', 'Endangered', 'Vulnerable', 'Near Threatened', 'Least Concern'
    hotspot_designation BOOLEAN DEFAULT FALSE, -- Whether this is a designated hotspot
    recorded_year YEAR,
    FOREIGN KEY (forest_id) REFERENCES forests(forest_id),
    UNIQUE KEY unique_species_forest_year (forest_id, species_name, recorded_year)
);

-- ============================================
-- TABLE: climate_metrics
-- ============================================
-- Records climate data by location and year
-- ============================================
CREATE TABLE climate_metrics (
    metric_id INT PRIMARY KEY AUTO_INCREMENT,
    forest_id INT NOT NULL,
    year YEAR NOT NULL,
    average_temperature_celsius DECIMAL(5, 2) NOT NULL,
    total_precipitation_mm DECIMAL(10, 2) NOT NULL,
    temperature_range_celsius DECIMAL(5, 2) GENERATED ALWAYS AS (average_temperature_celsius * 0.5) STORED, -- Estimated range
    drought_severity VARCHAR(20), -- 'None', 'Mild', 'Moderate', 'Severe', 'Extreme'
    recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (forest_id) REFERENCES forests(forest_id),
    UNIQUE KEY unique_forest_year_climate (forest_id, year)
);

-- ============================================
-- TABLE: user_logins
-- ============================================
-- Tracks user access for the monitoring system
-- ============================================
CREATE TABLE user_logins (
    login_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL,
    login_year YEAR NOT NULL,
    login_count INT DEFAULT 1,
    last_login_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_username_year (username, login_year)
);

-- ============================================
-- INDEXES FOR PERFORMANCE
-- ============================================
CREATE INDEX idx_forest_name ON forests(forest_name);
CREATE INDEX idx_forest_type ON forests(forest_type);
CREATE INDEX idx_location ON forests(location);
CREATE INDEX idx_year ON forest_cover_change(year);
CREATE INDEX idx_forest_id_change ON forest_cover_change(forest_id);
CREATE INDEX idx_year_carbon ON carbon_sequestration(year);
CREATE INDEX idx_forest_id_carbon ON carbon_sequestration(forest_id);
CREATE INDEX idx_species_year ON biodiversity_hotspots(recorded_year);
CREATE INDEX idx_forest_id_biodiv ON biodiversity_hotspots(forest_id);
CREATE INDEX idx_year_climate ON climate_metrics(year);
CREATE INDEX idx_forest_id_climate ON climate_metrics(forest_id);
CREATE INDEX idx_username_year ON user_logins(login_year, username);

-- ============================================
-- STORED FUNCTIONS
-- ============================================

-- --------------------------------------------
-- Function: check_deforestation_alert
-- --------------------------------------------
-- Description: Checks if deforestation exceeds a threshold for a given forest and year
-- Returns: 'HIGH' if deforestation > 2% of total area, 'MODERATE' if > 1%, 'LOW' otherwise
-- --------------------------------------------
DELIMITER //
CREATE FUNCTION check_deforestation_alert(forest_id_param INT, year_param YEAR)
RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
    DECLARE alert_status VARCHAR(20);
    DEFOREST_THRESHOLD_HIGH DECIMAL(5, 2) := 2.0;
    DEFOREST_THRESHOLD_MODERATE DECIMAL(5, 2) := 1.0;
    
    SELECT deforestation_percentage INTO alert_status
    FROM forest_cover_change
    WHERE forest_id = forest_id_param AND year = year_param;
    
    IF alert_status IS NULL THEN
        RETURN 'NO DATA';
    END IF;
    
    IF alert_status > DEFOREST_THRESHOLD_HIGH THEN
        RETURN 'HIGH';
    ELSEIF alert_status > DEFOREST_THRESHOLD_MODERATE THEN
        RETURN 'MODERATE';
    ELSE
        RETURN 'LOW';
    END IF;
END //
DELIMITER ;

-- --------------------------------------------
-- Function: calculate_carbon_credits
-- --------------------------------------------
-- Description: Calculates potential carbon credits based on net positive carbon sequestration
-- Carbon price: $5 per tonne of CO2 (configurable)
-- Returns: total carbon credits in USD
-- --------------------------------------------
DELIMITER //
CREATE FUNCTION calculate_carbon_credits(forest_id_param INT, year_param YEAR)
RETURNS DECIMAL(12, 2)
DETERMINISTIC
BEGIN
    DECLARE credits_usd DECIMAL(12, 2);
    DECLARE net_balance DECIMAL(12, 2);
    
    SELECT net_co2_balance_tonnes INTO net_balance
    FROM carbon_sequestration
    WHERE forest_id = forest_id_param AND year = year_param;
    
    IF net_balance > 0 THEN
        -- Positive balance: sequestration > emissions
        -- At $5 per tonne CO2 credits
        SET credits_usd = net_balance * 5.00;
    ELSE
        -- Negative balance: no credits, maybe debt
        SET credits_usd = 0.00;
    END IF;
    
    RETURN credits_usd;
END //
DELIMITER ;

-- --------------------------------------------
-- Function: biodiversity_health_index
-- --------------------------------------------
-- Description: Calculates a biodiversity health index (0-100) for a forest based on:
-- - Number of species with positive growth
-- - Conservation status weighting (Critically Endangered = 0, Least Concern = 100)
-- - Population stability (current vs last year)
-- Returns: Health index score
-- --------------------------------------------
DELIMITER //
CREATE FUNCTION biodiversity_health_index(forest_id_param INT, year_param YEAR)
RETURNS DECIMAL(5, 2)
DETERMINISTIC
BEGIN
    DECLARE health_index DECIMAL(5, 2) DEFAULT 0;
    DECLARE total_species INT DEFAULT 0;
    DECLARE positive_growth INT DEFAULT 0;
    DECLARE weighted_sum DECIMAL(5, 2) DEFAULT 0;
    DECLARE conservation_weight DECIMAL(3, 2) DEFAULT 0;
    
    -- Get species data for this forest and year
    SELECT COUNT(*) INTO total_species
    FROM biodiversity_hotspots
    WHERE forest_id = forest_id_param AND recorded_year = year_param;
    
    IF total_species = 0 THEN
        RETURN 0;
    END IF;
    
    -- Calculate metrics
    SELECT COUNT(*), 
           SUM(CASE WHEN percentage_increase > 0 THEN 1 ELSE 0 END),
           SUM(CASE WHEN percentage_increase > 10 THEN 1 ELSE 0 END)
    INTO total_species, positive_growth, weighted_sum
    FROM biodiversity_hotspots
    WHERE forest_id = forest_id_param AND recorded_year = year_param;
    
    -- Conservation status weighting
    -- Critically Endangered = 0, Endangered = 25, Vulnerable = 50, Near Threatened = 75, Least Concern = 100
    SELECT AVG(
        CASE conservation_status
            WHEN 'Critically Endangered' THEN 0
            WHEN 'Endangered' THEN 25
            WHEN 'Vulnerable' THEN 50
            WHEN 'Near Threatened' THEN 75
            WHEN 'Least Concern' THEN 100
            ELSE 50
        END
    ) INTO conservation_weight
    FROM biodiversity_hotspots
    WHERE forest_id = forest_id_param AND recorded_year = year_param;
    
    -- Calculate composite index (40% growth + 60% conservation status)
    SET health_index = (weighted_sum / total_species * 40) + (conservation_weight * 0.6);
    
    RETURN health_index;
END //
DELIMITER ;

-- ============================================
-- SAMPLE DATA INSERTIONS
-- ==========================================--

-- Sample forests in Myanmar
INSERT INTO forests (forest_name, forest_type, total_area_hectares, location, coordinates, established_year, source_url) VALUES
('Bago Yoma Forests', 'deciduous', 12500.50, 'Bago Region', '17.5000, 96.5000', 1985, 'forestdepartmentgov.mm'),
('Irrawaddy Delta Mangroves', 'mangrove', 8900.25, 'Ayeyarwady Region', '16.5000, 94.5000', 2001, 'forestdepartmentgov.mm'),
('Northern Hills Evergreen', 'evergreen', 21000.00, 'Kachin State', '26.0000, 97.5000', 1998, 'forestdepartmentgov.mm'),
('Delta Mixed Forests', 'mixed', 15600.75, 'Yangon Region', '16.8000, 96.2000', 2005, 'worldrainforest.com'),
('Shan State Pine Forests', 'coniferous', 18300.25, 'Shan State', '20.5000, 97.5000', 1992, 'forestdepartmentgov.mm');

-- Sample forest cover change (2022-2024)
INSERT INTO forest_cover_change (forest_id, year, deforested_hectares, reforested_hectares, total_forest_area_hectares, deforestation_percentage, reforestation_percentage, source_observation) VALUES
(1, 2022, 125.50, 45.20, 12500.50, 1.00, 0.36, 'satellite imagery'),
(1, 2023, 118.30, 52.10, 12434.70, 0.95, 0.42, 'satellite imagery'),
(1, 2024, 135.70, 60.80, 12351.10, 1.10, 0.49, 'satellite imagery'),
(2, 2022, 89.20, 25.10, 8900.25, 1.00, 0.28, 'satellite imagery'),
(2, 2023, 78.60, 32.40, 8854.05, 0.89, 0.37, 'satellite imagery'),
(2, 2024, 92.80, 38.70, 8800.95, 1.05, 0.44, 'satellite imagery'),
(3, 2022, 210.50, 75.30, 21000.00, 1.00, 0.36, 'satellite imagery'),
(3, 2023, 198.20, 82.60, 20911.80, 0.94, 0.39, 'satellite imagery'),
(3, 2024, 225.80, 91.20, 20877.60, 1.08, 0.44, 'satellite imagery'),
(4, 2022, 156.30, 42.80, 15600.75, 1.00, 0.27, 'satellite imagery'),
(4, 2023, 142.70, 48.50, 15510.55, 0.92, 0.31, 'satellite imagery'),
(4, 2024, 168.90, 55.20, 15457.85, 1.09, 0.36, 'satellite imagery'),
(5, 2022, 189.20, 55.60, 18300.25, 1.03, 0.30, 'satellite imagery'),
(5, 2023, 175.40, 62.30, 18193.15, 0.96, 0.34, 'satellite imagery'),
(5, 2024, 198.70, 70.10, 18081.75, 1.10, 0.39, 'satellite imagery');

-- Sample carbon sequestration data
INSERT INTO carbon_sequestration (forest_id, year, total_carbon_sequestered_tonnes, total_co2_emitted_tonnes, source_observation) VALUES
(1, 2022, 85200.50, 21500.30, 'forest inventory'),
(1, 2023, 83800.20, 21100.10, 'forest inventory'),
(1, 2024, 82500.10, 20800.40, 'forest inventory'),
(2, 2022, 42500.75, 11200.50, 'mangrove assessment'),
(2, 2023, 43200.50, 11050.20, 'mangrove assessment'),
(2, 2024, 44100.25, 10900.80, 'mangrove assessment'),
(3, 2022, 112500.80, 28900.60, 'ecological survey'),
(3, 2023, 111800.30, 28500.40, 'ecological survey'),
(3, 2024, 110200.60, 28100.20, 'ecological survey'),
(4, 2022, 67800.45, 17800.30, 'forest inventory'),
(4, 2023, 66500.10, 17500.70, 'forest inventory'),
(4, 2024, 65200.80, 17200.40, 'forest inventory'),
(5, 2022, 78900.60, 20100.50, 'ecological survey'),
(5, 2023, 77500.30, 19800.20, 'ecological survey'),
(5, 2024, 76100.90, 19500.10, 'ecological survey');

-- Sample biodiversity hotspots data
INSERT INTO biodiversity_hotspots (forest_id, species_name, habitat_type, population_count, population_last_year, conservation_status, hotspot_designation, recorded_year) VALUES
(1, 'Asian Elephant', 'canopy', 45, 42, 'Endangered', TRUE, 2023),
(1, 'Sun Bear', 'understory', 38, 35, 'Vulnerable', FALSE, 2023),
(1, 'Great Hornbill', 'canopy', 125, 118, 'Near Threatened', FALSE, 2023),
(2, 'Irrawaddy Dolphin', 'mangrove', 62, 58, 'Critically Endangered', TRUE, 2023),
(2, 'Fishing Cat', 'understory', 24, 22, 'Endangered', FALSE, 2023),
(3, 'Tiger', 'canopy', 18, 15, 'Endangered', TRUE, 2023),
(3, 'Leopard', 'understory', 32, 28, 'Vulnerable', FALSE, 2023),
(3, 'Gaur', 'forest floor', 56, 50, 'Vulnerable', FALSE, 2023),
(4, 'Asian Elephant', 'canopy', 52, 48, 'Endangered', TRUE, 2023),
(4, 'Sun Bear', 'understory', 41, 38, 'Vulnerable', FALSE, 2023),
(5, 'Pygmy Slow Loris', 'canopy', 89, 85, 'Endangered', TRUE, 2023);

-- Sample climate metrics data
INSERT INTO climate_metrics (forest_id, year, average_temperature_celsius, total_precipitation_mm, drought_severity) VALUES
(1, 2022, 24.5, 1850.5, 'Moderate'),
(1, 2023, 25.1, 1780.2, 'Moderate'),
(1, 2024, 25.8, 1720.8, 'Moderate'),
(2, 2022, 26.8, 2100.3, 'None'),
(2, 2023, 27.2, 2050.7, 'None'),
(2, 2024, 27.8, 2010.5, 'None'),
(3, 2022, 22.1, 2500.8, 'Mild'),
(3, 2023, 22.5, 2480.3, 'Mild'),
(3, 2024, 23.0, 2450.1, 'Mild'),
(4, 2022, 25.3, 1950.2, 'Moderate'),
(4, 2023, 25.7, 1920.5, 'Moderate'),
(4, 2024, 26.1, 1890.3, 'Moderate'),
(5, 2022, 23.8, 2300.6, 'Mild'),
(5, 2023, 24.2, 2275.3, 'Mild'),
(5, 2024, 24.7, 2250.8, 'Mild');

-- Sample user logins
INSERT INTO user_logins (username, login_year, login_count) VALUES
('admin', 2024, 156),
('ranger1', 2024, 89),
('researcher1', 2024, 45),
('admin', 2023, 142),
('ranger1', 2023, 78),
('researcher1', 2023, 41),
('admin', 2022, 128),
('ranger1', 2022, 72),
('researcher1', 2022, 38);

-- ============================================
-- VIEWS FOR CALCULATIONS
-- ==========================================--

-- View: Forest Cover Change Summary
CREATE VIEW vw_forest_cover_summary AS
SELECT 
    f.forest_name,
    fc.year,
    fc.deforested_hectares,
    fc.reforested_hectares,
    fc.net_change_hectares,
    fc.deforestation_percentage,
    fc.reforestation_percentage
FROM forest_cover_change fc
JOIN forests f ON fc.forest_id = f.forest_id;

-- View: Carbon Sequestration Summary
CREATE VIEW vw_carbon_sequestration_summary AS
SELECT 
    f.forest_name,
    cs.year,
    cs.total_carbon_sequestered_tonnes,
    cs.total_co2_emitted_tonnes,
    cs.net_co2_balance_tonnes,
    cs.carbon_sequestration_rate_tonnes_hectare
FROM carbon_sequestration cs
JOIN forests f ON cs.forest_id = f.forest_id;

-- View: Biodiversity Hotspots Growth
CREATE VIEW vw_biodiversity_growth AS
SELECT 
    f.forest_name,
    bh.species_name,
    bh.population_count,
    bh.percentage_increase,
    bh.conservation_status,
    bh.hotspot_designation
FROM biodiversity_hotspots bh
JOIN forests f ON bh.forest_id = f.forest_id
WHERE bh.hotspot_designation = TRUE;

-- View: Climate Metrics Summary
CREATE VIEW vw_climate_summary AS
SELECT 
    f.forest_name,
    cm.year,
    cm.average_temperature_celsius,
    cm.total_precipitation_mm,
    cm.drought_severity
FROM climate_metrics cm
JOIN forests f ON cm.forest_id = f.forest_id;

-- ============================================
-- STORED PROCEDURE: generate_annual_report
-- ============================================
-- Description: Generates a comprehensive annual report for all forests
-- Parameters: p_year YEAR - The year to generate report for
-- Returns: Result set with summary statistics
-- --------------------------------------------
DELIMITER //
CREATE PROCEDURE generate_annual_report(IN p_year YEAR)
BEGIN
    -- ======================================
    -- 1. Forest Cover Change Summary
    -- ======================================
    SELECT 
        f.forest_name,
        fc.year,
        fc.deforested_hectares,
        fc.reforested_hectares,
        fc.net_change_hectares,
        fc.deforestation_percentage,
        check_deforestation_alert(f.forest_id, fc.year) AS alert_status
    FROM forest_cover_change fc
    JOIN forests f ON fc.forest_id = f.forest_id
    WHERE fc.year = p_year
    ORDER BY fc.deforestation_percentage DESC;

    -- ======================================
    -- 2. Carbon Sequestration Summary
    -- ======================================
    SELECT 
        f.forest_name,
        cs.year,
        cs.total_carbon_sequestered_tonnes,
        cs.total_co2_emitted_tonnes,
        cs.net_co2_balance_tonnes,
        calculate_carbon_credits(f.forest_id, cs.year) AS carbon_credits_usd,
        cs.carbon_sequestration_rate_tonnes_hectare
    FROM carbon_sequestration cs
    JOIN forests f ON cs.forest_id = f.forest_id
    WHERE cs.year = p_year
    ORDER BY cs.total_carbon_sequestered_tonnes DESC;

    -- ======================================
    -- 3. Biodiversity Health Summary
    -- ======================================
    SELECT 
        f.forest_name,
        bh.species_name,
        bh.population_count,
        bh.percentage_increase,
        bh.conservation_status,
        biodiversity_health_index(f.forest_id, bh.recorded_year) AS health_index
    FROM biodiversity_hotspots bh
    JOIN forests f ON bh.forest_id = f.forest_id
    WHERE bh.recorded_year = p_year
    ORDER BY biodiversity_health_index DESC;

    -- ======================================
    -- 4. Climate Metrics Summary
    -- ======================================
    SELECT 
        f.forest_name,
        cm.year,
        cm.average_temperature_celsius,
        cm.total_precipitation_mm,
        cm.drought_severity
    FROM climate_metrics cm
    JOIN forests f ON cm.forest_id = f.forest_id
    WHERE cm.year = p_year
    ORDER BY cm.average_temperature_celsius DESC;

    -- ======================================
    -- 5. Overall Forest Health Score
    -- ======================================
    SELECT 
        f.forest_name,
        biodiversity_health_index(f.forest_id, p_year) AS overall_health_index,
        check_deforestation_alert(f.forest_id, p_year) AS deforestation_alert,
        calculate_carbon_credits(f.forest_id, p_year) AS carbon_credits
    FROM forests f
    ORDER BY overall_health_index DESC;
END //
DELIMITER ;

-- 2. Carbon sequestration by forest type
SELECT 
    f.forest_type,
    cs.year,
    SUM(cs.total_carbon_sequestered_tonnes) AS total_carbon_sequestered,
    SUM(cs.total_co2_emitted_tonnes) AS total_co2_emitted,
    SUM(cs.net_co2_balance_tonnes) AS net_co2_balance
FROM carbon_sequestration cs
JOIN forests f ON cs.forest_id = f.forest_id
GROUP BY f.forest_type, cs.year
ORDER BY f.forest_type, cs.year;

-- 3. Biodiversity species growth rate
SELECT 
    species_name,
    forest_id,
    recorded_year,
    population_count,
    percentage_increase,
    conservation_status
FROM biodiversity_hotspots
WHERE percentage_increase > 10
ORDER BY percentage_increase DESC;

-- 4. Average temperature and precipitation by location
SELECT 
    f.location,
    cm.year,
    AVG(cm.average_temperature_celsius) AS avg_temp,
    AVG(cm.total_precipitation_mm) AS avg_precipitation
FROM climate_metrics cm
JOIN forests f ON cm.forest_id = f.forest_id
GROUP BY f.location, cm.year
ORDER BY f.location, cm.year;

-- ============================================
-- DEMONSTRATION OF NEW FUNCTIONS
-- ==========================================--

-- 1. Check deforestation alert for each forest in 2024
SELECT 
    f.forest_name,
    check_deforestation_alert(f.forest_id, 2024) AS alert_status_2024,
    check_deforestation_alert(f.forest_id, 2023) AS alert_status_2023,
    check_deforestation_alert(f.forest_id, 2022) AS alert_status_2022
FROM forests f
ORDER BY f.forest_id;

-- 2. Calculate carbon credits for each forest in 2024
SELECT 
    f.forest_name,
    calculate_carbon_credits(f.forest_id, 2024) AS carbon_credits_2024,
    total_carbon_sequestered_tonnes,
    total_co2_emitted_tonnes,
    net_co2_balance_tonnes
FROM carbon_sequestration cs
JOIN forests f ON cs.forest_id = f.forest_id
WHERE cs.year = 2024
ORDER BY carbon_credits_2024 DESC;

-- 3. Biodiversity health index for each forest in 2023
SELECT 
    f.forest_name,
    biodiversity_health_index(f.forest_id, 2023) AS health_index_2023,
    conservation_status,
    percentage_increase
FROM biodiversity_hotspots bh
JOIN forests f ON bh.forest_id = f.forest_id
WHERE bh.recorded_year = 2023
ORDER BY health_index_2023 DESC;

-- 4. Generate complete annual report for 2024
CALL generate_annual_report(2024);

-- 5. Generate annual report for 2023
CALL generate_annual_report(2023);