@echo off
rem Subida automatica a GitHub - Fases y salidas BT - herramienta v1.0.1
rem Doble clic para subir esta carpeta al repositorio fases-bt con el mensaje "vX.Y.Z: resumen".
rem Opciones: subir_a_github.bat -NuevoToken   |   subir_a_github.bat -SinRelease
chcp 65001 >nul
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0subir_a_github.ps1" %*
echo.
pause
