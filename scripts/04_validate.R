# 04_validate.R -- checks the processed data. Changes nothing. Stops with a message if a test fails.

source("scripts/00_setup.R")
d <- read.csv(file.path(PROC, "fresno_daily.csv"), stringsAsFactors = FALSE)
d$date <- as.Date(d$date)
wl <- read.csv(file.path(TAB, "wrangling_log.csv"), stringsAsFactors = FALSE)
n_days <- as.integer(END_DATE - START_DATE) + 1

in_range <- function(x, lo, hi) all(is.na(x) | (x >= lo & x <= hi))
tests <- c(
  "Each date appears once"                      = !any(duplicated(d$date)),
  "Row count equals days in 2020-2024"         = nrow(d) == n_days,
  "Dates run 2020-01-01 to 2024-12-31"          = min(d$date) == START_DATE && max(d$date) == END_DATE,
  "AQI within 0-500"                            = in_range(d$aqi, 0, 500),
  "High temperature within 10-125 deg F"        = in_range(d$tmax_f, 10, 125),
  "Low temperature within 0-100 deg F"          = in_range(d$tmin_f, 0, 100),
  "Low temperature never above high"            = all(is.na(d$tmin_f) | is.na(d$tmax_f) | d$tmin_f <= d$tmax_f),
  "Precipitation within 0-5 inches"             = in_range(d$precip_in, 0, 5),
  "Wind within 0-60 mph"                        = in_range(d$wind_mph, 0, 60),
  "Season takes only its 4 values"              = all(d$season %in% SEASON_LEVELS),
  "unhealthy is 0/1 and matches aqi > 100"      = all(is.na(d$aqi) | d$unhealthy == as.integer(d$aqi > UNHEALTHY_CUTOFF)),
  "aqi_yesterday equals previous day's aqi"     = isTRUE(all.equal(d$aqi_yesterday[-1], d$aqi[-nrow(d)])),
  "Wrangling log: final rows equal processed"   = tail(wl$rows_after, 1) == nrow(d)
)
res <- data.frame(test = names(tests), result = ifelse(tests, "pass", "FAIL"))
write.csv(res, file.path(TAB, "validation.csv"), row.names = FALSE)
print(res, row.names = FALSE)
if (!all(tests)) stop("Validation failed: ", paste(names(tests)[!tests], collapse = "; "))
