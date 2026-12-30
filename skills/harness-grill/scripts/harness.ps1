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

# HARNESS_PYTHON is a path (spaces allowed) or a command with arguments ("py -3").
function Split-HarnessOverride {
  $v = $env:HARNESS_PYTHON.Replace('"', '').Trim()
  if (-not $v) { return }
  $isFile = $false
  # Test-Path throws on illegal characters in Windows PowerShell 5.1
  try { $isFile = Test-Path -LiteralPath $v -PathType Leaf } catch { $isFile = $false }
  if ($isFile) { return $v }
  return ($v -split '\s+')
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
    $parts = @(Split-HarnessOverride)
    if ($parts.Count -gt 0) {
      $exe = $parts[0]
      $prefix = @($parts | Select-Object -Skip 1)
    }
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

try {
  Invoke-HarnessPython -ForwardArgs $args
} catch {
  # An unexpected error would end with exit 1, which a host treats as non-blocking.
  if ($args.Count -gt 0 -and $args[0] -eq "guard") {
    [Console]::Error.WriteLine("Blocked: the Harness Grill launcher failed; failing closed. $($_.Exception.Message)")
    Write-Output "Blocked by Harness Grill: launcher failed; failing closed."
    exit 2
  }
  throw
}
