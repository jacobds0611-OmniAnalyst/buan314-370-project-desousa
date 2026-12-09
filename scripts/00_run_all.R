# 00_run_all.R -- runs every numbered script in order from a clean session.
# Usage (from the project folder):  Rscript scripts/00_run_all.R

scripts <- c("01_download.R", "02_audit.R", "03_clean.R", "04_validate.R",
             "05_explore.R", "06_figures.R", "07_models.R",
             "08_export_html.R", "09_report_tables.R")

t_all <- Sys.time()
for (s in scripts) {
  t0 <- Sys.time()
  message("== Running ", s)
  source(file.path("scripts", s), local = new.env())
  message("   done in ", round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1), " s")
}
suppressPackageStartupMessages({ library(ggplot2); library(jsonlite) })
writeLines(capture.output(sessionInfo()), "documentation/session_info.txt")
message("All scripts finished in ", round(as.numeric(difftime(Sys.time(), t_all, units = "secs")), 1), " s")
