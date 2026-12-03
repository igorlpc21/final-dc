
-- FINAL DC | TESTE DE CONSISTÊNCIA FINANCEIRA
-- Objetivo: identificar descontos e valores líquidos incorretos.
-- No dbt, um teste passa quando retorna ZERO registros.

WITH auditoria AS (

    SELECT
        id_venda,
        sku,
        id_lote,

        -- Calcula o valor bruto da venda
        quantidade * preco_tabela_unit AS valor_bruto,

        -- O percentual utiliza escala decimal:
        -- 0.40 representa desconto de 40%.
        ROUND(
            quantidade * preco_tabela_unit
            * desconto_percentual,
            2
        ) AS desconto_calculado,

        -- Valores registrados na origem
        desconto_total,
        valor_liquido,

        -- Campos utilizados nas verificações
        quantidade,
        preco_tabela_unit,
        desconto_percentual

    FROM {{ ref('stg_vendas') }}

)

SELECT
    id_venda,
    sku,
    id_lote,
    desconto_total,
    desconto_calculado,
    valor_liquido

FROM auditoria

WHERE
    -- Identifica campos financeiros ausentes
    quantidade IS NULL
    OR preco_tabela_unit IS NULL
    OR desconto_percentual IS NULL
    OR desconto_total IS NULL
    OR valor_liquido IS NULL

    -- Identifica descontos calculados incorretamente
    OR ABS(desconto_calculado - desconto_total) > 0.01

    -- Identifica valores líquidos divergentes
    OR ABS(
        ROUND(valor_bruto - desconto_total, 2)
        - valor_liquido
    ) > 0.01
