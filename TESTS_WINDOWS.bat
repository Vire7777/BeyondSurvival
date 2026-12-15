@echo off
setlocal EnableDelayedExpansion
cd /d "%~dp0"
echo SOUPIR: Beyond Survival - tests Godot
set "GODOT="
rem Use the Godot found on the Desktop, otherwise ask for its path.
if exist "%USERPROFILE%\Desktop\Godot_v4.7.2-stable_win64.exe" set "GODOT=%USERPROFILE%\Desktop\Godot_v4.7.2-stable_win64.exe"
if not defined GODOT set /p "GODOT=Path to the Godot 4.7.2 executable (without quotes): "
if not exist "%GODOT%" (
  echo Godot executable not found.
  pause
  exit /b 1
)
"%GODOT%" --headless --path "%CD%\game" --editor --import --quit
if errorlevel 1 (
  echo Import failed.
  pause
  exit /b 1
)
rem Every test runs even if a previous one failed. Tests stop themselves on a
rem script error (watchdog in tests/test_base.gd), so this script cannot hang.
set "FAILED="
for %%T in (run_tests production_smoke mastery_smoke careers_ui_smoke maintenance_supply_smoke maintenance_ui_smoke ui_smoke management_ui_smoke storage_smoke bastion_setup_smoke economy_smoke leader_profile_smoke menu_smoke debug_mode_smoke determinism_smoke economy_loop_smoke scenery_smoke touch_smoke elections_smoke partner_life_smoke stats_smoke) do (
  echo.
  echo ===== %%T =====
  "%GODOT%" --headless --path "%CD%\game" --script res://tests/%%T.gd
  if errorlevel 1 set "FAILED=!FAILED! %%T"
)
echo.
if defined FAILED (
  echo FAILED:!FAILED!
  echo Copy the first FAIL or SCRIPT ERROR above and share it for debugging.
  pause
  exit /b 1
)
echo ALL TESTS PASSED.
pause
exit /b 0
