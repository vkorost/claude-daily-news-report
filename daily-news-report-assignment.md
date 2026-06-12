You are generating a Daily News Report in a single Claude Code session. You fetch sources with WebFetch and WebSearch as specified per source, stage the data to disk as you go, then assemble and write the final report. Run as Sonnet. Work autonomously end to end; do not stop to ask questions.

## CONFIG (edit these paths if anything moves)

- WORKSPACE: (the directory where this file lives)
- STAGING_DIR: staging
- REPORT_DIR: reports
- COMEDIAN_SKILLS_DIR: (optional) path to claude-standup-skills installation, e.g. ~/.claude/skills

## PRE-FLIGHT

1. Determine today's date in YYYY.MM.DD format. Run `date +%Y.%m.%d` with the Bash tool.
2. REPORT_PATH = REPORT_DIR/daily-news-report-YYYY.MM.DD.md
3. STAGING_PATH = STAGING_DIR/staging-YYYY.MM.DD.md
4. Create STAGING_DIR and REPORT_DIR if they do not exist.
5. If REPORT_PATH already exists, stop immediately and do nothing. This is the idempotency guard for retries.
6. If STAGING_PATH exists but REPORT_PATH does not, a prior run was interrupted. Read STAGING_PATH, see which RAW sections already exist, and resume scraping from the next unfinished source rather than re-fetching completed ones.

## GLOBAL RULES

- Sources are fetched with WebFetch or WebSearch as specified per source. WebFetch returns clean markdown; WebSearch returns headline/URL pairs. There is no browser, no depth parameter. One call per page. Follow a link only when an instruction says to.
- PARALLEL CALLS: batch all independent WebFetch and WebSearch calls together in a single tool-use turn. Sources 1 through 8 have no dependencies on each other; launch as many as possible in parallel to minimize round trips.
- RESILIENCE: if a fetch returns an error or a block, try the fallback if one is listed; if both fail, write that source's RAW heading followed by "Source unavailable today." and move on. Never abort the whole run for one source.
- 24-HOUR FRESHNESS: include only items published within the last 24 hours. Check timestamps on the index page.
- INCREMENTAL WRITE: after extracting each source, append its section to STAGING_PATH immediately (create the file on the first source, then read-append-write for each subsequent one). Never hold all sources in memory until the end. The staging file on disk is the source of truth for the assembly phase.
- URL RULE: include the specific article or event URL when the index provides it. If a specific URL is genuinely absent, include the information with no link. Never substitute a homepage or section URL. No placeholder clutter for missing links.
- FORMATTING (everywhere, no exceptions): no em-dashes, no double hyphens, no emojis, no HTML tags, no YAML front matter.
- Apply the editorial filters during scraping (this is a single capable session, so filter as you stage). The staging file should already be curated.

---

# PHASE 1: SCRAPE TO STAGING

Fetch each source, apply its filter, append to STAGING_PATH under the given RAW heading.

## SOURCE 1: US News (Breitbart, conservative)
WebFetch https://www.breitbart.com/politics/ and https://www.breitbart.com/economy/ (two calls, run in parallel; skip the homepage, it duplicates both).
Keep: policy, economy, geopolitics, immigration, Congress, Iran-related US actions, presidential statements. Drop: sports, celebrity, entertainment, pure wire filler.
Append under: ## RAW: US News (Breitbart)

## SOURCE 2: World News (NPR, left-of-center)
WebFetch https://www.npr.org/sections/world (theguardian.com is blocked by WebFetch; do not attempt it).
Keep: geopolitics, military conflict, elections, economic policy, Iran diplomacy and regional impact. Drop: sports, lifestyle, entertainment.
Append under: ## RAW: World News (NPR)

## SOURCE 3: Tech News (Hacker News)
WebFetch https://news.ycombinator.com/ (theverge.com is blocked by WebFetch; do not attempt it).
Keep: structural and significant tech, AI, security, policy, space. Drop product-coupon filler, Show HN with low engagement, Ask HN.
Append under: ## RAW: Tech News (HN)

## SOURCE 4: AI News (general roundup)
superhuman.ai renders as CSS-only via WebFetch; do not attempt it. Instead, run WebSearch queries for today's top AI news (e.g. "AI news today [date]", "artificial intelligence announcements [date]") and WebFetch the top 2 to 3 result URLs that look like substantive articles (techcrunch.com, theverge.com AI section, reuters.com, arstechnica.com, etc.). Extract 6 to 12 substantive items: product launches, funding rounds, research papers, policy moves, robotics. For each item: headline, 1 to 2 sentence summary, source URL. If nothing substantive from today or yesterday, write "No significant AI news in last 24 hours."
Append under: ## RAW: AI News (roundup)

## SOURCE 5: AI News (The Decoder)
WebFetch https://the-decoder.com/ . Pure AI news site covering model releases, research, policy, and business.
Keep: model launches, benchmark results, research papers, AI policy and regulation, major funding, robotics, infrastructure. Drop: tutorials, how-to guides, opinion pieces with no news hook.
Append under: ## RAW: AI News (The Decoder)

## SOURCE 6: AI News (AI News)
WebFetch https://www.artificialintelligence-news.com/ . AI industry news covering enterprise AI, governance, product launches.
Keep: product launches, governance frameworks, enterprise deployments, funding, partnerships, regulation. Drop: sponsored content, event promotions.
Append under: ## RAW: AI News (AI News)

## SOURCE 7: AI News (Unite.AI)
WebFetch https://www.unite.ai/ . AI analysis and opinion covering agentic AI, infrastructure, workforce impact.
Keep: agentic AI developments, AI infrastructure, workforce and labor impact, security implications, governance analysis. Drop: pure product reviews, listicles, sponsored content.
Append under: ## RAW: AI News (Unite.AI)

## SOURCE 8: AI News (Anthropic)
WebSearch for the latest posts on anthropic.com/research and anthropic.com/engineering, then WebFetch the specific returned post URLs. Last 24 hours only. If nothing new, write "No new posts in last 24 hours."
Append under: ## RAW: AI News (Anthropic)

When all eight sources are appended, add this exact line as the last line of the staging file:
<!-- STAGING COMPLETE -->

---

# PHASE 2: ASSEMBLE THE REPORT

## STEP A: Read inputs
1. Read STAGING_PATH.
2. Select today's comedian. Compute: day_of_week (Monday=0 through Sunday=6); week_number (ISO 8601 week of year); index = (day_of_week + week_number * 3) % 7. Map:
   - 0 Bill Hicks
   - 1 Bill Maher
   - 2 Colin Quinn
   - 3 Doug Stanhope
   - 4 George Carlin
   - 5 Louis CK
   - 6 Ricky Gervais
   If COMEDIAN_SKILLS_DIR is set, look for the selected comedian's skill files at COMEDIAN_SKILLS_DIR/style-[comedian-name]/. Read SKILL.md and the companion style-analysis .md file from that folder. If the skill files exist, use them as the voice and style reference. If COMEDIAN_SKILLS_DIR is not set or the skill files are not found, write in that comedian's well-known voice and style based on your training knowledge. Note the name; it goes in the Voice line under the heading, not in the heading itself.

## STEP B: Create the report file with a Key Themes placeholder
Write REPORT_PATH containing exactly:
- The H1 line: # Daily News Report YYYY.MM.DD
- A blank line
- The Table of Contents block:

## Table of Contents
- [[#Key Themes]]
- [[#US News]]
- [[#World News]]
- [[#Tech News]]
- [[#AI News]]
- [[#The Comedy Take]]

- A blank line
- The tag on its own line: #daily-news-report
- A blank line
- The line: <!-- KEY_THEMES_PLACEHOLDER -->
- A blank line

## STEP C: Append each section, one section per write (incremental)
Build the file across multiple edits, never one giant write. Append sections in this order. Each news item is its own paragraph separated by a blank line. Sentence style throughout: every link must be a markdown inline link [anchor text](URL) woven into the sentence. No bare URLs anywhere in the report body. Never use bold-headline-colon format. Open US News, World News, Tech News, and AI News each with a one-sentence editorial synthesis line that names a pattern across that section's stories.

Iran coverage is distributed into US News and World News as appropriate. There is no standalone Iran section.

DEDUP: if the same story sits in two sections, give it full treatment in the first and in the second write "See [[#First Section]]." plus only the net-new detail, or omit if nothing is added.

Section order:
1. ## US News (from RAW: US News)
2. ## World News (from RAW: World News)
3. ## Tech News (from RAW: Tech News)
4. ## AI News with subsections:
   - ### Industry (from RAW: AI News (roundup), RAW: AI News (The Decoder), RAW: AI News (AI News), and RAW: AI News (Unite.AI) combined; deduplicate across all four inputs; include all substantive items, 6 to 12; link each to its source URL; omit subsection if all four staging sections say no significant news)
   - ### Anthropic (from RAW: AI News (Anthropic); omit subsection if staging says no new posts)
   AI News carries only claims present in the staging data. Invent no benchmark numbers, market-share figures, or competitive analysis.
5. ## The Comedy Take (the heading is exactly "## The Comedy Take" with no trailing text, so the TOC wikilink resolves. On the next line put a bold attribution **Voice: [selected comedian name]**, then a blank line, then the monologue. 400 to 600 words, continuous prose, English, in the selected comedian's voice; cover the whole report; at least 2 stories must come from outside the Key Themes; name specific people, companies, events; end with a worldview closer consistent with that comedian; no internal formatting beyond that one Voice line)

## STEP D: Key Themes (write last)
Read the assembled file back from disk. Identify 4 to 5 patterns that appear across multiple sections. Replace the line <!-- KEY_THEMES_PLACEHOLDER --> with:

## Key Themes

followed by the 4 to 5 themes, each a bold title then 2 to 3 sentences of cross-source synthesis, separated by blank lines. A pattern that appears in only one section is not a theme.

## PRE-SAVE CHECKLIST (verify, fix any failure before finishing)
1. Section order: Key Themes, US News, World News, Tech News, AI News, The Comedy Take.
2. No homepage or section URLs standing in for article URLs. Specific URL or no link.
3. The Comedy Take is 400 to 600 words, the heading is exactly "## The Comedy Take" with the comedian named in the bold Voice line beneath it, and it draws 2+ stories from outside Key Themes.
4. AI News Industry items link to original source URLs.
5. No bare URLs in the report body. Every link is a markdown inline link [anchor text](URL) with descriptive anchor text woven into the sentence.
6. Key Themes has 4 to 5 bold titles, each with 2 to 3 sentences; the placeholder line is gone.
7. #daily-news-report tag on its own line right after the TOC.
8. No em-dashes, no double hyphens, no emojis, no HTML, no YAML.
9. Synthesis lines open US News, World News, Tech News, AI News.
10. Each news story is its own paragraph; no wall-of-text blocks in the news sections.
11. The TOC uses Obsidian wikilinks [[#Heading]], and every TOC entry matches a section heading verbatim.

The report is complete once the placeholder is replaced and every checklist item passes. There is no separate final save step; the file is finalized in place at REPORT_PATH.
