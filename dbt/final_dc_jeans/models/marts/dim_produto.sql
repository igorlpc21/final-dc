
-- FINAL DC | DIMENSÃO DE PRODUTOS
-- Granularidade: uma linha por SKU.
-- Origem: modelo stg_produtos do dbt.
-- Não altera os dados da RAW.

{{ config(
    materialized='table'
) }}

WITH produtos AS (

    SELECT
        -- Chave de negócio do produto
        sku,

        -- Referência comercial
        referencia,

        -- Características para análise
        categoria,
        modelo,
        lavagem,
        tamanho,

        -- Preço de tabela
        preco_tabela

    FROM {{ ref('stg_produtos') }}

)

SELECT
    sku,
    referencia,
    categoria,
    modelo,
    lavagem,
    tamanho,
    preco_tabela

FROM produtos
