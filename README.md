
<div align="center">

# FINAL DC
### Engenharia de Dados & Business Intelligence

<img src="docs/assets/banner-final-dc.png" alt="Banner do Final DC" width="100%">

**Do dado à decisão: transformando informações operacionais em inteligência de negócio.**

![Apache Hop](https://img.shields.io/badge/Apache%20Hop-ETL-00A6E2?style=for-the-badge)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![dbt](https://img.shields.io/badge/dbt%20Core-FF694B?style=for-the-badge&logo=dbt&logoColor=white)
![Metabase](https://img.shields.io/badge/Metabase-509EE2?style=for-the-badge&logo=metabase&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)

**Projeto de portfólio | Varejo de jeans feminino | Dados fictícios de 2025**

</div>

---

## 📌 Sobre o projeto

O **Final DC** é um projeto de Engenharia de Dados, Análise de Dados e Business Intelligence desenvolvido a partir de um cenário fictício de uma loja de jeans feminino.

O desafio foi construir uma solução que transformasse dados armazenados em planilhas Excel em informações estruturadas, confiáveis e úteis para a gestão comercial.

A solução contempla:

- Análise exploratória dos dados.
- Validação e integração com Apache Hop.
- Armazenamento em PostgreSQL.
- Transformações e modelagem dimensional com dbt Core.
- Testes automatizados de qualidade.
- Dashboards interativos no Metabase.
- Indicadores de vendas, estoque e desempenho comercial.

O objetivo não foi apenas desenvolver gráficos, mas trabalhar o ciclo de dados desde a origem até a análise para tomada de decisão.

---

## 🎯 Desafio de negócio

Imagine uma loja que registra suas operações em planilhas, mas enfrenta dificuldades para responder perguntas como:

- Quanto a empresa faturou durante o ano?
- Quais categorias geram mais receita?
- Quais vendedores atingiram suas metas?
- Quais tamanhos têm maior saída?
- Quais produtos precisam de reposição?
- Quanto do estoque está parado há mais de 90 dias?
- Quais lotes podem ser avaliados para promoções?
- Quais indicadores ajudam a melhorar o planejamento comercial?

O Final DC foi desenvolvido para estruturar os dados necessários para responder a essas perguntas.

### Contexto da empresa fictícia

| Característica | Descrição |
|---|---|
| Segmento | Varejo de jeans feminino |
| Categorias | Calça, short, saia, jaqueta e macacão |
| Vendedores | 5 |
| Formas de pagamento | Crédito, débito, PIX e dinheiro |
| Controle de estoque | Produtos, tamanhos, modelos e lotes |
| Metas | Acompanhamento mensal |
| Produtos antigos | Análise de lotes acima de 90 dias |
| Período analisado | Janeiro a dezembro de 2025 |

---

## 🏗️ Arquitetura da solução

<div align="center">

<img src="docs/assets/pipeline-final-dc.png" alt="Pipeline de engenharia de dados do Final DC" width="100%">

</div>

### Fluxo tecnológico

**Excel → Apache Hop → PostgreSQL → dbt Core → Metabase**

| Camada | Tecnologia | Responsabilidade |
|---|---|---|
| Origem | Excel | Dados operacionais |
| Integração | Apache Hop | Validação, extração e carga |
| Armazenamento | PostgreSQL | Persistência dos dados |
| Transformação | dbt Core | Staging, modelagem e testes |
| Visualização | Metabase | Indicadores e dashboards |

A arquitetura representa a estrutura desenvolvida para integração e análise dos dados.

**Observação técnica:** os dashboards originais do Metabase utilizam o Data Warehouse operacional. O ambiente dbt DEV foi desenvolvido e homologado separadamente. A migração automática dos dashboards para os modelos dbt DEV não faz parte desta entrega.

---

# ⚙️ Engenharia de Dados

## 1. Origem e análise exploratória

A fonte principal é uma planilha Excel contendo informações de:

- Produtos.
- Lotes de entrada.
- Vendas realizadas.
- Metas mensais dos vendedores.

O primeiro trabalho consiste em compreender os dados, suas relações e as regras de negócio.

Na análise exploratória, foram consideradas questões como consistência dos campos, formatos, relacionamentos e possíveis problemas que poderiam comprometer os indicadores.

**Arquivo de demonstração:**

`dados/originais/Final_DC_Jeans.xlsx`

**Notebook:**

`notebooks/01_analise_exploratoria.ipynb`

---

## 2. Integração e ETL com Apache Hop

O Apache Hop foi utilizado para construir os processos de validação e carga dos dados.

Entre as regras implementadas estão:

- Verificação de datas válidas.
- Quantidades maiores que zero.
- Conferência dos valores financeiros.
- Consistência das informações de produtos e lotes.
- Validação das referências utilizadas nas vendas.
- Identificação de registros inconsistentes.
- Interrupção do processo quando condições de validação não são atendidas.

### Workflow desenvolvido

<div align="center">

<img src="docs/assets/apache-hop-workflow-dbt-dev.png" alt="Workflow real do Apache Hop no projeto Final DC" width="65%">

<sub>Captura real do Apache Hop: controle da execução das etapas de validação, carga e processamento.</sub>

</div>

O workflow organiza as etapas do processo, incluindo a verificação da existência do arquivo, a validação da planilha, a carga dos dados e a chamada de transformação com dbt.

Também foram configurados caminhos de tratamento de falhas, permitindo interromper a execução quando uma etapa não é concluída corretamente.

### Arquivos públicos do Apache Hop

```text
hop/
├── carga_diaria.publico.hwf
├── carga_diaria_dbt_dev.publico.hwf
├── carga_raw.publico.hpl
├── carga_raw_dbt_dev.publico.hpl
├── validar_excel.publico.hpl
├── validar_excel_dbt_dev.publico.hpl
├── project-config.json
└── validacao_raw_select.sql
```

Os arquivos com sufixo `.publico` foram preparados para compartilhamento sem publicar as configurações privadas de conexão do ambiente original.

**Nota:** as versões públicas ainda não foram homologadas em uma instalação independente. É necessário configurar as conexões, as variáveis de ambiente e os caminhos de execução.

---

## 3. Armazenamento no PostgreSQL

O PostgreSQL é utilizado para armazenar os dados carregados e disponibilizá-los para as transformações analíticas.

No ambiente DEV, foram validados os seguintes volumes:

| Tabela RAW | Registros |
|---|---:|
| Produtos | 252 |
| Lotes | 2.706 |
| Metas | 60 |
| Vendas | 7.047 |

A separação entre dados de origem e modelos analíticos permite organizar melhor o processo de transformação.

---

## 4. Modelagem dimensional com dbt Core

O dbt Core foi utilizado para organizar as transformações SQL, desenvolver modelos analíticos e aplicar testes de qualidade.

Foram implementados **13 modelos dbt**, divididos entre staging, dimensões, fatos e marts.

### Staging — 4 modelos

| Modelo | Descrição |
|---|---|
| `stg_produtos` | Preparação dos dados de produtos |
| `stg_lotes` | Preparação dos dados de lotes |
| `stg_metas` | Preparação das metas mensais |
| `stg_vendas` | Preparação dos registros de vendas |

### Dimensões — 4 modelos

| Modelo | Descrição |
|---|---|
| `dim_produto` | Características dos produtos |
| `dim_vendedor` | Informações dos vendedores |
| `dim_forma_pagamento` | Métodos de pagamento |
| `dim_data` | Estrutura temporal |

### Tabelas fato — 2 modelos

| Modelo | Descrição |
|---|---|
| `fato_vendas` | Registros e métricas de vendas |
| `fato_metas` | Metas comerciais |

### Marts analíticos — 3 modelos

| Modelo | Descrição |
|---|---|
| `mart_desempenho_vendedores` | Desempenho e metas |
| `mart_estoque_lotes` | Análises de lotes e estoque |
| `mart_movimentacao_estoque_mensal` | Movimentação mensal de estoque |

### Testes e qualidade

O ambiente dbt DEV foi homologado com:

| Indicador | Quantidade |
|---|---:|
| Modelos dbt | **13** |
| Testes dbt | **85** |
| Total de verificações aprovadas na homologação | **98** |

As verificações incluem unicidade, integridade referencial, consistência financeira, regras de estoque, duplicidades e reconciliação de indicadores.

---

# 📊 Business Intelligence — Metabase

O Metabase foi utilizado para transformar os dados do Data Warehouse operacional em dashboards e análises comerciais.

Foram desenvolvidas três áreas principais:

1. Visão Geral de Vendas.
2. Inteligência de Estoque.
3. Insights e Recomendações Comerciais.

As imagens apresentadas nesta seção são **capturas reais do Metabase**, referentes aos dashboards desenvolvidos com dados fictícios do ano de 2025.

---

## Dashboard 01 — Visão Geral de Vendas

O primeiro dashboard reúne indicadores para acompanhar o desempenho comercial.

### Indicadores principais

| Indicador | Resultado |
|---|---:|
| Faturamento líquido | **R$ 999.375,34** |
| Vendas realizadas | **4.715** |
| Peças vendidas | **7.069** |
| Ticket médio | **R$ 211,96** |

### Visão principal do dashboard

<div align="center">

<img src="docs/assets/metabase-vendas-visao-geral.png" alt="Dashboard real de vendas no Metabase" width="100%">

</div>

O painel apresenta os indicadores de faturamento, quantidade de vendas, peças vendidas e ticket médio, além de gráficos de faturamento por mês e por categoria.

### Desempenho dos vendedores e metas

<div align="center">

<img src="docs/assets/metabase-vendas-vendedores-metas.png" alt="Faturamento por vendedor e ranking de metas" width="100%">

</div>

Essa análise permite comparar o faturamento dos vendedores e observar a frequência com que cada profissional atingiu suas metas mensais.

### Pagamentos e tamanhos vendidos

<div align="center">

<img src="docs/assets/metabase-vendas-pagamentos-tamanhos.png" alt="Formas de pagamento e tamanhos mais vendidos" width="100%">

</div>

As visualizações permitem avaliar a participação das formas de pagamento no faturamento e identificar os tamanhos com maior volume de peças vendidas.

**Aplicação de negócio:** apoiar decisões relacionadas a metas, desempenho comercial, mix de produtos e comportamento das vendas.

---

## Dashboard 02 — Inteligência de Estoque

O segundo dashboard foi desenvolvido para acompanhar o saldo histórico de estoque e identificar oportunidades de melhoria na gestão dos produtos.

**Data de referência:** 31/12/2025.

### Indicadores principais

| Indicador | Resultado |
|---|---:|
| Peças em estoque | **231** |
| SKUs com saldo | **57** |
| Lotes com saldo | **98** |
| Peças em lotes acima de 90 dias | **55** |

### Indicadores de estoque

<div align="center">

<img src="docs/assets/metabase-estoque-indicadores.png" alt="Indicadores reais de estoque no Metabase" width="100%">

</div>

### Evolução do saldo e estoque por categoria

<div align="center">

<img src="docs/assets/metabase-estoque-evolucao-categorias.png" alt="Evolução mensal do estoque e saldo por categoria" width="100%">

</div>

Esses gráficos permitem acompanhar a evolução mensal do saldo e a distribuição dos produtos entre as categorias.

### Distribuição por tamanho e modelo

<div align="center">

<img src="docs/assets/metabase-estoque-tamanhos-modelos.png" alt="Estoque histórico por tamanho e modelo" width="100%">

</div>

A análise ajuda a identificar quais combinações de categoria, tamanho e modelo apresentam maior concentração de estoque.

### Sinais históricos de estoque

<div align="center">

<img src="docs/assets/metabase-estoque-sinais.png" alt="Regras e sinais históricos de estoque" width="100%">

</div>

Foram desenvolvidas análises para investigar condições como:

- Produtos sem saldo e com vendas recentes.
- Produtos com saldo e baixa movimentação.
- SKUs com cobertura positiva inferior ao limite de referência.
- Lotes antigos sem vendas recentes.
- Eventuais inconsistências de saldo.

Esses sinais são utilizados como apoio à investigação e não representam, isoladamente, ordens de compra.

### Análise de SKUs e cobertura

<details>
<summary><strong>Visualizar tabelas de SKUs sem saldo e cobertura estimada</strong></summary>

<br>

<img src="docs/assets/metabase-estoque-skus-cobertura.png" alt="Tabelas reais de SKUs e cobertura estimada" width="100%">

</details>

### Lotes elegíveis para análise de promoção

<details>
<summary><strong>Visualizar lotes antigos e política promocional</strong></summary>

<br>

<img src="docs/assets/metabase-estoque-lotes-promocao.png" alt="Lotes antigos elegíveis para avaliação promocional" width="100%">

</details>

A regra comercial considera produtos em lotes acima de 90 dias para possível aplicação de desconto de 40%.

A aplicação efetiva de qualquer promoção exige avaliação de margem e validação comercial.

**Aplicação de negócio:** apoiar a gestão de estoque, o planejamento de reposição e a identificação de produtos com baixa movimentação.

---

## Dashboard 03 — Insights e Recomendações Comerciais

O terceiro dashboard reúne sinais para apoiar a investigação de oportunidades comerciais.

### Indicadores de investigação

| Indicador | Resultado |
|---|---:|
| SKUs sem saldo com vendas recentes | **170** |
| SKUs com cobertura abaixo do limite de referência | **8** |
| Peças antigas sem venda recente | **37** |
| Peças em lotes acima de 90 dias | **55** |

### Visão dos indicadores

<div align="center">

<img src="docs/assets/metabase-insights-indicadores.png" alt="Indicadores reais de insights comerciais no Metabase" width="100%">

</div>

As análises consideram o histórico até 31/12/2025.

Os indicadores P1 e P2 representam prioridades de investigação, não pedidos automáticos de compra.

### Ranking para investigação de reposição

<div align="center">

<img src="docs/assets/metabase-insights-investigacoes.png" alt="Ranking real de investigação de reposição e lotes antigos" width="100%">

</div>

Esse painel permite examinar registros considerando:

- SKU e características do produto.
- Saldo disponível.
- Vendas recentes.
- Demanda média estimada.
- Cobertura de estoque.
- Idade dos lotes.

A finalidade é auxiliar a identificação de produtos que merecem atenção comercial.

**Aplicação de negócio:** apoiar análises de reposição, planejamento de compras, avaliação de promoções e investigação de produtos com baixo giro.

---

# 📈 Resultados do projeto

<div align="center">

### Indicadores históricos de 2025

| Vendas | Estoque | Qualidade |
|---|---|---|
| R$ 999.375,34 faturados | 231 peças em estoque | 85 testes dbt |
| 4.715 vendas | 57 SKUs com saldo | 13 modelos dbt |
| 7.069 peças vendidas | 98 lotes com saldo | 98 verificações aprovadas |

</div>

Os resultados demonstram como diferentes áreas de análise podem ser construídas a partir de dados operacionais estruturados.

### Exemplos de decisões apoiadas pelos indicadores

**Vendas:** comparar períodos, categorias e vendedores para compreender o desempenho comercial.

**Estoque:** avaliar saldo, movimentação e concentração de produtos para apoiar o planejamento.

**Reposição:** identificar produtos que exigem investigação antes de novas compras.

**Promoções:** identificar lotes antigos e avaliar oportunidades de redução do estoque parado.

**Qualidade:** detectar inconsistências que poderiam comprometer os indicadores.

---

## 📂 Estrutura do repositório

```text
final-dc/
│
├── dados/
│   └── originais/
│       └── Final_DC_Jeans.xlsx
│
├── docs/
│   └── assets/
│       ├── banner-final-dc.png
│       ├── pipeline-final-dc.png
│       ├── visao-geral-final-dc.png
│       ├── dashboard-vendas.png
│       ├── dashboard-estoque.png
│       ├── dashboard-insights.png
│       │
│       ├── apache-hop-workflow-dbt-dev.png
│       ├── metabase-vendas-visao-geral.png
│       ├── metabase-vendas-vendedores-metas.png
│       ├── metabase-vendas-pagamentos-tamanhos.png
│       ├── metabase-estoque-indicadores.png
│       ├── metabase-estoque-evolucao-categorias.png
│       ├── metabase-estoque-tamanhos-modelos.png
│       ├── metabase-estoque-sinais.png
│       ├── metabase-estoque-skus-cobertura.png
│       ├── metabase-estoque-lotes-promocao.png
│       ├── metabase-insights-indicadores.png
│       └── metabase-insights-investigacoes.png
│
├── hop/
│   ├── carga_diaria.publico.hwf
│   ├── carga_diaria_dbt_dev.publico.hwf
│   ├── carga_raw.publico.hpl
│   ├── carga_raw_dbt_dev.publico.hpl
│   ├── validar_excel.publico.hpl
│   └── validar_excel_dbt_dev.publico.hpl
│
├── dbt/
│   └── final_dc_jeans/
│       ├── models/
│       │   ├── staging/
│       │   └── marts/
│       ├── tests/
│       ├── dbt_project.yml
│       └── README.md
│
├── metabase/
│   └── compose.yaml
│
├── notebooks/
│   └── 01_analise_exploratoria.ipynb
│
├── executar_dbt_dev.cmd
├── executar_dbt_dev.ps1
├── executar_final_dc.cmd
├── .gitignore
└── README.md
```

---

## 🚀 Reprodução do projeto

O projeto foi desenvolvido em ambiente Windows, utilizando Apache Hop, PostgreSQL, dbt Core e Metabase.

### Pré-requisitos

- Git.
- Python.
- PostgreSQL.
- Apache Hop.
- dbt Core e adaptador PostgreSQL.
- Metabase.
- Docker, quando utilizado para executar os serviços.

### Clonar o repositório

```bash
git clone https://github.com/igorlpc21/final-dc.git
cd final-dc
```

### Configuração do ambiente

Para reproduzir o projeto, é necessário:

1. Criar e configurar um banco PostgreSQL.
2. Configurar as conexões do Apache Hop.
3. Definir as variáveis de ambiente utilizadas pelas transformações.
4. Ajustar os caminhos dos arquivos e dos executores.
5. Configurar o perfil do dbt Core.
6. Executar os modelos e testes.
7. Configurar o Metabase para consultar o banco de dados.

Os arquivos públicos utilizam referências como:

- `${PROJECT_HOME}`
- `${FINAL_DC_DB_PASSWORD}`

O executor `executar_final_dc.cmd` pertence ao ambiente local de desenvolvimento e contém dependências de instalação que podem precisar de adaptação.

As versões públicas do Apache Hop foram preparadas para compartilhamento, mas ainda não foram validadas em uma instalação independente.

### Comandos de referência para dbt

Após configurar o ambiente e acessar o diretório do projeto dbt:

```bash
dbt debug
dbt run
dbt test
```

Esses comandos são exemplos de execução e exigem um perfil de conexão válido.

---

## 🔐 Segurança

O repositório utiliza um arquivo `.gitignore` para evitar a publicação de:

- Senhas e perfis privados.
- Backups.
- Logs.
- Ambientes virtuais.
- Arquivos temporários.
- Configurações locais sensíveis.
- Componentes fora do escopo.

As credenciais devem ser configuradas no ambiente de execução, sem publicação de senhas reais no repositório.

---

## ✅ Status do projeto

| Componente | Situação |
|---|---|
| Análise exploratória | Concluída |
| Apache Hop | Pipeline local homologado |
| PostgreSQL | Carga e armazenamento validados |
| dbt Core | 13 modelos homologados |
| Testes dbt | 85 testes aprovados |
| Metabase | Dashboards desenvolvidos |
| GitHub | Repositório publicado |
| Workflows públicos | Preparados para documentação |
| Reprodução independente | Pendente de homologação |

### Limitações e escopo

Os dashboards originais do Metabase foram desenvolvidos sobre o Data Warehouse operacional.

O ambiente dbt DEV foi homologado separadamente. A migração dos dashboards originais para os modelos dbt DEV não foi realizada nesta entrega.

A automação de notificações via Telegram foi retirada do escopo final.

Os dados e indicadores representam exclusivamente um cenário fictício de 2025.

---

## 💡 Considerações finais

O Final DC demonstra a aplicação prática de conceitos de Engenharia e Análise de Dados em um cenário comercial.

O desenvolvimento contemplou desde o entendimento da origem dos dados até a construção de pipelines, estruturas analíticas, testes de qualidade e dashboards.

O principal objetivo foi mostrar que o valor de uma solução de Business Intelligence não está apenas nos gráficos, mas também na confiabilidade dos dados, na organização dos processos e na capacidade de transformar informações em decisões.

---

## 👨‍💻 Autor

**Igor Monteiro**

Áreas de atuação e estudo:

- Engenharia de Dados.
- Análise de Dados.
- Business Intelligence.
- SQL e bancos de dados.
- ETL / ELT.
- Modelagem dimensional.
- Visualização de dados.

[GitHub — igorlpc21](https://github.com/igorlpc21)

---

<div align="center">

### FINAL DC

**Engenharia de Dados | Análise de Dados | Business Intelligence**

*Do dado à decisão.*

</div>
