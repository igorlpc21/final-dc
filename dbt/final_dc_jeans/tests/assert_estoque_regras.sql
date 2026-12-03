
-- FINAL DC | TESTE DAS REGRAS DE ESTOQUE
-- Verifica saldo, promocao e preco sugerido.
-- Zero linhas retornadas = teste aprovado.

WITH auditoria AS (

    SELECT
        id_lote,
        sku,
        saldo_disponivel,
        idade_dias,
        preco_tabela,
        elegivel_promocao,
        preco_sugerido,

        -- Regra esperada de elegibilidade
        CASE
            WHEN saldo_disponivel > 0
             AND idade_dias > 90
            THEN 1
            ELSE 0
        END AS promocao_esperada,

        -- Regra esperada para o preco
        CASE
            WHEN saldo_disponivel > 0
             AND idade_dias > 90
            THEN ROUND(preco_tabela * 0.60, 2)
            ELSE preco_tabela
        END AS preco_esperado

    FROM {{ ref('mart_estoque_lotes') }}

)

SELECT
    id_lote,
    sku,
    saldo_disponivel,
    idade_dias,
    elegivel_promocao,
    promocao_esperada,
    preco_sugerido,
    preco_esperado

FROM auditoria

WHERE
    -- Impede estoque negativo
    saldo_disponivel IS NULL
    OR saldo_disponivel < 0

    -- Impede dados incompletos
    OR idade_dias IS NULL
    OR preco_tabela IS NULL
    OR preco_sugerido IS NULL

    -- Confere a classificacao da promocao
    OR elegivel_promocao IS DISTINCT FROM promocao_esperada

    -- Confere o desconto de 40%
    OR ABS(preco_sugerido - preco_esperado) > 0.01
