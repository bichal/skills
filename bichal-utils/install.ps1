# Installs the agy-council skill and hook on native Windows (PowerShell 5.1+). Idempotent. Untested on real Windows.
$ErrorActionPreference = 'Stop'
$src = $PSScriptRoot
$bin = Join-Path $HOME '.local/bin'; $share = Join-Path $HOME '.local/share/agy'; $sk = Join-Path $HOME '.claude/skills/agy-council'; $st = Join-Path $HOME '.claude/settings.json'
New-Item -ItemType Directory -Force -Path $bin, $share, $sk, (Split-Path $st) | Out-Null
Copy-Item "$src/scripts/*.ps1" $bin -Force
Copy-Item "$src/share/agy-review.schema.json" $share -Force
Copy-Item "$src/skills/agy-council/SKILL.md" $sk -Force
Write-Host 'Scripts, schema and skills installed.'
if (-not (Test-Path $st)) { '{}' | Set-Content $st -Encoding UTF8 }
$raw = Get-Content $st -Raw
if ($raw -match 'agy-council-auto') { Write-Host 'Stop hook already registered.' }
else {
  Copy-Item $st "$st.bak" -Force
  $cfg = $raw | ConvertFrom-Json
  $cmd = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.local\bin\agy-council-auto.ps1"'
  $entry = [pscustomobject]@{ hooks = @([pscustomobject]@{ type = 'command'; command = $cmd; timeout = 300; statusMessage = 'agy council: review...' }) }
  if (-not $cfg.PSObject.Properties['hooks']) { $cfg | Add-Member hooks ([pscustomobject]@{}) }
  $old = if ($cfg.hooks.PSObject.Properties['Stop']) { @($cfg.hooks.Stop) } else { @() }
  $cfg.hooks | Add-Member -Force Stop (@($old) + $entry)
  $json = $cfg | ConvertTo-Json -Depth 20
  [System.IO.File]::WriteAllText($st, $json, (New-Object System.Text.UTF8Encoding($false)))
  Write-Host "Stop hook added to $st (backup: $st.bak)."
}
if (-not (Get-Command agy -ErrorAction SilentlyContinue)) { Write-Host 'agy (Antigravity CLI) missing: Claude will ask whether to install it when you use agy-council.' }
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Write-Host 'git missing.' }
