# Data provenance

File facts (addresses, download time, size, MD5 checksum, rows, columns) are written automatically by `scripts/01_download.R` to [data_provenance_files.md](data_provenance_files.md).

> JD: fields marked UNVERIFIED need you to open the page and quote or confirm the sentence. The course checkpoint requires that nothing stay UNVERIFIED.

## 1. EPA daily AQI by county

| Field | Record |
|---|---|
| Source and publisher | "Daily AQI by County" pre-generated files, U.S. Environmental Protection Agency, AirData (Air Quality System) |
| Address | Landing page https://aqs.epa.gov/aqsweb/airdata/download_files.html. Files `https://aqs.epa.gov/aqsweb/airdata/daily_aqi_by_county_YYYY.zip`, 2020-2024 |
| Version | UNVERIFIED: copy the "last updated" date shown next to each year on the landing page |
| License and citation | UNVERIFIED: quote the EPA terms or disclaimer sentence. U.S. federal government data |
| How obtained | Scripted download (01_download.R) |
| What it covers | One row per county per day. AQI is the highest AQI among the county's monitors and pollutants that day (UNVERIFIED: confirm the wording in the EPA file description). Fresno County kept in 03_clean.R |
| Known limits | County-wide maximum, not the school's location. Monitors and pollutants reporting can vary by day (`sites_reporting`). Recent years may be revised as data are certified |

## 2. NOAA GHCN-Daily, Fresno Yosemite International Airport

| Field | Record |
|---|---|
| Source and publisher | Global Historical Climatology Network - Daily (GHCN-Daily), NOAA National Centers for Environmental Information |
| Address | https://www.ncei.noaa.gov/data/global-historical-climatology-network-daily/access/USW00093193.csv |
| Version | UNVERIFIED: the station file is updated continuously. Record the download date from data_provenance_files.md |
| License and citation | UNVERIFIED: quote the NOAA terms sentence. Suggested citation: Menne, M.J., et al. (2012), GHCN-Daily, Version 3, NOAA NCDC, doi:10.7289/V5D21VHZ (confirm on the NCEI page) |
| How obtained | Scripted download (01_download.R) |
| What it covers | One row per day for one station. TMAX/TMIN in tenths of deg C, PRCP in tenths of mm, AWND in tenths of m/s (GHCN-Daily readme) |
| Known limits | One airport station stands in for the whole county. Observed weather stands in for the forecast the athletic director would really have |
