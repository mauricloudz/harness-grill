#!/usr/bin/env pwsh
$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$PyScript = Join-Path $ScriptDir "harness.py"

function Invoke-HarnessPython {
  param([string[]]$ForwardArgs)

  if (Get-Command py -ErrorAction SilentlyContinue) {
    & py -3 -c "import sys" 2>$null
    if ($LASTEXITCODE -eq 0) {
      & py -3 $PyScript @ForwardArgs
      exit $LASTEXITCODE
    }
  }

  foreach ($bin in @("python", "python3")) {
    if (Get-Command $bin -ErrorAction SilentlyContinue) {
      & $bin -c "import sys" 2>$null
      if ($LASTEXITCODE -eq 0) {
        & $bin $PyScript @ForwardArgs
        exit $LASTEXITCODE
      }
    }
  }

  Write-Error "Python 3 is required to run Harness Grill scripts. Install Python 3 from https://www.python.org/"
  exit 1
}

Invoke-HarnessPython -ForwardArgs $args
