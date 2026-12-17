# When should a Fresno high school move outdoor practice indoors?
### Daily air quality and weather in Fresno County, 2020-2024

**Jacob De Sousa** · BUAN 314-370 · Dr. Levkoff · University of San Diego

| Deliverable | Link |
|---|---|
| Interactive report | https://jacobds0611-omnianalyst.github.io/buan314-370-project-desousa/ |
| Static report (PDF) | [report/main.pdf](report/main.pdf) |
| Slides (PDF) | [presentation/slides.pdf](presentation/slides.pdf) |
| Postmortem | [documentation/postmortem.md](documentation/postmortem.md) |
| Prompt log | [documentation/prompt_log.md](documentation/prompt_log.md) |

## Problem statements
**Descriptive.** A Fresno high school athletic director has to decide whether to hold, delay, or cancel outdoor games and practices when the air is bad. Before making those calls, they need to see how daily air quality (AQI, in AQI points) and the share of unhealthy days (AQI above 100) changed by season, month, temperature and wind in Fresno County from 2020 to 2024, with one row per day. Knowing which parts of the year are riskiest lets them plan the season instead of reacting last minute.

**Predictive.** On the morning of a game or practice, the athletic director wants two estimates for that day, using yesterday's AQI and today's weather forecast: the day's AQI in AQI points (regression problem), and whether the day will be unhealthy, AQI above 100, yes or no (classification problem). Cancelling when it wasn't needed takes away a fair experience from the athletes, like playing your rival, but not cancelling when you should have can get someone hurt and opens the school up to legal liability. The AD needs a warning they can trust before the event starts.

**Prescriptive.** Given those predictions, for each scheduled outdoor event the athletic director chooses whether to hold it, delay it, move it indoors, or cancel it. The goal is to minimize the hours athletes spend exercising outdoors in unhealthy air, while each team still gets its minimum weekly practice time, no outdoor activity happens above the level the San Joaquin Valley Air District's guidelines allow, and indoor events fit in the gym slots available.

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

Fresh-copy test: on 12/16/2026 the master script was rerun on a Windows 11 laptop with R 4.6.2 (ggplot2, jsonlite). It finished without errors in about 31 seconds, all validation tests passed, and every table, number and model result matched the committed outputs; only build dates and the session record changed.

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
I used Anthropic's Claude, through the Claude app (chat, its cloud workspace, and access to this project folder on my laptop), throughout the project. Claude wrote the R scripts, the interactive web page, the LaTeX report template and the documentation files, and ran the pipeline on the real data. I chose the topic and the decision-maker, explained how an athletic director actually makes these calls, wrote down my expectations before seeing the results, and approved the cleaning steps. Claude helped write and draft the problem statements, the interpretations, the findings and the report text based on my input and the output tables, and I reviewed and edited them. The work was checked three ways: the pipeline's validation tests must pass before anything else runs, every number in the report is written by the scripts rather than typed by hand, and the claims in the text were compared against the output tables. One thing that check caught: the yes/no model misses about half of the unhealthy days at the usual 0.5 cutoff, which is now part of the findings. Every prompt is listed in [documentation/prompt_log.md](documentation/prompt_log.md).
