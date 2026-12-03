
-- FINAL DC | DIMENSÃO DE FORMAS DE PAGAMENTO
-- Granularidade: uma linha por forma de pagamento.
-- Origem: stg_vendas.
-- Materialização: tabela física no PostgreSQL.

{{ config(
    materialized='table'
) }}

WITH pagamentos AS (

    SELECT
        -- Obtém a forma de pagamento padronizada
        forma_pagamento

    FROM {{ ref('stg_vendas') }}

),

pagamentos_distintos AS (

    -- Remove repetições e mantém uma linha por forma.
    SELECT DISTINCT
        forma_pagamento

    FROM pagamentos

    -- Evita registros sem identificação.
    WHERE forma_pagamento IS NOT NULL

)

SELECT
    -- Chave de negócio da dimensão
    forma_pagamento

FROM pagamentos_distintos
