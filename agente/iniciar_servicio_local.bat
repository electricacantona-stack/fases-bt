@echo off
rem Servicio local del agente - Fases y salidas BT - v1.2.0
rem Deja esta ventana abierta mientras uses la aplicacion (o instala el arranque automatico:
rem   powershell -ExecutionPolicy Bypass -File servicio_local.ps1 -Instalar )
chcp 65001 >nul
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0servicio_local.ps1" %*
pause
