from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.providers.postgres.hooks.postgres import PostgresHook
from datetime import datetime, timedelta

default_args = {
    'owner': 'aluno',
    'depends_on_past': False,
    'retries': 1,
    'retry_delay': timedelta(minutes=5)
}

def extract(**context):
    # Example: read SalesOrderHeader and SalesOrderDetail from a source DB
    # Here we simulate reading by fetching from Postgres (assumes data loaded there)
    pg = PostgresHook(postgres_conn_id='postgres_default')
    sql = """SELECT soh.SalesOrderID, soh.OrderDate, sod.ProductID, sod.OrderQty, sod.LineTotal
             FROM Sales.SalesOrderHeader soh
             JOIN Sales.SalesOrderDetail sod ON soh.SalesOrderID = sod.SalesOrderID
             LIMIT 1000;
          """
    conn = pg.get_conn()
    cur = conn.cursor()
    cur.execute(sql)
    rows = cur.fetchall()
    # push to xcom
    context['ti'].xcom_push(key='extracted_rows', value=rows)

def transform(**context):
    rows = context['ti'].xcom_pull(key='extracted_rows', task_ids='extract')
    transformed = []
    for r in rows:
        salesorderid, orderdate, productid, qty, linetotal = r
        # simple transform example
        transformed.append({
            'order_id': salesorderid,
            'order_date': orderdate.strftime('%Y-%m-%d') if hasattr(orderdate, 'strftime') else str(orderdate),
            'product_id': productid,
            'quantity': qty,
            'line_total': float(linetotal)
        })
    context['ti'].xcom_push(key='transformed_rows', value=transformed)

def load_dimensions(**context):
    transformed = context['ti'].xcom_pull(key='transformed_rows', task_ids='transform')
    pg = PostgresHook(postgres_conn_id='postgres_default')
    conn = pg.get_conn()
    cur = conn.cursor()
    # This is a simplified example: in a real scenario, you'd upsert into dim tables.
    for row in transformed:
        cur.execute("""INSERT INTO dim_produto (id_produto, nome_produto)
                       VALUES (%s, %s)
                       ON CONFLICT (id_produto) DO NOTHING;""",
                    (row['product_id'], f'Produto {row["product_id"]}'))
    conn.commit()

def load_fact(**context):
    transformed = context['ti'].xcom_pull(key='transformed_rows', task_ids='transform')
    pg = PostgresHook(postgres_conn_id='postgres_default')
    conn = pg.get_conn()
    cur = conn.cursor()
    for row in transformed:
        cur.execute("""INSERT INTO fato_vendas (id_tempo, id_cliente, id_produto, quantidade, valor_unitario, valor_total, custo_unitario, lucro_total)
                       VALUES ( (SELECT id_tempo FROM dim_tempo WHERE data = %s LIMIT 1),
                                1, %s, %s, %s, %s, %s, %s );""",
                    (row['order_date'], row['product_id'], row['quantity'], row['line_total']/row['quantity'] if row['quantity'] else 0,
                     row['line_total'], 0, row['line_total']))
    conn.commit()

with DAG(
    'etl_adventureworks',
    default_args=default_args,
    description='ETL para AdventureWorks -> DW Postgres',
    schedule_interval='@daily',
    start_date=datetime(2025, 1, 1),
    catchup=False,
    max_active_runs=1
) as dag:

    t_extract = PythonOperator(
        task_id='extract',
        python_callable=extract,
        provide_context=True
    )

    t_transform = PythonOperator(
        task_id='transform',
        python_callable=transform,
        provide_context=True
    )

    t_load_dims = PythonOperator(
        task_id='load_dims',
        python_callable=load_dimensions,
        provide_context=True
    )

    t_load_fact = PythonOperator(
        task_id='load_fact',
        python_callable=load_fact,
        provide_context=True
    )

    t_extract >> t_transform >> t_load_dims >> t_load_fact
