# 02_audit.R -- profiles the raw data BEFORE any cleaning. Report only: changes nothing,
# saves no data. Output: documentation/data_audit.md

source("scripts/00_setup.R")

epa_all <- do.call(rbind, lapply(file.path(RAW, sprintf("daily_aqi_by_county_%d.zip", YEARS)), read_epa_zip))
epa <- epa_all[epa_all$state_name == STATE & epa_all$county_name == COUNTY, ]
noaa_all <- read_noaa(file.path(RAW, paste0(NOAA_ID, ".csv")))
noaa_all$DATE <- as.Date(noaa_all$DATE)
noaa <- noaa_all[noaa_all$DATE >= START_DATE & noaa_all$DATE <= END_DATE, ]

profile <- function(df) {
  do.call(rbind, lapply(names(df), function(v) {
    x <- df[[v]]
    num <- is.numeric(x)
    data.frame(
      column    = v,
      type      = class(x)[1],
      missing   = sprintf("%.1f%%", 100 * mean(is.na(x))),
      distinct  = length(unique(x[!is.na(x)])),
      summary   = if (num && any(!is.na(x))) {
        q <- quantile(x, c(0, .5, 1), na.rm = TRUE)
        sprintf("min %s / median %s / mean %s / max %s", q[1], q[2], round(mean(x, na.rm = TRUE), 1), q[3])
      } else if (!num) {
        tt <- sort(table(x), decreasing = TRUE)[1:min(3, length(unique(x)))]
        paste(sprintf("%s (%d)", names(tt), as.integer(tt)), collapse = "; ")
      } else "",
      stringsAsFactors = FALSE)
  }))
}

# Keep the NOAA profile to the columns that are not mostly attribute flags.
noaa_cols <- names(noaa)[!grepl("_ATTRIBUTES$", names(noaa))]

epa_dates  <- as.Date(epa$date)
all_days   <- seq(START_DATE, END_DATE, by = "day")
issues <- data.frame(
  check = c("EPA rows for Fresno County (all 5 years)",
            "EPA duplicated dates for Fresno",
            "EPA calendar days with no Fresno row",
            "EPA AQI below 0 or above 500",
            "EPA dates outside 2020-2024",
            "NOAA rows in 2020-2024",
            "NOAA calendar days with no row",
            "NOAA days missing TMAX",
            "NOAA days missing PRCP",
            "NOAA days missing AWND (average wind speed)"),
  count = c(nrow(epa),
            sum(duplicated(epa_dates)),
            length(setdiff(all_days, epa_dates)),
            sum(epa$aqi < 0 | epa$aqi > 500, na.rm = TRUE),
            sum(epa_dates < START_DATE | epa_dates > END_DATE),
            nrow(noaa),
            length(setdiff(all_days, noaa$DATE)),
            sum(is.na(noaa$TMAX)),
            sum(is.na(noaa$PRCP)),
            if ("AWND" %in% names(noaa)) sum(is.na(noaa$AWND)) else NA),
  stringsAsFactors = FALSE)

writeLines(c(
  "# Data audit (raw data, before cleaning)",
  "",
  "Written by scripts/02_audit.R. Nothing was changed.",
  "",
  sprintf("EPA files hold %s rows for all U.S. counties; %s rows are Fresno County, California.",
          format(nrow(epa_all), big.mark = ","), nrow(epa)),
  "",
  "## Problems checked", "", md_table(issues), "",
  "## EPA daily AQI, Fresno County rows", "", md_table(profile(epa)), "",
  sprintf("## NOAA GHCN-Daily, station %s, 2020-2024 rows (attribute-flag columns omitted)", NOAA_ID), "",
  md_table(profile(noaa[, noaa_cols])), "",
  "NOAA GHCN-Daily stores TMAX/TMIN in tenths of degrees C, PRCP in tenths of mm, AWND in tenths of m/s (GHCN-Daily readme)."
), file.path(DOC, "data_audit.md"))

print(issues)
