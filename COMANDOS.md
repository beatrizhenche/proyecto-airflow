# Comandos y resultados

| Fase | Comando o acción | Qué quería comprobar | Resultado observado |
|---|---|---|---|

Registra los comandos principales en orden. Incluye la ejecución del DAG, la
consulta a PostgreSQL, la prueba de persistencia, la construcción de la imagen
y la comprobación del Deployment. No pegues contraseñas ni tokens.

# Comandos y resultados

| Fase | Comando o acción | Qué quería comprobar | Resultado observado |
|---|---|---|---|
| Preparación | `docker --version` | Comprobar que Docker está instalado | Versión 29.9.3 |
| Preparación | `docker compose version` | Comprobar que Docker Compose está instalado | Versión 5.7.0 |
| Preparación | `git --version` | Comprobar que Git está instalado | Versión 2.53.0 |
| Preparación | `minikube version` | Comprobar que Minikube está instalado | Versión 1.39.0 |
| Preparación | `kubectl version --client` | Comprobar que kubectl está instalado | Versión 1.37.2 |
| Preparación | `docker ps` | Comprobar el funcionamiento de Docker | No hay contenedores en ejecución |
| Preparación | `git clone` | Descargar el repositorio del profesor | Descarga correcta |
| Preparación | `cp -r` | Copiar los archivos de la práctica | Archivos copiados correctamente |
| Git | `git init -b main` | Crear mi repositorio local | Repositorio inicializado en main |
| Git | `git status` | Consultar el estado de los archivos | Archivos sin seguimiento |
| Configuración | `cp .env.example .env` | Crear mi configuración local | Archivo .env creado |
| Configuración | `git check-ignore -v .env` | Comprobar que Git ignora el archivo .env | Archivo excluido correctamente |
| Git | `git remote -v` | Comprobar la conexión con GitHub | Repositorio remoto configurado correctamente |
| Git | `git branch -M main` | Establecer el nombre de la rama principal | Rama main |
| Git | `git push -u origin main` | Subir el proyecto a GitHub | Proyecto subido correctamente |
| Git | `git status` | Comprobar el estado del repositorio | Rama actualizada y árbol de trabajo limpio |
| Docker Compose | `docker compose config -q` | Validar la configuración | Código de salida 0, sin errores |
| Docker Compose | `docker compose config --services` | Identificar los servicios | postgres y airflow |
| Verificación de datos | `docker compose exec postgres psql -U airflow -d datos -c "SELECT COUNT(*) FROM productos;"` | Comprobar si se duplican los registros al volver a ejecutar el DAG | He vuelto a ejecutar el DAG y he comprobado que la tabla ha pasado de 3 a 6 registros, ya que se han insertado de nuevo los mismos productos. |
| Docker Compose | `docker compose up -d` | Arrancar los servicios | Se han creado los contenedores, la red y el volumen de PostgreSQL. |
| Docker Compose | `docker compose ps` | Comprobar el estado de los contenedores | He comprobado que ambos contenedores están en ejecución y que PostgreSQL aparece como healthy. |
| Docker Compose | `docker compose logs --tail=30 airflow` | Revisar los logs de Airflow | He comprobado que Airflow se ha inicializado correctamente y ha creado las tablas de su base de metadatos. |
| Airflow | Primera ejecución del DAG | Comprobar el funcionamiento de la ETL | Las tareas extraer y transformar se han ejecutado correctamente, pero cargar ha fallado. |
| Diagnóstico | `docker compose exec airflow printenv ETL_DB_HOST` | Comprobar el host de conexión de la ETL | Me ha devuelto localhost. |
| Solución | `docker compose up -d --force-recreate airflow` | Aplicar los cambios realizados en .env | Se ha recreado el contenedor de Airflow con la nueva configuración. |
| Verificación | `docker compose exec airflow printenv ETL_DB_HOST` | Comprobar que se han aplicado los cambios | Me ha devuelto postgres. |
| Airflow | Nueva ejecución del DAG | Comprobar que se ha solucionado el fallo | Las tres tareas se han ejecutado correctamente. |
| PostgreSQL | `docker compose exec postgres psql -U airflow -d datos -c "SELECT id, nombre, precio_con_iva FROM productos ORDER BY id;"` | Comprobar los datos cargados | He comprobado que los nombres están en mayúsculas y que los precios incluyen el 21 % de IVA. |
| Persistencia | `docker compose down` | Detener y eliminar los contenedores | Se han eliminado los contenedores y la red, pero se ha conservado el volumen. |
| Persistencia | `docker compose up -d` | Volver a crear los contenedores | Se han creado de nuevo los contenedores utilizando el volumen que ya teníamos. |
| Persistencia | `docker compose exec postgres psql -U airflow -d datos -c "SELECT COUNT(*) FROM productos;"` | Comprobar que se han conservado los datos | Me ha devuelto 6 registros, los mismos que tenía antes de eliminar los contenedores, sin necesidad de volver a ejecutar el DAG. |
| Imagen Docker | `docker build -t airflow-etl:1.0 .` | Construir mi propia imagen de Airflow | He construido correctamente la imagen airflow-etl:1.0 utilizando el Dockerfile. |
| Imagen Docker | `docker run --rm --entrypoint ls airflow-etl:1.0 /opt/airflow/dags/etl_productos.py /opt/airflow/data/productos.csv` | Comprobar que el DAG y el CSV están dentro de la imagen | He ejecutado el comando y me ha devuelto las rutas de los dos archivos, por lo que he comprobado que están dentro de la imagen sin necesidad de montar carpetas externas. |
| Kubernetes | `minikube start --driver=docker` | Arrancar mi clúster local de Kubernetes | He arrancado Minikube utilizando Docker correctamente. |
| Kubernetes | `minikube image load airflow-etl:1.0` | Cargar mi imagen Docker en Minikube | He cargado la imagen sin que me haya devuelto ningún error. |
| Kubernetes | `kubectl --context=minikube apply -f k8s/airflow-deployment.yaml` | Crear el Deployment de Airflow | Se ha creado correctamente el Deployment airflow-etl. |
| Kubernetes | `kubectl --context=minikube rollout status deployment/airflow-etl --timeout=180s` | Comprobar el despliegue | He comprobado que el despliegue ha terminado correctamente. |
| Kubernetes | `kubectl --context=minikube get deployment airflow-etl` | Comprobar el estado de las réplicas | Me ha devuelto 1/1 en la columna READY, por lo que la réplica está preparada. |
| Kubernetes | `kubectl --context=minikube port-forward deployment/airflow-etl 8083:8080` | Acceder a la interfaz de Airflow | He accedido desde localhost:8083 y he comprobado que aparece el DAG etl_productos sin llegar a ejecutarlo. |
| Limpieza | `Ctrl+C` | Cerrar el port-forward | He cerrado la conexión temporal con Airflow. |
| Limpieza | `kubectl --context=minikube delete -f k8s/airflow-deployment.yaml` | Eliminar el Deployment | He eliminado correctamente el Deployment de Airflow. |