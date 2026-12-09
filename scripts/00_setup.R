# 00_setup.R -- shared paths, constants, palette and figure style.
# Every other script sources this file first.

suppressPackageStartupMessages({
  library(ggplot2)
  library(jsonlite)
})

set.seed(314)

YEARS      <- 2020:2024
START_DATE <- as.Date("2020-01-01")
END_DATE   <- as.Date("2024-12-31")
STATE      <- "California"
COUNTY     <- "Fresno"
NOAA_ID    <- "USW00093193"   # Fresno Yosemite International Airport
UNHEALTHY_CUTOFF <- 100       # AQI above 100 = "Unhealthy for Sensitive Groups" or worse

RAW  <- "data/raw"
PROC <- "data/processed"
TAB  <- "output/tables"
FIG  <- "output/figures"
DOC  <- "documentation"
for (d in c(RAW, PROC, TAB, FIG, DOC)) dir.create(d, recursive = TRUE, showWarnings = FALSE)

# Okabe-Ito colors: readable under common color-vision deficiencies.
SEASON_LEVELS <- c("Winter", "Spring", "Summer", "Fall")
SEASON_COLORS <- c(Winter = "#0072B2", Spring = "#009E73", Summer = "#E69F00", Fall = "#D55E00")
WIND_LEVELS   <- c("Calm (under 5 mph)", "Light (5 to 10 mph)", "Breezy (10 mph or more)")
WIND_COLORS   <- setNames(c("#555555", "#56B4E9", "#0072B2"), WIND_LEVELS)
UNHEALTHY_COLOR <- "#CC79A7"
LINE_COLOR      <- "#333333"

theme_project <- function(base = 12) {
  theme_minimal(base_size = base) +
    theme(
      plot.background  = element_rect(fill = "white", color = NA),
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(color = "#E5E5E5"),
      plot.title       = element_text(face = "bold", size = base + 1),
      plot.caption     = element_text(color = "#555555", size = base - 3, hjust = 0),
      legend.position  = "top",
      strip.text       = element_text(face = "bold")
    )
}

SOURCE_NOTE <- "Source: U.S. EPA AirData daily AQI by county; NOAA GHCN-Daily station USW00093193. Fresno County, 2020-2024."

save_fig <- function(p, name, height = 4.2) {
  wrap <- function(s, w) if (is.null(s)) s else paste(strwrap(s, w), collapse = "\n")
  p$labels$title   <- wrap(p$labels$title, 62)
  p$labels$caption <- wrap(p$labels$caption, 92)
  ggsave(file.path(FIG, paste0(name, ".png")), p, width = 6.5, height = height, dpi = 200, bg = "white")
  ggsave(file.path(FIG, paste0(name, ".pdf")), p, width = 6.5, height = height, bg = "white")
}

# Write a data frame as a simple markdown table.
md_table <- function(df) {
  df[] <- lapply(df, function(x) ifelse(is.na(x), "", as.character(x)))
  c(paste0("| ", paste(names(df), collapse = " | "), " |"),
    paste0("|", paste(rep("---", ncol(df)), collapse = "|"), "|"),
    apply(df, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |")))
}

read_epa_zip <- function(zip) {
  inner <- unzip(zip, list = TRUE)$Name[1]
  x <- read.csv(unz(zip, inner), check.names = FALSE, stringsAsFactors = FALSE)
  names(x) <- tolower(gsub("[^A-Za-z]+", "_", names(x)))
  x
}

read_noaa <- function(path) read.csv(path, stringsAsFactors = FALSE, na.strings = c("", "NA"))
