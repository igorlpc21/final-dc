
-- FINAL DC | FATO DE VENDAS
-- Granularidade: uma linha por combinacao de
-- id_venda + sku + id_lote.
-- Origem: stg_vendas.
-- Materializacao: tabela fisica no PostgreSQL.

{{ config(
    materialized='table'
) }}

WITH vendas AS (

    SELECT
        -- Identificador da venda
        id_venda,

        -- Chave de data no formato AAAAMMDD
        TO_CHAR(data_venda, 'YYYYMMDD')::integer AS data_key,

        -- Chaves de negocio das dimensoes
        vendedor,
        forma_pagamento,
        sku,

        -- Identificador do lote
        id_lote,

        -- Medidas quantitativas e financeiras
        quantidade,
        preco_tabela_unit,
        desconto_percentual,
        desconto_total,
        valor_liquido,

        -- Calcula o valor bruto da linha
        quantidade * preco_tabela_unit AS valor_bruto

    FROM {{ ref('stg_vendas') }}

)

SELECT
    id_venda,
    data_key,
    vendedor,
    forma_pagamento,
    sku,
    id_lote,
    quantidade,
    preco_tabela_unit,
    desconto_percentual,
    desconto_total,
    valor_bruto,
    valor_liquido

FROM vendas
