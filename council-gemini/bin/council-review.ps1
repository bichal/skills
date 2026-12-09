# council-review.ps1 — versión NATIVA de Windows (PowerShell 5.1+ y 7). Equivale a council-review (bash).
# Uso: council-review.ps1 [-c "contexto"] [-Check] [args de git diff]   (sin args: git diff HEAD)
param(
  [Alias('c')][string]$Context = '',
  [switch]$Check,
  [Parameter(ValueFromRemainingArguments = $true)][string[]]$GitArgs
)
$ErrorActionPreference = 'Stop'
$utf8 = New-Object System.Text.UTF8Encoding($false)
[Console]::OutputEncoding = $utf8; $OutputEncoding = $utf8

$missing = @(); foreach ($n in 'agy', 'git') { if (-not (Get-Command $n -ErrorAction SilentlyContinue)) { $missing += $n } }
if ($Check) {
  $m = if ($missing.Count) { $missing -join ' ' } else { 'none' }
  Write-Output "os=Windows missing=$m"; exit ([int]($missing.Count -gt 0))
}
if ($missing.Count) { [Console]::Error.WriteLine("COUNCIL_MISSING: " + ($missing -join ' ')); exit 3 }

git rev-parse --git-dir *> $null
if ($LASTEXITCODE -ne 0) { [Console]::Error.WriteLine('No es un repo git'); exit 2 }
if ($GitArgs -and $GitArgs[0] -eq '--') { $GitArgs = $GitArgs | Select-Object -Skip 1 }
$diff = if ($GitArgs) { (git diff @GitArgs) -join "`n" } else { (git diff HEAD) -join "`n" }
if (-not $diff) { [Console]::Error.WriteLine('Sin cambios que revisar'); exit 0 }
$max = 20000   # Windows limita la línea de comandos a ~32 KB
if ($diff.Length -gt $max) { $diff = $diff.Substring(0, $max) + "`n[... diff truncado; revisa el resto con git diff ...]" }

function ConvertTo-WinArg([string]$s) {   # reglas de CommandLineToArgvW
  if ($s -eq '') { return '""' }
  $s = [regex]::Replace($s, '(\\*)"', '$1$1\"')
  $s = [regex]::Replace($s, '(\\+)$', '$1$1')
  return '"' + $s + '"'
}

# ---- Selección de modelo/esfuerzo: solo bolsa Gemini, nunca xhigh/max ----
$state = Join-Path $HOME '.cache/council'; New-Item -ItemType Directory -Force -Path $state | Out-Null
$changed = @($diff -split "`n" | Where-Object { $_ -match '^[+-]' -and $_ -notmatch '^(\+\+\+|---)' })
$lines = $changed.Count
$sens = [bool]($diff -match '(?i)eval\(|exec\(|os\.system|subprocess|shell=True|passw|secret|token|crypto|auth|sql|chmod|sudo|rm -rf')
$eff = 'low'; $fam = 'hydrogen'
if ($lines -ge 600 -or $sens) { $eff = 'high'; $fam = 'neon' } elseif ($lines -ge 120) { $eff = 'medium'; $fam = 'carbon' }
if ($env:COUNCIL_FAMILY) { $fam = $env:COUNCIL_FAMILY }
function Get-AgyText([string[]]$a) {   # ejecuta agy con stdin cerrado y devuelve stdout
  $i = New-Object System.Diagnostics.ProcessStartInfo; $i.FileName = (Get-Command agy).Source
  $i.Arguments = ($a | ForEach-Object { ConvertTo-WinArg $_ }) -join ' '
  $i.UseShellExecute = $false; $i.CreateNoWindow = $true; $i.RedirectStandardInput = $true; $i.RedirectStandardOutput = $true; $i.RedirectStandardError = $true
  $i.StandardOutputEncoding = $utf8
  $pr = [System.Diagnostics.Process]::Start($i); $pr.StandardInput.Close()
  $o = $pr.StandardOutput.ReadToEndAsync(); $null = $pr.StandardError.ReadToEndAsync()
  if (-not $pr.WaitForExit(60000)) { $pr.Kill() }; return $o.Result
}
$usage = (Get-AgyText @('usage')) -split "`r?`n"
function Get-Quota([string]$k) { foreach ($l in $usage) { $f = $l -split "`t"; if ($f[0] -eq 'Gemini Models' -and $f[1] -like "*$k*") { return [int]($f[2] -replace '%', '') } }; return 100 }
$q5 = Get-Quota 'Five Hour'; $qw = Get-Quota 'Weekly'
$minQ = if ($env:COUNCIL_MIN_QUOTA) { [int]$env:COUNCIL_MIN_QUOTA } else { 10 }
if ($q5 -lt $minQ -or $qw -lt 5) { [Console]::Error.WriteLine("Council omitido: cuota Gemini baja (5h=$q5%, semana=$qw%)"); exit 0 }
if ($q5 -lt 30 -or $qw -lt 15) { $eff = 'low'; $fam = 'hydrogen' }
$mf = Join-Path $state 'models.txt'
if (-not (Test-Path $mf) -or ((Get-Date) - (Get-Item $mf).LastWriteTime).TotalMinutes -gt 360) {
  $ml = (Get-AgyText @('models')) -split "`r?`n" | ForEach-Object { ($_ -split "`t")[0] } | Where-Object { $_ -like 'gemini-*' }
  if ($ml) { Set-Content -Path $mf -Value $ml }
}
$ok = @(Get-Content $mf -ErrorAction SilentlyContinue | Where-Object { $_ -match '^gemini-\d+(\.\d+)?-[a-z0-9]+-(low|medium|high)$' })
function Get-Newest($list) { $list | Sort-Object { [version]((($_ -split '-')[1]) + $(if ((($_ -split '-')[1]) -notmatch '\.') { '.0' } else { '' })) } | Select-Object -Last 1 }
$model = $env:COUNCIL_MODEL
if (-not $model) {
  foreach ($e in @($eff, 'medium', 'low')) { $c = Get-Newest ($ok | Where-Object { $_ -like "*-$fam-$e" }); if ($c) { $model = $c; break } }
  if (-not $model) { $model = Get-Newest ($ok | Where-Object { $_ -like "*-$eff" }) }   # modelo Gemini más nuevo disponible
}
if (-not $model -or $model -match '(xhigh|max)$' -or $model -match '^(claude|gpt)-') { [Console]::Error.WriteLine('Council: sin modelo Gemini adecuado'); exit 0 }
[Console]::Error.WriteLine("Council: modelo=$model (líneas=$lines, sensible=$([int]$sens), cuota5h=$q5%, semana=$qw%)")
if ($env:COUNCIL_DRYRUN -eq '1') { exit 0 }
if (-not $Context) { $Context = 'no indicado' }
$prompt = "Eres revisor de código. No uses herramientas ni ejecutes comandos: todo lo necesario está en el diff de abajo. No modifiques nada. Revisa el diff buscando bugs de correctitud, casos límite, seguridad, regresiones y problemas de mantenimiento. Ignora estilo menor. Si no hay problemas reales, verdict=ok y findings vacío. Responde en español.`nContexto de la tarea: $Context`n`nDIFF:`n$diff"

$timeout = if ($env:COUNCIL_TIMEOUT) { [int]$env:COUNCIL_TIMEOUT } else { 300 }
$schema = Join-Path $HOME '.local/share/council/review.schema.json'
$argv = @('-p', $prompt, '--model', $model, '--mode', 'plan', '--output-format', 'json', '--json-schema', $schema, '--print-timeout', "${timeout}s")

$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = (Get-Command agy).Source
$psi.Arguments = ($argv | ForEach-Object { ConvertTo-WinArg $_ }) -join ' '
$psi.UseShellExecute = $false; $psi.CreateNoWindow = $true
$psi.RedirectStandardInput = $true; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
$psi.StandardOutputEncoding = $utf8; $psi.StandardErrorEncoding = $utf8
$p = [System.Diagnostics.Process]::Start($psi)
$p.StandardInput.Close()                         # equivale a </dev/null: evita cuelgues sin TTY
$out = $p.StandardOutput.ReadToEndAsync(); $err = $p.StandardError.ReadToEndAsync()
if (-not $p.WaitForExit(($timeout + 30) * 1000)) { $p.Kill(); [Console]::Error.WriteLine('Council: timeout'); exit 124 }
[Console]::Out.Write($out.Result)
if ($err.Result) { [Console]::Error.Write($err.Result) }
exit $p.ExitCode
