# Postmortem evidence

Counts taken from the record only: documentation/prompt_log.md, the wrangling log and the commit history. Where the record is silent: "no record". Compiled by Claude (Prompt 13.1) on 12/17/2026. The ratings are in postmortem.md and were made by me.

| Task | Prompts in the record | Times I asked again or corrected it | Checkpoints that failed on the first try | Errors of the assistant I caught (log entry) | Times the task sent me back |
|---|---|---|---|---|---|
| Brainstorming research questions | 2 (11/18, 11/28) | 1: 11/28 "you choose" project abandoned | no record | 11/28: "Claude (chat) picked the Sonoma shelter data and built a Python project. Abandoned on 11/30 in favor of the Fresno topic decided on 11/18" | 1 (topic loop, 11/28 to 11/30) |
| Refining the problem statements | 1 (12/10) | 1: "it moved the moment of prediction from the evening before to the morning of the event because of my answer" (12/10) | no record | 12/10: prediction timing corrected from evening before to morning of | no record |
| Searching for data | 1 (11/18) | no record | no record | no record | no record |
| Checking data viability | 1 (11/18) | no record | no record | no record | no record |
| Collecting data and recording provenance | 2 (11/30, 12/16) | no record | 1: license lines were unverified until 12/16 ("verified the data license wording", 12/16) | no record | no record |
| Cleaning and preprocessing | 2 (11/30, 12/16) | no record | no record | no record | no record |
| Building the codebook | 1 (11/30) | no record | no record | no record | no record |
| Exploratory analysis | 2 (11/30, 12/16) | no record | no record | no record | no record |
| Prototyping the visualizations | 1 (11/30) | no record | no record | no record | no record |
| The interactive HTML report | 2 (11/30, 12/09) | no record | no record | no record | no record |
| Regression models | 2 (11/30, 12/16) | no record | 1: "the yes/no model misses 186 of 387 unhealthy days at a 0.5 cutoff" (12/16) | no record (the log credits the assistant with finding this) | no record |
| Version control and GitHub | 2 (12/09, 12/16) | no record | 1: one commit from 12/9 until 12/16 (commit history) | no record | no record |
| The replication package | 3 (11/30, 12/16, 12/17) | no record | 1: "R is not yet installed on my laptop, so the fresh-copy test is still to run" (12/16) | no record | no record |
| The static report in LaTeX | 3 (11/30, 12/16, 12/16 "DO THE CHECK") | 1: drafted text replaced by my own writing on 12/17 | 1: "found no slides PDF and no correlation table in the report" (12/16) | 12/16: missing correlation table and slides PDF | no record |
| Preparing the presentation | 2 (12/02, 12/16) | no record | 1: "found no slides PDF" (12/16) | no record | no record |
