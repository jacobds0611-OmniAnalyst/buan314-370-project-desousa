# 05_explore.R -- summary tables that answer the exploration sub-questions, plus the correlation matrix.
# Numbers only; no interpretation. Tables saved in output/tables as eda_XX_*.csv.

source("scripts/00_setup.R")
d <- read.csv(file.path(PROC, "fresno_daily.csv"), stringsAsFactors = FALSE)
d$season    <- factor(d$season, levels = SEASON_LEVELS)
d$wind_band <- factor(d$wind_band, levels = WIND_LEVELS)
a <- d[!is.na(d$aqi), ]

summ <- function(x) data.frame(n = length(x), mean = round(mean(x), 1), median = median(x),
                               sd = round(sd(x), 1), min = min(x), p25 = quantile(x, .25, names = FALSE),
                               p75 = quantile(x, .75, names = FALSE), max = max(x),
                               n_unhealthy = sum(x > UNHEALTHY_CUTOFF),
                               pct_unhealthy = round(100 * mean(x > UNHEALTHY_CUTOFF), 1))
by_group <- function(df, g) {
  out <- do.call(rbind, lapply(split(df$aqi, df[g], drop = TRUE), summ))
  keys <- do.call(rbind, strsplit(rownames(out), ".", fixed = TRUE))
  colnames(keys) <- g
  cbind(as.data.frame(keys, stringsAsFactors = FALSE), out, row.names = NULL)
}
save_tab <- function(x, name) { write.csv(x, file.path(TAB, paste0(name, ".csv")), row.names = FALSE); x }

# 1 One variable: AQI distribution, unhealthy share, category counts
save_tab(summ(a$aqi), "eda_01_aqi_overall")
cat_tab <- as.data.frame(table(category = a$aqi_category)); cat_tab$pct <- round(100 * cat_tab$Freq / sum(cat_tab$Freq), 1)
save_tab(cat_tab, "eda_02_aqi_categories")
# 2 Weather variable summaries
wv <- c("tmax_f", "tmin_f", "precip_in", "wind_mph", "humidity_pct")
save_tab(do.call(rbind, lapply(wv, function(v) { x <- d[[v]]; data.frame(variable = v, n = sum(!is.na(x)),
  missing = sum(is.na(x)), mean = round(mean(x, na.rm = TRUE), 1), median = median(x, na.rm = TRUE),
  min = min(x, na.rm = TRUE), max = max(x, na.rm = TRUE)) })), "eda_03_weather_summary")
# 3 Time: by year, by season, season x year, by month (all years), monthly series
save_tab(by_group(a, "year"), "eda_04_by_year")
save_tab(by_group(a, "season"), "eda_05_by_season")
save_tab(by_group(a, c("season", "year")), "eda_06_season_year")
save_tab(by_group(a, "month"), "eda_07_by_month")
a$ym <- format(as.Date(a$date), "%Y-%m")
save_tab(by_group(a, "ym"), "eda_08_monthly_series")
# 4 Category x category: defining pollutant, overall and on unhealthy days
pol <- as.data.frame(table(pollutant = a$defining_pollutant)); names(pol)[2] <- "n_days"
pol$n_unhealthy_days <- sapply(pol$pollutant, function(p) sum(a$defining_pollutant == p & a$unhealthy == 1))
pol$mean_aqi <- sapply(pol$pollutant, function(p) round(mean(a$aqi[a$defining_pollutant == p]), 1))
save_tab(pol, "eda_09_pollutant")
save_tab(as.data.frame.matrix(table(a$season, a$defining_pollutant)), "eda_10_pollutant_by_season")
# 5 Numeric x category: wind band, rain, weekend
save_tab(by_group(a[!is.na(a$wind_band), ], "wind_band"), "eda_11_wind_band")
save_tab(by_group(a[!is.na(a$rain_day), ], "rain_day"), "eda_12_rain_day")
save_tab(by_group(a, "weekend"), "eda_13_weekend")
# 6 Three variables: wind band within season; temperature band within season
save_tab(by_group(a[!is.na(a$wind_band), ], c("season", "wind_band")), "eda_14_season_wind")
a$temp_band <- cut(a$tmax_f, c(-Inf, 60, 75, 90, Inf), labels = c("Under 60F", "60-75F", "75-90F", "90F+"), right = FALSE)
save_tab(by_group(a[!is.na(a$temp_band), ], c("season", "temp_band")), "eda_15_season_temp")
# 7 Persistence: yesterday unhealthy -> today unhealthy
p <- a[!is.na(a$aqi_yesterday), ]
p$yesterday_unhealthy <- as.integer(p$aqi_yesterday > UNHEALTHY_CUTOFF)
pt <- aggregate(unhealthy ~ yesterday_unhealthy, p, function(x) c(n = length(x), pct = round(100 * mean(x), 1)))
save_tab(do.call(data.frame, pt), "eda_16_persistence")
# 8 Missing values by variable
save_tab(data.frame(variable = names(d), n_missing = sapply(d, function(x) sum(is.na(x)))), "eda_17_missing")

# Correlation matrix (pairwise complete rows)
cv <- c("aqi", "unhealthy", "aqi_yesterday", "tmax_f", "tmin_f", "precip_in", "rain_day", "wind_mph",
        "humidity_pct", "weekend", "month")
cv <- cv[sapply(cv, function(v) sum(!is.na(d[[v]])) > 0)]
cm <- round(cor(d[, cv], use = "pairwise.complete.obs"), 2)
write.csv(cbind(variable = rownames(cm), as.data.frame(cm)), file.path(TAB, "eda_18_correlation_matrix.csv"), row.names = FALSE)
pairs <- which(upper.tri(cm), arr.ind = TRUE)
pl <- data.frame(var1 = rownames(cm)[pairs[, 1]], var2 = colnames(cm)[pairs[, 2]], r = cm[pairs])
pl$n_rows <- mapply(function(x, y) sum(complete.cases(d[, c(x, y)])), pl$var1, pl$var2)
pl <- pl[abs(pl$r) >= 0.2, ]; pl <- pl[order(-abs(pl$r)), ]
save_tab(pl, "eda_19_strong_pairs")
message("EDA tables written: ", length(list.files(TAB, "^eda_")))
print(cm[c("aqi", "unhealthy"), ])
