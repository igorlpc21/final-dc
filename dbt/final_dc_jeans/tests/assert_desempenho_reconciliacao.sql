
-- FINAL DC | TESTE DE RECONCILIACAO COMERCIAL
-- Compara o desempenho mensal com as tabelas fato.
-- Zero linhas retornadas = teste aprovado.

WITH vendas_mensais AS (

    -- Calcula o faturamento por vendedor e mes
    -- diretamente na tabela fato de vendas.
    SELECT
        vendedor,
        DATE_TRUNC(
            'month',
            TO_DATE(data_key::text, 'YYYYMMDD')
        )::date AS mes_referencia,
        SUM(valor_liquido) AS faturamento_esperado

    FROM {{ ref('fato_vendas') }}

    GROUP BY
        vendedor,
        DATE_TRUNC(
            'month',
            TO_DATE(data_key::text, 'YYYYMMDD')
        )::date

),

metas AS (

    -- Recupera o valor planejado de cada vendedor e mes.
    SELECT
        vendedor,
        mes_referencia,
        meta_faturamento AS meta_esperada

    FROM {{ ref('fato_metas') }}

),

esperado AS (

    -- Combina as metas com o faturamento calculado.
    SELECT
        m.vendedor,
        m.mes_referencia,
        m.meta_esperada,
        COALESCE(v.faturamento_esperado, 0)
            AS faturamento_esperado

    FROM metas AS m

    LEFT JOIN vendas_mensais AS v
        ON m.vendedor = v.vendedor
       AND m.mes_referencia = v.mes_referencia

),

comparacao AS (

    -- Compara os resultados esperados com o mart.
    SELECT
        e.vendedor,
        e.mes_referencia,
        e.meta_esperada,
        e.faturamento_esperado,
        d.meta_faturamento AS meta_obtida,
        d.faturamento_realizado AS faturamento_obtido

    FROM esperado AS e

    FULL OUTER JOIN
        {{ ref('mart_desempenho_vendedores') }} AS d
        ON e.vendedor = d.vendedor
       AND e.mes_referencia = d.mes_referencia

)

SELECT *
FROM comparacao

WHERE
    -- Detecta registros ausentes ou adicionais.
    meta_esperada IS NULL
    OR meta_obtida IS NULL

    -- Detecta divergencias nas metas.
    OR ABS(meta_esperada - meta_obtida) > 0.01

    -- Detecta divergencias no faturamento.
    OR faturamento_esperado IS NULL
    OR faturamento_obtido IS NULL
    OR ABS(
        faturamento_esperado - faturamento_obtido
    ) > 0.01
