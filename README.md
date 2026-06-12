# Claude Daily News Report

An automated daily news report pipeline powered by [Claude Code](https://docs.anthropic.com/en/docs/claude-code). Fetches 8 news sources, curates them through editorial filters, and assembles a structured daily briefing capped off with a rotating comedian's take on the day's news.

## What it produces

The pipeline outputs **Obsidian-flavored markdown** files with wikilink-based table of contents (`[[#Section]]`), inline links woven into prose, and tag metadata. The reports are designed to drop straight into an [Obsidian](https://obsidian.md/) vault.

If you prefer a different output format (plain markdown, HTML, PDF, etc.), edit `daily-news-report-assignment.md` and adjust the formatting rules and TOC style to suit your needs, or ask Claude Code to convert the output after generation.

See [`example-report.md`](example-report.md) for an illustration of the format. Its content is fictional placeholder material; live runs produce real stories linked to their sources.

## Reading on phone, tablet, or e-ink

The output is plain Obsidian markdown in your vault, so [Obsidian Sync](https://obsidian.md/sync) (or whatever folder-sync tool already covers the vault) propagates each morning's report to every device the vault is on. Generate on the PC on a schedule, then read on a phone, tablet, or e-ink reader without rerunning anything. The wikilink TOC and inline links resolve in Obsidian's mobile reader the same as on desktop.

## Report sections

- **Key Themes** - cross-section patterns identified after assembly
- **US News** - from Breitbart (politics + economy)
- **World News** - from NPR World
- **Tech News** - from Hacker News
- **AI News** - aggregated from WebSearch roundup, The Decoder, AI News, Unite.AI, and Anthropic
- **The Comedy Take** - 400-600 word monologue in a rotating comedian's voice covering the day's news

## Comedian rotation

A different comedian voice writes The Comedy Take each day, selected by a deterministic formula (`(day_of_week + week_number * 3) % 7`):

Bill Hicks, Bill Maher, Colin Quinn, Doug Stanhope, George Carlin, Louis CK, Ricky Gervais.

### Comedian skill files (optional but recommended)

For higher-quality comedian voices, install the companion skill pack:

**[claude-standup-skills](https://github.com/vkorost/claude-standup-skills)**

These skill files contain detailed style analyses and writing instructions for each comedian. When installed, the pipeline reads them automatically and produces more authentic voice work.

**Without the skills**, the pipeline falls back on Claude's training knowledge of each comedian's style. The results are decent but less precisely calibrated. The report will still generate successfully either way.

To install, clone the skills repo into your Claude Code skills directory (typically `~/.claude/skills/`) and set the `COMEDIAN_SKILLS_DIR` path in `daily-news-report-assignment.md`.

## Requirements

- [Claude Code CLI](https://docs.anthropic.com/en/docs/claude-code) installed and authenticated
- Windows (the launcher `run-daily-news-report.bat` is a Windows batch file)

## Usage

```
run-daily-news-report.bat
```

The script creates `staging/`, `reports/`, and `logs/` directories automatically and streams readable progress as it runs (assistant text, each fetch, file writes, and the final cost) rather than raw JSON. Reports land in `reports/daily-news-report-YYYY.MM.DD.md`. Staging files and logs older than 7 days are cleaned up on each run.

The pipeline is idempotent: if today's report already exists, it exits immediately. If a prior run was interrupted, it resumes from the last completed source using the staging file.

## Running unattended

The pipeline is built to run with no one at the keyboard. Put the whole folder at a stable path (for example `C:\claude-daily-news-report\`), then create a Windows Task Scheduler task pointing at the launcher.

In the task's Actions tab, set Program/script to the full path of `run-daily-news-report.bat`, and set "Add arguments (optional)" to `scheduled`. The launcher changes to its own directory on startup and builds every path from there, so it self-locates regardless of the working directory the task runs from; you do not need to set "Start in". The `scheduled` argument tells the launcher to skip its end-of-run keypress prompt. Without it, an unattended run blocks on that prompt and the task never leaves the Running state.

Give the task itself a recognizable name (for example "Claude Daily News Report"). That name, not the script filename, is what you will see in the scheduler's task list.

In the task settings, enable:

- **Run whether user is logged on or not** so the report generates on a locked or logged-out machine.
- **Wake the computer to run this task** so a sleeping PC wakes for the scheduled run.
- **Run task as soon as possible after a scheduled start is missed** so a machine that was off at the scheduled time still produces the report once it powers back on.

Because the run is idempotent, a missed-then-late run and the next on-time run cannot produce two reports for the same day. Whichever fires first writes the file; the other exits on the existing-report check.

Each run consumes Claude Code usage (one `claude -p` invocation making several fetches plus a multi-step assembly pass). Cost scales with source count and report length. A scheduled daily run is one invocation per day.

## Configuration

Edit the `CONFIG` section at the top of `daily-news-report-assignment.md`:

- **STAGING_DIR** - where intermediate staging files go (default: `staging`)
- **REPORT_DIR** - where final reports land (default: `reports`)
- **COMEDIAN_SKILLS_DIR** - path to installed comedian skill files (optional)

The model is set in the launcher, not in the assignment's `CONFIG`. The pipeline is tuned for Claude Sonnet, which follows the formatting and assembly rules more reliably than larger models do on this kind of structured, rule-bound work. Override it with the `--model` flag on the `claude -p` invocation in `run-daily-news-report.bat`.

## Customizing the report

Everything the pipeline does is defined in `daily-news-report-assignment.md`, the instruction set Claude Code executes. To change behavior, edit that file:

- **Sources** - add, remove, or replace source URLs and their editorial filters. Verify any new source is fetchable (see Source selection).
- **Freshness window** - the default admits only items published in the last 24 hours. Widen or narrow it in the freshness rule.
- **Sections and order** - section names, order, and the TOC are defined in the assembly phase.
- **Comedian rotation** - the voice roster and the selection formula live in the assembly phase.

The prompt is the product here. The launcher and directory plumbing are replaceable; the editorial logic in `daily-news-report-assignment.md` is the part worth tending.

## How it works

1. **Phase 1 (Scrape)** - Fetches all 8 sources in parallel using WebFetch and WebSearch, applies editorial filters, writes incrementally to a staging file
2. **Phase 2 (Assemble)** - Reads the staging file, selects the comedian, builds the report section by section, deduplicates cross-section stories, writes Key Themes last after identifying cross-cutting patterns
3. **Checklist** - Validates formatting, link quality, section order, and content rules before finishing

## Why no browser

Every source is fetched over HTTP through Claude Code's `WebFetch` and `WebSearch`. There is no headless browser, no Selenium, Playwright, or Chrome automation, and no DOM scraping. That removes the most common failure mode for scheduled scrapers: a browser session that hangs, loses login state, or breaks when a site ships new markup. The tradeoff is that sites which block plain HTTP fetches cannot be used (see Source selection).

## Source selection

The default sources were chosen because they return content to a plain HTTP fetch. Some major outlets (for example BBC and Ars Technica) block `WebFetch` at the domain level and cannot be used without a browser, which is why the defaults are Breitbart, NPR, and Hacker News rather than those. If you swap in your own source, verify it is fetchable first: point Claude Code at the URL with `WebFetch` and confirm you get article text back, not an empty response or a block page. A source that consistently returns nothing is almost certainly blocking automated fetches and needs replacing, not debugging.

## Troubleshooting

- **No report was produced.** Confirm today's report does not already exist (the run exits immediately if it does) and that Claude Code is authenticated. For scheduled runs, check Task Scheduler history to confirm the task fired.
- **The scheduled task runs but never finishes (stays in Running state).** The launcher reached its end-of-run keypress prompt and is waiting for input that will never arrive. Add `scheduled` to the task's arguments so the prompt is skipped.
- **A section is empty or missing.** That source returned nothing within the freshness window, or it is blocking fetches. Empty sources are omitted by design. Empty for several days running means it is likely blocking automated fetches.
- **A prior run was interrupted.** Rerun. The pipeline resumes from the last completed source using the staging file and rebuilds only what is missing.

## Repository layout

- `daily-news-report-assignment.md` - the instruction set Claude Code executes (the core of the project)
- `run-daily-news-report.bat` - Windows launcher; creates the working directories, runs the pipeline, streams progress, and cleans up old staging files and logs
- `render-stream.ps1` - turns Claude Code's stream-json output into readable live progress; invoked by the launcher
- `example-report.md` - an illustrative sample of the output format, with fictional placeholder content
- `CLAUDE.md` - project context Claude Code loads automatically. Do not rename it; the CLI looks for this exact filename.
- `README.md` - this file
- `LICENSE` - MIT license
- `.gitignore` - keeps the generated `staging/`, `reports/`, and `logs/` directories out of version control

Generated at runtime, not committed: `staging/`, `reports/`, `logs/`.

## License

MIT
