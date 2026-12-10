@echo off
title Servidor Ride Motors
cd /d "%~dp0"
echo ============================================
echo   Servidor de Ride Motors
echo   NO cierres esta ventana mientras uses la pagina
echo ============================================
echo.
call npx json-server --watch db.json --port 3000
echo.
echo El servidor se detuvo. Revisa el mensaje de arriba.
pause
