# Proposal (Milestone 1)

## Three problem statements

**Descriptive (what happened?)**
A Fresno high school athletic director has to decide whether to hold, delay, or cancel outdoor games and practices when the air is bad. Before making those calls, they need to see how daily air quality (AQI, in AQI points) and the share of unhealthy days (AQI above 100) changed by season, month, temperature and wind in Fresno County from 2020 to 2024, with one row per day. Knowing which parts of the year are riskiest lets them plan the season instead of reacting last minute.

**Predictive (what could happen?)**
On the morning of a game or practice, the athletic director wants two estimates for that day, using yesterday's AQI and today's weather forecast: the day's AQI in AQI points (regression problem), and whether the day will be unhealthy, AQI above 100, yes or no (classification problem). Cancelling when it wasn't needed takes away a fair experience from the athletes, like playing your rival, but not cancelling when you should have can get someone hurt and opens the school up to legal liability. The AD needs a warning they can trust before the event starts.

**Prescriptive (what should be done?)**
Given those predictions, for each scheduled outdoor event the athletic director chooses whether to hold it, delay it, move it indoors, or cancel it. The goal is to minimize the hours athletes spend exercising outdoors in unhealthy air, while each team still gets its minimum weekly practice time, no outdoor activity happens above the level the San Joaquin Valley Air District's guidelines allow, and indoor events fit in the gym slots available.

Written from my answers to Claude's questions on 12/10/2026 (see prompt_log.md) and edited on 12/16/2026.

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
