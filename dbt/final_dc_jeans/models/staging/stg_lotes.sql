
-- FINAL DC | STAGING DE LOTES
-- Objetivo: padronizar os lotes recebidos pela loja.
-- A tabela RAW permanece inalterada.

WITH lotes AS (

    SELECT
        -- Identificador único do lote
        NULLIF(TRIM(id_lote), '') AS id_lote,

        -- Produto vinculado ao lote
        NULLIF(TRIM(sku), '') AS sku,

        -- Origem da mercadoria
        NULLIF(TRIM(origem), '') AS origem,

        -- Data de entrada no estoque
        data_entrada,

        -- Quantidade originalmente recebida
        quantidade_entrada,

        -- Data de início da promoção, quando existir
        inicio_promocao

    FROM {{ source('raw', 'lotes') }}

)

SELECT
    id_lote,
    sku,
    origem,
    data_entrada,
    quantidade_entrada,
    inicio_promocao
FROM lotes
