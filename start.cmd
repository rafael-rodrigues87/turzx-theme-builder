@echo off
title TURZX theme builder
if not exist "%~dp0builder.ps1" (
  echo.
  echo   First extract the ZIP: right-click it, choose Extract All, and open start.cmd in the new folder.
  echo.
  pause
  exit /b 1
)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0builder.ps1" %*
if errorlevel 1 pause
