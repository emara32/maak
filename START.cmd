@echo off
rem Double-click to check, test and run MA'AK on the Android emulator.
title MAAK
cd /d "%~dp0"
call tool\setup.cmd
if errorlevel 1 (
  echo.
  echo The code has errors to fix. They are saved in logs\setup.log
  echo Go back to Claude and say: done
  pause
  exit /b 1
)
echo.
call tool\run_emulator.cmd
if errorlevel 2 (
  echo.
  echo No Android emulator is set up on this computer.
  echo In Android Studio open: More Actions, Virtual Device Manager, Create.
  echo Then double-click START.cmd again.
  pause
  exit /b 2
)
echo.
echo The app has stopped. Go back to Claude and say: done
pause
