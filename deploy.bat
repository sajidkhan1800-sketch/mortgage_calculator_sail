@echo off
title Appian Mortgage Calculator - Auto Deploy
color 1F
echo.
echo ============================================================
echo   Appian Mortgage Calculator SAIL - Auto Deploy
echo ============================================================
echo.

:: Check Node.js
where node >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Node.js is not installed or not in PATH.
    echo Please install Node.js from https://nodejs.org/ and rerun.
    pause
    exit /b 1
)

:: Check .env file
if not exist .env (
    echo NOTICE: .env file not found.
    echo Copying .env.example to .env ...
    copy .env.example .env >nul
    echo.
    echo Please open .env in a text editor and set your Appian credentials,
    echo then run this script again.
    echo.
    start notepad .env
    pause
    exit /b 0
)

:: Install npm packages
echo [1/3] Installing npm packages...
call npm install
if %errorlevel% neq 0 (
    echo ERROR: npm install failed.
    pause
    exit /b 1
)
echo.

:: Install Playwright browsers
echo [2/3] Installing Playwright Chromium browser...
call npx playwright install chromium
if %errorlevel% neq 0 (
    echo ERROR: Playwright browser install failed.
    pause
    exit /b 1
)
echo.

:: Run deployment
echo [3/3] Running auto-deploy to Appian...
echo.
node playwright/autodeploy.js

echo.
echo ============================================================
echo   Deployment script finished. Check output above.
echo ============================================================
echo.
pause
