# Data Warehouse NovaDrive - Airflow + Snowflake + dbt

Pipeline ELT de ponta a ponta para uma montadora de veículos fictícia (NovaDrive): os dados de vendas, que chegam em tempo real a um banco PostgreSQL, são extraídos e carregados no Snowflake por uma DAG do Airflow rodando em uma instância AWS EC2, transformados e modelados de forma dimensional com o dbt e apresentados em um dashboard no Looker Studio.

---

## Problema de negócio

A NovaDrive tem um sistema transacional (PostgreSQL) que registra continuamente vendas, veículos, clientes, vendedores e concessionárias. Esse banco não foi pensado para análise: consultas analíticas concorrem com a operação e os dados estão normalizados para gravação, não para leitura.

O objetivo do projeto é construir um **Data Warehouse** que centralize esses dados, organize-os em um modelo dimensional e permita responder perguntas como:

- Quais veículos mais vendem e geram mais receita?
- Qual o desempenho de cada vendedor e concessionária?
- Como as vendas evoluem ao longo do tempo?

---

## Arquitetura

![Arquitetura](docs/img/arquitetura.png)

| Etapa | Ferramenta | O que faz |
|---|---|---|
| Origem | **PostgreSQL** | Banco transacional com novas vendas geradas em tempo real |
| Orquestração | **Apache Airflow** (Docker em **AWS EC2**) | DAG que extrai as tabelas do Postgres e carrega no Snowflake |
| Armazenamento | **Snowflake** | Data Warehouse em nuvem; schema `stage` recebe os dados crus |
| Transformação | **dbt Cloud** | Limpeza, modelagem dimensional e camada de análises |
| Visualização | **Looker Studio** | Dashboard de vendas |

---

## Modelagem (dbt)

![Lineage do dbt](docs/img/lineage_dbt.png)

O projeto dbt está organizado em camadas:

| Camada | Modelos | Função |
|---|---|---|
| **Sources** | `veiculos`, `vendedores`, `clientes`, `concessionarias`, `cidades`, `estados`, `vendas` | Tabelas cruas no schema `stage` do Snowflake |
| **Staging** | `stg_*` | Padronização de nomes, tipos e limpeza — 1 modelo por source |
| **Dimensions** | `dim_veiculos`, `dim_vendedores`, `dim_clientes`, `dim_concessionarias`, `dim_cidades`, `dim_estados` | Entidades descritivas do negócio |
| **Facts** | `fct_vendas` | Fato central: uma linha por venda, ligada às dimensões |
| **Analysis** | `analise_vendas_veiculos`, `analise_vendas_vendedor`, `analise_vendas_temporal`, `analise_vendas_concessionarias` | Agregações prontas para consumo no dashboard |

**Hierarquia geográfica:** `dim_estados` → `dim_cidades` → `dim_concessionarias`. As dimensões geográficas são mantidas normalizadas (trecho em *snowflake schema*), o que permite analisar vendas por concessionária, cidade e estado sem duplicar atributos.

A documentação completa, descrição dos modelos, colunas e lineage interativo, está publicada via GitHub Pages: **[ver documentação do dbt](https://marialicer.github.io/dw-montadora-airflow-dbt-snowflake/)**.

---

## Orquestração (Airflow)

![DAG no Airflow](docs/img/dag_airflow.png)

O Airflow roda via **Docker Compose** em uma instância **AWS EC2** (Ubuntu). A DAG conecta-se ao PostgreSQL de origem e carrega as tabelas no schema `stage` do Snowflake. As credenciais ficam nas *Connections* do Airflow, fora do código.

Passo a passo da configuração da instância: [`airflow/setup_ec2.md`](airflow/setup_ec2.md)

---

## Dashboard

![Dashboard](docs/img/dashboard.png)

Dashboard construído no Looker Studio sobre os modelos da camada de análise, com visões de vendas por estados, concessionária e cidade.

🔗 **[Acessar o dashboard](https://datastudio.google.com/reporting/d4cf15f1-89b4-4e9a-b179-db98db050d26)**

> O ambiente Snowflake utilizado foi uma conta trial; caso o dashboard não carregue os dados, as imagens acima registram o resultado final.

---

## Estrutura do repositório

```
├── airflow/
│   ├── docker-compose.yaml      # Airflow via Docker (exemplos desativados)
│   ├── .env.example
│   ├── setup_ec2.md             # configuração da instância EC2
│   └── dags/                    # DAG de carga Postgres → Snowflake
├── dbt_project/
│   ├── dbt_project.yml
│   └── models/
│       ├── staging/
│       ├── dimensions/
│       ├── facts/
│       └── analysis/
├── sql/
│   └── setup_snowflake.sql      # warehouse, database, schema e tabelas de stage
└── docs/                        # documentação do dbt (GitHub Pages) e imagens
```

---

## Como reproduzir

1. **Snowflake** — criar uma conta e executar [`sql/setup_snowflake.sql`](sql/setup_snowflake.sql) para criar warehouse, database `novadrive`, schema `stage` e as tabelas.
2. **Airflow** — subir uma instância EC2 seguindo [`airflow/setup_ec2.md`](airflow/setup_ec2.md), copiar a DAG para a pasta `dags/` e criar as Connections do Postgres e do Snowflake pela interface (Admin → Connections).
3. **dbt** — conectar o projeto da pasta `dbt_project/` ao Snowflake (dbt Cloud ou dbt Core) e executar:
   ```bash
   dbt build
   dbt docs generate
   ```
4. **Looker Studio** — conectar ao Snowflake e usar os modelos da camada `analysis` como fonte.

---

## Decisões técnicas

- **ELT em vez de ETL:** os dados são carregados crus no Snowflake e transformados dentro do warehouse, aproveitando o poder de processamento da nuvem e mantendo o histórico original disponível.
- **Camadas no dbt (staging → dimensions/facts → analysis):** separa limpeza, modelagem e regras de negócio, facilitando manutenção e reaproveitamento.
- **Airflow em EC2 com Docker:** ambiente isolado e reproduzível; o EBS foi ampliado para 20 GB para comportar as imagens do Airflow.
- **Warehouse com `AUTO_SUSPEND = 60`:** o Snowflake suspende o processamento após 1 minuto ocioso, reduzindo o consumo de créditos.

---

## Próximos passos

- [ ] Ampliar os testes de qualidade no dbt (`unique`, `not_null`, `relationships` entre fato e dimensões)
- [ ] Transformar `fct_vendas` em modelo incremental
- [ ] Adicionar CI com GitHub Actions executando `dbt build` a cada push

---

## Stack

`PostgreSQL` `Apache Airflow` `Docker` `AWS EC2` `Snowflake` `dbt` `SQL` `Looker Studio`

---

## Créditos

Projeto desenvolvido a partir do curso **[Bootcamp Engenharia de Dados](https://www.udemy.com/course/bootcamp-engenharia-de-dados/)** (Udemy), que forneceu a empresa fictícia NovaDrive e o banco de origem. 

---

**Maria Alice Rocha** · [GitHub](https://github.com/marialicer)
