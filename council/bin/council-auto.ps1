# council-auto.ps1 — hook Stop NATIVO de Windows. Equivale a council-auto (bash).
# Entorno: COUNCIL_MIN_LINES (40), COUNCIL_MAX_ROUNDS (2), COUNCIL_OFF=1. Excluir repo: fichero .nocouncil en su raíz.
$ErrorActionPreference = 'SilentlyContinue'
if ($env:COUNCIL_OFF -eq '1') { exit 0 }
$utf8 = New-Object System.Text.UTF8Encoding($false)
[Console]::InputEncoding = $utf8; [Console]::OutputEncoding = $utf8; $OutputEncoding = $utf8
try { $in = [Console]::In.ReadToEnd() | ConvertFrom-Json } catch { exit 0 }
if ($in.stop_hook_active -eq $true) { exit 0 }                       # evita bucles
$sid = if ($in.session_id) { [string]$in.session_id } else { 'nosession' }
if ($in.cwd) { Set-Location -LiteralPath $in.cwd }
if (-not (Get-Command git)) { exit 0 }
$root = git rev-parse --show-toplevel 2>$null
if (-not $root) { exit 0 }
if (Test-Path -LiteralPath (Join-Path $root '.nocouncil')) { exit 0 }
$state = Join-Path $HOME '.cache/council'; New-Item -ItemType Directory -Force -Path $state | Out-Null
if (Test-Path (Join-Path $state 'declined')) { exit 0 }               # el usuario dijo "no instalar"

$lines = 0
git diff HEAD --numstat | ForEach-Object { $f = $_ -split "`t"; if ($f[0] -match '^\d+$') { $lines += [int]$f[0] + [int]$f[1] } }
$min = if ($env:COUNCIL_MIN_LINES) { [int]$env:COUNCIL_MIN_LINES } else { 40 }
if ($lines -lt $min) { exit 0 }

if (-not (Get-Command agy)) {
  $asked = Join-Path $state "asked-$sid"; if (Test-Path $asked) { exit 0 }; New-Item -ItemType File -Path $asked | Out-Null
  @{ decision = 'block'; reason = 'Council no puede revisar este cambio: faltan agy. Antes de seguir, usa AskUserQuestion para preguntar al usuario si quiere instalarlo (si, no) y sigue los pasos de la skill council. No instales nada sin su si.' } | ConvertTo-Json -Compress
  exit 0
}
$diffText = (git diff HEAD) -join "`n"
$hash = ($diffText | git hash-object --stdin)
if (Test-Path (Join-Path $state "seen-$hash")) { exit 0 }             # ya revisado
$roundsF = Join-Path $state "rounds-$sid"
$rounds = if (Test-Path $roundsF) { [int](Get-Content $roundsF -Raw) } else { 0 }
$maxR = if ($env:COUNCIL_MAX_ROUNDS) { [int]$env:COUNCIL_MAX_ROUNDS } else { 2 }
if ($rounds -ge $maxR) { exit 0 }
Set-Content -Path $roundsF -Value ($rounds + 1); New-Item -ItemType File -Force -Path (Join-Path $state "seen-$hash") | Out-Null

Push-Location $root
$raw = & (Join-Path $PSScriptRoot 'council-review.ps1') -Context "Revisión automática tras un cambio de $lines líneas" 2>$null
Pop-Location
try { $res = ($raw -join "`n") | ConvertFrom-Json } catch { exit 0 }
$so = $res.structured_output; if (-not $so) { exit 0 }
$important = @($so.findings | Where-Object { $_.severity -eq 'high' -or $_.severity -eq 'medium' })
if ($important.Count -eq 0) { @{ systemMessage = "Council (Gemini): sin problemas relevantes en $lines líneas." } | ConvertTo-Json -Compress; exit 0 }
$items = $important | ForEach-Object { "- [$($_.severity)] $($_.file):$(if ($_.line) { $_.line } else { '?' }) $($_.issue) -> $($_.suggestion)" }
$reason = "Council (Gemini) revisó el diff y reporta:`n$($so.summary)`n`n" + ($items -join "`n") + "`n`nVerifica cada hallazgo contra el código antes de aceptarlo (Gemini puede equivocarse); corrige los reales y explica al usuario cuáles descartas y por qué."
@{ decision = 'block'; reason = $reason } | ConvertTo-Json -Compress
exit 0
