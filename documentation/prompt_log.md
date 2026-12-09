# Prompt log

| Date | Prompt (as written) | What the assistant did | Files changed |
|---|---|---|---|
| 2026-11-18 | (Claude Project chats) Brainstormed topics; dropped plea-deal rates; chose Fresno air quality | Proposed topics; ran a viability screen preview (viability_screen.R) on EPA + NOAA data | none in this repo |
| 2026-11-28 | "you choose" (topic) | Claude (chat) picked the Sonoma shelter data and built a Python project. **Abandoned on 11/30** in favor of the Fresno topic decided on 11/18 | none in this repo |
| 2026-11-30 | "okay yeah lets switch to the airquality idea try to complete this project as much as you can on your own feel free to deploy agents or iterate on yourself. Make sure its quite effeicent and doesnt use up to much ussuage" | Claude (chat, cloud workspace) wrote CLAUDE.md, scripts 00-09, the HTML page, the LaTeX skeleton and the documentation drafts. Tested the pipeline on made-up data, then ran it on the real EPA/NOAA files | all files |

> JD: from here on, work in Claude Code in this folder. CLAUDE.md tells it to add a row here after every prompt. Add a loop-back row if you change the question or data.
