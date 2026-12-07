@echo off
REM ============================================================
REM  Starts the E-Cabinet Laravel API with the bundled PHP 8.4.
REM  (Plain "php artisan serve" uses XAMPP's PHP 8.2, which is
REM   too old for Laravel 13 - that causes the Request.php
REM   "syntax error, unexpected token" message.)
REM ============================================================
cd /d "%~dp0flutter_app"
"..\php84\php.exe" -c "..\php84\php.ini" artisan serve --host=127.0.0.1 --port=8000
pause
