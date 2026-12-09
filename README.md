# When should a Fresno high school move outdoor practice indoors?
### Daily air quality and weather in Fresno County, 2020-2024

**Jacob De Sousa** · BUAN 314-370 · Dr. Levkoff · University of San Diego

| Deliverable | Link |
|---|---|
| Interactive report | JD: `https://USERNAME.github.io/buan314-370-project-desousa/` |
| Static report (PDF) | [report/main.pdf](report/main.pdf) |
| Recorded presentation | JD: video link |
| Slides (PDF) | [presentation/](presentation/) |
| Postmortem | [documentation/postmortem.md](documentation/postmortem.md) |

## Problem statements
JD: paste your three statements from [documentation/proposal.md](documentation/proposal.md), in your own words.

## Data
- **EPA AirData, Daily AQI by County** (2020-2024), filtered to Fresno County: https://aqs.epa.gov/aqsweb/airdata/download_files.html
- **NOAA GHCN-Daily**, station USW00093193 (Fresno Yosemite International Airport): https://www.ncei.noaa.gov/data/global-historical-climatology-network-daily/access/USW00093193.csv

Both are U.S. government data (JD: confirm the license sentence in [documentation/data_provenance.md](documentation/data_provenance.md)). `scripts/01_download.R` downloads them into `data/raw` and records each file's checksum.

## How to run it
1. Install R (4.3 or later) and the packages `ggplot2` and `jsonlite`.
2. Download or clone this repository.
3. Open a terminal in the repository folder.
4. Run `Rscript scripts/00_run_all.R`.
5. Outputs appear in `output/`, `docs/index.html` and `report/static/`. It takes under a minute, plus the download time.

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
| 07_models.R | Linear regression (AQI) and linear probability model (unhealthy day); scenarios | processed data | output/tables/model_*, figures fig07-09 |
| 08_export_html.R | Writes the page's data block into docs/index.html | processed data, tables | docs/index.html |
| 09_report_tables.R | LaTeX tables, number macros, figure copies for the report | tables, figures | report/static/ |

## Folders
`data/raw` (never edited) · `data/processed` · `documentation` (proposal, provenance, audit, codebook, wrangling log, EDA plan, prompt log, postmortem) · `scripts` · `output/tables`, `output/figures` · `report/static` (LaTeX for Overleaf) · `presentation` · `docs` (interactive report served by GitHub Pages)

## AI-use statement
JD: write in your own words: which assistant(s) you used, for what, and how you checked the work. See [documentation/prompt_log.md](documentation/prompt_log.md).
