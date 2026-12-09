# Proposal (Milestone 1)

## Three problem statements

> **DRAFT by Claude, written from your Nov 18 decision. The course requires the final wording to be yours: rewrite all three in your own words, then run Prompt 1.4 on your version.**

**Descriptive (what happened?)**
A Fresno high school athletic director needs to see how daily air quality (AQI, in AQI points) and the share of unhealthy-air days (AQI above 100) varied by season, month, temperature and wind from 2020 to 2024, with one row per day in Fresno County. The aim is to learn when outdoor practices are most at risk.

**Predictive (what could happen?)**
Each evening before practice, the athletic director wants two estimates for tomorrow, made from today's AQI and tomorrow's weather forecast:
- **Regression problem:** tomorrow's AQI, in AQI points.
- **Classification problem:** whether tomorrow will be an unhealthy-air day (AQI above 100: yes or no).

**Prescriptive (what should be done?)**
Given those predictions, on which days should each team's practice move indoors or be rescheduled? The objective is to minimize athletes' hours of outdoor exercise in unhealthy air. The constraints are that each team still gets its required weekly practice hours, and that indoor time stays within the available gym slots.

| Part | Descriptive | Predictive | Prescriptive |
|---|---|---|---|
| Decision-maker | Athletic director | Athletic director | Athletic director |
| Decision or need | When practices are at risk | Move tomorrow's practice or not | Which days to move indoors or reschedule |
| Outcome measure | Daily AQI (points); unhealthy-day share (%) | Tomorrow's AQI (points); unhealthy yes/no | Outdoor hours in unhealthy air |
| Scope | One row = one day, Fresno County, 2020-2024 | Same; prediction made the evening before | One season of practices |
| Value | Plan the season around risky months | Decide in time to book the gym and notify teams | Protect athletes without losing practice time |

## Data sources (links opened)

| Source | Publisher | Link | Row = | Notes |
|---|---|---|---|---|
| Daily AQI by County, 2020-2024 | U.S. EPA, AirData / Air Quality System | https://aqs.epa.gov/aqsweb/airdata/download_files.html | county-day | Filtered to Fresno County |
| GHCN-Daily, station USW00093193 (Fresno Yosemite Intl) | NOAA NCEI | https://www.ncei.noaa.gov/data/global-historical-climatology-network-daily/access/USW00093193.csv | station-day | High/low temp, rain, wind, humidity |

## Viability scorecard

> JD: confirm each line yourself (open the pages, quote the license sentence). The evidence column is filled from the pipeline output.

| Criterion | Score | Evidence |
|---|---|---|
| Access | pass | Both files download free with no sign-in (01_download.R) |
| License | concern, JD to quote | EPA and NOAA data are U.S. government works. Quote the terms sentence from each page |
| Relevance | pass | Contains AQI (both targets) plus weather drivers |
| Granularity | pass | One row per day |
| Size | pass | See data_provenance_files.md and the processed row count (1,827 days) |
| Variable mix | pass | Numeric: AQI, yesterday's AQI, high/low temp, rain, wind, humidity. Categorical: season, AQI category, defining pollutant, wind band. Two-category: unhealthy |
| Correlation | pass | See output/tables/eda_19_strong_pairs.csv (yesterday's AQI vs AQI and vs unhealthy) |
| Documentation | pass | EPA AirData file descriptions; NOAA GHCN-Daily readme |
| Provenance | pass | Original publishers (EPA AQS monitors; NOAA weather station) |
| Privacy and ethics | pass | No personal data |
| Room to grow | concern | The prescriptive lever (practice schedule, gym slots) is not in the data. It would need the school's practice calendar |
