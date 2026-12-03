
-- FINAL DC | STAGING DE METAS
-- Objetivo: padronizar as metas mensais dos vendedores.
-- Não modifica os dados da tabela RAW.

WITH metas AS (

    SELECT
        -- Mantém a data de referência da meta
        mes_referencia,

        -- Remove espaços e transforma texto vazio em NULL
        NULLIF(TRIM(vendedor), '') AS vendedor,

        -- Mantém o valor numérico da meta
        meta_faturamento

    FROM {{ source('raw', 'metas') }}

)

SELECT
    mes_referencia,
    vendedor,
    meta_faturamento
FROM metas
