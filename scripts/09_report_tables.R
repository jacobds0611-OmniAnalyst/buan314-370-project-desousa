# 09_report_tables.R -- writes LaTeX tables and number macros for the static report, and copies the figures.
# Every number in the report comes from report/static/numbers.tex, so none is typed by hand.

source("scripts/00_setup.R")
out <- "report/static"
dir.create(file.path(out, "tables"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(out, "figures"), recursive = TRUE, showWarnings = FALSE)
tab <- function(n) read.csv(file.path(TAB, paste0(n, ".csv")), stringsAsFactors = FALSE, check.names = FALSE)
esc <- function(x) gsub("([%&_#$])", "\\\\\\1", as.character(x))

to_tex <- function(df, file, caption, label, align = NULL, size = "\\small") {
  align <- align %||% paste0("l", strrep("r", ncol(df) - 1))
  body <- apply(df, 1, function(r) paste0(paste(esc(r), collapse = " & "), " \\\\"))
  writeLines(c(paste0("\\begin{table}[htbp]\\centering", size), sprintf("\\caption{%s}\\label{%s}", caption, label),
               sprintf("\\begin{tabular}{%s}", align), "\\toprule", paste0(paste(esc(names(df)), collapse = " & "), " \\\\"),
               "\\midrule", body, "\\bottomrule", "\\end{tabular}", "\\end{table}"), file.path(out, "tables", file))
}
`%||%` <- function(a, b) if (is.null(a)) b else a

s <- tab("eda_05_by_season")[, c("season", "n", "mean", "median", "n_unhealthy", "pct_unhealthy")]
names(s) <- c("Season", "Days", "Mean AQI", "Median AQI", "Unhealthy days", "Unhealthy (%)")
to_tex(s, "tab_season.tex", "Daily AQI by season, Fresno County 2020--2024", "tab:season")

wb <- tab("eda_11_wind_band")[, c("wind_band", "n", "median", "pct_unhealthy")]
names(wb) <- c("Wind band", "Days", "Median AQI", "Unhealthy (%)")
to_tex(wb, "tab_wind.tex", "Daily AQI by wind band", "tab:wind")

ne <- tab("model_numeric_estimates"); le <- tab("model_lpm_estimates")
mt <- data.frame(Term = ne$term, `AQI model` = ne$estimate, `AQI p-value` = ne$p_value,
                 `Unhealthy model` = le$estimate, `Unhealthy p-value` = le$p_value, check.names = FALSE)
to_tex(mt, "tab_models.tex", "Estimated coefficients of the two linear regressions (Spring is the comparison season)", "tab:models")

sc <- tab("model_scenarios")[, c("case", "aqi_yesterday", "tmax_f", "wind_mph", "rain_day", "season", "pred_aqi", "pred_prob_unhealthy")]
names(sc) <- c("Case", "Yesterday AQI", "High (F)", "Wind (mph)", "Rain", "Season", "Predicted AQI", "P(unhealthy)")
to_tex(sc, "tab_scenarios.tex", "Predictions for three practice-day scenarios", "tab:scenarios", "p{3.2cm}rrrrlrr", size = "\\footnotesize\\setlength{\\tabcolsep}{3pt}")

cr <- tab("eda_18_correlation_matrix")
short <- c(aqi = "AQI", unhealthy = "Unhealthy", aqi_yesterday = "AQI yest.", tmax_f = "High", tmin_f = "Low",
           precip_in = "Rain (in)", rain_day = "Rain day", wind_mph = "Wind", humidity_pct = "Humidity",
           weekend = "Weekend", month = "Month")
cr$variable <- short[cr$variable]; names(cr) <- c("", short[names(cr)[-1]])
to_tex(cr, "tab_corr.tex", "Correlation matrix of the numeric variables and the unhealthy-day indicator", "tab:corr", size = "\\scriptsize\\setlength{\\tabcolsep}{3pt}")

cb <- read.csv(file.path(PROC, "fresno_daily.csv"), nrows = 1)
wl <- tab("wrangling_log")[, c("step", "what", "rows_before", "rows_after")]
names(wl) <- c("Step", "What changed", "Rows before", "Rows after")
to_tex(wl, "tab_wrangling.tex", "Wrangling log", "tab:wrangling", "rp{9cm}rr")

# Fitted equations (Part 10: "the fitted equation" for each model), labels from the codebook
eq_line <- function(e, lhs) {
  lab <- c(aqi_yesterday = "\\text{Previous day's AQI}", tmax_f = "\\text{High temp (}^\\circ\\text{F)}",
           wind_mph = "\\text{Wind (mph)}", rain_day = "\\text{Rain day}", seasonWinter = "\\text{Winter}",
           seasonSummer = "\\text{Summer}", seasonFall = "\\text{Fall}")
  s <- paste0(lhs, " &= ", sprintf("%.4f", e$estimate[e$term == "(Intercept)"]))
  for (k in names(lab)) { b <- e$estimate[e$term == k]
    if (k %in% c("wind_mph", "seasonWinter")) s <- paste0(s, " \\\\\n &\\quad")
    s <- paste0(s, if (b < 0) " - " else " + ", sprintf("%.4f", abs(b)), "\\,", lab[[k]]) }
  s
}
eqs <- c(eq_line(ne, "\\widehat{\\text{AQI}}"), eq_line(le, "\\widehat{P}(\\text{Unhealthy})"))
writeLines(c("\\begin{align*}", paste0(eqs[1], " \\\\[4pt]"), eqs[2], "\\end{align*}"), file.path(out, "tables", "eq_models.tex"))

# Classification table (Part 10: "the classification table") at the 0.5 cutoff and the 0.3 cutoff
mp <- read.csv(file.path(PROC, "model_predictions.csv"))
ct <- do.call(rbind, lapply(c(0.5, 0.3), function(k) data.frame(
  Cutoff = k, Actual = c("Not unhealthy", "Unhealthy"),
  `Predicted not unhealthy` = c(sum(mp$pred_prob < k & mp$unhealthy == 0), sum(mp$pred_prob < k & mp$unhealthy == 1)),
  `Predicted unhealthy` = c(sum(mp$pred_prob >= k & mp$unhealthy == 0), sum(mp$pred_prob >= k & mp$unhealthy == 1)),
  check.names = FALSE)))
to_tex(ct, "tab_classification.tex", "Classification table for the yes/no model: actual against predicted, at the 0.5 and 0.3 cutoffs", "tab:class", "rlrr")

# Codebook: key variables (Section 2) and full codebook (Appendix A), read from documentation/codebook.md
cbl <- readLines("documentation/codebook.md")
cbl <- cbl[grepl("^\\| ", cbl) & !grepl("^\\|---", cbl)]
cbp <- lapply(strsplit(sub("^\\| ", "", sub(" \\|$", "", cbl)), " \\| "), trimws)
cbd <- as.data.frame(do.call(rbind, cbp[-1]), stringsAsFactors = FALSE); names(cbd) <- cbp[[1]]
key <- cbd[cbd$name %in% c("aqi", "unhealthy", "aqi_yesterday", "tmax_f", "wind_mph", "rain_day", "season"), c("name", "label", "units", "observed_range")]
names(key) <- c("Variable", "Label", "Units", "Range in the data")
to_tex(key, "tab_keyvars.tex", "Key variables (full codebook in Appendix A)", "tab:keyvars", "lp{5.2cm}lp{4.2cm}", size = "\\footnotesize")
full <- cbd[, c("name", "label", "type", "units", "transformation", "missing", "observed_range")]
names(full) <- c("Variable", "Label", "Type", "Units", "Transformation", "Missing", "Range")
to_tex(full, "tab_codebook.tex", "Codebook: one row per variable in data/processed/fresno\\_daily.csv", "tab:codebook",
       "lp{2.6cm}p{1.3cm}p{1.1cm}p{3.0cm}rp{2.6cm}", size = "\\scriptsize\\setlength{\\tabcolsep}{3pt}")

# Number macros
o <- tab("eda_01_aqi_overall"); f <- tab("model_fit"); fv <- setNames(f$value, f$measure)
ss <- tab("eda_05_by_season"); pers <- tab("eda_16_persistence"); cm <- tab("eda_18_correlation_matrix")
r_of <- function(a, b) cm[cm$variable == a, b]
nums <- c(
  NDays = o$n, NUnhealthy = o$n_unhealthy, PctUnhealthy = o$pct_unhealthy, MeanAQI = o$mean, MedianAQI = o$median, MaxAQI = o$max,
  PctSummer = ss$pct_unhealthy[ss$season == "Summer"], PctFall = ss$pct_unhealthy[ss$season == "Fall"],
  PctWinter = ss$pct_unhealthy[ss$season == "Winter"], PctSpring = ss$pct_unhealthy[ss$season == "Spring"],
  RYesterday = r_of("aqi", "aqi_yesterday"), RTemp = r_of("aqi", "tmax_f"), RWind = r_of("aqi", "wind_mph"),
  PctAfterUnhealthy = pers$unhealthy.pct[pers$yesterday_unhealthy == 1], PctAfterHealthy = pers$unhealthy.pct[pers$yesterday_unhealthy == 0],
  NModel = fv[["Rows used"]], RsqNum = fv[["Numeric model R-squared"]], RMSE = fv[["Numeric model RMSE (AQI points)"]],
  RsqLPM = fv[["LPM R-squared"]], PctCorrect = fv[["LPM share classified correctly (%)"]],
  PctMajority = fv[["Always-guess-majority share correct (%)"]], NBelowZero = fv[["LPM predictions below 0"]],
  NAboveOne = fv[["LPM predictions above 1"]], PctOutside = fv[["LPM share of predictions outside 0-1 (%)"]])
writeLines(c("% Written by scripts/09_report_tables.R -- do not edit by hand",
             sprintf("\\newcommand{\\%s}{%s}", names(nums), sapply(nums, function(v) format(v, big.mark = ",", trim = TRUE, scientific = FALSE)))),
           file.path(out, "numbers.tex"))

figs <- list.files(FIG, "\\.pdf$", full.names = TRUE)
file.copy(figs, file.path(out, "figures"), overwrite = TRUE)
message("Report tables, ", length(nums), " number macros and ", length(figs), " figures written to ", out)
