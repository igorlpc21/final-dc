
-- FINAL DC | TESTE DE UNICIDADE DO DESEMPENHO
-- Granularidade: uma linha por vendedor e mes.
-- Zero linhas retornadas significa teste aprovado.

SELECT
    -- Identifica o vendedor
    vendedor,

    -- Identifica o mes de referencia
    mes_referencia,

    -- Conta quantos registros existem nessa combinacao
    COUNT(*) AS quantidade_registros

FROM {{ ref('mart_desempenho_vendedores') }}

-- Agrupa por vendedor e mes
GROUP BY
    vendedor,
    mes_referencia

-- Retorna apenas combinacoes repetidas
HAVING COUNT(*) > 1
