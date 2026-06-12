@echo off
REM ============================================================
REM  Daily News Report - Claude Code automated run
REM  Fetches news from 8 sources, produces an Obsidian-formatted
REM  daily briefing with US, World, Tech, AI news and comedy take.
REM
REM  Requirements: Claude Code CLI (claude) installed and authenticated.
REM  Usage (interactive): run-daily-news-report.bat
REM  Usage (scheduled):   run-daily-news-report.bat scheduled
REM    The "scheduled" argument skips the end-of-run keypress prompt.
REM ============================================================

cd /d "%~dp0"

REM Create directories if needed
if not exist staging mkdir staging
if not exist reports mkdir reports
if not exist logs mkdir logs

REM Clean up staging files and logs older than 7 days
forfiles /p "%~dp0staging" /m "staging-*.md" /d -7 /c "cmd /c del @path" 2>nul
forfiles /p "%~dp0logs" /m "*.log" /d -7 /c "cmd /c del @path" 2>nul

REM Run the assignment with live progress display
type "%~dp0daily-news-report-assignment.md" | claude -p "Execute the piped assignment now, in full." --model sonnet --allowedTools "Bash,WebFetch,WebSearch,Read,Write,Edit,Glob,Grep,Agent" --verbose --output-format stream-json | powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0render-stream.ps1"

REM Skip the keypress prompt when run unattended (Task Scheduler passes "scheduled").
if /i "%~1"=="scheduled" exit /b 0

echo.
echo === Finished. Press any key to close. ===
pause >nul