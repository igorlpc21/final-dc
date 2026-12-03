
-- FINAL DC | TESTE DE METAS POSITIVAS
-- Um teste personalizado do dbt deve retornar
-- zero linhas para ser considerado aprovado.

SELECT
    mes_referencia,
    vendedor,
    meta_faturamento

FROM {{ ref('stg_metas') }}

-- Retorna somente as metas inválidas.
WHERE meta_faturamento <= 0
