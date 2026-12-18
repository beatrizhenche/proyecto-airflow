# Utilizamos la imagen oficial de Airflow como imagen base
FROM apache/airflow:3.3.1-python3.14

# Copiamos el DAG dentro de la imagen
COPY dags/etl_productos.py /opt/airflow/dags/etl_productos.py

# Copiamos el CSV que contiene los productos
COPY data/productos.csv /opt/airflow/data/productos.csv