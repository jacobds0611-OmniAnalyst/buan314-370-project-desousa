# 07_models.R -- the two required linear regressions, fitted on all usable rows (no split).
#   Regression problem:     aqi       ~ aqi_yesterday + tmax_f + wind_mph + rain_day + season
#   Classification problem: unhealthy ~ same predictors  (linear probability model)
# Moment of prediction: the morning of the game or practice. aqi_yesterday is observed by then;
# the day's weather comes from the forecast (here, observed weather stands in for the forecast).

source("scripts/00_setup.R")
d <- read.csv(file.path(PROC, "fresno_daily.csv"), stringsAsFactors = FALSE)
d$season <- relevel(factor(d$season, levels = SEASON_LEVELS), ref = "Spring")

preds <- c("aqi_yesterday", "tmax_f", "wind_mph", "rain_day", "season")
need  <- c("aqi", "unhealthy", preds)
m <- d[complete.cases(d[, need]), ]
dropped <- sapply(need, function(v) sum(is.na(d[[v]])))

f_num <- aqi ~ aqi_yesterday + tmax_f + wind_mph + rain_day + season
f_lpm <- unhealthy ~ aqi_yesterday + tmax_f + wind_mph + rain_day + season
fit_num <- lm(f_num, data = m)
fit_lpm <- lm(f_lpm, data = m)

est <- function(fit) { s <- summary(fit)$coefficients
  data.frame(term = rownames(s), estimate = round(s[, 1], 4), std_error = round(s[, 2], 4),
             t_value = round(s[, 3], 2), p_value = signif(s[, 4], 3), row.names = NULL) }
write.csv(est(fit_num), file.path(TAB, "model_numeric_estimates.csv"), row.names = FALSE)
write.csv(est(fit_lpm), file.path(TAB, "model_lpm_estimates.csv"), row.names = FALSE)

eq <- function(fit, y) { b <- coef(fit)
  paste0(y, " = ", sprintf("%.3f", b[1]), paste(sprintf(" %s %.3f x %s", ifelse(b[-1] < 0, "-", "+"), abs(b[-1]), names(b)[-1]), collapse = "")) }

m$pred_aqi  <- fitted(fit_num)
m$pred_prob <- fitted(fit_lpm)
m$pred_yes  <- as.integer(m$pred_prob >= 0.5)
rmse <- sqrt(mean(residuals(fit_num)^2))
conf <- table(predicted = factor(m$pred_yes, 0:1, c("No", "Yes")), actual = factor(m$unhealthy, 0:1, c("No", "Yes")))
acc  <- mean(m$pred_yes == m$unhealthy)
base <- max(mean(m$unhealthy), 1 - mean(m$unhealthy))

fit_tab <- data.frame(
  measure = c("Rows used", "Rows left out (missing values)", "Numeric model R-squared", "Numeric model RMSE (AQI points)",
              "LPM R-squared", "LPM smallest predicted probability", "LPM largest predicted probability",
              "LPM predictions below 0", "LPM predictions above 1", "LPM share of predictions outside 0-1 (%)",
              "LPM share classified correctly (%)", "Always-guess-majority share correct (%)",
              "Share of unhealthy days in model rows (%)", "Average predicted probability (%)"),
  value = c(nrow(m), nrow(d) - nrow(m), round(summary(fit_num)$r.squared, 3), round(rmse, 1),
            round(summary(fit_lpm)$r.squared, 3), round(min(m$pred_prob), 3), round(max(m$pred_prob), 3),
            sum(m$pred_prob < 0), sum(m$pred_prob > 1), round(100 * mean(m$pred_prob < 0 | m$pred_prob > 1), 1),
            round(100 * acc, 1), round(100 * base, 1), round(100 * mean(m$unhealthy), 1), round(100 * mean(m$pred_prob), 1)))
write.csv(fit_tab, file.path(TAB, "model_fit.csv"), row.names = FALSE)
write.csv(as.data.frame.matrix(conf), file.path(TAB, "model_lpm_confusion.csv"))
# Cutoff check: missing an unhealthy day costs more than an unneeded move, so compare lower cutoffs
cut_tab <- do.call(rbind, lapply(c(0.5, 0.4, 0.3, 0.25), function(k) data.frame(
  cutoff = k, unhealthy_days_caught = sum(m$pred_prob >= k & m$unhealthy == 1),
  unhealthy_days_missed = sum(m$pred_prob < k & m$unhealthy == 1),
  false_alarms = sum(m$pred_prob >= k & m$unhealthy == 0))))
write.csv(cut_tab, file.path(TAB, "model_cutoffs.csv"), row.names = FALSE)
write.csv(data.frame(variable = names(dropped), n_missing = dropped), file.path(TAB, "model_rows_dropped_by_variable.csv"), row.names = FALSE)
writeLines(c(eq(fit_num, "Predicted AQI"), eq(fit_lpm, "P(unhealthy)")), file.path(TAB, "model_equations.txt"))

# Scenario predictions for the athletic director
sc <- data.frame(
  case = c("Hot, calm summer day after a smoky day", "Cool, still winter day after a hazy day", "Windy, rainy spring day"),
  aqi_yesterday = c(130, 95, 40), tmax_f = c(102, 55, 65), wind_mph = c(4, 2.5, 13), rain_day = c(0, 0, 1),
  season = factor(c("Summer", "Winter", "Spring"), levels = levels(m$season)))
sc$pred_aqi <- round(predict(fit_num, sc), 1)
sc$pred_prob_unhealthy <- round(predict(fit_lpm, sc), 3)
rng <- sapply(c("aqi_yesterday", "tmax_f", "wind_mph"), function(v) range(m[[v]]))
sc$outside_data_range <- apply(sc[, c("aqi_yesterday", "tmax_f", "wind_mph")], 1, function(r)
  paste(names(r)[r < rng[1, names(r)] | r > rng[2, names(r)]], collapse = ", "))
write.csv(sc, file.path(TAB, "model_scenarios.csv"), row.names = FALSE)

# Check: three rows worked by hand
b <- coef(fit_num); chk <- m[c(10, 500, 1500), ]
chk$by_hand <- b[1] + b["aqi_yesterday"] * chk$aqi_yesterday + b["tmax_f"] * chk$tmax_f + b["wind_mph"] * chk$wind_mph +
  b["rain_day"] * chk$rain_day + ifelse(chk$season == "Spring", 0, b[paste0("season", chk$season)])
write.csv(chk[, c("date", "aqi_yesterday", "tmax_f", "wind_mph", "rain_day", "season", "by_hand", "pred_aqi", "aqi")],
          file.path(TAB, "model_check_rows.csv"), row.names = FALSE)
stopifnot(isTRUE(all.equal(unname(chk$by_hand), unname(chk$pred_aqi))))
stopifnot(abs(mean(m$pred_prob) - mean(m$unhealthy)) < 1e-8)

write.csv(m[, c("date", "season", "aqi", "unhealthy", "pred_aqi", "pred_prob")], file.path(PROC, "model_predictions.csv"), row.names = FALSE)

# Model figures
cap <- paste0(SOURCE_NOTE, " n = ", format(nrow(m), big.mark = ","), " days.")
m$season <- factor(m$season, levels = SEASON_LEVELS)
p7 <- ggplot(m, aes(pred_aqi, aqi, color = season)) + geom_abline(slope = 1, intercept = 0, color = "grey40") +
  geom_point(alpha = 0.45, size = 1) + scale_color_manual(values = SEASON_COLORS, name = NULL) +
  labs(title = sprintf("Predicted AQI is typically off by about %.0f points (R-squared = %.2f)", rmse, summary(fit_num)$r.squared),
       x = "Predicted AQI (AQI points)", y = "Actual AQI (AQI points)", caption = cap) + theme_project()
save_fig(p7, "fig07_pred_vs_actual", height = 4.6)
p8 <- ggplot(m, aes(pred_aqi, aqi - pred_aqi)) + geom_hline(yintercept = 0, color = "grey40") +
  geom_point(alpha = 0.4, size = 1, color = LINE_COLOR) +
  labs(title = "Prediction errors spread wider as predicted AQI rises", x = "Predicted AQI (AQI points)",
       y = "Actual minus predicted (AQI points)", caption = cap) + theme_project()
save_fig(p8, "fig08_residuals")
m$actual <- factor(ifelse(m$unhealthy == 1, "Actually unhealthy", "Actually not unhealthy"),
                   levels = c("Actually not unhealthy", "Actually unhealthy"))
p9 <- ggplot(m, aes(pred_prob, fill = actual)) + geom_vline(xintercept = 0.5, linetype = "dashed") +
  geom_histogram(binwidth = 0.05, boundary = 0, color = "white") + facet_wrap(~actual, ncol = 1, scales = "free_y") +
  scale_fill_manual(values = c("#999999", UNHEALTHY_COLOR), guide = "none") +
  labs(title = sprintf("The model classifies %.0f%% of days correctly (vs %.0f%% by always guessing 'not unhealthy')", 100 * acc, 100 * base),
       x = "Predicted probability of an unhealthy day", y = "Days", caption = cap) + theme_project()
save_fig(p9, "fig09_lpm_probabilities", height = 4.8)

print(est(fit_num)); print(est(fit_lpm)); print(fit_tab); print(conf); print(sc)
