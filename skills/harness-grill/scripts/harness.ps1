#!/usr/bin/env pwsh
$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$PyScript = Join-Path $ScriptDir "harness.py"
$ProbeCode = 'import sys; raise SystemExit(0 if sys.version_info[0] == 3 else 1)'

function Test-HarnessPython {
  param([string]$Exe, [string[]]$Prefix)
  if (-not (Get-Command $Exe -ErrorAction SilentlyContinue)) { return $false }
  try {
    & $Exe @Prefix -c $ProbeCode 2>$null | Out-Null
    return ($LASTEXITCODE -eq 0)
  } catch {
    return $false
  }
}

function Exit-Harness {
  param([int]$Code, [bool]$IsGuard)
  # The guard must only ever exit 0 (allow) or 2 (block): any other code is a
  # non-blocking hook error for the host, so convert it into a block.
  if ($IsGuard -and $Code -ne 0 -and $Code -ne 2) {
    [Console]::Error.WriteLine("Blocked: the Harness Grill guard failed with exit code $Code; failing closed.")
    Write-Output "Blocked by Harness Grill: guard failed with exit code $Code; failing closed."
    exit 2
  }
  exit $Code
}

function Invoke-HarnessPython {
  param([string[]]$ForwardArgs)

  $isGuard = ($ForwardArgs.Count -gt 0 -and $ForwardArgs[0] -eq "guard")
  $exe = $null
  $prefix = @()

  if ($env:HARNESS_PYTHON) {
    $exe = $env:HARNESS_PYTHON
  } elseif (Test-HarnessPython -Exe "py" -Prefix @("-3")) {
    $exe = "py"; $prefix = @("-3")
  } elseif (Test-HarnessPython -Exe "python" -Prefix @()) {
    $exe = "python"
  } elseif (Test-HarnessPython -Exe "python3" -Prefix @()) {
    $exe = "python3"
  }

  if (-not $exe) {
    if ($isGuard) {
      [Console]::Error.WriteLine("Blocked: no working Python 3 found to evaluate Harness Grill guardrails (set HARNESS_PYTHON to override).")
      Write-Output "Blocked by Harness Grill: no working Python 3 found to evaluate guardrails."
      exit 2
    }
    [Console]::Error.WriteLine("Error: Python 3 is required to run Harness Grill scripts. Install Python 3 from https://www.python.org/ (or set HARNESS_PYTHON).")
    exit 1
  }

  $code = 1
  try {
    & $exe @prefix $PyScript @ForwardArgs
    if ($null -ne $LASTEXITCODE) { $code = [int]$LASTEXITCODE }
  } catch {
    [Console]::Error.WriteLine("Harness Grill: failed to run '$exe': $($_.Exception.Message)")
    $code = 1
  }
  Exit-Harness -Code $code -IsGuard $isGuard
}

Invoke-HarnessPython -ForwardArgs $args
