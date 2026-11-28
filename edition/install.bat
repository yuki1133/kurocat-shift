@echo off
chcp 65001 >nul
title 双猫轮班 KuroCat · 配置向导
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"
if errorlevel 1 pause
