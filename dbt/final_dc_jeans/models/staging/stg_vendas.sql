
-- FINAL DC | STAGING DE VENDAS
-- Objetivo: padronizar os registros da tabela RAW.
-- Não altera os dados originais.

WITH vendas AS (

    SELECT
        -- Identificador da venda
        NULLIF(TRIM(id_venda), '') AS id_venda,

        -- Data em que a venda aconteceu
        data_venda,

        -- Identificação do vendedor
        NULLIF(TRIM(vendedor), '') AS vendedor,

        -- Método de pagamento
        NULLIF(TRIM(forma_pagamento), '') AS forma_pagamento,

        -- Produto vendido
        NULLIF(TRIM(sku), '') AS sku,

        -- Lote de origem do produto
        NULLIF(TRIM(id_lote), '') AS id_lote,

        -- Quantidade de peças vendidas
        quantidade,

        -- Valor unitário antes dos descontos
        preco_tabela_unit,

        -- Percentual de desconto aplicado
        desconto_percentual,

        -- Valor total descontado
        desconto_total,

        -- Valor líquido registrado na venda
        valor_liquido

    FROM {{ source('raw', 'vendas') }}

)

SELECT
    id_venda,
    data_venda,
    vendedor,
    forma_pagamento,
    sku,
    id_lote,
    quantidade,
    preco_tabela_unit,
    desconto_percentual,
    desconto_total,
    valor_liquido

FROM vendas
