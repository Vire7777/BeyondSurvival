@echo off
setlocal
cd /d "%~dp0"
echo SOUPIR: Beyond Survival - v0.0.41
set "GODOT="
set /p "GODOT=Path to the Godot 4.7.2 executable (without quotes): "
if not exist "%GODOT%" (
  echo Godot executable not found.
  pause
  exit /b 1
)
"%GODOT%" --headless --path "%CD%\game" --editor --import --quit
if errorlevel 1 goto failed
"%GODOT%" --headless --path "%CD%\game" --script res://tests/run_tests.gd
if errorlevel 1 goto failed
"%GODOT%" --headless --path "%CD%\game" --script res://tests/production_smoke.gd
if errorlevel 1 goto failed
"%GODOT%" --headless --path "%CD%\game" --script res://tests/mastery_smoke.gd
if errorlevel 1 goto failed
"%GODOT%" --headless --path "%CD%\game" --script res://tests/careers_ui_smoke.gd
if errorlevel 1 goto failed
"%GODOT%" --headless --path "%CD%\game" --script res://tests/maintenance_supply_smoke.gd
if errorlevel 1 goto failed
"%GODOT%" --headless --path "%CD%\game" --script res://tests/maintenance_ui_smoke.gd
if errorlevel 1 goto failed
"%GODOT%" --headless --path "%CD%\game" --script res://tests/ui_smoke.gd
if errorlevel 1 goto failed
"%GODOT%" --headless --path "%CD%\game" --script res://tests/storage_smoke.gd
if errorlevel 1 goto failed
"%GODOT%" --headless --path "%CD%\game" --script res://tests/bastion_setup_smoke.gd
if errorlevel 1 goto failed
echo All commands returned zero. Review PASS/FAIL and Godot error messages above.
pause
exit /b 0
:failed
echo A command failed. Copy the first error and share it for debugging.
pause
exit /b 1
