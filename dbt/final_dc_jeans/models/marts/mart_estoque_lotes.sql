
-- FINAL DC | INTELIGENCIA DE ESTOQUE POR LOTE
-- Granularidade: uma linha por lote.
-- Data de referencia historica: 31/12/2025.
-- Materializacao: tabela fisica no PostgreSQL.

{{ config(
    materialized='table'
) }}

WITH parametros AS (

    -- Mantem a data de referencia fixa para a analise historica.
    SELECT '2025-12-31'::date AS data_referencia

),

vendas_por_lote AS (

    -- Consolida as quantidades vendidas por lote
    -- ate a data de referencia.
    SELECT
        id_lote,
        SUM(quantidade) AS quantidade_vendida

    FROM {{ ref('stg_vendas') }}

    WHERE data_venda <= (
        SELECT data_referencia FROM parametros
    )

    GROUP BY id_lote

),

estoque AS (

    SELECT
        l.id_lote,
        l.sku,

        -- Caracteristicas comerciais do produto
        p.categoria,
        p.modelo,
        p.lavagem,
        p.tamanho,
        p.preco_tabela,

        -- Informacoes da entrada
        l.origem,
        l.data_entrada,
        l.inicio_promocao,
        l.quantidade_entrada,

        -- Quantidade vendida do lote
        COALESCE(v.quantidade_vendida, 0)
            AS quantidade_vendida,

        -- Saldo de pecas ainda disponiveis
        l.quantidade_entrada
          - COALESCE(v.quantidade_vendida, 0)
            AS saldo_disponivel,

        -- Dias transcorridos desde a entrada do lote
        par.data_referencia - l.data_entrada
            AS idade_dias,

        par.data_referencia

    FROM {{ ref('stg_lotes') }} AS l

    INNER JOIN {{ ref('dim_produto') }} AS p
        ON l.sku = p.sku

    CROSS JOIN parametros AS par

    LEFT JOIN vendas_por_lote AS v
        ON l.id_lote = v.id_lote

    -- Nao considera entradas posteriores ao fechamento.
    WHERE l.data_entrada <= par.data_referencia

),

classificacao AS (

    SELECT
        *,

        -- Lotes antigos com saldo positivo:
        -- elegiveis segundo a regra de mais de 90 dias.
        CASE
            WHEN saldo_disponivel > 0
             AND idade_dias > 90
            THEN 1
            ELSE 0
        END AS elegivel_promocao

    FROM estoque

)

SELECT
    id_lote,
    sku,
    categoria,
    modelo,
    lavagem,
    tamanho,
    origem,
    data_entrada,
    inicio_promocao,
    data_referencia,
    quantidade_entrada,
    quantidade_vendida,
    saldo_disponivel,
    idade_dias,
    preco_tabela,
    elegivel_promocao,

    -- Calcula o preco com desconto de 40%.
    -- Este valor e apenas uma simulacao analitica.
    CASE
        WHEN elegivel_promocao = 1
        THEN ROUND(preco_tabela * 0.60, 2)
        ELSE preco_tabela
    END AS preco_sugerido

FROM classificacao
