@echo off
setlocal
cd /d "%~dp0"
set /p "GODOT=Path to Godot executable (without quotes): "
if not exist "%GODOT%" exit /b 1
"%GODOT%" --headless --path "%CD%\game" --editor --import --quit
if errorlevel 1 exit /b 1
"%GODOT%" --headless --path "%CD%\game" --script res://tests/viability_benchmark.gd > "%CD%\docs\BENCHMARK_v0.0.41.log" 2>&1
set "RESULT=%ERRORLEVEL%"
echo Exit code: %RESULT%. See docs\BENCHMARK_v0.0.41.log
pause
exit /b %RESULT%
