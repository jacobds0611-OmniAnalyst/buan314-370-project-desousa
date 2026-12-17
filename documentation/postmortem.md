# Postmortem: the AI assistant as a partner

Assistant used: Anthropic's Claude, in the Claude app. Evidence for each rating is in [prompt_log.md](prompt_log.md).

| Task | Rating (strong partner / useful with supervision / left more to be desired) | Evidence (moment from prompt log) | What I had to supply or catch |
|---|---|---|---|
| Brainstorming research questions | Useful with supervision | 11/18 topic chats; 11/28 it picked a different topic | I had already chosen Fresno air quality; it built a shelter project in Python before I caught it |
| Refining the problem statements | Strong partner | 12/10 question-and-answer | The real situation: coaches' pressure, rival games, deciding at the last second, delaying instead of cancelling |
| Searching for data | Strong partner | 11/18, 11/30 | Confirming the data fit an athletic director's decision |
| Checking data viability | Strong partner | 11/18 viability screen | Nothing major |
| Collecting data and recording provenance | Useful with supervision | 11/30, 12/16 | Its workspace could not reach the EPA or NOAA sites, so the data had to come through my laptop; license lines stayed unverified until 12/16 |
| Cleaning and preprocessing | Strong partner | 11/30 wrangling log | Approving each step |
| Building the codebook | Strong partner | 11/30 | Nothing major |
| Exploratory analysis | Strong partner | 11/30 tables; 12/16 expectations | My expectations had to come first, before seeing the results |
| Prototyping the visualizations | Strong partner | 11/30 figures | Nothing major |
| The interactive HTML report | Strong partner | 11/30 page; 12/9 GitHub Pages | Turning on Pages myself |
| Regression models | Useful with supervision | 11/30 models; 12/16 cutoff check | The 87% accuracy looked good until we saw it missed about half of the unhealthy days |
| Version control and GitHub | Left more to be desired | 12/9 setup | Setup instructions were clear, but I ended up with one commit for weeks; the plan to commit daily didn't happen |
| The replication package | Strong partner | 11/30 run_all script | Nothing major |
| The static report in LaTeX | Strong partner | 12/16 | Checking the text against my own answers |
| Preparing the presentation | Useful with supervision | 12/2 slide outline | The recorded presentation was dropped by Dr. Levkoff on 12/9, so this was not finished |

## Six answers

**1. Where was the assistant the strongest partner, and why?**
The assistant was most helpful when it came to coding and actually building the project. I could explain what I wanted in plain English, almost like explaining an idea to another person, and it could turn that into working code. It helped build the R scripts that handled everything from downloading and cleaning the data to checking the data, running the regression models, creating visualizations, and building the final report and website. Being able to connect all those pieces into one project was something I would have struggled to accomplish on my own, especially within the time available. It allowed me to focus more on the overall direction of the project rather than getting stuck on every technical detail.

**2. Where did it leave the most to be desired, and what did it cost you?**
The biggest weakness was honestly that I trusted the assistant too much without always understanding or checking what it was doing. There were times when I didn't have a clear picture of exactly where the project stood or how certain results were being calculated. One example was the classification model, where the accuracy initially looked very good. I didn't immediately recognize that the model was missing a significant number of unhealthy air quality days. This showed me that just because something looks statistically successful doesn't necessarily mean it is useful. I also spent additional time working around technical limitations with the assistant's environment and getting the project organized. Looking back, I could have saved time by being more involved and checking the work throughout the process instead of waiting until the end.

**3. One mistake you caught and how; one you nearly missed.**
One mistake I nearly missed was the classification model's performance. Its accuracy was around 87%, which initially sounded like a strong result. However, when I asked for a more thorough evaluation, I found that at the default 0.5 cutoff it only identified 201 of the 387 unhealthy days. For a project intended to help an athletic director make decisions about outdoor sporting events, missing unhealthy air quality days is a serious limitation. Looking at a different cutoff helped demonstrate how the model could identify more unhealthy days, although this also introduced more false alarms.

Another issue I caught was the timing of the athletic director's decision. The original approach had the decision being made the evening before an event. Based on my own experience with high school sports, I felt that this didn't accurately reflect how these decisions are actually made. Conditions can change, and the decision could potentially wait until the morning of the event. I brought this up, and we adjusted the project accordingly.

**4. An early prompt vs a late prompt for a similar task: what changed?**
One of the biggest differences between my early and later prompts was how much responsibility I gave the assistant. Early in the project, I essentially asked it to complete as much of the project as possible on its own. This helped get a lot of work done quickly, but it also meant I wasn't always involved in understanding the decisions being made. Later, I started asking the assistant to evaluate my own expectations and reasoning rather than simply completing tasks. For example, I gave it my expectations about unhealthy air quality days, seasonal patterns, and how weather conditions might influence air quality. We then compared those expectations against the actual data. This approach made me more involved in the analysis and helped me better understand what the results were actually showing.

**5. What could you now do without an assistant, and what couldn't you?**
I could now explain the main findings of the project in my own words, including when Fresno's air quality tends to be worse, why yesterday's air quality is useful for predicting today's, and how wind and rain can influence air quality. I also understand better why accuracy alone can be misleading when evaluating a classification model. Outside of the analysis, I could set up a GitHub repository and publish a project using GitHub Pages. However, I still couldn't independently write an entire R pipeline or create a LaTeX report from scratch. I would also struggle to evaluate regression and classification outputs closely enough to catch every potential issue without assistance. Those are skills I want to continue developing because this project showed me that understanding and verifying the results is just as important as producing them.

**6. Three sentences of advice for next term's student.**
Start your project early and commit your work regularly instead of waiting until the end to put everything together. Use AI as a tool to help you work through problems, but don't hand over the entire project without understanding what it is doing. Most importantly, learn to question your results and check the actual numbers because something that looks correct at first can turn out to be misleading.
