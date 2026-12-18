# 03_clean.R -- builds the analysis file: one row per calendar day, Fresno County, 2020-2024.
# Reads data/raw only. Writes data/processed/fresno_daily.csv, the wrangling log and the codebook.
# No rows are dropped and no missing values are filled; missing values stay NA.

source("scripts/00_setup.R")

log_rows <- list()
log_step <- function(what, why, before, after) {
  log_rows[[length(log_rows) + 1]] <<- data.frame(
    step = length(log_rows) + 1, what = what, why = why,
    rows_before = before, rows_after = after, script = "03_clean.R",
    approved = "Approved by JD, 12/16/2026", stringsAsFactors = FALSE)
}

# --- 1. EPA: stack the five yearly files -------------------------------------
zips <- file.path(RAW, sprintf("daily_aqi_by_county_%d.zip", YEARS))
epa_list <- lapply(zips, read_epa_zip)
epa <- do.call(rbind, epa_list)
log_step("Stacked the five EPA yearly files (2020-2024)", "One table for the whole period",
         sum(sapply(epa_list, nrow)), nrow(epa))

# --- 2. EPA: keep Fresno County ----------------------------------------------
n0 <- nrow(epa)
epa <- epa[epa$state_name == STATE & epa$county_name == COUNTY, ]
log_step("Kept rows for Fresno County, California", "The decision-maker's location", n0, nrow(epa))

# --- 3. EPA: keep and rename needed columns ----------------------------------
epa <- data.frame(
  date               = as.Date(epa$date),
  aqi                = as.numeric(epa$aqi),
  aqi_category       = epa$category,
  defining_pollutant = epa$defining_parameter,
  sites_reporting    = as.numeric(epa$number_of_sites_reporting),
  stringsAsFactors = FALSE)
log_step("Kept 5 EPA columns and renamed them (date, aqi, aqi_category, defining_pollutant, sites_reporting)",
         "Clear names; other columns (state/county codes, defining site) are constant or not needed", nrow(epa), nrow(epa))

# --- 4. NOAA: keep 2020-2024 -------------------------------------------------
noaa <- read_noaa(file.path(RAW, paste0(NOAA_ID, ".csv")))
n0 <- nrow(noaa)
noaa$DATE <- as.Date(noaa$DATE)
noaa <- noaa[noaa$DATE >= START_DATE & noaa$DATE <= END_DATE, ]
log_step("Kept NOAA rows dated 2020-01-01 to 2024-12-31", "Match the EPA period", n0, nrow(noaa))

# --- 5. NOAA: keep weather columns, convert units ----------------------------
getcol <- function(df, v) if (v %in% names(df)) as.numeric(df[[v]]) else rep(NA_real_, nrow(df))
noaa <- data.frame(
  date       = noaa$DATE,
  tmax_f     = round(getcol(noaa, "TMAX") / 10 * 9 / 5 + 32, 1),   # tenths of deg C -> deg F
  tmin_f     = round(getcol(noaa, "TMIN") / 10 * 9 / 5 + 32, 1),
  precip_in  = round(getcol(noaa, "PRCP") / 10 / 25.4, 2),         # tenths of mm -> inches
  wind_mph   = round(getcol(noaa, "AWND") / 10 * 2.23694, 1),      # tenths of m/s -> mph
  humidity_pct = getcol(noaa, "RHAV"))                              # average relative humidity, percent
log_step("Kept NOAA TMAX, TMIN, PRCP, AWND, RHAV and converted to deg F, inches, mph",
         "Units an athletic director uses; GHCN-Daily stores tenths of metric units", nrow(noaa), nrow(noaa))

# --- 6. Join both onto a complete calendar -----------------------------------
cal <- data.frame(date = seq(START_DATE, END_DATE, by = "day"))
d <- merge(cal, epa, by = "date", all.x = TRUE)
d <- merge(d, noaa, by = "date", all.x = TRUE)
d <- d[order(d$date), ]
log_step("Joined EPA and NOAA onto a complete calendar of days (left joins on date)",
         "One row per day; days missing from a source stay in with NA", nrow(cal), nrow(d))

# --- 7. Derived variables ----------------------------------------------------
m <- as.integer(format(d$date, "%m"))
d$year          <- as.integer(format(d$date, "%Y"))
d$month         <- m
d$season        <- factor(ifelse(m %in% c(12, 1, 2), "Winter", ifelse(m %in% 3:5, "Spring",
                          ifelse(m %in% 6:8, "Summer", "Fall"))), levels = SEASON_LEVELS)
d$weekend       <- as.integer(format(d$date, "%u") %in% c("6", "7"))
d$aqi_yesterday <- c(NA, head(d$aqi, -1))
d$unhealthy     <- as.integer(d$aqi > UNHEALTHY_CUTOFF)
d$rain_day      <- as.integer(d$precip_in > 0)
d$wind_band     <- factor(ifelse(is.na(d$wind_mph), NA, ifelse(d$wind_mph < 5, WIND_LEVELS[1],
                          ifelse(d$wind_mph < 10, WIND_LEVELS[2], WIND_LEVELS[3]))), levels = WIND_LEVELS)
log_step("Created year, month, season, weekend, aqi_yesterday, unhealthy, rain_day, wind_band",
         "Targets (unhealthy) and predictors known the morning of the event (aqi_yesterday)", nrow(d), nrow(d))

write.csv(d, file.path(PROC, "fresno_daily.csv"), row.names = FALSE)

# --- Wrangling log -----------------------------------------------------------
wl <- do.call(rbind, log_rows)
writeLines(c("# Wrangling log", "",
             "Written by scripts/03_clean.R each time it runs. No rows were dropped; missing values were kept as NA.", "",
             md_table(wl)), file.path(DOC, "wrangling_log.md"))
write.csv(wl, file.path(TAB, "wrangling_log.csv"), row.names = FALSE)

# --- Codebook ----------------------------------------------------------------
cb <- data.frame(
  name = c("date", "aqi", "aqi_category", "defining_pollutant", "sites_reporting",
           "tmax_f", "tmin_f", "precip_in", "wind_mph", "humidity_pct",
           "year", "month", "season", "weekend", "aqi_yesterday", "unhealthy", "rain_day", "wind_band"),
  label = c("Calendar day", "Daily Air Quality Index, Fresno County", "EPA AQI category",
            "Pollutant with the highest AQI that day", "Monitoring sites reporting",
            "Daily high temperature", "Daily low temperature", "Daily precipitation",
            "Average daily wind speed", "Average daily relative humidity",
            "Year", "Month", "Season", "Weekend day", "Previous day's AQI",
            "Unhealthy air day (AQI above 100)", "Any measurable rain", "Wind speed band"),
  type = c("Date", "Whole number", "Category", "Category", "Whole number",
           "Number", "Number", "Number", "Number", "Whole number",
           "Whole number", "Whole number", "Category (ordered)", "0/1", "Whole number", "0/1", "0/1", "Category (ordered)"),
  units = c("", "AQI points", "", "", "sites", "deg F", "deg F", "inches", "mph", "percent",
            "", "1-12", "", "", "AQI points", "", "", ""),
  from = c("EPA Date", "EPA AQI", "EPA Category", "EPA Defining Parameter", "EPA Number of Sites Reporting",
           "NOAA TMAX", "NOAA TMIN", "NOAA PRCP", "NOAA AWND", "NOAA RHAV",
           "date", "date", "month", "date", "aqi (previous day)", "aqi", "precip_in", "wind_mph"),
  transformation = c("Complete calendar 2020-2024", "None", "None", "None", "None",
                     "tenths deg C / 10 * 9/5 + 32", "tenths deg C / 10 * 9/5 + 32", "tenths mm / 10 / 25.4",
                     "tenths m/s / 10 * 2.23694", "None",
                     "From date", "From date", "Dec-Feb Winter, Mar-May Spring, Jun-Aug Summer, Sep-Nov Fall",
                     "1 = Saturday or Sunday", "aqi shifted one day; NA on 2020-01-01", "1 if aqi > 100, else 0",
                     "1 if precip_in > 0", "under 5 / 5 to 10 / 10 or more mph"),
  definition_source = c("EPA AirData file", "EPA AirData daily AQI files", "EPA AirData daily AQI files",
                        "EPA AirData daily AQI files", "EPA AirData daily AQI files",
                        rep("NOAA GHCN-Daily readme", 5), rep("Derived in 03_clean.R", 8)),
  stringsAsFactors = FALSE)
cb$missing <- sprintf("%.1f%%", sapply(cb$name, function(v) 100 * mean(is.na(d[[v]]))))
cb$observed_range <- sapply(cb$name, function(v) {
  x <- d[[v]]
  if (is.numeric(x)) sprintf("%s to %s", min(x, na.rm = TRUE), max(x, na.rm = TRUE))
  else if (inherits(x, "Date")) sprintf("%s to %s", min(x), max(x))
  else paste(sort(unique(as.character(x[!is.na(x)]))), collapse = ", ")
})
stopifnot(nrow(cb) == ncol(d))
writeLines(c("# Codebook", "",
             "One row per variable in data/processed/fresno_daily.csv. Ranges and missing shares are computed from the processed file by scripts/03_clean.R.",
             "NOAA definitions and units come from the GHCN-Daily readme, saved as data/raw/readme.txt (TMAX/TMIN tenths of deg C, PRCP tenths of mm, AWND tenths of m/s, RHAV percent). EPA's file documentation, saved as data/raw/FileFormats.html, does not describe the Daily AQI by County files; the EPA variables are taken from those files' own column headers (Date, AQI, Category, Defining Parameter, Number of Sites Reporting).", "",
             md_table(cb)), file.path(DOC, "codebook.md"))

message("Processed rows: ", nrow(d), "; columns: ", ncol(d))
print(wl[, c("step", "rows_before", "rows_after")])
