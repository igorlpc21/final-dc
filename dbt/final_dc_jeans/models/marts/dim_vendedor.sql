
-- FINAL DC | DIMENSÃO DE VENDEDORES
-- Granularidade: uma linha por vendedor.
-- Origem: vendas e metas padronizadas pelo dbt.
-- Materialização: tabela física no PostgreSQL.

{{ config(
    materialized='table'
) }}

WITH vendedores_vendas AS (

    -- Identifica os vendedores presentes nas vendas
    SELECT vendedor
    FROM {{ ref('stg_vendas') }}

),

vendedores_metas AS (

    -- Identifica os vendedores cadastrados nas metas
    SELECT vendedor
    FROM {{ ref('stg_metas') }}

),

vendedores_consolidados AS (

    -- UNION remove nomes repetidos automaticamente.
    -- Inclui vendedores que apareçam em qualquer fonte.
    SELECT vendedor
    FROM vendedores_vendas

    UNION

    SELECT vendedor
    FROM vendedores_metas

)

SELECT
    -- Chave de negócio do vendedor
    vendedor

FROM vendedores_consolidados

-- Evita criar registros sem identificação.
WHERE vendedor IS NOT NULL
