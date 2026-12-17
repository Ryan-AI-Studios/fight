@echo off
setlocal
cd /d "%~dp0"
set "SHOWDOWN_GODOT=%~dp0.local\godot\4.8-stable\Godot_v4.8-stable_win64.exe"
if exist "%SHOWDOWN_GODOT%" goto play
node tools\verify.mjs --setup
if errorlevel 1 goto failed
if not exist "%SHOWDOWN_GODOT%" goto failed
:play
"%SHOWDOWN_GODOT%" --path "%~dp0game"
if errorlevel 1 goto failed
exit /b 0
:failed
echo.
echo The show could not start. Review the error above.
pause
exit /b 1
