@echo off
chcp 65001 >nul
title KuroCat Shift Edition - Setup
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"
if errorlevel 1 pause
