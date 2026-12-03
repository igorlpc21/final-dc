
-- FINAL DC | MOVIMENTACAO MENSAL DE ESTOQUE
-- Granularidade: uma linha por mes de 2025.
-- Considera o estoque inicial vindo de 2024.
-- Materializacao: tabela no banco de desenvolvimento.

{{ config(
    materialized='table'
) }}

WITH parametros AS (

    -- Define o primeiro dia do periodo analisado.
    SELECT '2025-01-01'::date AS inicio_periodo

),

estoque_inicial AS (

    -- Calcula o saldo acumulado antes de 2025.
    SELECT
        (
            SELECT COALESCE(SUM(quantidade_entrada), 0)
            FROM {{ ref('stg_lotes') }}
            WHERE data_entrada < (
                SELECT inicio_periodo FROM parametros
            )
        )
        -
        (
            SELECT COALESCE(SUM(quantidade), 0)
            FROM {{ ref('stg_vendas') }}
            WHERE data_venda < (
                SELECT inicio_periodo FROM parametros
            )
        ) AS saldo_inicial

),

calendario AS (

    -- Seleciona os 12 meses de 2025.
    SELECT
        data AS mes_referencia

    FROM {{ ref('dim_data') }}

    WHERE ano = 2025
      AND data = inicio_mes

),

entradas AS (

    -- Agrupa as entradas por mes.
    SELECT
        DATE_TRUNC('month', data_entrada)::date
            AS mes_referencia,

        SUM(quantidade_entrada) AS pecas_recebidas

    FROM {{ ref('stg_lotes') }}

    WHERE data_entrada >= '2025-01-01'
      AND data_entrada < '2026-01-01'

    GROUP BY 1

),

saidas AS (

    -- Agrupa as vendas por mes.
    SELECT
        DATE_TRUNC('month', data_venda)::date
            AS mes_referencia,

        SUM(quantidade) AS pecas_vendidas

    FROM {{ ref('stg_vendas') }}

    WHERE data_venda >= '2025-01-01'
      AND data_venda < '2026-01-01'

    GROUP BY 1

),

movimentacao AS (

    -- Reune entradas e saidas de todos os meses.
    SELECT
        c.mes_referencia,

        COALESCE(e.pecas_recebidas, 0)
            AS pecas_recebidas,

        COALESCE(s.pecas_vendidas, 0)
            AS pecas_vendidas

    FROM calendario AS c

    LEFT JOIN entradas AS e
        ON c.mes_referencia = e.mes_referencia

    LEFT JOIN saidas AS s
        ON c.mes_referencia = s.mes_referencia

),

saldos AS (

    SELECT
        m.*,

        -- Saldo no inicio de cada mes:
        -- saldo historico + movimentos anteriores.
        i.saldo_inicial
        + COALESCE(
            SUM(m.pecas_recebidas - m.pecas_vendidas)
            OVER (
                ORDER BY m.mes_referencia
                ROWS BETWEEN UNBOUNDED PRECEDING
                         AND 1 PRECEDING
            ),
            0
        ) AS estoque_inicial,

        -- Saldo no fim do mes:
        -- saldo historico + movimentos acumulados.
        i.saldo_inicial
        + SUM(m.pecas_recebidas - m.pecas_vendidas)
          OVER (
              ORDER BY m.mes_referencia
              ROWS BETWEEN UNBOUNDED PRECEDING
                       AND CURRENT ROW
          ) AS estoque_final

    FROM movimentacao AS m
    CROSS JOIN estoque_inicial AS i

)

SELECT
    mes_referencia,

    estoque_inicial,
    pecas_recebidas,
    pecas_vendidas,
    estoque_final,

    -- Media simples entre o saldo inicial e final
    -- do mes. Nao representa a media diaria.
    ROUND(
        (estoque_inicial + estoque_final) / 2.0,
        2
    ) AS estoque_medio_mensal

FROM saldos
