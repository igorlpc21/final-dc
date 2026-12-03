
-- FINAL DC | TESTE DE VALORES VÁLIDOS DAS VENDAS
-- Objetivo: impedir quantidades, preços e descontos inválidos.
-- O teste é aprovado quando retorna zero registros.

SELECT
    id_venda,
    sku,
    quantidade,
    preco_tabela_unit,
    desconto_percentual,
    desconto_total,
    valor_liquido

FROM {{ ref('stg_vendas') }}

WHERE
    -- Quantidade obrigatoriamente positiva
    quantidade IS NULL
    OR quantidade <= 0

    -- Preço unitário deve ser válido
    OR preco_tabela_unit IS NULL
    OR preco_tabela_unit < 0

    -- Percentual entre 0% e 100%
    OR desconto_percentual IS NULL
    OR desconto_percentual < 0
    OR desconto_percentual > 1

    -- Desconto total não pode ser negativo
    OR desconto_total IS NULL
    OR desconto_total < 0

    -- Valor líquido não pode ser negativo
    OR valor_liquido IS NULL
    OR valor_liquido < 0
