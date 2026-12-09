# Exploration plan

> JD: fill in **What I expect** for every row BEFORE you look at the tables (the course requires this order), then write **What I found** in your words from the tables.

| # | Sub-question | Variables | Answered by | Chart | What I expect | What I found |
|---|---|---|---|---|---|---|
| 1 | How is daily AQI distributed, and how often is it unhealthy? | aqi, unhealthy | eda_01, eda_02 | Fig 1 | | |
| 2 | How did AQI change month to month, 2020-2024? | aqi, date | eda_08 | Fig 1 (line) | | |
| 3 | Which seasons have the most unhealthy days, and does that hold every year? | unhealthy, season, year | eda_05, eda_06 | Fig 2 (bars) | | |
| 4 | Which months are riskiest? | aqi, month | eda_07 | (table) | | |
| 5 | How strongly does yesterday's AQI predict today's? | aqi, aqi_yesterday | eda_16, eda_18 | Fig 3 (scatter) | | |
| 6 | Does the yesterday-today link differ by season? | aqi, aqi_yesterday, season | eda_06, Fig 3 colors | Fig 3 | | |
| 7 | How does high temperature relate to AQI, and does it differ by season? | aqi, tmax_f, season | eda_15 | Fig 4 (faceted scatter) | | |
| 8 | Do windy days have cleaner air? | aqi, wind_band | eda_11, eda_14 | Fig 5 (box plot) | | |
| 9 | Do rainy days have cleaner air? | aqi, rain_day | eda_12 | (table) | | |
| 10 | Which pollutant drives unhealthy days, by season? | defining_pollutant, season, unhealthy | eda_09, eda_10 | (table) | | |
| 11 | Are weekends different? (check before dropping weekend) | aqi, weekend | eda_13 | (table) | | |
| 12 | Which variables are most correlated with each target? | all numeric + unhealthy | eda_18, eda_19 | Fig 6 (heat map) | | |
| 13 | Where are values missing, and could that matter? | all | eda_17 | (table) | | |
