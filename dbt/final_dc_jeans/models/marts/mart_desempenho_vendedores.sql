
-- FINAL DC | DESEMPENHO MENSAL DOS VENDEDORES
-- Granularidade: uma linha por vendedor e mes.
-- Compara as metas planejadas com o faturamento realizado.

{{ config(
    materialized='table'
) }}

WITH vendas_mensais AS (

    -- Agrupa as vendas antes de relacionar com as metas.
    -- Isso evita multiplicar o valor da meta mensal.
    SELECT
        vendedor,

        DATE_TRUNC(
            'month',
            TO_DATE(data_key::text, 'YYYYMMDD')
        )::date AS mes_referencia,

        SUM(valor_liquido) AS faturamento_realizado,

        SUM(quantidade) AS pecas_vendidas,

        COUNT(DISTINCT id_venda) AS vendas_distintas

    FROM {{ ref('fato_vendas') }}

    GROUP BY
        vendedor,
        DATE_TRUNC(
            'month',
            TO_DATE(data_key::text, 'YYYYMMDD')
        )::date

),

desempenho AS (

    SELECT
        m.data_key,
        m.mes_referencia,
        m.vendedor,

        -- Meta estabelecida para o vendedor no mes.
        m.meta_faturamento,

        -- Faturamento realizado no mesmo periodo.
        COALESCE(v.faturamento_realizado, 0)
            AS faturamento_realizado,

        -- Quantidade de pecas comercializadas.
        COALESCE(v.pecas_vendidas, 0)
            AS pecas_vendidas,

        -- Numero de vendas distintas.
        COALESCE(v.vendas_distintas, 0)
            AS vendas_distintas

    FROM {{ ref('fato_metas') }} AS m

    LEFT JOIN vendas_mensais AS v
        ON m.vendedor = v.vendedor
       AND m.mes_referencia = v.mes_referencia

)

SELECT
    data_key,
    mes_referencia,
    vendedor,
    meta_faturamento,
    faturamento_realizado,
    pecas_vendidas,
    vendas_distintas,

    -- Diferenca entre realizado e planejado.
    ROUND(
        faturamento_realizado - meta_faturamento,
        2
    ) AS diferenca_meta,

    -- Percentual de atingimento.
    ROUND(
        100 * faturamento_realizado
        / NULLIF(meta_faturamento, 0),
        2
    ) AS percentual_atingimento,

    -- Indicador: 1 = bateu a meta; 0 = nao bateu.
    CASE
        WHEN faturamento_realizado >= meta_faturamento
        THEN 1
        ELSE 0
    END AS meta_batida

FROM desempenho
