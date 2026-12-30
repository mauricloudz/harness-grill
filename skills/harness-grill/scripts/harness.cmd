@echo off
setlocal
set "SCRIPT_DIR=%~dp0"
set "PY_SCRIPT=%SCRIPT_DIR%harness.py"
set "HG_GUARD="
set "HG_CALL="
if /i "%~1"=="guard" set "HG_GUARD=1"
rem Without `call`, a .bat interpreter shim ends this script and skips :finish. Only the guard needs it: `call`
rem parses the arguments twice, which changes a percent sign or a caret.
if defined HG_GUARD set "HG_CALL=call"

rem HARNESS_PYTHON is a path (spaces allowed) or a command with arguments ("py -3"); it is used without probing.
if defined HARNESS_PYTHON goto :use_override

where py >nul 2>&1
if errorlevel 1 goto :try_python
call py -3 -c "import sys; raise SystemExit(0 if sys.version_info[0] == 3 else 1)" >nul 2>&1
if errorlevel 1 goto :try_python
%HG_CALL% py -3 "%PY_SCRIPT%" %*
goto :finish

:try_python
where python >nul 2>&1
if errorlevel 1 goto :try_python3
call python -c "import sys; raise SystemExit(0 if sys.version_info[0] == 3 else 1)" >nul 2>&1
if errorlevel 1 goto :try_python3
%HG_CALL% python "%PY_SCRIPT%" %*
goto :finish

:try_python3
where python3 >nul 2>&1
if errorlevel 1 goto :no_python
call python3 -c "import sys; raise SystemExit(0 if sys.version_info[0] == 3 else 1)" >nul 2>&1
if errorlevel 1 goto :no_python
%HG_CALL% python3 "%PY_SCRIPT%" %*
goto :finish

:use_override
rem Quotes are dropped first: a quoted value inside `if exist "..."` is a syntax error that aborts the batch.
set "HG_PY=%HARNESS_PYTHON:"=%"
rem A blank value must not run: an empty command would open harness.py through its file association.
set "HG_EXE="
for /f "tokens=1" %%A in ("%HG_PY%") do set "HG_EXE=%%A"
if not defined HG_EXE goto :no_python
if exist "%HG_PY%" goto :run_override_file
%HG_CALL% %HG_PY% "%PY_SCRIPT%" %*
goto :finish

:run_override_file
%HG_CALL% "%HG_PY%" "%PY_SCRIPT%" %*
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
