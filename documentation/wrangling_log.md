# Wrangling log

Written by scripts/03_clean.R each time it runs. No rows were dropped; missing values were kept as NA.

| step | what | why | rows_before | rows_after | script | approved |
|---|---|---|---|---|---|---|
| 1 | Stacked the five EPA yearly files (2020-2024) | One table for the whole period | 1631727 | 1631727 | 03_clean.R | Approved by JD, 12/16/2026 |
| 2 | Kept rows for Fresno County, California | The decision-maker's location | 1631727 | 1827 | 03_clean.R | Approved by JD, 12/16/2026 |
| 3 | Kept 5 EPA columns and renamed them (date, aqi, aqi_category, defining_pollutant, sites_reporting) | Clear names; other columns (state/county codes, defining site) are constant or not needed | 1827 | 1827 | 03_clean.R | Approved by JD, 12/16/2026 |
| 4 | Kept NOAA rows dated 2020-01-01 to 2024-12-31 | Match the EPA period | 30291 | 1827 | 03_clean.R | Approved by JD, 12/16/2026 |
| 5 | Kept NOAA TMAX, TMIN, PRCP, AWND, RHAV and converted to deg F, inches, mph | Units an athletic director uses; GHCN-Daily stores tenths of metric units | 1827 | 1827 | 03_clean.R | Approved by JD, 12/16/2026 |
| 6 | Joined EPA and NOAA onto a complete calendar of days (left joins on date) | One row per day; days missing from a source stay in with NA | 1827 | 1827 | 03_clean.R | Approved by JD, 12/16/2026 |
| 7 | Created year, month, season, weekend, aqi_yesterday, unhealthy, rain_day, wind_band | Targets (unhealthy) and predictors known the morning of the event (aqi_yesterday) | 1827 | 1827 | 03_clean.R | Approved by JD, 12/16/2026 |
