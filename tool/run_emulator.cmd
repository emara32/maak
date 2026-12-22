@echo off
rem Starts the Android emulator and runs the app on it.
rem Exit code 2 means that no emulator is set up.
cd /d "%~dp0.."
set "PATH=%USERPROFILE%\flutter\bin;%PATH%"
if not exist logs mkdir logs
set "LOG=logs\emulator.log"
echo === emulator > %LOG%

set "SDK=%LOCALAPPDATA%\Android\Sdk"
if not exist "%SDK%\emulator\emulator.exe" if defined ANDROID_HOME set "SDK=%ANDROID_HOME%"
set "ADB=%SDK%\platform-tools\adb.exe"
set "EMU=%SDK%\emulator\emulator.exe"
if not exist "%EMU%" goto none
if not exist "%ADB%" goto none

"%ADB%" devices | findstr /b "emulator-" >nul && goto wait

set "AVD="
"%EMU%" -list-avds 2>nul | findstr /v /b "INFO WARNING ERROR" > logs\avds.txt
for /f "usebackq delims=" %%a in ("logs\avds.txt") do if not defined AVD set "AVD=%%a"
if not defined AVD goto none
echo Starting the emulator: %AVD%
echo starting %AVD% >> %LOG%
start "MAAK emulator" /min "%EMU%" -avd "%AVD%"

:wait
echo Waiting for the emulator to be ready...
set /a TRIES=0
:again
"%ADB%" -e shell getprop sys.boot_completed 2>nul | findstr "1" >nul && goto ready
set /a TRIES+=1
if %TRIES% geq 72 goto slow
timeout /t 5 /nobreak >nul
goto again

:ready
set "DEVICE="
"%ADB%" devices | findstr /b "emulator-" > logs\device.txt
for /f "usebackq tokens=1" %%d in ("logs\device.txt") do if not defined DEVICE set "DEVICE=%%d"
echo Building the app. The first time can take 5 to 15 minutes...
echo === run on %DEVICE% >> %LOG%
call flutter run -d %DEVICE% >> %LOG% 2>&1
echo run exit code %ERRORLEVEL% >> %LOG%
exit /b 0

:slow
echo the emulator did not finish starting >> %LOG%
echo The emulator did not finish starting.
exit /b 1

:none
echo no emulator found, sdk: %SDK% >> %LOG%
exit /b 2
