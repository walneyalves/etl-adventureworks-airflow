# Construção de um Data Warehouse e Processo ETL para Análise de Vendas da Base AdventureWorks

**Autor:** Alfredo França — Unisales  
**Disciplina:** Projeto de Análise e Fluxo de Dados - OLAP e ETL (EADGERENCIAL02)  

## 1. Introdução

A análise de dados tem se tornado um ponto central para empresas que precisam entender seu desempenho e tomar decisões baseadas em evidências. Nesse contexto, a construção de um **Data Warehouse (DW)** e a utilização de técnicas de **ETL (Extract, Transform, Load)** são fundamentais para organizar informações e permitir análises mais profundas, principalmente quando os dados de origem se encontram em estruturas operacionais complexas.

Este trabalho apresenta o desenvolvimento de um DW baseado na base **AdventureWorks**, amplamente utilizada para fins acadêmicos. O objetivo foi criar um modelo multidimensional, propor indicadores relevantes para análise e desenvolver um processo ETL utilizando o **Apache Airflow**, tendo o **PostgreSQL** como base do Data Warehouse.

Além disso, o ambiente de execução do Airflow e do PostgreSQL foi configurado via **Docker** com `docker compose`, o que garantiu reprodutibilidade, isolamento das dependências e facilidade de implantação. O uso de containers facilitou a instalação local e permitiu demonstrar a execução do pipeline sem alterações no ambiente do desenvolvedor.

## 2. Desenvolvimento

### 2.1 Análise do Modelo AdventureWorks

A base AdventureWorks apresenta um cenário de vendas composto por pedidos, clientes, produtos e territórios. Apesar de ser bem estruturada, ela segue um formato **OLTP**, adequado para operações, mas não para análises.

As principais tabelas analisadas e utilizadas na construção do DW foram:

- **SalesOrderHeader** – informações gerais do pedido  
- **SalesOrderDetail** – itens vendidos em cada pedido  
- **Product** – catálogo de produtos  
- **Customer** – dados dos clientes  
- **SalesTerritory** – localização das vendas  

A partir da análise, identificou-se que grande parte das consultas de interesse exigiria junções complexas. Isso reforçou a necessidade de um modelo multidimensional para simplificar a análise e melhorar o desempenho das consultas.

### 2.2 Definição dos Indicadores

Foram definidos dez indicadores que representam bem o contexto de vendas e fornecem suporte para decisões gerenciais. A seleção foi feita considerando padrões comuns de análise comercial e informações disponíveis na base.

**Indicadores definidos:**
1. Faturamento total mensal  
2. Quantidade de pedidos por mês  
3. Ticket médio  
4. Faturamento por categoria de produto  
5. Total de unidades vendidas por produto  
6. Faturamento por território  
7. Top 10 clientes por valor de compra  
8. Crescimento percentual do faturamento mês a mês  
9. Participação de cada categoria no faturamento total  
10. Margem estimada por produto  

### 2.3 Modelo Multidimensional Proposto

O modelo adotado foi um esquema estrela, com uma tabela fato central (**fato_vendas**) e as dimensões **dim_tempo**, **dim_produto**, **dim_cliente** e **dim_territorio**. A tabela fato armazena medidas como quantidade, valor_unitario, valor_total, custo_unitario e lucro_total, além das chaves para cada dimensão.

*(No repositório acompanham-se os diagramas e o dicionário de dados.)*

### 2.4 Processo ETL no Apache Airflow

O pipeline foi implementado como uma DAG no Airflow, com as seguintes etapas principais:

1. **extração** — leitura das tabelas fonte (AdventureWorks)  
2. **transformação** — limpeza, padronização e cálculo de colunas derivadas (ex.: lucro)  
3. **carga de dimensões** — inserção/atualização das tabelas de dimensões no PostgreSQL  
4. **carga da tabela fato** — inserção dos registros consolidados

A DAG foi criada para rodar de forma idempotente e inclui validações simples após cada carga. O ambiente de execução do Airflow foi implantado via Docker Compose, com um serviço PostgreSQL para o DW e um serviço Adminer para inspeção rápida do banco. Isso garante que qualquer avaliador consiga subir o ambiente localmente com os comandos indicados no README.

### 2.5 Scripts SQL para Cálculo dos Indicadores

Alguns exemplos de consultas utilizadas para validar e extrair os KPIs:

**Faturamento mensal**
```sql
SELECT ano, mes, SUM(valor_total) AS faturamento
FROM fato_vendas
JOIN dim_tempo USING (id_tempo)
GROUP BY ano, mes
ORDER BY ano, mes;
```

**Ticket médio**
```sql
SELECT SUM(valor_total) / COUNT(id_venda) AS ticket_medio
FROM fato_vendas;
```

**Top 10 clientes**
```sql
SELECT c.nome, SUM(f.valor_total) AS total
FROM fato_vendas f
JOIN dim_cliente c USING (id_cliente)
GROUP BY c.nome
ORDER BY total DESC
LIMIT 10;
```

## 3. Considerações Finais

A construção do Data Warehouse baseada na AdventureWorks permitiu transformar um modelo operacional em uma estrutura analítica adequada para geração de insights. O uso do Airflow para orquestração e do Docker para o ambiente de execução facilitou a replicação e demonstração do projeto.

Como próximos passos recomenda-se criar dashboards (Power BI ou Metabase) e adicionar testes automatizados ao pipeline.

---

## Repositório e Execução

O repositório acompanha:
- DAG do Airflow em `dags/etl_adventureworks.py`  
- Scripts SQL em `sql/`  
- docker-compose para subir Airflow + PostgreSQL + Adminer  
- README com instruções de uso

Abra o README para instruções rápidas de execução.

--- 
