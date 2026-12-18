# Proposal (Milestone 1)

## Three problem statements

**Descriptive (what happened?)**
A Fresno high school athletic director needs to understand historical air quality trends to make informed decisions about outdoor athletic activities. Using daily data from Fresno County between 2020 and 2024, the analysis will examine how AQI and the percentage of unhealthy days (AQI above 100) vary by season, month, temperature, and wind conditions. Identifying these patterns will help the athletic director anticipate periods of poor air quality and plan athletic schedules accordingly.

**Predictive (what could happen?)**
On the morning of a scheduled outdoor athletic event, the athletic director needs to predict air quality using the previous day's AQI and the current day's weather forecast. A regression model will predict the day's numerical AQI, while a classification model will predict whether the AQI will exceed 100. These predictions will help the athletic director protect athletes' health while avoiding unnecessary cancellations and disruptions.

**Prescriptive (what should be done?)**
Based on the predicted AQI, the athletic director must decide whether to hold, delay, move indoors, or cancel each scheduled outdoor athletic event. The objective is to minimize the number of hours athletes spend exercising outdoors in unhealthy air while meeting minimum weekly practice requirements, complying with the San Joaquin Valley Air District's air quality guidelines, and accounting for available indoor gym space.

Final version, written 12/17/2026.

| Part | Descriptive | Predictive | Prescriptive |
|---|---|---|---|
| Decision-maker | Athletic director | Athletic director | Athletic director |
| Decision or need | When practices are at risk | Hold, delay, move or cancel today's event | Which events to hold, delay, move indoors or cancel |
| Outcome measure | Daily AQI (points); unhealthy-day share (%) | The day's AQI (points); unhealthy yes/no | Outdoor hours in unhealthy air |
| Scope | One row = one day, Fresno County, 2020-2024 | Same; prediction made the morning of the event | One season of practices |
| Value | Plan the season around risky months | A warning the AD can trust before the event | Protect athletes without losing practice time |

## Data sources (links opened)

| Source | Publisher | Link | Row = | Notes |
|---|---|---|---|---|
| Daily AQI by County, 2020-2024 | U.S. EPA, AirData / Air Quality System | https://aqs.epa.gov/aqsweb/airdata/download_files.html | county-day | Filtered to Fresno County |
| GHCN-Daily, station USW00093193 (Fresno Yosemite Intl) | NOAA NCEI | https://www.ncei.noaa.gov/data/global-historical-climatology-network-daily/access/USW00093193.csv | station-day | High/low temp, rain, wind, humidity |

## Viability scorecard

| Criterion | Score | Evidence |
|---|---|---|
| Access | pass | Both files download free with no sign-in (01_download.R) |
| License | pass | Both are U.S. government data, free to use with citation (see data_provenance.md) |
| Relevance | pass | Contains AQI (both targets) plus weather drivers |
| Granularity | pass | One row per day |
| Size | pass | See data_provenance_files.md and the processed row count (1,827 days) |
| Variable mix | pass | Numeric: AQI, yesterday's AQI, high/low temp, rain, wind, humidity. Categorical: season, AQI category, defining pollutant, wind band. Two-category: unhealthy |
| Correlation | pass | See output/tables/eda_19_strong_pairs.csv (yesterday's AQI vs AQI and vs unhealthy) |
| Documentation | pass | EPA AirData file descriptions; NOAA GHCN-Daily readme |
| Provenance | pass | Original publishers (EPA AQS monitors; NOAA weather station) |
| Privacy and ethics | pass | No personal data |
| Room to grow | concern | The prescriptive lever (practice schedule, gym slots) is not in the data. It would need the school's practice calendar |
