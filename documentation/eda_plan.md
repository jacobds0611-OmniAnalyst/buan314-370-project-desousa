# Exploration plan

> "What I expect" was written on 12/16/2026 before I looked at the tables (my answers in chat, see prompt_log.md). Rows marked "not answered before looking" I left to the data.

| # | Sub-question | Variables | Answered by | Chart | What I expect | What I found |
|---|---|---|---|---|---|---|
| 1 | How is daily AQI distributed, and how often is it unhealthy? | aqi, unhealthy | eda_01, eda_02 | Fig 1 | About 1 in 3 days unhealthy; from living there it felt like most days were bad | 388 of 1,827 days (21%), about 1 in 5. Most days are Moderate (58%). Lower than I guessed |
| 2 | How did AQI change month to month, 2020-2024? | aqi, date | eda_08 | Fig 1 (line) | (not answered before looking) | Same yearly cycle every year: cleanest in March-April, worst July-October. Biggest spike Sept 2020 (monthly mean 162, max 346), likely wildfire smoke |
| 3 | Which seasons have the most unhealthy days, and does that hold every year? | unhealthy, season, year | eda_05, eda_06 | Fig 2 (bars) | Summer worst (hot, valley traps air, little wind); fall best (more wind) | Summer (33%) and fall (32%) are tied for worst; spring is best (5%). Summer right, fall wrong. Fall swings most by year (55% in 2020, 15% in 2023) |
| 4 | Which months are riskiest? | aqi, month | eda_07 | (table) | (not answered before looking) | September worst (43% unhealthy), then August (41%) and July (39%). March had no unhealthy days |
| 5 | How strongly does yesterday's AQI predict today's? | aqi, aqi_yesterday | eda_16, eda_18 | Fig 3 (scatter) | Strongly: air doesn't reset every day, bad air needs time to clear | After an unhealthy day, 65.5% next days unhealthy vs 9.2% after a healthy day; r = 0.78. As expected |
| 6 | Does the yesterday-today link differ by season? | aqi, aqi_yesterday, season | eda_06, Fig 3 colors | Fig 3 | (not answered before looking) | Strong in every season; the cloud of points sits highest in summer and fall |
| 7 | How does high temperature relate to AQI, and does it differ by season? | aqi, tmax_f, season | eda_15 | Fig 4 (faceted scatter) | Hotter days worse (heat makes pollutants act up) | Yes. Fall days 90F+ were 66% unhealthy vs about 18% for 60-90F. Heat likely stands in for sun-made ozone and fire season too |
| 8 | Do windy days have cleaner air? | aqi, wind_band | eda_11, eda_14 | Fig 5 (box plot) | Yes, more wind means more airflow | Yes. Calm 26%, light 21%, breezy 0.6% unhealthy. Breezy days are rare (9%) |
| 9 | Do rainy days have cleaner air? | aqi, rain_day | eda_12 | (table) | Yes, rain cleans the air | Yes. 2 of 195 rainy days unhealthy (1%) vs 24% of dry days |
| 10 | Which pollutant drives unhealthy days, by season? | defining_pollutant, season, unhealthy | eda_09, eda_10 | (table) | (not answered before looking) | Ozone defined 229 unhealthy days, PM2.5 152. PM2.5 dominates winter, ozone summer |
| 11 | Are weekends different? (check before dropping weekend) | aqi, weekend | eda_13 | (table) | (not answered before looking) | No difference: 21.3% weekdays vs 21.1% weekends. Weekend left out of the models |
| 12 | Which variables are most correlated with each target? | all numeric + unhealthy | eda_18, eda_19 | Fig 6 (heat map) | Yesterday's AQI, then heat and wind | AQI with yesterday's AQI r = 0.78, high temp 0.41, wind -0.33. High/low temp r = 0.94, so only the high is used |
| 13 | Where are values missing, and could that matter? | all | eda_17 | (table) | (not answered before looking) | Only wind (7 days), humidity (4) and yesterday's AQI (1, the first day) are missing. Models use 1,819 of 1,827 days |
