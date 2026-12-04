@echo off
rem Duplo clique -> pede credenciais de administrador -> retira o admin ao Filipe.
setlocal
cd /d "%~dp0"

net session >nul 2>&1
if errorlevel 1 (
    echo A pedir elevacao...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0alternar-admin.ps1" -Remover -Forcar
echo.
echo Log: %~dp0alteracoes.log
pause
