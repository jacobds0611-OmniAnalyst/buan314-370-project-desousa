# 06_figures.R -- the six report figures (PNG + PDF, 6.5 in wide) in one project style.
# Titles are built from the numbers so they always match the data. JD: rewrite titles in your words if you like.

source("scripts/00_setup.R")
d <- read.csv(file.path(PROC, "fresno_daily.csv"), stringsAsFactors = FALSE)
d$date      <- as.Date(d$date)
d$season    <- factor(d$season, levels = SEASON_LEVELS)
d$wind_band <- factor(d$wind_band, levels = WIND_LEVELS)
a <- d[!is.na(d$aqi), ]
cap <- function(n) paste0(SOURCE_NOTE, " n = ", format(n, big.mark = ","), " days.")

# Fig 1 -- monthly average AQI over time (line)
mo <- read.csv(file.path(TAB, "eda_08_monthly_series.csv"), stringsAsFactors = FALSE)
mo$month_date <- as.Date(paste0(mo$ym, "-01"))
p1 <- ggplot(mo, aes(month_date, mean)) +
  geom_hline(yintercept = UNHEALTHY_CUTOFF, linetype = "dashed", color = UNHEALTHY_COLOR) +
  annotate("text", x = min(mo$month_date), y = UNHEALTHY_CUTOFF + 6, label = "Unhealthy above 100",
           hjust = 0, size = 3.2, color = UNHEALTHY_COLOR) +
  geom_line(color = LINE_COLOR, linewidth = 0.8) + geom_point(size = 1.2, color = LINE_COLOR) +
  scale_x_date(date_breaks = "1 year", date_labels = "%Y") +
  labs(title = sprintf("Air was unhealthy on %s of %s days (%.1f%%), mostly in summer and fall",
                       format(sum(a$unhealthy), big.mark = ","), format(nrow(a), big.mark = ","), 100 * mean(a$unhealthy)),
       x = "Month", y = "Average daily AQI (AQI points)", caption = cap(nrow(a))) + theme_project()
save_fig(p1, "fig01_monthly_aqi")

# Fig 2 -- share of unhealthy days by season and year (grouped bars; 3 variables)
sy <- read.csv(file.path(TAB, "eda_06_season_year.csv"), stringsAsFactors = FALSE)
sy$season <- factor(sy$season, levels = SEASON_LEVELS)
ss <- read.csv(file.path(TAB, "eda_05_by_season.csv"), stringsAsFactors = FALSE)
p2 <- ggplot(sy, aes(factor(year), pct_unhealthy, fill = season)) +
  geom_col(position = position_dodge(width = 0.8), width = 0.75) +
  scale_fill_manual(values = SEASON_COLORS, name = NULL) +
  labs(title = sprintf("Summer (%.0f%%) and fall (%.0f%%) had the most unhealthy days; spring had %.0f%%",
                       ss$pct_unhealthy[ss$season == "Summer"], ss$pct_unhealthy[ss$season == "Fall"],
                       ss$pct_unhealthy[ss$season == "Spring"]),
       x = "Year", y = "Unhealthy days (% of days in season)", caption = cap(nrow(a))) + theme_project()
save_fig(p2, "fig02_unhealthy_season_year")

# Fig 3 -- yesterday's AQI vs today's AQI, colored by season (scatter; 3 variables)
s3 <- a[!is.na(a$aqi_yesterday), ]
r3 <- cor(s3$aqi, s3$aqi_yesterday)
p3 <- ggplot(s3, aes(aqi_yesterday, aqi, color = season)) +
  geom_hline(yintercept = UNHEALTHY_CUTOFF, linetype = "dashed", color = "grey60") +
  geom_vline(xintercept = UNHEALTHY_CUTOFF, linetype = "dashed", color = "grey60") +
  geom_point(alpha = 0.45, size = 1.1) +
  scale_color_manual(values = SEASON_COLORS, name = NULL) +
  labs(title = sprintf("Today's AQI tracks yesterday's closely (r = %.2f)", r3),
       x = "Yesterday's AQI (AQI points)", y = "Today's AQI (AQI points)", caption = cap(nrow(s3))) +
  theme_project()
save_fig(p3, "fig03_yesterday_vs_today", height = 4.6)

# Fig 4 -- high temperature vs AQI, one panel per season (faceted scatter + smoother)
s4 <- a[!is.na(a$tmax_f), ]
rs <- sapply(split(s4, s4$season), function(x) cor(x$tmax_f, x$aqi))
p4 <- ggplot(s4, aes(tmax_f, aqi, color = season)) +
  geom_point(alpha = 0.35, size = 0.9) +
  geom_smooth(method = "loess", formula = y ~ x, se = FALSE, color = LINE_COLOR, linewidth = 0.7) +
  facet_wrap(~season, nrow = 1) + scale_color_manual(values = SEASON_COLORS, guide = "none") +
  labs(title = sprintf("Heat and AQI move together most in %s (r = %.2f)",
                       tolower(names(rs)[which.max(rs)]), max(rs)),
       x = "Daily high temperature (deg F)", y = "Daily AQI (AQI points)", caption = cap(nrow(s4))) +
  theme_project()
save_fig(p4, "fig04_temp_by_season", height = 3.8)

# Fig 5 -- AQI by wind band (box plots)
s5 <- a[!is.na(a$wind_band), ]
med <- tapply(s5$aqi, s5$wind_band, median)
p5 <- ggplot(s5, aes(wind_band, aqi, fill = wind_band)) +
  geom_hline(yintercept = UNHEALTHY_CUTOFF, linetype = "dashed", color = UNHEALTHY_COLOR) +
  geom_boxplot(outlier.alpha = 0.3, width = 0.6) +
  scale_fill_manual(values = WIND_COLORS, guide = "none") +
  labs(title = sprintf("Median AQI is %g on calm days and %g on breezy days", med[1], med[3]),
       x = "Average wind speed that day", y = "Daily AQI (AQI points)", caption = cap(nrow(s5))) +
  theme_project()
save_fig(p5, "fig05_aqi_by_wind")

# Fig 6 -- correlation heat map
cm <- read.csv(file.path(TAB, "eda_18_correlation_matrix.csv"), stringsAsFactors = FALSE, check.names = FALSE)
vars <- cm$variable
long <- data.frame(x = rep(vars, times = length(vars)), y = rep(vars, each = length(vars)),
                   r = as.vector(as.matrix(cm[, -1])))
long$x <- factor(long$x, levels = vars); long$y <- factor(long$y, levels = rev(vars))
top <- long[long$y == "aqi" & long$x != "aqi" & long$x != "unhealthy", ]; top <- top[which.max(abs(top$r)), ]
p6 <- ggplot(long, aes(x, y, fill = r)) + geom_tile(color = "white") +
  geom_text(aes(label = sprintf("%.2f", r)), size = 2.6) +
  scale_fill_gradient2(low = "#0072B2", mid = "white", high = "#D55E00", midpoint = 0, limits = c(-1, 1), name = "r") +
  labs(title = sprintf("Yesterday's AQI is the variable most correlated with AQI (r = %.2f)", top$r),
       x = NULL, y = NULL, caption = paste(SOURCE_NOTE, "Pairwise complete days.")) +
  theme_project(10) + theme(axis.text.x = element_text(angle = 40, hjust = 1), panel.grid = element_blank())
save_fig(p6, "fig06_correlation_heatmap", height = 5.2)

message("Figures saved: ", length(list.files(FIG, "\\.png$")))
