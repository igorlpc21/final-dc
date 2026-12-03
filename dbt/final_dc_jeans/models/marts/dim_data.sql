
-- FINAL DC | DIMENSÃO DE DATAS
-- Granularidade: uma linha por dia.
-- Período: 01/01/2024 até 31/12/2026.
-- Materialização: tabela física no PostgreSQL.

{{ config(
    materialized='table'
) }}

WITH calendario AS (

    -- Gera uma linha para cada dia do intervalo.
    SELECT
        data_calendario::date AS data

    FROM generate_series(
        '2024-01-01'::date,
        '2026-12-31'::date,
        INTERVAL '1 day'
    ) AS datas(data_calendario)

)

SELECT
    -- Chave numérica no padrão AAAAMMDD
    TO_CHAR(data, 'YYYYMMDD')::integer AS data_key,

    -- Data completa
    data,

    -- Componentes para filtros e agrupamentos
    EXTRACT(YEAR FROM data)::integer AS ano,
    EXTRACT(MONTH FROM data)::integer AS mes,
    EXTRACT(DAY FROM data)::integer AS dia,

    -- Trimestre do ano
    EXTRACT(QUARTER FROM data)::integer AS trimestre,

    -- Número do dia da semana:
    -- segunda-feira = 1, domingo = 7
    EXTRACT(ISODOW FROM data)::integer AS dia_semana,

    -- Indica se a data pertence ao fim de semana
    CASE
        WHEN EXTRACT(ISODOW FROM data) IN (6, 7)
        THEN TRUE
        ELSE FALSE
    END AS fim_semana,

    -- Primeiro dia do mês, útil para relacionar metas
    DATE_TRUNC('month', data)::date AS inicio_mes,

    -- Rótulo para apresentar nos dashboards
    TO_CHAR(data, 'MM/YYYY') AS mes_ano

FROM calendario
