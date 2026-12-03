
# FINAL DC | EXECUCAO AUTOMATIZADA DO DBT
# Ambiente exclusivo de desenvolvimento.

$ErrorActionPreference = "Stop"

# Executavel instalado no ambiente virtual.
$dbt = "C:\Projetos\final-dc\.venv\Scripts\dbt.exe"

# Pasta do projeto dbt.
$projeto = "C:\Projetos\final-dc\dbt\final_dc_jeans"

# Pasta das credenciais e configuracoes do dbt.
$perfis = "$projeto\profiles"

# Impede execucao caso o executavel nao exista.
if (-not (Test-Path $dbt)) {
    Write-Error "Executavel dbt nao encontrado."
    exit 1
}

# Exige a credencial do ambiente DEV.
# A senha nao e armazenada neste arquivo.
if ([string]::IsNullOrWhiteSpace($env:DBT_DEV_PASSWORD)) {
    Write-Error "Variavel DBT_DEV_PASSWORD nao configurada."
    exit 1
}

# Executa os modelos e respectivos testes.
& $dbt build `
    --project-dir $projeto `
    --profiles-dir $perfis `
    --target dev

# Verifica se o dbt terminou com sucesso.
if ($LASTEXITCODE -ne 0) {
    Write-Error "Falha na execucao do dbt."
    exit 1
}

Write-Host "FINAL DC | dbt concluido com sucesso."

exit 0
