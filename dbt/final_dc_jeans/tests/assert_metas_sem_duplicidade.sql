
-- FINAL DC | TESTE DE DUPLICIDADE DE METAS
-- Regra: cada vendedor pode ter apenas uma meta por mês.
-- O teste será aprovado quando retornar zero linhas.

SELECT
    -- Identifica o mês, independentemente do dia cadastrado
    DATE_TRUNC('month', mes_referencia) AS mes,

    -- Identifica o vendedor
    vendedor,

    -- Conta quantas metas existem para essa combinação
    COUNT(*) AS quantidade_metas

FROM {{ ref('stg_metas') }}

-- Agrupa os registros por mês e vendedor
GROUP BY
    DATE_TRUNC('month', mes_referencia),
    vendedor

-- Mostra apenas combinações duplicadas
HAVING COUNT(*) > 1
