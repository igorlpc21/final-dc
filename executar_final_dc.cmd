@echo off
setlocal

REM FINAL DC - Pipeline de Engenharia de Dados
REM Excel -> Apache Hop -> PostgreSQL -> dbt

REM Evita executar a carga sem a credencial DEV
if not defined DBT_DEV_PASSWORD (
    echo ERRO: DBT_DEV_PASSWORD nao configurada.
    exit /b 11
)

REM Verifica se o workflow existe
if not exist "C:\Projetos\final-dc\hop\carga_diaria_dbt_dev.hwf" (
    echo ERRO: Workflow nao encontrado.
    exit /b 12
)

REM Executa o workflow de ETL e modelagem
call "C:\Ferramentas\hop\apache-hop-client-2.20.0\hop\hop-run.bat" --project=final_dc --file="C:\Projetos\final-dc\hop\carga_diaria_dbt_dev.hwf" --level=BASIC

REM Captura e propaga o resultado da execucao
set "CODIGO=%ERRORLEVEL%"

if not "%CODIGO%"=="0" (
    echo ERRO: Pipeline finalizado com falha.
    exit /b %CODIGO%
)

echo Pipeline Final DC concluido com sucesso.
exit /b 0
