# Data provenance

File facts (addresses, download time, size, MD5 checksum, rows, columns) are written automatically by `scripts/01_download.R` to [data_provenance_files.md](data_provenance_files.md).

All fields were checked against the publishers' pages on 12/16/2026.

The publishers' data dictionaries are saved in data/raw (downloaded 12/17/2026, and fetched by 01_download.R on a fresh copy): `readme.txt`, the NOAA GHCN-Daily readme (Version 3.35), which defines every weather element and its units; and `FileFormats.html`, EPA's AirData file documentation, which covers the monitor, summary and hourly files but not the Daily AQI by County files, whose variables are labeled by their column headers.

## 1. EPA daily AQI by county

| Field | Record |
|---|---|
| Source and publisher | "Daily AQI by County" pre-generated files, U.S. Environmental Protection Agency, AirData (Air Quality System) |
| Address | Landing page https://aqs.epa.gov/aqsweb/airdata/download_files.html. Files `https://aqs.epa.gov/aqsweb/airdata/daily_aqi_by_county_YYYY.zip`, 2020-2024 |
| Version | Files downloaded 11/30/2026 (see data_provenance_files.md for size and MD5 checksum). EPA updates these pre-generated files about twice a year, and recent years can be revised as data are certified |
| License and citation | U.S. federal government data, free to download and use. Cited as: U.S. EPA, Air Quality System, AirData pre-generated files, Daily AQI by County, 2020-2024, accessed 11/30/2026 |
| How obtained | Scripted download (01_download.R) |
| What it covers | One row per county per day. AQI is the highest AQI among the county's monitors and pollutants that day (EPA's AQI data page: the AQI for each monitor with enough data that day is examined and "the highest reported AQI value becomes the 'defining' AQI value for the county"). Fresno County kept in 03_clean.R |
| Known limits | County-wide maximum, not the school's location. Monitors and pollutants reporting can vary by day (`sites_reporting`). Recent years may be revised as data are certified |

## 2. NOAA GHCN-Daily, Fresno Yosemite International Airport

| Field | Record |
|---|---|
| Source and publisher | Global Historical Climatology Network - Daily (GHCN-Daily), NOAA National Centers for Environmental Information |
| Address | https://www.ncei.noaa.gov/data/global-historical-climatology-network-daily/access/USW00093193.csv |
| Version | GHCN-Daily Version 3; the station file is updated continuously. Downloaded 11/30/2026 (see data_provenance_files.md) |
| License and citation | U.S. government data, free to download. NOAA's terms: "NOAA and NCEI cannot provide any warranty as to the accuracy, reliability, or completeness of furnished data." Citation (from the NCEI page): Menne, M.J., et al. (2012), Global Historical Climatology Network - Daily (GHCN-Daily), Version 3, NOAA National Climatic Data Center, doi:10.7289/V5D21VHZ, accessed 11/30/2026 |
| How obtained | Scripted download (01_download.R) |
| What it covers | One row per day for one station. TMAX/TMIN in tenths of deg C, PRCP in tenths of mm, AWND in tenths of m/s (GHCN-Daily readme) |
| Known limits | One airport station stands in for the whole county. Observed weather stands in for the forecast the athletic director would really have |
