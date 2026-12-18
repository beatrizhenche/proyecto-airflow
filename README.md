
# Entrega final — ETL con Airflow y PostgreSQL

## Alumno y repositorio

- **Nombre:** Beatriz Henche Aguilares
- **URL del repositorio:** https://github.com/beatrizhenche/proyecto-airflow

## Requisitos

Para realizar esta práctica utilizamos las siguientes herramientas:

| Herramienta | Versión |
|---|---|
| Sistema operativo | Ubuntu 26.04 |
| Docker | 29.9.3 |
| Docker Compose | 5.7.0 |
| Git | 2.53.0 |
| Minikube | 1.39.0 |
| kubectl | 1.37.2 |

## Arrancar el proyecto

Para comenzar la práctica, clonamos el repositorio original, copiamos los archivos correspondientes a la evaluación final y creamos nuestro propio repositorio de GitHub.

Para arrancar el proyecto desde cero ejecutamos los siguientes comandos:

```bash
git clone https://github.com/beatrizhenche/proyecto-airflow.git
cd proyecto-airflow
cp .env.example .env
```

Una vez creado el archivo `.env`, configuramos una contraseña local de prueba y comprobamos que este archivo está incluido en `.gitignore` para evitar subir las credenciales a GitHub.

Validamos la configuración de Docker Compose, arrancamos los servicios y comprobamos el estado de los contenedores:

```bash
docker compose config -q
docker compose up -d
docker compose ps
```

En el archivo `docker-compose.yml` tenemos dos servicios:

- Airflow: se encarga de organizar y ejecutar las tareas de la ETL.
- PostgreSQL: almacena tanto los metadatos de Airflow como los resultados de la ETL en dos bases de datos diferentes.

La base de datos `airflow` almacena la información interna de Airflow y la base de datos `datos` almacena los productos transformados.

PostgreSQL dispone de un healthcheck para comprobar que está preparado para aceptar conexiones y de un volumen llamado `postgres_data` para conservar los datos.

Accedemos a Airflow desde http://localhost:8082 y ejecutamos el DAG `etl_productos`.

### Fallo inicial

En la primera ejecución del DAG comprobamos que las tareas extraer y transformar se ejecutan correctamente, pero la tarea cargar falla.

Revisamos los logs de Airflow y comprobamos que la ETL estaba intentando conectarse a PostgreSQL desde localhost, que hacía referencia al propio contenedor de Airflow y no al contenedor de PostgreSQL.

Modificamos la variable `ETL_DB_HOST` en el archivo `.env`, sustituyendo `localhost` por `postgres`, y recreamos el contenedor de Airflow para aplicar los cambios.

```bash
docker compose up -d --force-recreate airflow
```

También corregimos el archivo `.env.example` y el valor por defecto de `docker-compose.yml` para que el proyecto pueda ejecutarse correctamente desde cero.

Volvemos a ejecutar el DAG y comprobamos que las tres tareas se ejecutan correctamente.

El diagnóstico completo se encuentra en [FALLOS.md](FALLOS.md).

![Ejecución correcta del DAG](evidencias/01_dag_correcto.png)

## Comprobar la ETL

El DAG está compuesto por tres tareas:

- **Extraer:** leemos los productos y sus precios del archivo CSV.
- **Transformar:** eliminamos los espacios del principio y del final de los nombres, los convertimos a mayúsculas y calculamos el precio aplicando un 21 % de IVA.
- **Cargar:** creamos la tabla productos si no existe e insertamos los datos transformados en PostgreSQL.

Para comprobar los resultados ejecutamos la siguiente consulta:

```bash
docker compose exec postgres psql -U airflow -d datos -c "SELECT id, nombre, precio_con_iva FROM productos ORDER BY id;"
```

Comprobamos que los nombres de los productos están en mayúsculas y que los precios incluyen el IVA.

| Producto | Precio con IVA |
|---|---:|
| TECLADO | 24.20 |
| RATON | 12.10 |
| PANTALLA | 121.00 |

![Consulta de PostgreSQL](evidencias/02_consulta_postgresql.png)

Volvemos a ejecutar el DAG y comprobamos el número de registros de la tabla:

```bash
docker compose exec postgres psql -U airflow -d datos -c "SELECT COUNT(*) FROM productos;"
```

La consulta nos devuelve 6 registros en lugar de 3, ya que cada vez que ejecutamos la ETL se vuelven a insertar los mismos productos. Por tanto, comprobamos que la ETL no es idempotente.

## Persistencia y limpieza

Para comprobar la persistencia de los datos, eliminamos los contenedores y los volvemos a crear:

```bash
docker compose down
docker compose up -d
```

Después volvemos a consultar el número de registros:

```bash
docker compose exec postgres psql -U airflow -d datos -c "SELECT COUNT(*) FROM productos;"
```

La consulta nos devuelve los mismos 6 registros que teníamos antes de eliminar los contenedores, sin necesidad de volver a ejecutar el DAG.

Esto se debe a que los datos se almacenan en un volumen de Docker independiente del contenedor.

![Persistencia de los datos](evidencias/03_persistencia.png)

Para detener el proyecto sin eliminar los datos utilizamos `docker compose down`.

Si utilizamos `docker compose down -v`, también eliminamos el volumen y perdemos los datos almacenados.

## Imagen de Docker y Deployment local

### Construcción de la imagen

Completamos el Dockerfile utilizando la imagen oficial de Airflow como base y añadimos dos instrucciones COPY para incorporar el DAG y el CSV dentro de la imagen.

Construimos nuestra propia imagen con el siguiente comando:

```bash
docker build -t airflow-etl:1.0 .
```

Después comprobamos que los dos archivos están dentro de la imagen sin necesidad de montar carpetas externas:

```bash
docker run --rm --entrypoint ls airflow-etl:1.0 /opt/airflow/dags/etl_productos.py /opt/airflow/data/productos.csv
```

El comando nos devuelve las rutas de los dos archivos, por lo que comprobamos que se han incorporado correctamente dentro de la imagen.

![Contenido de la imagen Docker](evidencias/04_contenido_imagen.png)

### Despliegue en Kubernetes

Arrancamos Minikube utilizando Docker y cargamos la imagen que hemos construido anteriormente:

```bash
minikube start --driver=docker
minikube image load airflow-etl:1.0
```

Utilizamos el manifiesto proporcionado por el profesor, que define un Deployment con una réplica y utiliza nuestra imagen airflow-etl:1.0.

Aplicamos el manifiesto y comprobamos el estado del despliegue:

```bash
kubectl --context=minikube apply -f k8s/airflow-deployment.yaml
kubectl --context=minikube rollout status deployment/airflow-etl --timeout=180s
kubectl --context=minikube get deployment airflow-etl
```

Comprobamos que el Deployment nos devuelve 1/1 en la columna READY, por lo que la réplica está preparada.

![Deployment de Kubernetes](evidencias/05_deployment.png)

Para acceder a la interfaz de Airflow utilizamos port-forward:

```bash
kubectl --context=minikube port-forward deployment/airflow-etl 8083:8080
```

Accedemos desde http://localhost:8083 y comprobamos que aparece el DAG etl_productos.

No ejecutamos el DAG en Kubernetes, ya que este despliegue no incluye PostgreSQL y la ETL se ejecuta únicamente en Docker Compose.

![Airflow en Kubernetes](evidencias/06_airflow_kubernetes.png)

Por último, cerramos el port-forward con Ctrl+C y eliminamos el Deployment:

```bash
kubectl --context=minikube delete -f k8s/airflow-deployment.yaml
```

## Conclusiones

Con esta práctica he aprendido a desplegar una ETL utilizando Docker Compose, Airflow y PostgreSQL.

También he entendido mejor cómo se comunican los contenedores entre sí, cómo funcionan las variables de entorno y cómo los volúmenes permiten conservar los datos aunque se eliminen los contenedores.

He aprendido a revisar los logs para localizar un fallo de conexión y a comprobar que la solución que he aplicado funciona correctamente.

Además, he construido mi propia imagen Docker y he conseguido desplegar Airflow en un clúster local de Kubernetes.

Como posible mejora, modificaría la carga de datos para evitar que se dupliquen los registros cada vez que se ejecuta la ETL.


