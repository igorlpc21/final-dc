
<div align="center">

# FINAL DC
### Engenharia de Dados & Business Intelligence

<img src="docs/assets/banner-final-dc.png" alt="Banner do projeto Final DC" width="100%">

**Do dado à decisão: transformando dados operacionais em inteligência de negócio.**

![Apache Hop](https://img.shields.io/badge/Apache%20Hop-ETL-00A6E2?style=for-the-badge)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![dbt](https://img.shields.io/badge/dbt%20Core-FF694B?style=for-the-badge&logo=dbt&logoColor=white)
![Metabase](https://img.shields.io/badge/Metabase-509EE2?style=for-the-badge&logo=metabase&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)

**Projeto de portfólio | Loja fictícia de jeans feminino | Dados de 2025**

</div>

---

## 📌 Sobre o projeto

O **Final DC** é um projeto de Engenharia de Dados, Análise de Dados e Business Intelligence desenvolvido a partir de um cenário fictício de uma loja de jeans feminino.

O desafio foi transformar dados operacionais armazenados em planilhas Excel em informações estruturadas, validadas e úteis para a gestão comercial.

O projeto contempla:

- Análise exploratória dos dados.
- Integração e validação com Apache Hop.
- Armazenamento em PostgreSQL.
- Transformações SQL com dbt Core.
- Modelagem dimensional e marts analíticos.
- Testes automatizados de qualidade.
- Dashboards interativos no Metabase.
- Análises de vendas, estoque e desempenho comercial.

O objetivo é demonstrar o desenvolvimento de uma solução de dados que vai além dos dashboards, trabalhando a qualidade e a organização das informações desde a origem.

---

## 🎯 Desafio de negócio

O cenário representa uma empresa que utiliza planilhas para registrar suas operações comerciais.

O projeto busca ajudar a responder perguntas como:

- Quanto a empresa faturou durante o ano?
- Quais categorias geraram mais receita?
- Quais vendedores atingiram suas metas?
- Quais tamanhos tiveram maior volume de vendas?
- Quais produtos apresentam baixa cobertura de estoque?
- Quais lotes estão armazenados há mais de 90 dias?
- Quais produtos podem ser avaliados para reposição ou promoção?
- Como acompanhar o desempenho comercial ao longo do tempo?

### Contexto da empresa fictícia

| Característica | Descrição |
|---|---|
| Segmento | Varejo de jeans feminino |
| Categorias | Calça, short, saia, jaqueta e macacão |
| Vendedores | 5 |
| Pagamentos | Crédito, débito, PIX e dinheiro |
| Estoque | Controle por produtos e lotes |
| Metas | Acompanhamento mensal |
| Produtos antigos | Análise de lotes acima de 90 dias |
| Período | Janeiro a dezembro de 2025 |

---

# 🏗️ Arquitetura da solução

<div align="center">

<img src="docs/assets/pipeline-final-dc.png" alt="Arquitetura ilustrativa do projeto Final DC" width="100%">

<sub>Representação visual das tecnologias utilizadas no projeto.</sub>

</div>

### Fluxo tecnológico

**Excel → Apache Hop → PostgreSQL → dbt Core → Metabase**

| Etapa | Tecnologia | Responsabilidade |
|---|---|---|
| Origem | Excel | Dados operacionais |
| Integração | Apache Hop | Validação, extração e carga |
| Armazenamento | PostgreSQL | Persistência dos dados |
| Transformação | dbt Core | Modelagem SQL e testes |
| Visualização | Metabase | Dashboards e indicadores |

> **Observação técnica:** a imagem apresenta a arquitetura geral da solução. Os dashboards originais do Metabase utilizam o Data Warehouse operacional, enquanto o ambiente dbt DEV foi desenvolvido e homologado separadamente. A migração automática desses dashboards para os modelos dbt DEV não foi realizada nesta entrega.

### Visão geral do projeto

<details>
<summary><strong>Visualizar infográfico completo do Final DC</strong></summary>

<br>

<img src="docs/assets/visao-geral-final-dc.png" alt="Infográfico ilustrativo do Final DC" width="100%">

</details>

---

# ⚙️ Engenharia de Dados

## 1. Origem e análise exploratória

A fonte principal é uma planilha Excel contendo informações de:

- Produtos.
- Lotes de entrada.
- Vendas.
- Metas mensais.

A análise exploratória foi utilizada para compreender os dados disponíveis, identificar seus relacionamentos e definir as regras necessárias para o processamento.

**Arquivos utilizados:**

- Planilha: `dados/originais/Final_DC_Jeans.xlsx`
- Notebook: `notebooks/01_analise_exploratoria.ipynb`

---

## 2. Integração e ETL com Apache Hop

O Apache Hop foi utilizado para desenvolver os processos de validação e carga.

Entre as regras implementadas estão:

- Verificação de datas válidas.
- Validação de quantidades positivas.
- Conferência de valores financeiros.
- Consistência entre vendas, produtos e lotes.
- Verificação de identificadores.
- Tratamento de registros inconsistentes.
- Interrupção do processamento em situações de falha.

### Workflow real do Apache Hop

<div align="center">

<img src="docs/assets/apache-hop-workflow-dbt-dev.png" alt="Workflow real de integração no Apache Hop" width="65%">

<sub>Captura real do workflow desenvolvido no ambiente local.</sub>

</div>

O workflow coordena as etapas do processamento, incluindo:

1. Verificação da existência da planilha.
2. Execução da validação dos dados.
3. Carregamento dos dados no PostgreSQL.
4. Chamada das transformações com dbt.
5. Tratamento de falhas e interrupção do processo.

O fluxo também contém uma etapa relacionada à carga no Data Warehouse operacional.

### Principais arquivos públicos do Apache Hop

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

As versões com o sufixo `.publico` foram preparadas para compartilhamento, preservando as configurações privadas do ambiente local.

**Limitação:** essas versões públicas ainda não foram homologadas em uma instalação independente e exigem configuração de conexões, variáveis de ambiente e caminhos de execução.

---

## 3. Armazenamento no PostgreSQL

O PostgreSQL foi utilizado para armazenar os dados carregados pelo Apache Hop.

No ambiente DEV, as tabelas RAW foram validadas com os seguintes volumes:

| Tabela RAW | Registros |
|---|---:|
| Produtos | 252 |
| Lotes | 2.706 |
| Metas | 60 |
| Vendas | 7.047 |

Essas tabelas fornecem as informações utilizadas na modelagem analítica com dbt Core.

---

## 4. Modelagem dimensional com dbt Core

O dbt Core foi utilizado para organizar as transformações SQL, desenvolver modelos analíticos e implementar testes de qualidade.

O projeto possui **13 modelos**, distribuídos entre staging, dimensões, tabelas fato e marts analíticos.

### Staging — 4 modelos

| Modelo | Finalidade |
|---|---|
| `stg_produtos` | Preparação dos dados de produtos |
| `stg_lotes` | Preparação dos dados de lotes |
| `stg_metas` | Preparação das metas mensais |
| `stg_vendas` | Preparação dos registros de vendas |

### Dimensões — 4 modelos

| Modelo | Finalidade |
|---|---|
| `dim_produto` | Características dos produtos |
| `dim_vendedor` | Informações dos vendedores |
| `dim_forma_pagamento` | Formas de pagamento |
| `dim_data` | Estrutura temporal |

### Tabelas fato — 2 modelos

| Modelo | Finalidade |
|---|---|
| `fato_vendas` | Registros e métricas de vendas |
| `fato_metas` | Metas comerciais |

### Marts analíticos — 3 modelos

| Modelo | Finalidade |
|---|---|
| `mart_desempenho_vendedores` | Desempenho e metas dos vendedores |
| `mart_estoque_lotes` | Análises de estoque por lote |
| `mart_movimentacao_estoque_mensal` | Movimentação mensal do estoque |

Os modelos estão disponíveis no diretório:

`dbt/final_dc_jeans/models/`

O repositório contém os arquivos SQL e YAML utilizados na implementação.

---

## 5. Testes e qualidade dos dados

A qualidade dos dados foi incorporada ao processo de transformação.

Entre as verificações estão:

- Unicidade de chaves.
- Integridade referencial.
- Consistência financeira.
- Ausência de duplicidades indevidas.
- Quantidades e valores válidos.
- Consistência entre produtos, lotes e vendas.
- Regras de estoque.
- Reconciliação de indicadores.

### Resultado da homologação

| Indicador | Resultado |
|---|---:|
| Modelos dbt | **13** |
| Testes dbt | **85** |
| Verificações aprovadas | **98** |
| Erros | **0** |
| Avisos | **0** |

### Evidência da execução

O log da homologação no ambiente dbt DEV registrou:

```text
Completed successfully
Done. PASS=98 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=98
```

**Resultado:** 98 verificações aprovadas, sem erros ou avisos.

O resultado é apresentado diretamente a partir do log, sem depender de imagens ou capturas adicionais.

---

# 📊 Business Intelligence — Metabase

Os dashboards originais foram desenvolvidos no Metabase, utilizando o Data Warehouse operacional.

A solução foi organizada em três áreas:

1. Visão Geral de Vendas.
2. Inteligência de Estoque.
3. Insights e Recomendações Comerciais.

As imagens abaixo são **capturas reais dos dashboards desenvolvidos**, utilizando dados fictícios referentes ao ano de 2025.

---

## Dashboard 01 — Visão Geral de Vendas

O primeiro dashboard reúne os principais indicadores de desempenho comercial.

### Indicadores principais

| Indicador | Resultado |
|---|---:|
| Faturamento líquido | **R$ 999.375,34** |
| Quantidade de vendas | **4.715** |
| Peças vendidas | **7.069** |
| Ticket médio | **R$ 211,96** |

### Visão principal do dashboard

<div align="center">

<img src="docs/assets/metabase-vendas-visao-geral.png" alt="Visão Geral de Vendas no Metabase" width="100%">

</div>

O painel permite acompanhar o faturamento, o volume de vendas, o ticket médio e a evolução mensal.

Também apresenta a contribuição de cada categoria para a receita.

### Desempenho dos vendedores e metas

<div align="center">

<img src="docs/assets/metabase-vendas-vendedores-metas.png" alt="Faturamento por vendedor e ranking de metas mensais" width="100%">

</div>

Essa análise permite comparar o faturamento dos vendedores e acompanhar a quantidade de meses em que cada profissional atingiu sua meta.

### Formas de pagamento e tamanhos vendidos

<div align="center">

<img src="docs/assets/metabase-vendas-pagamentos-tamanhos.png" alt="Formas de pagamento e tamanhos vendidos" width="100%">

</div>

As visualizações permitem analisar a participação das formas de pagamento e identificar os tamanhos com maior volume de peças vendidas.

**Aplicação comercial:** acompanhar resultados, comparar o desempenho dos vendedores e compreender o comportamento das vendas.

---

## Dashboard 02 — Inteligência de Estoque

O segundo dashboard foi desenvolvido para acompanhar os saldos históricos de estoque e identificar oportunidades de melhoria na gestão dos produtos.

**Data de referência: 31/12/2025.**

### Indicadores principais

| Indicador | Resultado |
|---|---:|
| Peças em estoque | **231** |
| SKUs com saldo | **57** |
| Lotes com saldo | **98** |
| Peças em lotes acima de 90 dias | **55** |

### Indicadores de estoque

<div align="center">

<img src="docs/assets/metabase-estoque-indicadores.png" alt="Indicadores históricos de estoque no Metabase" width="100%">

</div>

### Evolução do saldo e estoque por categoria

<div align="center">

<img src="docs/assets/metabase-estoque-evolucao-categorias.png" alt="Evolução mensal do saldo e estoque por categoria" width="100%">

</div>

Esses gráficos permitem observar a movimentação histórica dos saldos e a distribuição das peças entre as categorias.

### Distribuição por tamanho e modelo

<div align="center">

<img src="docs/assets/metabase-estoque-tamanhos-modelos.png" alt="Estoque por tamanho e modelo" width="100%">

</div>

A análise permite identificar combinações de categoria, tamanho e modelo com maior concentração de estoque.

### Sinais históricos de estoque

<div align="center">

<img src="docs/assets/metabase-estoque-sinais.png" alt="Sinais históricos de estoque" width="100%">

</div>

Foram desenvolvidas análises para investigar:

- Produtos sem saldo e com vendas recentes.
- Produtos com saldo e sem vendas recentes.
- SKUs com cobertura abaixo do limite de referência.
- Lotes antigos sem movimentação recente.
- Possíveis inconsistências nos saldos.

Esses sinais representam oportunidades de investigação e não ordens automáticas de compra.

### Análise de SKUs e cobertura

<details>
<summary><strong>Visualizar tabelas de SKUs e cobertura estimada</strong></summary>

<br>

<img src="docs/assets/metabase-estoque-skus-cobertura.png" alt="Análise de SKUs sem saldo e cobertura estimada" width="100%">

</details>

### Lotes antigos e política promocional

<details>
<summary><strong>Visualizar lotes elegíveis para avaliação promocional</strong></summary>

<br>

<img src="docs/assets/metabase-estoque-lotes-promocao.png" alt="Lotes antigos e política promocional" width="100%">

</details>

O cenário comercial considera produtos em lotes acima de 90 dias como candidatos à avaliação de desconto de 40%.

A aplicação efetiva de qualquer promoção depende da análise de margem e das condições comerciais.

**Aplicação comercial:** apoiar o planejamento de estoque, a investigação de reposição e a identificação de itens antigos.

---

## Dashboard 03 — Insights e Recomendações Comerciais

O terceiro dashboard reúne análises destinadas à identificação de oportunidades e ao apoio às decisões comerciais.

### Indicadores principais

| Indicador | Resultado |
|---|---:|
| SKUs sem saldo com vendas recentes | **170** |
| SKUs com cobertura abaixo do limite | **8** |
| Peças antigas sem vendas recentes | **37** |
| Peças em lotes acima de 90 dias | **55** |

### Indicadores de investigação

<div align="center">

<img src="docs/assets/metabase-insights-indicadores.png" alt="Indicadores reais de insights comerciais" width="100%">

</div>

Os indicadores utilizam o histórico até 31/12/2025.

As prioridades P1 e P2 representam classificações para investigação e não pedidos automáticos de compra.

### Ranking de investigação e lotes antigos

<div align="center">

<img src="docs/assets/metabase-insights-investigacoes.png" alt="Ranking de investigação de reposição e lotes antigos" width="100%">

</div>

As análises consideram:

- SKU.
- Categoria.
- Modelo.
- Tamanho.
- Saldo.
- Vendas recentes.
- Demanda média estimada.
- Cobertura de estoque.
- Idade dos lotes.

**Aplicação comercial:** apoiar o planejamento de compras, a avaliação de promoções e a investigação de produtos com baixa disponibilidade ou movimentação.

---

# 📈 Resultados consolidados

Os resultados abaixo representam o cenário fictício de 2025.

| Área | Indicador | Resultado |
|---|---|---:|
| Vendas | Faturamento anual | R$ 999.375,34 |
| Vendas | Quantidade de vendas | 4.715 |
| Vendas | Peças vendidas | 7.069 |
| Vendas | Ticket médio | R$ 211,96 |
| Estoque | Saldo em 31/12/2025 | 231 |
| Estoque | SKUs com saldo | 57 |
| Estoque | Lotes com saldo | 98 |
| Estoque | Peças em lotes acima de 90 dias | 55 |
| Engenharia | Modelos dbt | 13 |
| Qualidade | Testes dbt | 85 |
| Homologação | Verificações aprovadas | 98 |

### Acompanhamento de metas

No fechamento de dezembro de 2025:

- Meta total da equipe: **R$ 80.000,00**.
- Faturamento realizado: **R$ 80.216,76**.
- Vendedores que atingiram a meta: **2 de 5**.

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
│       │
│       ├── metabase-vendas-visao-geral.png
│       ├── metabase-vendas-vendedores-metas.png
│       ├── metabase-vendas-pagamentos-tamanhos.png
│       │
│       ├── metabase-estoque-indicadores.png
│       ├── metabase-estoque-evolucao-categorias.png
│       ├── metabase-estoque-tamanhos-modelos.png
│       ├── metabase-estoque-sinais.png
│       ├── metabase-estoque-skus-cobertura.png
│       ├── metabase-estoque-lotes-promocao.png
│       │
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

# 🚀 Como reproduzir o projeto

O projeto foi desenvolvido em ambiente Windows.

### Pré-requisitos

- Git.
- Python.
- PostgreSQL.
- Apache Hop.
- dbt Core com adaptador PostgreSQL.
- Metabase.
- Docker, quando utilizado para executar os serviços.

### 1. Clonar o repositório

```bash
git clone https://github.com/igorlpc21/final-dc.git
cd final-dc
```

### 2. Configurar o PostgreSQL

Criar um banco PostgreSQL e definir as credenciais necessárias para conexão.

As configurações privadas utilizadas no ambiente original não são publicadas.

### 3. Configurar o Apache Hop

Instalar o Apache Hop e configurar o projeto.

Será necessário ajustar as conexões do banco, os caminhos das transformações e as variáveis de ambiente.

Os arquivos públicos utilizam referências como:

- `${PROJECT_HOME}`
- `${FINAL_DC_DB_PASSWORD}`

Essas variáveis devem ser configuradas conforme o ambiente de execução.

### 4. Configurar o dbt Core

O projeto dbt está localizado em:

`dbt/final_dc_jeans/`

Após configurar o perfil e as dependências, os comandos básicos são:

```bash
dbt debug
dbt run
dbt test
```

A execução exige um banco PostgreSQL com as estruturas de origem esperadas pelos modelos.

### 5. Configurar o Metabase

O diretório `metabase/` contém a configuração utilizada para o ambiente de visualização.

Após iniciar o Metabase, configurar sua conexão com o PostgreSQL.

Os dashboards originais utilizam o Data Warehouse operacional.

As imagens deste README são capturas reais desses dashboards, mas não substituem suas definições e configurações originais.

### 6. Executor local

No ambiente de desenvolvimento, o executor principal é:

```bat
executar_final_dc.cmd
```

O arquivo depende dos caminhos locais das ferramentas e das configurações utilizadas no projeto.

**Importante:** os arquivos públicos do Apache Hop foram preparados para documentação, mas ainda não foram homologados em outra instalação.

---

## 🔐 Segurança

O repositório utiliza regras no `.gitignore` para evitar a publicação de:

- Credenciais privadas.
- Perfis locais de conexão.
- Backups.
- Logs.
- Ambientes virtuais.
- Arquivos temporários.
- Componentes fora do escopo.

As credenciais devem ser configuradas no ambiente de execução, sem incluir senhas reais no código publicado.

---

## ✅ Status do projeto

| Entrega | Situação |
|---|---|
| Análise exploratória | Concluída |
| Apache Hop | Pipeline local homologado |
| PostgreSQL | Cargas validadas |
| dbt Core | 13 modelos homologados |
| Qualidade | 85 testes aprovados |
| Metabase | Dashboards desenvolvidos |
| Documentação visual | Capturas reais incorporadas |
| GitHub | Repositório publicado |
| Reprodução independente | Não homologada |

### Limitações e escopo

O ambiente dbt DEV e o Data Warehouse operacional utilizado pelos dashboards originais do Metabase são estruturas distintas.

A migração automática dos dashboards para os modelos dbt DEV não foi realizada nesta entrega.

A automação de notificações via Telegram foi retirada do escopo final.

Todos os dados e indicadores representam exclusivamente um cenário fictício de 2025.

---

## 💡 Considerações finais

O Final DC demonstra a aplicação prática de técnicas de Engenharia de Dados e Business Intelligence em um cenário comercial.

O desenvolvimento contemplou o entendimento das fontes de dados, a construção de pipelines, a validação de informações, a modelagem dimensional e a criação de indicadores.

O projeto mostra que uma solução de BI envolve mais do que desenvolver gráficos: é necessário garantir consistência, organização e clareza para transformar dados em informações úteis para o negócio.

---

## 👨‍💻 Autor

**Igor Monteiro**

Engenharia de Dados | Análise de Dados | Business Intelligence

[GitHub — igorlpc21](https://github.com/igorlpc21)

---

<div align="center">

### FINAL DC

**Do dado à decisão.**

*Projeto demonstrativo com dados fictícios — 2025.*

</div>
