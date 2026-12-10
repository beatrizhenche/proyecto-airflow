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