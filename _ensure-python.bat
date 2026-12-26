@echo off
REM Finds a Python that has the needed libraries and gives it to the caller in PY and PYW.
REM Uses the Python of this PC if it already has them; otherwise a portable copy under
REM tools\python, downloaded here on first run (no installer, no admin).
REM Called (not run directly) by the launchers:
REM   call _ensure-python.bat "modules to import" "pip packages"

set "PY=python"
set "PYW=pythonw"
set "PY_CHECK=import sys; assert sys.version_info >= (3, 10); import %~1"

REM 1. The Python of this PC. The fake python.exe of the Store fails this check.
python -c "%PY_CHECK%" >nul 2>nul && exit /b 0

REM 2. The portable copy
set "PY_TOOLS=%~dp0tools"
set "PY=%PY_TOOLS%\python\python.exe"
set "PYW=%PY_TOOLS%\python\pythonw.exe"
if exist "%PY%" goto :libraries

echo.
echo Scarico Python portable, circa 25 MB, solo la prima volta...
if not exist "%PY_TOOLS%" mkdir "%PY_TOOLS%"
if exist "%PY_TOOLS%\tmp" rmdir /s /q "%PY_TOOLS%\tmp"
mkdir "%PY_TOOLS%\tmp"
"%SystemRoot%\System32\curl.exe" -L --fail -o "%PY_TOOLS%\tmp\python.tar.gz" "https://github.com/astral-sh/python-build-standalone/releases/download/20250409/cpython-3.12.10%%2B20250409-x86_64-pc-windows-msvc-install_only_stripped.tar.gz" || goto :failed
"%SystemRoot%\System32\tar.exe" -xf "%PY_TOOLS%\tmp\python.tar.gz" -C "%PY_TOOLS%\tmp" || goto :failed
move "%PY_TOOLS%\tmp\python" "%PY_TOOLS%\python" >nul || goto :failed
rmdir /s /q "%PY_TOOLS%\tmp"

:libraries
"%PY%" -c "%PY_CHECK%" >nul 2>nul && exit /b 0
echo Scarico le librerie, solo la prima volta...
"%PY%" -m pip install --disable-pip-version-check --no-warn-script-location %~2 || goto :failed
"%PY%" -c "%PY_CHECK%" && exit /b 0

:failed
echo.
echo Preparazione non riuscita: controlla la connessione e rilancia questo file.
echo.
pause
exit /b 1
