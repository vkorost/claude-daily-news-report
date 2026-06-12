# Daily News Report

Automated daily news report pipeline. The assignment file `daily-news-report-assignment.md` defines an 8-source scrape-to-staging-to-report pipeline that produces a curated daily briefing in Obsidian markdown format.

## Key Files
- `daily-news-report-assignment.md` - The assignment file (prompt). Defines all sources, filters, phases, and checklist.
- `run-daily-news-report.bat` - Batch script that runs the assignment via Claude Code with live progress display.
- `render-stream.ps1` - PowerShell stream renderer for readable console output.
- `staging/` - Intermediate staging files (`staging-YYYY.MM.DD.md`). Used for crash recovery.
- `reports/` - Final report output (`daily-news-report-YYYY.MM.DD.md`).
- `logs/` - Execution logs (auto-cleaned after 7 days).

## Source Fetch Methods
These sites work via WebFetch:
- breitbart.com (politics + economy pages)
- npr.org/sections/world
- news.ycombinator.com
- the-decoder.com
- artificialintelligence-news.com
- unite.ai

These sites do NOT work via WebFetch (use WebSearch instead):
- theguardian.com, theverge.com, techcrunch.com (blocked)
- superhuman.ai (CSS-only, beehiiv platform)
- venturebeat.com (429)
- arstechnica.com, wired.com, reuters.com (blocked)

## Report Structure
Sections in order: Key Themes, US News, World News, Tech News, AI News (Industry/Anthropic), The Comedy Take (rotating comedian, 400-600 words).

## Comedian Rotation
Formula: `index = (day_of_week + week_number * 3) % 7`
0=Bill Hicks, 1=Bill Maher, 2=Colin Quinn, 3=Doug Stanhope, 4=George Carlin, 5=Louis CK, 6=Ricky Gervais.

## Formatting Rules
No em-dashes, no double hyphens, no emojis, no HTML, no YAML. Sentence-style links woven into prose. Each news item is its own paragraph.