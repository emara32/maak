@echo off
rem Adds the platform folders, then checks and tests the project.
rem Ends with an error when the code does not compile.
cd /d "%~dp0.."
set "PATH=%USERPROFILE%\flutter\bin;%PATH%"
if not exist logs mkdir logs
if not exist pubspec.yaml tar -xf source.zip
if not exist pubspec.yaml exit /b 1
set "LOG=logs\setup.log"
echo [1/4] Preparing Flutter. The first time can take a few minutes...
echo === version > %LOG%
call flutter --version >> %LOG% 2>&1
echo === create >> %LOG%
call flutter create --project-name maak --org com.maak --platforms android,ios,web . >> %LOG% 2>&1
echo [2/4] Downloading packages...
echo === pub get >> %LOG%
call flutter pub get >> %LOG% 2>&1
echo === doctor >> %LOG%
call flutter doctor -v >> %LOG% 2>&1
echo === devices >> %LOG%
call flutter devices >> %LOG% 2>&1
call flutter emulators >> %LOG% 2>&1
echo [3/4] Checking the code...
echo === analyze >> %LOG%
call flutter analyze --no-fatal-infos --no-fatal-warnings >> %LOG% 2>&1
set "RESULT=%ERRORLEVEL%"
echo analyze exit code %RESULT% >> %LOG%
echo [4/4] Testing the 43 screens...
echo === test >> %LOG%
call flutter test --reporter expanded >> %LOG% 2>&1
echo test exit code %ERRORLEVEL% >> %LOG%
echo === finished >> %LOG%
exit /b %RESULT%
