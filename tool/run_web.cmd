@echo off
rem Runs the app in Chrome. Close Chrome to stop it.
cd /d "%~dp0.."
set "PATH=%USERPROFILE%\flutter\bin;%PATH%"
if not exist logs mkdir logs
call flutter run -d chrome > logs\run.log 2>&1
