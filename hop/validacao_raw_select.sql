-- Final DC - Etapa 1 - validacao RAW
-- Somente SELECT. Consultas executadas via Metabase, banco ID 2: db_final_dc.
-- Resultados documentados em DIAGNOSTICO_RAW.md.
-- Reexecutar em janela de leitura estavel para comparar o mesmo estado.

-- 01 - Colunas, tipos, nulabilidade e defaults instalados
SELECT
    current_database() AS database_name, table_schema, table_name, ordinal_position, column_name, data_type,
    udt_name, character_maximum_length, numeric_precision, numeric_scale, is_nullable, column_default
FROM information_schema.columns
WHERE table_schema = 'raw' AND table_name IN ('produtos', 'lotes',
    'metas', 'vendas')
ORDER BY table_name, ordinal_position;

-- 02 - Constraints instaladas (resultado observado: nenhuma)
SELECT
    n.nspname AS schema_name, c.relname AS table_name, con.conname AS constraint_name, con.contype::text AS
    constraint_type, con.convalidated AS validated, pg_get_constraintdef(con.oid) AS definition
FROM pg_catalog.pg_constraint con
JOIN pg_catalog.pg_class c ON c.oid = con.conrelid
JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'raw' AND c.relname IN
    ('produtos','lotes','metas','vendas')
ORDER BY c.relname, con.conname;

-- 03 - Indices instalados (resultado observado: nenhum)
SELECT
    schemaname, tablename, indexname, indexdef
FROM pg_catalog.pg_indexes
WHERE schemaname = 'raw' AND tablename IN
    ('produtos','lotes','metas','vendas')
ORDER BY tablename, indexname;

-- 04 - Triggers de usuario (ver resultado no diagnostico)
SELECT
    n.nspname AS schema_name, c.relname AS table_name, t.tgname AS trigger_name, t.tgenabled AS enabled,
    pg_get_triggerdef(t.oid) AS definition
FROM pg_catalog.pg_trigger t
JOIN pg_catalog.pg_class c ON c.oid=t.tgrelid
JOIN pg_catalog.pg_namespace n ON n.oid=c.relnamespace
WHERE n.nspname='raw' AND c.relname IN
    ('produtos','lotes','metas','vendas') AND NOT t.tgisinternal
ORDER BY c.relname,t.tgname;

-- 05 - Contagens, chaves distintas e totais de controle
SELECT
    'raw.produtos' AS tabela, count(*) AS registros, count(DISTINCT sku) AS chaves_distintas,
    sum(preco_tabela) AS total_controle
FROM raw.produtos

UNION ALL
SELECT
    'raw.lotes', count(*), count(DISTINCT id_lote), sum(quantidade_entrada)
FROM raw.lotes

UNION ALL
SELECT
    'raw.metas', count(*), count(DISTINCT (mes_referencia,vendedor)), sum(meta_faturamento)
FROM raw.metas

UNION ALL
SELECT
    'raw.vendas', count(*), count(DISTINCT (id_venda,sku,id_lote)), sum(valor_liquido)
FROM raw.vendas;

-- 06 - Controles adicionais de vendas e periodo
SELECT
    count(DISTINCT id_venda) AS vendas_distintas, sum(quantidade) AS pecas,
    sum(quantidade*preco_tabela_unit) AS bruto, sum(desconto_total) AS desconto, sum(valor_liquido) AS
    liquido, min(data_venda) AS primeira_venda, max(data_venda) AS ultima_venda
FROM raw.vendas;

-- 07 - Nulos e textos vazios por coluna
SELECT
    tabela, campo, count(*) FILTER (WHERE valor = 'null'::jsonb) AS nulos, count(*) FILTER
    (WHERE jsonb_typeof(valor) = 'string' AND btrim(valor #>> '{}') =
    '') AS textos_vazios
FROM (SELECT
    'raw.produtos'::text AS tabela, j.key AS campo, j.value AS valor
FROM raw.produtos r
CROSS JOIN LATERAL jsonb_each(to_jsonb(r)) j
UNION ALL
SELECT
    'raw.lotes', j.key, j.value
FROM raw.lotes r
CROSS JOIN LATERAL jsonb_each(to_jsonb(r)) j
UNION ALL
SELECT
    'raw.metas', j.key, j.value
FROM raw.metas r
CROSS JOIN LATERAL jsonb_each(to_jsonb(r)) j
UNION ALL
SELECT
    'raw.vendas', j.key, j.value
FROM raw.vendas r
CROSS JOIN LATERAL jsonb_each(to_jsonb(r)) j) x
GROUP BY tabela,campo
ORDER BY tabela,campo;

-- 08 - Duplicacoes nas chaves candidatas
SELECT
    'raw.produtos: sku' AS teste, count(*) AS grupos_duplicados, coalesce(sum(n-1),0) AS linhas_excedentes
FROM (SELECT
    count(*) n
FROM raw.produtos
GROUP BY sku
HAVING count(*)>1) d
UNION ALL
SELECT
    'raw.lotes: id_lote',count(*),coalesce(sum(n-1),0)
FROM (SELECT
    count(*) n
FROM raw.lotes
GROUP BY id_lote
HAVING count(*)>1) d
UNION ALL
SELECT
    'raw.metas: mes_referencia/vendedor',count(*),coalesce(sum(n-1),0)
FROM (SELECT
    count(*) n
FROM raw.metas
GROUP BY mes_referencia,vendedor
HAVING count(*)>1) d
UNION ALL
SELECT
    'raw.vendas: id_venda/sku/id_lote',count(*),coalesce(sum(n-1),0)
FROM (SELECT
    count(*) n
FROM raw.vendas
GROUP BY id_venda,sku,id_lote
HAVING count(*)>1) d;

-- 09 - Colisoes de chaves apos btrim/lower (diagnostico, sem alterar dados)
SELECT
    'produtos_sku_normalizado' AS teste,count(*) AS grupos_duplicados
FROM (SELECT
    lower(btrim(sku))
FROM raw.produtos
GROUP BY lower(btrim(sku))
HAVING count(*)>1) x

UNION ALL
SELECT
    'lotes_id_normalizado',count(*)
FROM (SELECT
    lower(btrim(id_lote))
FROM raw.lotes
GROUP BY lower(btrim(id_lote))
HAVING count(*)>1) x

UNION ALL
SELECT
    'vendas_chave_normalizada',count(*)
FROM (SELECT
    lower(btrim(id_venda)),lower(btrim(sku)),lower(btrim(id_lote))
FROM raw.vendas
GROUP BY 1,2,3
HAVING count(*)>1) x

UNION ALL
SELECT
    'metas_chave_normalizada',count(*)
FROM (SELECT
    mes_referencia,lower(btrim(vendedor))
FROM raw.metas
GROUP BY 1,2
HAVING count(*)>1) x;

-- 10 - Orfaos, compatibilidade de SKU/lote, cronologia e saldo
SELECT
    'lotes_sem_produto' AS teste, count(*) AS ocorrencias
FROM raw.lotes l
WHERE NOT EXISTS (SELECT
    1
FROM raw.produtos p
WHERE p.sku=l.sku)

UNION ALL
SELECT
    'vendas_sem_produto',count(*)
FROM raw.vendas v
WHERE NOT EXISTS (SELECT
    1
FROM raw.produtos p
WHERE p.sku=v.sku)

UNION ALL
SELECT
    'vendas_sem_lote',count(*)
FROM raw.vendas v
WHERE NOT EXISTS (SELECT
    1
FROM raw.lotes l
WHERE l.id_lote=v.id_lote)

UNION ALL
SELECT
    'vendas_lote_sku_incompativel',count(*)
FROM raw.vendas v
WHERE EXISTS (SELECT
    1
FROM raw.lotes l
WHERE l.id_lote=v.id_lote) AND NOT EXISTS (SELECT
    1
FROM raw.lotes l
WHERE l.id_lote=v.id_lote AND l.sku=v.sku)

UNION ALL
SELECT
    'vendas_antes_entrada_lote',count(*)
FROM raw.vendas v
JOIN raw.lotes l ON l.id_lote=v.id_lote AND l.sku=v.sku
WHERE v.data_venda<l.data_entrada

UNION ALL
SELECT
    'lotes_saldo_negativo',count(*)
FROM raw.lotes l
LEFT JOIN (SELECT
    id_lote,sku,sum(quantidade) AS saidas
FROM raw.vendas
GROUP BY id_lote,sku) v ON v.id_lote=l.id_lote AND v.sku=l.sku
WHERE l.quantidade_entrada-coalesce(v.saidas,0)<0;

-- 11 - Dominios e formulas, promocao confirmada no Excel em D+91
SELECT
    'produtos_preco_invalido' AS teste,count(*) AS ocorrencias
FROM raw.produtos
WHERE preco_tabela IS NULL OR preco_tabela<0.01 OR preco_tabela::text IN
    ('NaN','Infinity','-Infinity')

UNION ALL
SELECT
    'lotes_quantidade_invalida',count(*)
FROM raw.lotes
WHERE quantidade_entrada IS NULL OR quantidade_entrada<1

UNION ALL
SELECT
    'metas_valor_invalido',count(*)
FROM raw.metas
WHERE meta_faturamento IS NULL OR meta_faturamento<0.01 OR meta_faturamento::text IN
    ('NaN','Infinity','-Infinity')

UNION ALL
SELECT
    'metas_mes_fora_primeiro_dia',count(*)
FROM raw.metas
WHERE mes_referencia IS NULL OR mes_referencia<>date_trunc('month',mes_referencia)::date

UNION ALL
SELECT
    'vendas_valores_invalidos',count(*)
FROM raw.vendas
WHERE quantidade IS NULL OR quantidade<1 OR preco_tabela_unit IS NULL OR preco_tabela_unit<0.01 OR
    desconto_percentual IS NULL OR desconto_percentual NOT BETWEEN 0 AND 1 OR desconto_total IS NULL OR
    desconto_total<0 OR valor_liquido IS NULL OR valor_liquido<0 OR preco_tabela_unit::text IN
    ('NaN','Infinity','-Infinity') OR desconto_percentual::text IN
    ('NaN','Infinity','-Infinity') OR desconto_total::text IN
    ('NaN','Infinity','-Infinity') OR valor_liquido::text IN
    ('NaN','Infinity','-Infinity')

UNION ALL
SELECT
    'vendas_formula_desconto_diverge',count(*)
FROM raw.vendas
WHERE desconto_total IS DISTINCT
FROM round(quantidade*preco_tabela_unit*desconto_percentual,2)

UNION ALL
SELECT
    'vendas_formula_liquido_diverge',count(*)
FROM raw.vendas
WHERE valor_liquido IS DISTINCT
FROM round(quantidade*preco_tabela_unit-desconto_total,2)

UNION ALL
SELECT
    'lotes_inicio_promocao_diverge_entrada_91',count(*)
FROM raw.lotes
WHERE inicio_promocao IS DISTINCT
FROM data_entrada+91;

-- 12 - Assinatura de todas as linhas e colunas, preservando multiplicidades
SELECT
    'raw.produtos' AS tabela, count(*) AS registros, md5(coalesce(string_agg(row_md5, ''
ORDER BY row_md5 COLLATE "C"),'')) AS row_multiset_md5
FROM (SELECT
    md5(array_to_json(ARRAY[sku::text,referencia::text,categoria::text,modelo::text,lavagem::text,tamanho::text,preco_tabela::text])::text)
    AS row_md5
FROM raw.produtos) r

UNION ALL
SELECT
    'raw.lotes', count(*), md5(coalesce(string_agg(row_md5, ''
ORDER BY row_md5 COLLATE "C"),''))
FROM (SELECT
    md5(array_to_json(ARRAY[id_lote::text,sku::text,origem::text,data_entrada::text,quantidade_entrada::text,inicio_promocao::text])::text)
    AS row_md5
FROM raw.lotes) r

UNION ALL
SELECT
    'raw.metas', count(*), md5(coalesce(string_agg(row_md5, ''
ORDER BY row_md5 COLLATE "C"),''))
FROM (SELECT
    md5(array_to_json(ARRAY[mes_referencia::text,vendedor::text,meta_faturamento::text])::text) AS row_md5
FROM raw.metas) r

UNION ALL
SELECT
    'raw.vendas', count(*), md5(coalesce(string_agg(row_md5, ''
ORDER BY row_md5 COLLATE "C"),''))
FROM (SELECT
    md5(array_to_json(ARRAY[id_venda::text,data_venda::text,vendedor::text,forma_pagamento::text,sku::text,id_lote::text,quantidade::text,preco_tabela_unit::text,desconto_percentual::text,desconto_total::text,valor_liquido::text])::text)
    AS row_md5
FROM raw.vendas) r;
