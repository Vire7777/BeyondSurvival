@echo off
setlocal
cd /d "%~dp0"
set "GODOT="
if exist "%USERPROFILE%\Desktop\Godot_v4.7.2-stable_win64.exe" set "GODOT=%USERPROFILE%\Desktop\Godot_v4.7.2-stable_win64.exe"
if not defined GODOT set /p "GODOT=Path to Godot executable (without quotes): "
if not exist "%GODOT%" exit /b 1
"%GODOT%" --headless --path "%CD%\game" --editor --import --quit
if errorlevel 1 exit /b 1
"%GODOT%" --headless --path "%CD%\game" --script res://tests/viability_benchmark.gd > "%CD%\docs\BENCHMARK_latest.log" 2>&1
set "RESULT=%ERRORLEVEL%"
echo Exit code: %RESULT%. See docs\BENCHMARK_latest.log
pause
exit /b %RESULT%
