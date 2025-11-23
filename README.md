# AdventureWorks DW - ETL com Airflow (Docker)

Repositório com a implementação do Data Warehouse e do pipeline ETL para a base AdventureWorks.
Esta versão está preparada para execução via **Docker Compose**: Airflow + PostgreSQL + Adminer.

## Estrutura do projeto
```
/dags
/sql
/images
docker-compose.yaml
README.md
article.md
```

## Requisitos
- Docker (versão compatível com docker compose)
- Docker Compose

## Como rodar (passo a passo)
1. Clone o repositório:
```bash
git clone <seu-repositorio>
cd adventureworks_dw_project
```

2. Inicialize containers:
```bash
docker compose up -d
```

3. Acesse:
- Airflow Web: http://localhost:8085 (user: admin / senha: admin)
- Adminer: http://localhost:8080 (conecte com host: postgres, user: airflow, pass: airflow, db: adventureworks_dw)

4. Copie os scripts SQL de `sql/create_tables.sql` e rode no banco `adventureworks_dw` (Adminer ou psql) para criar as tabelas do DW.

5. Configure uma conexão no Airflow (se necessário) chamada `postgres_default` apontando para:
```
Host: postgres
Database: adventureworks_dw
User: airflow
Password: airflow
Port: 5432
```

6. A DAG `etl_adventureworks` estará disponível no Airflow. Execute manualmente ou aguarde o agendamento diário.

## Observações
- Os dados fontes (AdventureWorks OLTP) não são incluídos por questões de licença; este repositório assume que o avaliador fornecerá as tabelas de origem no mesmo banco PostgreSQL ou que você adaptará a extração para o SQL Server original.
- Ajuste os scripts SQL conforme o seu ambiente e versão do PostgreSQL.

