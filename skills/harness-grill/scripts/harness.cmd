@echo off
setlocal
set "SCRIPT_DIR=%~dp0"
set "PY_SCRIPT=%SCRIPT_DIR%harness.py"
set "HG_GUARD="
if /i "%~1"=="guard" set "HG_GUARD=1"

rem HARNESS_PYTHON overrides interpreter discovery and is used without probing.
if defined HARNESS_PYTHON goto :use_override

where py >nul 2>&1
if errorlevel 1 goto :try_python
py -3 -c "import sys; raise SystemExit(0 if sys.version_info[0] == 3 else 1)" >nul 2>&1
if errorlevel 1 goto :try_python
py -3 "%PY_SCRIPT%" %*
goto :finish

:try_python
where python >nul 2>&1
if errorlevel 1 goto :try_python3
python -c "import sys; raise SystemExit(0 if sys.version_info[0] == 3 else 1)" >nul 2>&1
if errorlevel 1 goto :try_python3
python "%PY_SCRIPT%" %*
goto :finish

:try_python3
where python3 >nul 2>&1
if errorlevel 1 goto :no_python
python3 -c "import sys; raise SystemExit(0 if sys.version_info[0] == 3 else 1)" >nul 2>&1
if errorlevel 1 goto :no_python
python3 "%PY_SCRIPT%" %*
goto :finish

:use_override
"%HARNESS_PYTHON%" "%PY_SCRIPT%" %*
goto :finish

:no_python
if defined HG_GUARD goto :guard_no_python
echo Error: Python 3 is required to run Harness Grill scripts. Install Python 3 from https://www.python.org/ ^(or set HARNESS_PYTHON^) >&2
exit /b 1

:guard_no_python
echo Blocked: no working Python 3 found to evaluate Harness Grill guardrails ^(set HARNESS_PYTHON to override^). >&2
echo Blocked by Harness Grill: no working Python 3 found to evaluate guardrails.
exit /b 2

:finish
rem Capture the exit code on its own line: %ERRORLEVEL% is expanded when the line is parsed.
set "HG_RC=%ERRORLEVEL%"
if not defined HG_GUARD exit /b %HG_RC%
if "%HG_RC%"=="0" exit /b 0
if "%HG_RC%"=="2" exit /b 2
echo Blocked: the Harness Grill guard failed with exit code %HG_RC%; failing closed. >&2
echo Blocked by Harness Grill: guard failed with exit code %HG_RC%; failing closed.
exit /b 2
