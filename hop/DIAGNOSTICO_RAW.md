# Diagnóstico da camada RAW — Final DC

Revisão original de 18/11/2026; reconferência de 25/11/2026, preparada para avaliação antes da próxima etapa.

## Reconferência de 25/11/2026

Foram relidos os pipelines e o workflow existentes, pesquisado o DDL no escopo Final DC e executados somente SELECTs pelo Metabase, banco ID 2. A consulta de colunas confirmou novamente `db_final_dc`, as 27 colunas e os tipos descritos abaixo. Os controles 02–12 do arquivo SQL foram reexecutados: nenhuma constraint, índice ou trigger de usuário; contagens, somas e assinaturas idênticas às tabelas deste diagnóstico; zero ocorrências nos testes de nulos, vazios, duplicação, vínculos e fórmulas. Nenhum resultado foi truncado.

O SHA-256 do Excel atual foi recalculado e permanece `cb07cf34d44622681b53c83bd256e2a68af109f2442cf61585e39ce6e6526666`, idêntico ao arquivo reconciliado em 18/11. Não foi refeita a análise exploratória nem a leitura célula a célula: a reconferência reutiliza a reconciliação anterior da mesma origem e confirma novamente os checksums completos do destino. Os SELECTs foram executados em chamadas separadas, sem garantia de snapshot único entre chamadas.

O DDL de criação da RAW continua não localizado. Permanecem as configurações `truncate=Y` e `commit=1000` nas quatro saídas e os dez campos de vendas com `null_allowed=Y`. A correspondência dos dados atuais passou; a proteção de cargas futuras contra falhas e concorrência continua pendente. As recomendações abaixo são propostas para revisão, sem implementação nesta etapa.

Não houve execução de Hop, carga, DDL, migração, Telegram, polling, agendamento ou instalação do dbt. Somente este diagnóstico foi atualizado; pipelines e estrutura PostgreSQL foram preservados.

A leitura do PostgreSQL confirmou as tabelas e os tipos reais. O estado consultado reconciliou com o Excel nas quatro tabelas, incluindo assinatura de todas as colunas com multiplicidade de linhas. Os testes SELECT retornaram zero ocorrências para nulos, textos vazios, duplicações nas chaves candidatas, vínculos inválidos e regras de domínio verificadas. A estrutura RAW permite nulos e está sem constraints, índices e triggers de usuário. O risco de carga parcial permanece no desenho de ingestão.

A análise usou arquivos locais e consultas exclusivamente SELECT via Metabase, banco ID 2, nome `Final DC - DW Jeans`. `current_database()` retornou `db_final_dc`. A análise exploratória e o ETL existentes foram preservados. Esta etapa produziu este diagnóstico e o arquivo [validacao_raw_select.sql](validacao_raw_select.sql).

## 1. Arquivos responsáveis pela RAW

| Artefato real | Papel confirmado |
|---|---|
| [carga_diaria.hwf](carga_diaria.hwf) | Verifica o Excel, chama `executar_validar_excel`, depois `executar_carga_raw` e por último `executar_carga_dw` |
| [validar_excel.hpl](validar_excel.hpl) | Lê as quatro abas, valida campos, conta registros e encaminha erros para Abort |
| [carga_raw.hpl](carga_raw.hpl) | Lê novamente o Excel e grava nas quatro tabelas RAW por TableOutput |
| `metadata/rdbms/postgres_final_dc.json` | Conexão nomeada `postgres_final_dc`, com configuração privada |
| [Final_DC_Jeans.xlsx](../dados/originais/Final_DC_Jeans.xlsx) | Origem efetivamente configurada nos leitores e no workflow |

Os leitores apontam para `C:/Projetos/final-dc/dados/originais/Final_DC_Jeans.xlsx`. A variante `Final_DC_Jeans_TESTE.xlsx` existente na pasta de dados não é a origem configurada nestes pipelines.

| Aba | Transform de entrada | Transform de saída | Destino |
|---|---|---|---|
| `Produtos` | `ler_excel_produtos` | `gravar_raw_produtos` | `raw.produtos` |
| `Lotes` | `ler_excel_lotes` | `gravar_raw_lotes` | `raw.lotes` |
| `Metas Mensais` | `ler_excel_metas` | `gravar_raw_metas` | `raw.metas` |
| `Vendas` | `ler_excel_vendas` | `gravar_raw_vendas` | `raw.vendas` |

Todas as saídas usam mapeamento explícito de campos, `auto_update_table_structure=N`, `always_drop_and_recreate=N`, `add_columns=N`, `drop_columns=N` e `change_column_types=N`. Esses arquivos pressupõem tabelas existentes.

## 2. SQL de criação e estrutura real instalada

A busca nos arquivos SQL, Hop, notebook, documentos e snapshots do escopo Final DC não localizou um script de criação das quatro tabelas RAW. O SQL embutido em `carga_diaria.hwf` carrega o DW e referencia a RAW existente. O DDL de provisionamento permanece sem localização nesta cópia do projeto.

Para superar essa lacuna documental, os SELECTs 01–04 do arquivo entregue consultaram `information_schema.columns`, `pg_catalog.pg_constraint`, `pg_catalog.pg_indexes` e `pg_catalog.pg_trigger`.

**Resultado instalado.** São 27 colunas. Todas têm `is_nullable = YES` e `column_default = NULL`. As quatro tabelas retornaram zero constraints, zero índices e zero triggers de usuário nos respectivos catálogos. Portanto, não há PK, UNIQUE, FK ou CHECK declarados nessas tabelas no estado consultado.

### `raw.produtos`

| Coluna | Tipo PostgreSQL confirmado |
|---|---|
| `sku` | `text` |
| `referencia` | `text` |
| `categoria` | `text` |
| `modelo` | `text` |
| `lavagem` | `text` |
| `tamanho` | `text` |
| `preco_tabela` | `numeric(12,2)` |

### `raw.lotes`

| Coluna | Tipo PostgreSQL confirmado |
|---|---|
| `id_lote` | `text` |
| `sku` | `text` |
| `origem` | `text` |
| `data_entrada` | `date` |
| `quantidade_entrada` | `integer` |
| `inicio_promocao` | `date` |

### `raw.metas`

| Coluna | Tipo PostgreSQL confirmado |
|---|---|
| `mes_referencia` | `date` |
| `vendedor` | `text` |
| `meta_faturamento` | `numeric(12,2)` |

### `raw.vendas`

| Coluna | Tipo PostgreSQL confirmado |
|---|---|
| `id_venda` | `text` |
| `data_venda` | `date` |
| `vendedor` | `text` |
| `forma_pagamento` | `text` |
| `sku` | `text` |
| `id_lote` | `text` |
| `quantidade` | `integer` |
| `preco_tabela_unit` | `numeric(12,2)` |
| `desconto_percentual` | `numeric(7,4)` |
| `desconto_total` | `numeric(12,2)` |
| `valor_liquido` | `numeric(12,2)` |

Os tipos Hop são `String`, `Date`, `Integer` e `BigNumber`. A precisão PostgreSQL acima foi obtida no catálogo do servidor. Há uma diferença entre leitores em `inicio_promocao`, tratado como `String` na validação e `Date` na carga RAW.

## 3. Grão, chaves candidatas e campos obrigatórios

| Tabela | Grão e chave candidata | Resultado de unicidade atual |
|---|---|---|
| `raw.produtos` | Uma linha por `sku` | 252 registros e 252 SKUs |
| `raw.lotes` | Uma linha por `id_lote`, com vínculo a `sku` | 2.706 registros e 2.706 lotes |
| `raw.metas` | Uma linha por `mes_referencia` e `vendedor` | 60 registros e 60 combinações |
| `raw.vendas` | Um item por `id_venda`, `sku` e `id_lote` | 7.047 registros e 7.047 combinações |

Essas são chaves candidatas verificadas nos dados e compatíveis com o consumo atual. Sua formalização como regra de negócio deve anteceder qualquer restrição futura. A tabela de vendas contém 4.715 IDs de venda para 7.047 itens. Um teste de unicidade apenas de `id_venda` classificaria itens legítimos da mesma venda como duplicações.

Os testes de chave após `lower(btrim(...))` também retornaram zero grupos duplicados. Essa normalização foi aplicada somente no SELECT diagnóstico.

| Tabela | Campos necessários ao contrato de integridade | Situação no Validator Hop |
|---|---|---|
| `raw.produtos` | `sku`, `categoria`, `preco_tabela` | Os três possuem `null_allowed=N`. SKU e categoria têm comprimento mínimo 1, preço mínimo 0,01 |
| `raw.lotes` | `id_lote`, `sku`, `data_entrada`, `quantidade_entrada` | Os quatro possuem `null_allowed=N`. Quantidade mínima 1 |
| `raw.vendas` | Todos os onze campos listados na estrutura acima, para identificação, vínculos e reconciliação financeira | Apenas `desconto_percentual` possui `null_allowed=N`. Os outros dez possuem `null_allowed=Y` |
| `raw.metas` | `mes_referencia`, `vendedor`, `meta_faturamento` | Os três possuem `null_allowed=N`. Valor mínimo 0,01 |

Em produtos, `referencia`, `modelo`, `lavagem` e `tamanho` alimentam atributos e segmentações. Eles estão preenchidos atualmente, mas sua obrigatoriedade ainda precisa ser formalizada, pois o Validator não os cobre. Em lotes, `origem` também está preenchida, sem regra de obrigatoriedade no Validator. `inicio_promocao` é derivado no Excel e merece validação de consistência com a data de entrada, inclusive quando faltar o valor calculado.

A validação de vendas já tem limites de quantidade mínima 1, preço mínimo 0,01, desconto percentual entre 0 e 1 e valores de desconto e líquido maiores ou iguais a zero. Permitir nulo impede que esses limites, isoladamente, assegurem preenchimento. A descrição de quantidade obrigatória diverge de `null_allowed=Y`.

Para campos textuais obrigatórios, testar tanto `IS NULL` quanto `btrim(campo) = ''`. O banco atualmente aceita os dois casos.

## 4. Controles de registros e reconciliação Excel → PostgreSQL

Em `validar_excel.hpl`, os transforms `contar_registros_produtos`, `contar_registros_lotes`, `contar_registros_metas` e `contar_registros_vendas` usam `COUNT_ANY`. Os campos resultantes são `total_produtos`, `total_lotes`, `total_metas` e `total_vendas`. Cada `verificar_quantidade_*` exige valor maior que zero. Os Dummy que alimentam contagem e validação usam `distribute=N`, preservando a cópia do fluxo para cada ramo.

Esse controle rejeita abas vazias. Não foi encontrado um gate que compare essas contagens do Excel às contagens efetivamente gravadas na RAW, nem persistência desses quatro totais para reconciliação após a carga. O SQL DW compara RAW e fatos posteriormente, o que não comprova por si só que a RAW recebeu o Excel completo.

Os leitores usam cabeçalho, ignoram linhas vazias, não param na primeira linha vazia, não têm limite de linhas e não ignoram erros de leitura. A conferência local desconsiderou o cabeçalho e linhas completamente vazias, lendo as quatro abas mapeadas.

### Resultados observados nesta revisão

| Destino | Registros no Excel | Registros no PostgreSQL | Total de controle Excel = PostgreSQL |
|---|---:|---:|---|
| `raw.produtos` | 252 | 252 | Soma de `preco_tabela` = 38.794,80 |
| `raw.lotes` | 2.706 | 2.706 | Soma de `quantidade_entrada` = 7.300 |
| `raw.metas` | 60 | 60 | Soma de `meta_faturamento` = 960.000,00 |
| `raw.vendas` | 7.047 | 7.047 | Soma de `valor_liquido` = 999.375,34 |

A soma dos preços dos produtos é usada como total técnico de controle e não representa faturamento. Em vendas, os controles adicionais confirmaram 7.069 peças e desconto total de 24.347,76. O PostgreSQL retornou bruto de 1.023.723,10, consistente com desconto mais líquido. As datas de venda vão de 01/01/2025 a 31/12/2025.

### Conferência de todas as colunas

O arquivo Excel foi aberto somente para leitura, usando valores armazenados das células e preservando suas fórmulas. Datas foram representadas em ISO, inteiros como texto inteiro e decimais na escala real do PostgreSQL, com arredondamento decimal HALF_UP. Identificadores mantiveram espaços e caixa originais. Cada linha foi serializada como array JSON na ordem de colunas do Hop. Foram ordenados os MD5 das linhas e calculado o MD5 de sua concatenação, preservando linhas repetidas.

A consulta 12 calcula a mesma assinatura no PostgreSQL. Os quatro resultados coincidiram com os do Excel.

| Tabela | Assinatura MD5 do multiconjunto, igual nos dois lados |
|---|---|
| `raw.produtos` | `30fd8b41d153f7aa6a50ae7b40e41074` |
| `raw.lotes` | `88b546efb1d787d10013390461b8a6c0` |
| `raw.metas` | `a04836f98605ff62fa3b3315d772743f` |
| `raw.vendas` | `650fefc6454e94fa1876daa1393561af` |

MD5 foi usado como checksum de reconciliação. Ele tem possibilidade teórica de colisão. A conferência foi acompanhada de contagens, totais, chaves e testes de integridade independentes. Para identificação da origem, o SHA-256 do Excel lido foi `cb07cf34d44622681b53c83bd256e2a68af109f2442cf61585e39ce6e6526666`.

Há 2.706 células com fórmula em `inicio_promocao`, todas com resultado armazenado disponível. A fórmula compartilhada tem origem em `F2`, com expressão `D2+91`. O PostgreSQL confirmou a diferença de 91 dias entre início da promoção e entrada para os 2.706 lotes. Essa regra corresponde à idade superior a 90 dias usada no projeto. O teste SQL utiliza D+91.

As consultas foram realizadas em chamadas separadas. Elas retratam o estado observado nesta revisão. Para uma conferência de execução futura, manter o Excel estável e uma janela consistente de leitura do destino, vinculando os controles ao mesmo processamento. A revisão não comprova atomicidade de cargas futuras.

## 5. SELECTs entregues e resultados

O arquivo [validacao_raw_select.sql](validacao_raw_select.sql) contém doze consultas, todas iniciadas por SELECT. Os nomes dos schemas, tabelas e colunas correspondem ao projeto e aos catálogos consultados. Nenhuma consulta cria objetos.

| Consulta | Controle | Resultado observado |
|---|---|---|
| 01 | Colunas, tipos, defaults e nulabilidade | 27 colunas, todas anuláveis, sem default |
| 02 | Constraints | Nenhuma |
| 03 | Índices | Nenhum |
| 04 | Triggers de usuário | Nenhum |
| 05 | Contagens, chaves distintas e somas | Correspondência nas quatro tabelas |
| 06 | Totais e datas de vendas | 4.715 vendas, 7.069 peças, líquido 999.375,34 |
| 07 | Nulos e textos vazios por coluna | Zero em todas as 27 colunas |
| 08 | Chaves candidatas duplicadas | Zero grupos e zero linhas excedentes nas quatro tabelas |
| 09 | Chaves após normalização diagnóstica | Zero grupos duplicados |
| 10 | Lotes/vendas órfãos, lote-SKU incompatível, venda anterior à entrada e saldo negativo por lote | Zero nas seis verificações |
| 11 | Valores válidos, mês de meta, fórmulas de desconto/líquido e promoção D+91 | Zero nas oito verificações |
| 12 | Checksum de todas as linhas e colunas | Correspondência nas quatro tabelas |

As fórmulas de vendas foram verificadas por linha com `desconto_total = round(quantidade * preco_tabela_unit * desconto_percentual, 2)` e `valor_liquido = round(quantidade * preco_tabela_unit - desconto_total, 2)`. A regra de desconto tem taxa fracionária, como 0,40 para 40%.

As consultas não retornaram registros individuais ou credenciais para o relatório. Os controles de nulos e de fórmulas são complementares, pois uma comparação comum pode omitir problemas envolvendo valores ausentes.

## 6. Duplicação, commits parciais e riscos

As quatro saídas `gravar_raw_*` possuem `truncate=Y`, `commit=1000`, `use_batch=Y`, `ignore_errors=N`, uma cópia por transform e `only_when_have_rows=N`. O fluxo RAW contém os quatro pares ExcelInput → TableOutput, sem transform de deduplicação, lookup ou upsert.

| Risco | Evidência e consequência | Recomendação mínima para revisão |
|---|---|---|
| Alto — carga parcial | Commits em lotes de 1.000 e quatro saídas. Não foi encontrada configuração explícita de transação única compartilhada nos artefatos locais | Confirmar configuração de execução efetiva e testar interrupção em base isolada. Definir publicação atômica ou recuperação integral das quatro tabelas antes da próxima carga operacional |
| Alto — duplicações e nulos futuros | Todas as colunas aceitam nulo. Ausência de constraints, índices e triggers de usuário. O pipeline não elimina duplicados do arquivo | Formalizar chaves candidatas e bloquear duplicados/nulos no gate de entrada. Avaliar restrições após revisão do contrato |
| Alto — validação permissiva em vendas | Dez campos têm `null_allowed=Y` | Alinhar a obrigatoriedade dos onze campos de venda com os cálculos e vínculos existentes |
| Alto — concorrência da carga completa | O lock consultivo de `carga_diaria.hwf` fica na etapa DW, depois da RAW | Definir exclusão mútua desde a leitura/validação até o término da publicação da RAW |
| Médio — controle de quantidade insuficiente | Gate atual verifica apenas contagem maior que zero | Comparar contagens, chaves e somas de origem/destino para cada execução e guardar o SHA-256 da origem |
| Médio — validação e carga leem o Excel separadamente | O arquivo pode mudar entre as duas leituras | Usar uma cópia estável ou verificar o mesmo hash de origem nas duas etapas |
| Médio — início da promoção validado como texto | Validação usa String, carga usa Date, origem tem fórmulas com cache | Alinhar a validação de tipo e conferir data derivada D+91 e disponibilidade de resultados das fórmulas |
| Médio — DDL sem localização | O catálogo confirma estrutura existente, mas o script de provisionamento não foi encontrado | Localizar ou documentar o DDL real para revisão e reprodução futura, preservando o servidor atual |

O truncamento configurado reduz o acúmulo entre recargas completas bem-sucedidas. Duplicações dentro do Excel continuam possíveis, e duas execuções concorrentes não estão protegidas de ponta a ponta pelo lock encontrado na etapa DW. O teste atual sem duplicados confirma os dados lidos, mas não exercita uma segunda carga real.

Não foi simulado crash ou rollback no Hop, pois isso exigiria uma carga em ambiente isolado. As configurações de execução externas ao projeto ainda precisam ser conferidas antes de concluir se há alguma transação compartilhada efetiva.

## 7. Critério de revisão antes do dbt

| Item | Situação nesta etapa |
|---|---|
| Arquivos e destinos RAW reais identificados | Concluído |
| Colunas, tipos e restrições reais consultados | Concluído |
| Reconciliação da origem atual com a RAW | Passou nos controles executados |
| Nulos, vazios, duplicações, vínculos e fórmulas atuais | Passaram nos SELECTs executados |
| DDL de provisionamento localizado | Pendente |
| Contrato formal das chaves e atributos obrigatórios | Pendente de revisão |
| Proteção de cargas futuras contra commits parciais e concorrência | Pendente de configuração efetiva e teste isolado |
| Alterações nos pipelines ou no PostgreSQL | Aguardam próxima etapa após revisão |
| Implementação do dbt | Aguardando esta revisão |

O diagnóstico sustenta a correspondência do Excel com o estado RAW consultado. O aceite da estratégia de ingestão depende das pendências de atomicidade, concorrência, validação de vendas e provisionamento acima.
