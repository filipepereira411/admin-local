@echo off
rem Duplo clique -> pede credenciais de administrador -> devolve o admin ao Filipe.
rem Sem administrador ativo so funciona em Modo de Seguranca (ver LEIA-ME.md).
setlocal
cd /d "%~dp0"

net session >nul 2>&1
if errorlevel 1 (
    echo A pedir elevacao...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0alternar-admin.ps1" -Restaurar
echo.
echo Log: %~dp0alteracoes.log
pause
