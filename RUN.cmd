@echo off
rem Double-click to run MA'AK on the Android emulator.
title MAAK
cd /d "%~dp0"
call tool\run_emulator.cmd
if errorlevel 2 (
  echo No Android emulator is set up on this computer.
  echo In Android Studio open: More Actions, Virtual Device Manager, Create.
)
echo.
echo The app has stopped.
pause
