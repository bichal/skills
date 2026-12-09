# Instala council en Windows nativo (PowerShell 5.1+). Idempotente. Sin probar en Windows real.
$ErrorActionPreference = 'Stop'
$src = $PSScriptRoot
$bin = Join-Path $HOME '.local/bin'; $share = Join-Path $HOME '.local/share/council'; $sk = Join-Path $HOME '.claude/skills/council'; $st = Join-Path $HOME '.claude/settings.json'
New-Item -ItemType Directory -Force -Path $bin, $share, $sk, (Split-Path $st) | Out-Null
Copy-Item "$src/bin/*.ps1" $bin -Force
Copy-Item "$src/share/review.schema.json" $share -Force
Copy-Item "$src/skills/council/SKILL.md" $sk -Force
Write-Host 'Scripts, esquema y skill instalados.'
if (-not (Test-Path $st)) { '{}' | Set-Content $st -Encoding UTF8 }
$raw = Get-Content $st -Raw
if ($raw -match 'council-auto') { Write-Host 'Hook Stop ya registrado.' }
else {
  Copy-Item $st "$st.bak" -Force
  $cfg = $raw | ConvertFrom-Json
  $cmd = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.local\bin\council-auto.ps1"'
  $entry = [pscustomobject]@{ hooks = @([pscustomobject]@{ type = 'command'; command = $cmd; timeout = 300; statusMessage = 'Council: revisión con Gemini...' }) }
  if (-not $cfg.PSObject.Properties['hooks']) { $cfg | Add-Member hooks ([pscustomobject]@{}) }
  $old = if ($cfg.hooks.PSObject.Properties['Stop']) { @($cfg.hooks.Stop) } else { @() }
  $cfg.hooks | Add-Member -Force Stop (@($old) + $entry)
  $json = $cfg | ConvertTo-Json -Depth 20
  [System.IO.File]::WriteAllText($st, $json, (New-Object System.Text.UTF8Encoding($false)))
  Write-Host "Hook Stop añadido a $st (copia: $st.bak)."
}
if (-not (Get-Command agy -ErrorAction SilentlyContinue)) { Write-Host 'Falta agy (Antigravity CLI): al usar council, Claude te preguntará si instalarlo.' }
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Write-Host 'Falta git.' }
