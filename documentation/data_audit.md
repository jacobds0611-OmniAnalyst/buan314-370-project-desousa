# Data audit (raw data, before cleaning)

Written by scripts/02_audit.R. Nothing was changed.

EPA files hold 1,631,727 rows for all U.S. counties; 1827 rows are Fresno County, California.

## Problems checked

| check | count |
|---|---|
| EPA rows for Fresno County (all 5 years) | 1827 |
| EPA duplicated dates for Fresno | 0 |
| EPA calendar days with no Fresno row | 0 |
| EPA AQI below 0 or above 500 | 0 |
| EPA dates outside 2020-2024 | 0 |
| NOAA rows in 2020-2024 | 1827 |
| NOAA calendar days with no row | 0 |
| NOAA days missing TMAX | 0 |
| NOAA days missing PRCP | 0 |
| NOAA days missing AWND (average wind speed) | 7 |

## EPA daily AQI, Fresno County rows

| column | type | missing | distinct | summary |
|---|---|---|---|---|
| state_name | character | 0.0% | 1 | California (1827) |
| county_name | character | 0.0% | 1 | Fresno (1827) |
| state_code | integer | 0.0% | 1 | min 6 / median 6 / mean 6 / max 6 |
| county_code | integer | 0.0% | 1 | min 19 / median 19 / mean 19 / max 19 |
| date | character | 0.0% | 1827 | 2020-01-01 (1); 2020-01-02 (1); 2020-01-03 (1) |
| aqi | integer | 0.0% | 155 | min 29 / median 70 / mean 78 / max 346 |
| category | character | 0.0% | 6 | Moderate (1056); Good (383); Unhealthy for Sensitive Groups (309) |
| defining_parameter | character | 0.0% | 3 | Ozone (891); PM2.5 (875); PM10 (61) |
| defining_site | character | 0.0% | 11 | 06-019-2016 (441); 06-019-4001 (378); 06-019-0500 (372) |
| number_of_sites_reporting | integer | 0.0% | 4 | min 8 / median 10 / mean 9.9 / max 11 |

## NOAA GHCN-Daily, station USW00093193, 2020-2024 rows (attribute-flag columns omitted)

| column | type | missing | distinct | summary |
|---|---|---|---|---|
| STATION | character | 0.0% | 1 | USW00093193 (1827) |
| DATE | Date | 0.0% | 1827 | 2020-01-01 (1); 2020-01-02 (1); 2020-01-03 (1) |
| LATITUDE | numeric | 0.0% | 1 | min 36.77999 / median 36.77999 / mean 36.8 / max 36.77999 |
| LONGITUDE | numeric | 0.0% | 1 | min -119.72016 / median -119.72016 / mean -119.7 / max -119.72016 |
| ELEVATION | numeric | 0.0% | 1 | min 101.9 / median 101.9 / mean 101.9 / max 101.9 |
| NAME | character | 0.0% | 1 | FRESNO YOSEMITE INTERNATIONAL, CA US (1827) |
| PRCP | integer | 0.0% | 63 | min 0 / median 0 / mean 6.8 / max 549 |
| SNOW | integer | 0.0% | 1 | min 0 / median 0 / mean 0 / max 0 |
| SNWD | integer | 0.0% | 1 | min 0 / median 0 / mean 0 / max 0 |
| TMAX | integer | 0.0% | 71 | min 50 / median 261 / mean 262 / max 456 |
| TMIN | integer | 0.0% | 54 | min -5 / median 122 / mean 127.2 / max 289 |
| ACMH | integer | 100.0% | 0 |  |
| ACSH | integer | 100.0% | 0 |  |
| ADPT | integer | 0.3% | 41 | min -44 / median 78 / mean 74.2 / max 183 |
| ASLP | integer | 0.7% | 83 | min 9997 / median 10142 / mean 10154 / max 10322 |
| ASTP | integer | 0.7% | 81 | min 9885 / median 10027 / mean 10036.4 / max 10203 |
| AWBT | integer | 0.3% | 39 | min 22 / median 122 / mean 127.1 / max 233 |
| AWND | integer | 0.4% | 72 | min 2 / median 26 / mean 26.5 / max 82 |
| FMTM | integer | 100.0% | 0 |  |
| FRGT | integer | 100.0% | 0 |  |
| PGTM | integer | 98.0% | 36 | min 621 / median 1528.5 / mean 1502.5 / max 2346 |
| PSUN | integer | 100.0% | 0 |  |
| RHAV | integer | 0.2% | 81 | min 18 / median 48 / mean 52.2 / max 99 |
| RHMN | integer | 0.2% | 83 | min 0 / median 26 / mean 31.7 / max 90 |
| RHMX | integer | 0.2% | 66 | min 26 / median 73 / mean 73.2 / max 100 |
| TAVG | integer | 100.0% | 0 |  |
| TSUN | integer | 100.0% | 0 |  |
| WDF1 | integer | 100.0% | 0 |  |
| WDF2 | integer | 0.4% | 36 | min 10 / median 300 / mean 264.9 / max 360 |
| WDF5 | integer | 0.8% | 36 | min 10 / median 300 / mean 259 / max 360 |
| WDFG | integer | 100.0% | 0 |  |
| WDFM | integer | 100.0% | 0 |  |
| WESD | integer | 100.0% | 0 |  |
| WSF1 | integer | 100.0% | 0 |  |
| WSF2 | integer | 0.4% | 30 | min 22 / median 63 / mean 64.3 / max 174 |
| WSF5 | integer | 0.8% | 42 | min 27 / median 81 / mean 83.3 / max 241 |
| WSFG | integer | 100.0% | 0 |  |
| WSFM | integer | 100.0% | 0 |  |
| SN02 | integer | 100.0% | 0 |  |
| SN03 | integer | 100.0% | 0 |  |
| SX02 | integer | 100.0% | 0 |  |
| SX03 | integer | 100.0% | 0 |  |
| WT01 | integer | 76.9% | 1 | min 1 / median 1 / mean 1 / max 1 |
| WT02 | integer | 94.8% | 1 | min 1 / median 1 / mean 1 / max 1 |
| WT03 | integer | 98.5% | 1 | min 1 / median 1 / mean 1 / max 1 |
| WT04 | integer | 100.0% | 0 |  |
| WT05 | integer | 99.9% | 1 | min 1 / median 1 / mean 1 / max 1 |
| WT06 | integer | 100.0% | 0 |  |
| WT07 | integer | 99.8% | 1 | min 1 / median 1 / mean 1 / max 1 |
| WT08 | integer | 68.9% | 1 | min 1 / median 1 / mean 1 / max 1 |
| WT09 | integer | 100.0% | 0 |  |
| WT10 | integer | 100.0% | 0 |  |
| WT11 | integer | 100.0% | 0 |  |
| WT13 | integer | 100.0% | 0 |  |
| WT14 | integer | 100.0% | 0 |  |
| WT16 | integer | 100.0% | 0 |  |
| WT18 | integer | 100.0% | 0 |  |
| WT21 | integer | 100.0% | 0 |  |
| WT22 | integer | 100.0% | 0 |  |

NOAA GHCN-Daily stores TMAX/TMIN in tenths of degrees C, PRCP in tenths of mm, AWND in tenths of m/s (GHCN-Daily readme).
