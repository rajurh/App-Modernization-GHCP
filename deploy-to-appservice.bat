@echo off
REM Batch file wrapper for PowerShell deployment script
REM This allows easy execution from Command Prompt

echo.
echo =========================================================
echo  Azure App Service Deployment - Blazor Application
echo =========================================================
echo.

REM Check if PowerShell is available
where powershell >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: PowerShell is not installed or not in PATH
    echo Please install PowerShell to use this script
    pause
    exit /b 1
)

REM Execute PowerShell script with execution policy bypass
powershell.exe -ExecutionPolicy Bypass -File "%~dp0deploy-to-appservice.ps1" %*

REM Check exit code
if %errorlevel% neq 0 (
    echo.
    echo Deployment failed with error code: %errorlevel%
    pause
    exit /b %errorlevel%
)

echo.
pause
