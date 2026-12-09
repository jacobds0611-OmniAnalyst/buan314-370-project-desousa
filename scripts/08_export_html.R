# 08_export_html.R -- builds exactly the data the interactive page needs and writes it into the
# marked data block inside docs/index.html (between DATA_START and DATA_END). Never edit that block by hand.

source("scripts/00_setup.R")
d <- read.csv(file.path(PROC, "fresno_daily.csv"), stringsAsFactors = FALSE)
pr <- read.csv(file.path(PROC, "model_predictions.csv"), stringsAsFactors = FALSE)
d <- merge(d, pr[, c("date", "pred_aqi", "pred_prob")], by = "date", all.x = TRUE)
d <- d[order(d$date), ]
a <- d[!is.na(d$aqi), ]
tab <- function(n) read.csv(file.path(TAB, paste0(n, ".csv")), stringsAsFactors = FALSE, check.names = FALSE)

# Box-plot statistics (same rule as ggplot: whiskers at 1.5 x IQR)
box <- lapply(WIND_LEVELS, function(w) { x <- a$aqi[!is.na(a$wind_band) & a$wind_band == w]
  q <- quantile(x, c(.25, .5, .75), names = FALSE); iqr <- q[3] - q[1]
  list(band = w, n = length(x), q1 = q[1], med = q[2], q3 = q[3],
       lo = min(x[x >= q[1] - 1.5 * iqr]), hi = max(x[x <= q[3] + 1.5 * iqr]),
       out = sort(unique(x[x < q[1] - 1.5 * iqr | x > q[3] + 1.5 * iqr]))) })

# Loess smoothers for the temperature panels (same settings as ggplot's default loess)
smooth <- lapply(SEASON_LEVELS, function(s) { x <- a[a$season == s & !is.na(a$tmax_f), ]
  fit <- loess(aqi ~ tmax_f, data = x); g <- seq(min(x$tmax_f), max(x$tmax_f), length.out = 40)
  list(season = s, x = round(g, 1), y = round(predict(fit, data.frame(tmax_f = g)), 1)) })

cm <- tab("eda_18_correlation_matrix")
coefs <- tab("model_numeric_estimates"); coefl <- tab("model_lpm_estimates")
fit <- tab("model_fit")

page_data <- list(
  meta = list(n_days = nrow(a), n_unhealthy = sum(a$unhealthy), pct_unhealthy = round(100 * mean(a$unhealthy), 1),
              source = SOURCE_NOTE, cutoff = UNHEALTHY_CUTOFF, built = format(Sys.Date())),
  colors = list(season = as.list(SEASON_COLORS), wind = unname(WIND_COLORS), unhealthy = UNHEALTHY_COLOR),
  seasons = SEASON_LEVELS, wind_levels = WIND_LEVELS,
  monthly = tab("eda_08_monthly_series")[, c("ym", "n", "mean", "max", "n_unhealthy")],
  season_year = tab("eda_06_season_year")[, c("season", "year", "n", "pct_unhealthy", "n_unhealthy")],
  daily = list(date = format(as.Date(a$date)), aqi = a$aqi, aqiy = a$aqi_yesterday, tmax = a$tmax_f,
               wind = a$wind_mph, rain = a$rain_day, season = match(a$season, SEASON_LEVELS) - 1,
               unhealthy = a$unhealthy, pred = round(a$pred_aqi, 1), prob = round(a$pred_prob, 3)),
  corr = list(vars = cm$variable, r = unname(as.matrix(cm[, -1]))),
  box = box, smooth = smooth,
  model = list(num = setNames(as.list(coefs$estimate), coefs$term), lpm = setNames(as.list(coefl$estimate), coefl$term),
               fit = setNames(as.list(fit$value), fit$measure), scenarios = tab("model_scenarios"))
)

json <- toJSON(page_data, auto_unbox = TRUE, digits = NA, na = "null", dataframe = "rows")
f <- "docs/index.html"
html <- readLines(f, warn = FALSE)
s <- grep("DATA_START", html); e <- grep("DATA_END", html)
stopifnot(length(s) == 1, length(e) == 1, e > s)
html <- c(html[1:s], paste0("<script id=\"page-data\" type=\"application/json\">", json, "</script>"), html[e:length(html)])
writeLines(html, f)
message(sprintf("Wrote page data into %s: %d days, %.0f KB file", f, nrow(a), file.size(f) / 1024))
