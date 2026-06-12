# Readable renderer for: claude -p --output-format stream-json
# Reads stream-json lines on stdin and prints human-readable progress.
# Display only. It does not affect the run. Unrecognized events are skipped.
$ErrorActionPreference = 'SilentlyContinue'
while ($null -ne ($line = [Console]::In.ReadLine())) {
  if ([string]::IsNullOrWhiteSpace($line)) { continue }
  try { $o = $line | ConvertFrom-Json } catch { continue }
  switch ($o.type) {
    'system' {
      if     ($o.subtype -eq 'init')      { Write-Host ("[start] model {0}" -f $o.model) -ForegroundColor DarkGray }
      elseif ($o.subtype -eq 'api_retry') { Write-Host ("[retry] attempt {0} ({1})" -f $o.attempt, $o.error) -ForegroundColor Yellow }
    }
    'assistant' {
      foreach ($b in $o.message.content) {
        if ($b.type -eq 'text' -and $b.text) {
          Write-Host $b.text -ForegroundColor Gray
        }
        elseif ($b.type -eq 'tool_use') {
          $arg = ''
          if     ($b.input.url)       { $arg = [string]$b.input.url }
          elseif ($b.input.file_path) { $arg = [string]$b.input.file_path }
          elseif ($b.input.path)      { $arg = [string]$b.input.path }
          elseif ($b.input.command)   { $arg = [string]$b.input.command }
          elseif ($b.input.query)     { $arg = [string]$b.input.query }
          if ($arg.Length -gt 100) { $arg = $arg.Substring(0,100) + '...' }
          Write-Host ("  -> {0}  {1}" -f $b.name, $arg) -ForegroundColor Cyan
        }
      }
    }
    'result' {
      Write-Host ""
      Write-Host ("[done] {0}" -f $o.subtype) -ForegroundColor Green
      if ($o.total_cost_usd) { Write-Host ("  cost: `$$($o.total_cost_usd)") -ForegroundColor DarkGray }
    }
  }
}
