@echo off
setlocal
set "SCRIPT_DIR=%~dp0"
set "PY_SCRIPT=%SCRIPT_DIR%harness.py"

where py >nul 2>&1
if %ERRORLEVEL%==0 (
  py -3 -c "import sys" >nul 2>&1
  if %ERRORLEVEL%==0 (
    py -3 "%PY_SCRIPT%" %*
    exit /b %ERRORLEVEL%
  )
)

where python >nul 2>&1
if %ERRORLEVEL%==0 (
  python -c "import sys" >nul 2>&1
  if %ERRORLEVEL%==0 (
    python "%PY_SCRIPT%" %*
    exit /b %ERRORLEVEL%
  )
)

where python3 >nul 2>&1
if %ERRORLEVEL%==0 (
  python3 -c "import sys" >nul 2>&1
  if %ERRORLEVEL%==0 (
    python3 "%PY_SCRIPT%" %*
    exit /b %ERRORLEVEL%
  )
)

echo Error: Python 3 is required to run Harness Grill scripts. Install Python 3 from https://www.python.org/ >&2
exit /b 1
