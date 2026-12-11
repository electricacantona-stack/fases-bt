@echo off
rem Fases y salidas BT - abre la aplicacion y arranca el servicio local del agente (v1.2.0)
rem El servicio se cierra solo al cerrar la aplicacion.
cd /d "%~dp0"
start "" /min powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0servicio_local.ps1" -Abrir
