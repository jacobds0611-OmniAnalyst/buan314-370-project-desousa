# 01_download.R -- downloads the raw files and the publishers' data dictionaries into data/raw
# (skips files already present) and records file facts (size, MD5 checksum, rows, columns).

source("scripts/00_setup.R")

epa_urls <- sprintf("https://aqs.epa.gov/aqsweb/airdata/daily_aqi_by_county_%d.zip", YEARS)
noaa_url <- sprintf("https://www.ncei.noaa.gov/data/global-historical-climatology-network-daily/access/%s.csv", NOAA_ID)
doc_urls <- c("https://aqs.epa.gov/aqsweb/airdata/FileFormats.html",              # EPA AirData file documentation
              "https://www.ncei.noaa.gov/pub/data/ghcn/daily/readme.txt")         # NOAA GHCN-Daily readme
urls  <- c(epa_urls, noaa_url, doc_urls)
files <- file.path(RAW, basename(urls))

status <- character(length(files))
for (i in seq_along(files)) {
  if (file.exists(files[i])) { status[i] <- "already present; not downloaded again"; next }
  ok <- tryCatch({ download.file(urls[i], files[i], mode = "wb", quiet = TRUE); TRUE },
                 error = function(e) FALSE, warning = function(w) FALSE)
  status[i] <- if (ok) paste("downloaded", format(Sys.time(), "%Y-%m-%d %H:%M %Z")) else "FAILED: download by hand and place in data/raw"
}
if (any(!file.exists(files))) stop("Missing raw files: ", paste(files[!file.exists(files)], collapse = ", "))

dims <- t(sapply(files, function(f) {
  if (grepl("\\.(html|txt)$", f)) return(c(NA, NA))   # data dictionaries: no rows/columns
  x <- if (grepl("\\.zip$", f)) read_epa_zip(f) else read_noaa(f)
  c(nrow(x), ncol(x))
}))

manifest <- data.frame(
  file      = basename(files),
  url       = urls,
  status    = status,
  size_kb   = round(file.size(files) / 1024),
  md5       = unname(tools::md5sum(files)),
  rows      = dims[, 1],
  columns   = dims[, 2],
  stringsAsFactors = FALSE
)
write.csv(manifest, file.path(RAW, "download_manifest.csv"), row.names = FALSE)

writeLines(c(
  "# Raw file facts (written by scripts/01_download.R)",
  "",
  paste("Generated:", format(Sys.time(), "%Y-%m-%d %H:%M %Z")),
  "",
  "Rows and columns are counted on the file as downloaded (for EPA zips, the single CSV inside).",
  "The EPA files cover every U.S. county; Fresno County is selected in 03_clean.R.",
  "",
  md_table(manifest)
), file.path(DOC, "data_provenance_files.md"))

message("Raw files ready: ", nrow(manifest))
print(manifest[, c("file", "size_kb", "rows", "columns")])
