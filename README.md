# When should a Fresno high school move outdoor practice indoors?
### Daily air quality and weather in Fresno County, 2020-2024

**Jacob De Sousa** · BUAN 314-370 · Dr. Levkoff · University of San Diego

| Deliverable | Link |
|---|---|
| Interactive report | https://jacobds0611-omnianalyst.github.io/buan314-370-project-desousa/ |
| Static report (PDF) | [report/main.pdf](report/main.pdf) |
| Slides (PDF) | [presentation/slides.pdf](presentation/slides.pdf) |
| Postmortem | [documentation/postmortem.md](documentation/postmortem.md) |
| Postmortem evidence | [documentation/postmortem_evidence.md](documentation/postmortem_evidence.md) |
| Prompt log | [documentation/prompt_log.md](documentation/prompt_log.md) |

## Problem statements
**Descriptive.** A Fresno high school athletic director needs to understand historical air quality trends to make informed decisions about outdoor athletic activities. Using daily data from Fresno County between 2020 and 2024, the analysis will examine how AQI and the percentage of unhealthy days (AQI above 100) vary by season, month, temperature, and wind conditions. Identifying these patterns will help the athletic director anticipate periods of poor air quality and plan athletic schedules accordingly.

**Predictive.** On the morning of a scheduled outdoor athletic event, the athletic director needs to predict air quality using the previous day's AQI and the current day's weather forecast. A regression model will predict the day's numerical AQI, while a classification model will predict whether the AQI will exceed 100. These predictions will help the athletic director protect athletes' health while avoiding unnecessary cancellations and disruptions.

**Prescriptive.** Based on the predicted AQI, the athletic director must decide whether to hold, delay, move indoors, or cancel each scheduled outdoor athletic event. The objective is to minimize the number of hours athletes spend exercising outdoors in unhealthy air while meeting minimum weekly practice requirements, complying with the San Joaquin Valley Air District's air quality guidelines, and accounting for available indoor gym space.

This project answers the descriptive and predictive statements; the prescriptive one is in the report's next steps.

## Data
- **EPA AirData, Daily AQI by County** (2020-2024), filtered to Fresno County: https://aqs.epa.gov/aqsweb/airdata/download_files.html
- **NOAA GHCN-Daily**, station USW00093193 (Fresno Yosemite International Airport): https://www.ncei.noaa.gov/data/global-historical-climatology-network-daily/access/USW00093193.csv

Both are U.S. government data, free to use with citation (details in [documentation/data_provenance.md](documentation/data_provenance.md)). `scripts/01_download.R` downloads them into `data/raw` and records each file's checksum.

## How to run it
1. Install R (4.3 or later) and the packages `ggplot2` and `jsonlite`.
2. Download or clone this repository.
3. Open a terminal in the repository folder.
4. Run `Rscript scripts/00_run_all.R`.
5. Outputs appear in `output/`, `docs/index.html` and `report/static/`. The PDF report is compiled from `report/static/main.tex` (`report/main.pdf`). It takes under a minute, plus the download time.

Fresh-copy test: on 12/16/2026 the master script was rerun on a Windows 11 laptop with R 4.6.2 (ggplot2, jsonlite). It finished without errors in about 31 seconds, all validation tests passed, and every table, number and model result matched the committed outputs; only build dates and the session record changed. On 12/17/2026 the published repository was cloned into a new, empty folder and run exactly as described above (`Rscript scripts/00_run_all.R`): it finished without errors in 22.5 seconds, and every table, number macro and processed data file matched the committed versions; only the build date on the web page changed.

Software versions used: [documentation/session_info.txt](documentation/session_info.txt).

## Scripts (run in this order by `00_run_all.R`)

| Script | What it does | Reads | Writes |
|---|---|---|---|
| 00_setup.R | Shared paths, constants, colors, figure style | - | - |
| 01_download.R | Downloads raw files if missing; records size, checksum, rows, columns | web | data/raw/, documentation/data_provenance_files.md |
| 02_audit.R | Profiles raw data before cleaning; changes nothing | data/raw | documentation/data_audit.md |
| 03_clean.R | Filters to Fresno, converts units, joins onto a full calendar, creates variables | data/raw | data/processed/fresno_daily.csv, wrangling log, codebook |
| 04_validate.R | Tests the processed data; stops if any test fails | processed data | output/tables/validation.csv |
| 05_explore.R | Summary tables for each sub-question and the correlation matrix | processed data | output/tables/eda_*.csv |
| 06_figures.R | Six report figures (PNG + PDF) | processed data, eda tables | output/figures/fig01-06 |
| 07_models.R | Linear regression (AQI) and linear probability model (unhealthy day); cutoff check; scenarios | processed data | output/tables/model_*, figures fig07-09 |
| 08_export_html.R | Writes the page's data block into docs/index.html | processed data, tables | docs/index.html |
| 09_report_tables.R | LaTeX tables, number macros, figure copies for the report | tables, figures | report/static/ |

## Folders
`data/raw` (never edited) · `data/processed` · `presentation` (slides) · `documentation` (proposal, provenance, audit, codebook, wrangling log, EDA plan, prompt log, postmortem) · `scripts` · `output/tables`, `output/figures` · `report/static` (LaTeX for Overleaf) · `docs` (interactive report served by GitHub Pages)

## AI-use statement
I used Anthropic's Claude (the Claude app, including access to my laptop) throughout this project. Claude wrote all of the code: the R scripts, the interactive web page, and the LaTeX report and slide templates. It also built the documentation files, ran the analysis, proposed the cleaning steps, which I accepted, and made the Git commits and pushes. I chose the topic and the decision-maker, defined how the athletic director's decision works, recorded my expectations before seeing results, and wrote the report's interpretation, findings and recommendations; Claude reviewed my writing for factual accuracy and wording. The work was checked by validation tests that must pass before any analysis runs, tables and number macros generated directly by the scripts, every number in the text checked against the data, and a fresh-copy rerun on my laptop. The prompt log is in [documentation/prompt_log.md](documentation/prompt_log.md).
