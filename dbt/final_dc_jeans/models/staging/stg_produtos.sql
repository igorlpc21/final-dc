-- FINAL DC | STAGING DE PRODUTOS
-- Objetivo: padronizar os dados da RAW
-- sem modificar a tabela original.

WITH produtos AS (

    SELECT
        -- Remove espaços e transforma textos vazios em NULL
        NULLIF(TRIM(sku), '') AS sku,
        NULLIF(TRIM(referencia), '') AS referencia,
        NULLIF(TRIM(categoria), '') AS categoria,
        NULLIF(TRIM(modelo), '') AS modelo,
        NULLIF(TRIM(lavagem), '') AS lavagem,
        NULLIF(TRIM(tamanho), '') AS tamanho,

        -- Preserva o valor numérico do preço
        preco_tabela

    -- O dbt identifica a tabela por meio do arquivo _sources.yml
    FROM {{ source('raw', 'produtos') }}

)

-- Retorna os produtos padronizados
SELECT *
FROM produtos