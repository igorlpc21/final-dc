
-- FINAL DC | TESTE FINANCEIRO DA FATO_VENDAS
-- Objetivo: verificar a consistencia financeira
-- de cada linha da tabela fato.
-- Zero linhas retornadas = teste aprovado.

SELECT
    id_venda,
    sku,
    id_lote,
    valor_bruto,
    desconto_total,
    valor_liquido

FROM {{ ref('fato_vendas') }}

WHERE
    -- Verifica campos financeiros obrigatorios
    valor_bruto IS NULL
    OR desconto_total IS NULL
    OR valor_liquido IS NULL

    -- Verifica o calculo do valor bruto
    OR ABS(
        valor_bruto - (quantidade * preco_tabela_unit)
    ) > 0.01

    -- Confere se o valor bruto menos os descontos
    -- corresponde ao valor liquido registrado
    OR ABS(
        ROUND(valor_bruto - desconto_total, 2)
        - valor_liquido
    ) > 0.01
