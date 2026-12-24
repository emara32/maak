@echo off
rem Prepares the backend the first time, then runs it. Double-click it.
title MA'AK backend
cd /d "%~dp0"
where php >nul 2>nul || goto nophp
where composer >nul 2>nul || goto nophp
if exist vendor goto ready
echo Preparing the backend for the first time. This takes a few minutes...
call composer install --no-interaction || goto failed
:ready
if exist .env goto run
copy .env.example .env >nul
rem A new project starts with SQLite, so MySQL is not needed to try it.
powershell -NoProfile -Command "(Get-Content .env) -replace '^DB_CONNECTION=.*','DB_CONNECTION=sqlite' -replace '^(DB_(HOST|PORT|DATABASE|USERNAME|PASSWORD)=)','# $1' | Set-Content -Encoding ascii .env" || goto failed
if not exist database\database.sqlite type nul > database\database.sqlite
call php artisan key:generate || goto failed
call php artisan storage:link
call php artisan migrate --seed --force || goto failed
:run
start "MA'AK schedule" /min cmd /c php artisan schedule:work
start "MA'AK queue" /min cmd /c php artisan queue:work
echo.
echo   API:         http://localhost:8000/api/v1/catalog
echo   Staff area:  http://localhost:8000/staff/index.html
echo   Sign in:     admin@example.com / password
echo.
start "" http://localhost:8000/staff/index.html
php artisan serve --host=0.0.0.0
goto :eof
:nophp
echo PHP 8.2+ and Composer are needed. The easiest way is Laragon: https://laragon.org/download
echo Install it, open its Terminal, then run this file from there.
pause
exit /b 1
:failed
echo Something went wrong. The reason is above.
pause
exit /b 1
