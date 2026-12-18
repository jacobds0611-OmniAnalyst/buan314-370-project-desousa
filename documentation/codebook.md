# Codebook

One row per variable in data/processed/fresno_daily.csv. Ranges and missing shares are computed from the processed file by scripts/03_clean.R.
NOAA definitions and units come from the GHCN-Daily readme, saved as data/raw/readme.txt (TMAX/TMIN tenths of deg C, PRCP tenths of mm, AWND tenths of m/s, RHAV percent). EPA's file documentation, saved as data/raw/FileFormats.html, does not describe the Daily AQI by County files; the EPA variables are taken from those files' own column headers (Date, AQI, Category, Defining Parameter, Number of Sites Reporting).

| name | label | type | units | from | transformation | definition_source | missing | observed_range |
|---|---|---|---|---|---|---|---|---|
| date | Calendar day | Date |  | EPA Date | Complete calendar 2020-2024 | EPA AirData file | 0.0% | 2020-01-01 to 2024-12-31 |
| aqi | Daily Air Quality Index, Fresno County | Whole number | AQI points | EPA AQI | None | EPA AirData daily AQI files | 0.0% | 29 to 346 |
| aqi_category | EPA AQI category | Category |  | EPA Category | None | EPA AirData daily AQI files | 0.0% | Good, Hazardous, Moderate, Unhealthy, Unhealthy for Sensitive Groups, Very Unhealthy |
| defining_pollutant | Pollutant with the highest AQI that day | Category |  | EPA Defining Parameter | None | EPA AirData daily AQI files | 0.0% | Ozone, PM10, PM2.5 |
| sites_reporting | Monitoring sites reporting | Whole number | sites | EPA Number of Sites Reporting | None | EPA AirData daily AQI files | 0.0% | 8 to 11 |
| tmax_f | Daily high temperature | Number | deg F | NOAA TMAX | tenths deg C / 10 * 9/5 + 32 | NOAA GHCN-Daily readme | 0.0% | 41 to 114.1 |
| tmin_f | Daily low temperature | Number | deg F | NOAA TMIN | tenths deg C / 10 * 9/5 + 32 | NOAA GHCN-Daily readme | 0.0% | 31.1 to 84 |
| precip_in | Daily precipitation | Number | inches | NOAA PRCP | tenths mm / 10 / 25.4 | NOAA GHCN-Daily readme | 0.0% | 0 to 2.16 |
| wind_mph | Average daily wind speed | Number | mph | NOAA AWND | tenths m/s / 10 * 2.23694 | NOAA GHCN-Daily readme | 0.4% | 0.4 to 18.3 |
| humidity_pct | Average daily relative humidity | Whole number | percent | NOAA RHAV | None | NOAA GHCN-Daily readme | 0.2% | 18 to 99 |
| year | Year | Whole number |  | date | From date | Derived in 03_clean.R | 0.0% | 2020 to 2024 |
| month | Month | Whole number | 1-12 | date | From date | Derived in 03_clean.R | 0.0% | 1 to 12 |
| season | Season | Category (ordered) |  | month | Dec-Feb Winter, Mar-May Spring, Jun-Aug Summer, Sep-Nov Fall | Derived in 03_clean.R | 0.0% | Fall, Spring, Summer, Winter |
| weekend | Weekend day | 0/1 |  | date | 1 = Saturday or Sunday | Derived in 03_clean.R | 0.0% | 0 to 1 |
| aqi_yesterday | Previous day's AQI | Whole number | AQI points | aqi (previous day) | aqi shifted one day; NA on 2020-01-01 | Derived in 03_clean.R | 0.1% | 29 to 346 |
| unhealthy | Unhealthy air day (AQI above 100) | 0/1 |  | aqi | 1 if aqi > 100, else 0 | Derived in 03_clean.R | 0.0% | 0 to 1 |
| rain_day | Any measurable rain | 0/1 |  | precip_in | 1 if precip_in > 0 | Derived in 03_clean.R | 0.0% | 0 to 1 |
| wind_band | Wind speed band | Category (ordered) |  | wind_mph | under 5 / 5 to 10 / 10 or more mph | Derived in 03_clean.R | 0.4% | Breezy (10 mph or more), Calm (under 5 mph), Light (5 to 10 mph) |
