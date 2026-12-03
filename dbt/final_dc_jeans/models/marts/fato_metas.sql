
-- FINAL DC | FATO DE METAS
-- Granularidade: uma meta por vendedor e mes.
-- Origem: stg_metas.
-- Materializacao: tabela fisica no PostgreSQL.

{{ config(
    materialized='table'
) }}

WITH metas AS (

    SELECT
        -- Normaliza a referencia para o primeiro dia do mes
        DATE_TRUNC(
            'month',
            mes_referencia
        )::date AS mes_referencia,

        -- Identificador do vendedor
        vendedor,

        -- Valor da meta mensal
        meta_faturamento

    FROM {{ ref('stg_metas') }}

)

SELECT
    -- Chave da dimensao de datas (primeiro dia do mes)
    TO_CHAR(
        mes_referencia,
        'YYYYMMDD'
    )::integer AS data_key,

    -- Preserva a data mensal para facilitar consultas
    mes_referencia,

    -- Chave da dimensao de vendedores
    vendedor,

    -- Medida financeira: meta planejada
    meta_faturamento

FROM metas
