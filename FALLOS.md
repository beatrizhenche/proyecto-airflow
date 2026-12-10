# Fallos y diagnóstico

| Síntoma | Diagnóstico: comando/log | Causa | Solución aplicada | Verificación |
|---|---|---|---|---|

Registra el fallo real que encuentres en la configuración inicial y cualquier
otro problema relevante. Si algo funciona a la primera, documenta esa
comprobación en `COMANDOS.md`; no inventes errores.


# Fallos y diagnóstico

| Síntoma | Diagnóstico: comando/log | Causa | Solución aplicada | Verificación |
|---|---|---|---|---|
| Las tareas extraer y transformar se han ejecutado correctamente, pero la tarea cargar ha fallado. | He revisado los logs de Airflow y he encontrado un error de conexión (OperationalError: Connection refused) en localhost:5432. He comprobado la variable de entorno mediante `docker compose exec airflow printenv ETL_DB_HOST` y me ha devuelto localhost. | La ETL estaba intentando conectarse a PostgreSQL desde localhost, que hace referencia al propio contenedor de Airflow y no al contenedor de PostgreSQL. | He modificado la variable ETL_DB_HOST en el archivo .env, sustituyendo localhost por postgres, y he recreado el contenedor de Airflow para aplicar los cambios. | He comprobado de nuevo la variable de entorno y he vuelto a ejecutar el DAG. Las tres tareas se han ejecutado correctamente, como se puede observar en evidencias/01_dag_correcto.png. |