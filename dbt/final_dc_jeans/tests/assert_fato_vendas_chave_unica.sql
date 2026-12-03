
-- FINAL DC | TESTE DE UNICIDADE DA FATO_VENDAS
-- Regra: cada combinação de id_venda, sku e id_lote
-- deve aparecer somente uma vez na tabela fato.
--
-- No dbt, um teste é aprovado quando retorna ZERO linhas.

SELECT
    -- Identificador da venda
    id_venda,

    -- Produto vendido
    sku,

    -- Lote de origem
    id_lote,

    -- Quantidade de vezes que a combinação aparece
    COUNT(*) AS quantidade_registros

FROM {{ ref('fato_vendas') }}

-- Agrupa os registros pela chave composta
GROUP BY
    id_venda,
    sku,
    id_lote

-- Retorna somente as combinações repetidas
HAVING COUNT(*) > 1
