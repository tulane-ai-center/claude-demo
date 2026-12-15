# Sample data: `faculty_research_survey.csv`

Synthetic data generated for this tutorial — it does not describe real people.

Each row is one simulated faculty respondent to a survey about research practices and AI tool use.

| Column | Meaning |
|---|---|
| `respondent_id` | Anonymous ID |
| `department` | Academic department |
| `discipline_area` | STEM, Social Science, or Humanities |
| `academic_rank` | Assistant / Associate / Full Professor |
| `years_experience` | Years in an academic appointment |
| `uses_ai_tools` | Whether the respondent reports using AI tools in their research |
| `hours_per_week_research` | Self-reported hours per week spent on research |
| `grant_funded` | Whether current research is grant-funded |
| `publications_last_3yrs` | Publications in the last 3 years |
| `satisfaction_score` | Self-reported research satisfaction, 1 (low) to 5 (high) |

The data was built with a few intentional patterns — AI tool users tend to report slightly fewer research hours, slightly more publications, and slightly higher satisfaction — so the tutorial's exploratory and statistical steps have something real to find. Treat any "finding" from this file as a demonstration of method, not a claim about actual AI use in research.
