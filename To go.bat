@echo off
title To go
cd /d "%~dp0"
call "%~dp0_ensure-python.bat" "requests, playwright" "requests playwright" || exit /b 1
"%PY%" "%~dp0maps_itinerary_standalone.py" %*
if errorlevel 1 pause
exit /b
