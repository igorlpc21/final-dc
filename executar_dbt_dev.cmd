@echo off
REM FINAL DC - Executar dbt no ambiente DEV

powershell.exe -NoProfile -NonInteractive -File "C:\Projetos\final-dc\executar_dbt_dev.ps1"

REM Propaga o resultado para o Apache Hop
exit /b %ERRORLEVEL%
