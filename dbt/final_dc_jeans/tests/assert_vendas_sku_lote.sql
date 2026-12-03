
-- FINAL DC | TESTE DE CORRESPONDÊNCIA SKU x LOTE
-- Objetivo: impedir vendas vinculadas a lotes
-- de produtos diferentes.
-- Zero registros retornados = teste aprovado.

SELECT
    v.id_venda,
    v.id_lote,
    v.sku AS sku_venda,
    l.sku AS sku_lote

-- Usa a view padronizada de vendas
FROM {{ ref('stg_vendas') }} AS v

-- Relaciona cada venda com seu lote
INNER JOIN {{ ref('stg_lotes') }} AS l
    ON v.id_lote = l.id_lote

-- Retorna apenas as vendas com SKU divergente
WHERE v.sku IS DISTINCT FROM l.sku
