@echo off
rem Fases y salidas BT - instala UNA vez el acceso directo del escritorio y el arranque desde la aplicacion (v1.2.0)
chcp 65001 >nul
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0servicio_local.ps1" -CrearAcceso
pause
