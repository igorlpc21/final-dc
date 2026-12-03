
# Final DC | Engenharia de Dados e Business Intelligence

Projeto de Engenharia de Dados e Business Intelligence desenvolvido a partir de um cenário fictício de uma loja de jeans feminino.

A proposta é demonstrar como transformar dados operacionais em informações estratégicas para apoiar decisões comerciais, utilizando um pipeline de dados que vai desde a planilha Excel até a visualização em dashboards.

## Objetivo do projeto

Desenvolver uma solução de dados para uma empresa do setor varejista, permitindo acompanhar:

- Faturamento e desempenho das vendas.
- Metas e produtividade dos vendedores.
- Movimentação e saldo de estoque.
- Produtos com maior e menor giro.
- Produtos com baixa cobertura de estoque.
- Lotes antigos e oportunidades de promoção.
- Indicadores para apoiar decisões comerciais.

O projeto também contempla validação, integração, modelagem dimensional e testes de qualidade dos dados.

---

## Arquitetura da solução

**Excel → Apache Hop → PostgreSQL → dbt Core → Metabase**

```text
             FONTE DE DADOS
                   |
                   v
            +-------------+
            |    Excel    |
            |  Arquivos   |
            |   .xlsx     |
            +-------------+
                   |
                   v
          +-----------------+
          |   Apache Hop    |
          |-----------------|
          | Validação       |
          | Extração        |
          | Transformação   |
          | Carga           |
          +-----------------+
                   |
                   v
          +-----------------+
          |   PostgreSQL    |
          |-----------------|
          | Tabelas RAW     |
          | Armazenamento   |
          +-----------------+
                   |
                   v
          +-----------------+
          |    dbt Core     |
          |-----------------|
          | Staging         |
          | Dimensões       |
          | Tabelas fato    |
          | Marts           |
          | Testes          |
          +-----------------+
                   |
                   v
          +-----------------+
          |    Metabase     |
          |-----------------|
          | Dashboards      |
          | Indicadores     |
          | Análises        |
          +-----------------+
```

**Nota:** essa arquitetura representa o fluxo proposto para a solução. Os dashboards originais do Metabase utilizam o Data Warehouse operacional; o ambiente dbt DEV foi desenvolvido e validado separadamente.

---

## Tecnologias utilizadas

| Tecnologia | Aplicação |
|---|---|
| Excel | Fonte de dados da empresa fictícia |
| Apache Hop | Validação, integração e carga de dados |
| PostgreSQL | Banco de dados relacional |
| dbt Core | Transformações SQL, modelagem e testes |
| Metabase | Dashboards e indicadores |
| SQL | Consultas, validações e análises |
| Python | Apoio à análise exploratória e automações |
| Git e GitHub | Versionamento e documentação |

---

## Cenário de negócio

A empresa fictícia trabalha com a venda de jeans feminino e possui diferentes categorias de produtos.

**Categorias comercializadas:**

- Calças
- Shorts
- Saias
- Jaquetas
- Macacões

O cenário também contempla:

- Cinco vendedores.
- Metas mensais de vendas.
- Diferentes tamanhos e modelos.
- Controle de entrada e saída de produtos.
- Identificação de lotes antigos.
- Análise de produtos para reposição.
- Política promocional para produtos antigos.

O período histórico analisado corresponde ao ano de **2025**.

---

## Etapas do projeto

### 1. Coleta e análise exploratória

Os dados têm origem em uma planilha Excel contendo informações relacionadas a:

- Produtos
- Lotes
- Vendas
- Metas mensais

Nessa etapa, são avaliados os dados disponíveis, as estruturas das tabelas, os relacionamentos e as regras de negócio.

A análise exploratória também auxilia na identificação de possíveis inconsistências antes do processamento.

### 2. Integração de dados com Apache Hop

O Apache Hop foi utilizado para implementar os processos de validação e carga.

Entre as verificações desenvolvidas estão:

- Consistência dos identificadores.
- Validação de datas.
- Quantidades positivas.
- Conferência dos valores financeiros.
- Integridade das referências entre vendas, produtos e lotes.
- Identificação de registros inconsistentes.

Os workflows organizam a execução das transformações e o carregamento dos dados no PostgreSQL.

### 3. Armazenamento no PostgreSQL

Os dados são carregados em tabelas RAW, responsáveis por armazenar as informações utilizadas nas etapas posteriores.

No ambiente DEV, foram validados os seguintes volumes:

| Tabela RAW | Registros |
|---|---:|
| Produtos | 252 |
| Lotes | 2.706 |
| Metas | 60 |
| Vendas | 7.047 |

Esses registros representam a base utilizada no processo de transformação e modelagem.

### 4. Transformação e modelagem com dbt Core

O dbt Core foi utilizado para organizar as transformações SQL e estruturar os dados em modelos analíticos.

O projeto contempla **13 modelos**, divididos entre staging, dimensões, fatos e marts.

#### Staging

- `stg_produtos`
- `stg_lotes`
- `stg_metas`
- `stg_vendas`

#### Dimensões

- `dim_produto`
- `dim_vendedor`
- `dim_forma_pagamento`
- `dim_data`

#### Tabelas fato

- `fato_vendas`
- `fato_metas`

#### Marts analíticos

- `mart_desempenho_vendedores`
- `mart_estoque_lotes`
- `mart_movimentacao_estoque_mensal`

Essa estrutura permite separar a preparação dos dados da construção de indicadores e análises de negócio.

### 5. Qualidade e testes

A qualidade dos dados foi tratada como parte essencial do processo.

Foram implementados **85 testes dbt**, incluindo verificações relacionadas a:

- Chaves únicas.
- Integridade referencial.
- Valores válidos.
- Consistência financeira.
- Duplicidades.
- Regras de estoque.
- Reconciliação de indicadores.

A execução de homologação registrou **13 modelos e 85 testes aprovados**.

### 6. Visualização no Metabase

O Metabase foi utilizado para desenvolver painéis voltados ao acompanhamento das operações comerciais.

Os dashboards foram organizados em três áreas principais.

**Visão Geral de Vendas**

- Faturamento.
- Quantidade de vendas.
- Peças vendidas.
- Ticket médio.
- Desempenho mensal.
- Resultados por categoria e vendedor.

**Inteligência de Estoque**

- Saldo de estoque.
- Produtos por categoria e tamanho.
- Lotes antigos.
- Produtos em promoção.
- Movimentação de estoque.
- Cobertura estimada.

**Insights Comerciais**

- Produtos com necessidade de reposição.
- Produtos com baixa cobertura.
- Itens antigos sem vendas recentes.
- Tendências comerciais.
- Indicadores de apoio à tomada de decisão.

---

## Resultados da demonstração

Os indicadores abaixo foram apurados a partir da base fictícia correspondente ao ano de 2025.

| Indicador | Resultado |
|---|---:|
| Faturamento anual | R$ 999.375,34 |
| Vendas realizadas | 4.715 |
| Peças vendidas | 7.069 |
| Ticket médio | R$ 211,96 |
| Estoque final | 231 peças |
| SKUs com saldo no final do período | 57 |
| Lotes com saldo no final do período | 98 |
| Peças em estoque com mais de 90 dias | 55 |

Esses indicadores permitem acompanhar o desempenho da operação e identificar oportunidades de melhoria no planejamento comercial e no controle de estoque.

---

## Estrutura do repositório

```text
final-dc/
|
|-- dados/
|   |-- originais/
|       |-- Final_DC_Jeans.xlsx
|
|-- hop/
|   |-- carga_diaria.publico.hwf
|   |-- carga_diaria_dbt_dev.publico.hwf
|   |-- carga_raw.publico.hpl
|   |-- carga_raw_dbt_dev.publico.hpl
|   |-- validar_excel.publico.hpl
|   |-- validar_excel_dbt_dev.publico.hpl
|   |-- project-config.json
|
|-- dbt/
|   |-- final_dc_jeans/
|       |-- models/
|       |   |-- staging/
|       |   |-- marts/
|       |-- tests/
|       |-- dbt_project.yml
|
|-- metabase/
|   |-- compose.yaml
|
|-- notebooks/
|   |-- 01_analise_exploratoria.ipynb
|
|-- executar_dbt_dev.cmd
|-- executar_dbt_dev.ps1
|-- executar_final_dc.cmd
|-- .gitignore
|-- README.md
```

A estrutura acima apresenta os principais arquivos do projeto. Configurações privadas, logs, backups e ambientes virtuais não fazem parte da versão pública.

---

## Execução do projeto

O ambiente original foi desenvolvido no Windows, utilizando PostgreSQL, Apache Hop, dbt Core e Metabase.

O executor local principal é:

`executar_final_dc.cmd`

Esse arquivo coordena a execução do workflow do Apache Hop responsável pelo processamento dos dados e pela chamada do dbt.

### Requisitos

Para reproduzir a solução, é necessário:

1. Instalar o PostgreSQL e criar as estruturas necessárias.
2. Instalar o Apache Hop e configurar o projeto.
3. Configurar as conexões do PostgreSQL.
4. Instalar o dbt Core e suas dependências.
5. Configurar o perfil de conexão do dbt.
6. Definir as variáveis de ambiente necessárias.
7. Configurar o Metabase e sua conexão com o banco de dados.

### Arquivos públicos do Apache Hop

As transformações e os workflows disponibilizados para o GitHub possuem o sufixo `.publico`.

As versões públicas utilizam referências parametrizadas, incluindo:

`${PROJECT_HOME}`

`${FINAL_DC_DB_PASSWORD}`

Essas variáveis precisam ser configuradas conforme o ambiente de execução.

**Importante:** os arquivos públicos foram preparados para compartilhamento e documentação, mas ainda não foram homologados em uma instalação independente. A configuração de conexões, caminhos e dependências é necessária para sua utilização.

O executor local também utiliza caminhos específicos do ambiente de desenvolvimento e pode exigir adaptação para execução em outro computador.

---

## Ambientes de desenvolvimento e visualização

O projeto possui duas estruturas que devem ser diferenciadas.

### Data Warehouse operacional

Utilizado na construção dos dashboards originais do Metabase.

### Ambiente dbt DEV

Utilizado no desenvolvimento e na homologação das transformações com dbt Core, incluindo staging, dimensões, fatos, marts e testes.

Os resultados do ambiente dbt DEV foram validados separadamente. A migração dos dashboards originais para os modelos do ambiente dbt DEV não foi realizada nesta entrega.

---

## Segurança e versionamento

Para evitar a exposição de informações locais, o repositório utiliza um arquivo `.gitignore`.

Entre os arquivos excluídos da publicação estão:

- Senhas e configurações privadas.
- Perfis locais de conexão.
- Ambientes virtuais Python.
- Backups.
- Logs.
- Arquivos temporários.
- Componentes fora do escopo da versão final.

As configurações de conexão devem ser fornecidas pelo responsável pela instalação, preferencialmente por variáveis de ambiente ou mecanismos apropriados de gerenciamento de segredos.

---

## Aplicações práticas

A solução demonstra como técnicas de engenharia e análise de dados podem apoiar empresas do varejo em atividades como:

- Acompanhamento diário das vendas.
- Gestão de metas comerciais.
- Identificação de produtos com baixo estoque.
- Controle de produtos sem giro.
- Planejamento de reposição.
- Análise do desempenho dos vendedores.
- Apoio a decisões baseadas em dados.

A arquitetura também pode servir como referência para soluções semelhantes em outros pequenos negócios, mediante adaptação das fontes de dados e regras de negócio.

---

## Status do projeto

**Pipeline local de engenharia de dados e modelagem homologado.**

- Validações e cargas realizadas com Apache Hop.
- Dados armazenados no PostgreSQL.
- Modelos e testes dbt homologados.
- Dashboards comerciais desenvolvidos no Metabase.
- Versões públicas dos workflows preparadas para documentação.
- Reprodução independente da versão pública ainda não validada.

A integração de notificações pelo Telegram foi retirada do escopo final.

---

## Considerações finais

O Final DC foi desenvolvido para demonstrar, na prática, a construção de uma solução de dados aplicada a um cenário comercial.

Mais do que criar dashboards, o objetivo foi trabalhar o ciclo de dados: compreender o negócio, validar informações, organizar integrações, estruturar modelos analíticos e transformar os resultados em indicadores úteis para a tomada de decisão.

**Engenharia de Dados | Análise de Dados | Business Intelligence**
