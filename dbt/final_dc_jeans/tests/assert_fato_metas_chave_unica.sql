
-- FINAL DC | TESTE DE UNICIDADE DA FATO_METAS
-- Regra: uma meta por vendedor e por mes.
-- Zero linhas retornadas = teste aprovado.

SELECT
    -- Identifica o mes
    DATE_TRUNC('month', mes_referencia) AS mes,

    -- Identifica o vendedor
    vendedor,

    -- Conta as ocorrencias dessa combinacao
    COUNT(*) AS quantidade_metas

FROM {{ ref('fato_metas') }}

-- Agrupa as metas por vendedor e mes
GROUP BY
    DATE_TRUNC('month', mes_referencia),
    vendedor

-- Retorna apenas os registros duplicados
HAVING COUNT(*) > 1
