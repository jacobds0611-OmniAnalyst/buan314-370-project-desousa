# Interactive report plan

Every report figure appears in docs/index.html, drawn by the page's own JavaScript, with no images or libraries. The data come from 08_export_html.R.

| Fig | Sub-question | In the page | What the reader can do | Why the interaction | Data |
|---|---|---|---|---|---|
| 1 Monthly AQI line | 1, 2 | Interactive | Hover a month: average, worst day, unhealthy count | Exact monthly numbers without a table | eda_08 (60 rows) |
| 2 Unhealthy share by season and year | 3 | Interactive | Turn seasons on and off | Compare two seasons directly without clutter | eda_06 (20 rows) |
| 3 Yesterday vs today scatter | 5, 6 | Interactive | Hover a point for the date; filter seasons | Find specific smoky days; isolate one season | daily (1,826 points) |
| 4 Temperature vs AQI by season | 7 | Static | - | Panels already separate seasons | daily + loess curves from R |
| 5 AQI by wind band | 8 | Static (hover on box) | Hover a box: n, median, middle half | - | box statistics from R |
| 6 Correlation heat map | 12 | Interactive | Hover a cell for the pair | Read small cells on a phone | eda_18 |
| 7-9 Model figures | models | Static | - | - | model predictions |
| Model calculator | predictive statement | Interactive | Enter yesterday's AQI and tomorrow's weather; get both predictions | The athletic director's actual evening decision | model coefficients |
| **Explorer** | 3, 7 | Interactive | **Control 1:** season (start: all). **Control 2:** high-temperature range (start: full range) | "On days like tomorrow, how often was the air unhealthy?" | daily |

Explorer output: a histogram of AQI for the matching days, plus the count, median AQI and unhealthy share.
