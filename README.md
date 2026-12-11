# Microservicio Pokémon

![CI/CD](https://github.com/Diego-ptb/Pokemon-Microservicio/actions/workflows/ci-cd.yml/badge.svg)

## 1. Descripción

Microservicio CRUD de Pokémon desarrollado con Spring Boot.

El repositorio forma parte de las evaluaciones de la asignatura **Ingeniería DevOps**:

* **Evaluación Parcial N°1:** control de versiones, estrategia de branching (GitFlow) y CI básica.
* **Evaluación Parcial N°2:** pipeline CI/CD completo en GitHub Actions con contenedores, pruebas automatizadas, análisis de seguridad, despliegue automático (entorno simulado y AWS EC2), base de datos en la nube con Supabase y orquestación con Docker Compose (secciones 10 a 18).
* **Evaluación Parcial N°3:** observabilidad con AWS CloudWatch (logs, métricas, alarmas y dashboard), métricas del pipeline y políticas de cumplimiento automatizadas que detienen el pipeline ante fallas (secciones 19 a 24).
* **Evaluación Final Transversal:** pruebas unitarias dentro del contenedor, publicación en Docker Hub, despliegue en Kubernetes con Istio en un entorno de producción simulado y pruebas de aceptación antes de producción (secciones 25 a 29; la sección 25 resume dónde está cada punto de la pauta).

**Aplicación desplegada en AWS EC2:**

* API: http://52.6.20.105/api/pokemons
* Swagger: http://52.6.20.105/swagger-ui.html
* Versión desplegada: http://52.6.20.105/actuator/info

> La instancia corre en un laboratorio de AWS Academy, que se apaga cuando termina la sesión. Si la URL no responde, el laboratorio está detenido; la evidencia de cada despliegue queda en *Actions* y en *Deployments*.

---

## 2. Integrantes

* Nombre: Diego Araya
* Nombre: Leonardo Mendez
* Nombre: Cristopher López

---

## 3. Tecnologías utilizadas

* Java 21 / Spring Boot 3.5 / Maven
* PostgreSQL: Supabase (nube) en production y AWS EC2; contenedor PostgreSQL 16 en local y staging
* JUnit 5, Mockito, MockMvc y JaCoCo (pruebas y cobertura)
* Docker (imagen multi-stage) y Docker Compose (orquestación)
* Nginx (gateway y balanceador de carga)
* GitHub Actions (CI/CD) y GitHub Container Registry (GHCR)
* SonarCloud (análisis estático), Dependabot y Grype (seguridad de dependencias e imagen)
* AWS CloudWatch (logs, métricas, alarmas y dashboard), CloudWatch Agent y SNS
* Gitleaks y script propio de auditoría (políticas de cumplimiento)
* Swagger / OpenAPI
* Git / GitHub

---


# 4. Estrategia de branching

Para el desarrollo colaborativo se utilizamos GitFlow, este nos permitio colaborar en distintas ramas. mientras unos subian el codigo base, el otro desarrollaba otra funcionalidad.
Se eligió GitFlow en lugar de Trunk-Based Development debido a que el proyecto requiere una separación clara entre el código estable y el código en desarrollo,

La estructura utilizada será:

main
│
└── develop
    ├── feature/getbyname
    ├── feature/deletebyname
    └── hotfix/errordeprueba
    └── hotfix/endpoints-duplicados


### Ramas principales

#### `main`

Contiene la versión base y ejecutable del proyecto.

Los cambios hacia main se realizan mediante Pull Requests desde la rama develop y deben ser revisados (github tiene un compilador para probar que no haya conflicto de codigo) antes de realizar el merge.

#### `develop`

Contiene la versión de desarrollo donde se integran las nuevas funcionalidades desde las ramas features mediane pull request

#### `feature/nombrefuncionalidad`

Se utiliza para desarrollar nuevas funcionalidades.

Ejemplos:
feature/gebyname
feature/deletebyname
feaure/swagger


Una vez terminada la funcionalidad, se crea un Pull Request hacia la rama develop.

#### `hotfix/<nombre>`

Se utiliza para solucionar errores criticos de manera rapida y se integra mediante pull request a la rama correspondiente.
Generalmente se integra en varias ramas para corregir el error, por ejemplo primero se hace el pullrequest al feature y luego al develop.

Ejemplos:
hotfix/errortipeo
hotfix/errorversion
hotfix/errorcodigoduplicado


Los cambios del hotfix deben ser revisados mediante Pull Request antes de integrarse a la rama correspondiente.

## 4.1 Comparación de modelos de ramificación (IE1)

| Modelo | Cómo funciona | Cuándo conviene | Limitaciones |
|---|---|---|---|
| **GitFlow** (el que usa este proyecto) | `main` (producción) y `develop` (integración) permanentes; ramas temporales `feature/*`, `release/*` y `hotfix/*` que vuelven por Pull Request | Equipos con entornos separados (staging y production), entregas por versión y necesidad de corregir producción sin arrastrar trabajo a medio terminar | Más ramas que mantener; integraciones más largas si las features duran mucho |
| **GitHub Flow** | Una sola rama estable (`main`); cada cambio en una rama corta que vuelve por Pull Request y se despliega de inmediato | Equipos pequeños con despliegue continuo a un solo entorno | No separa "integrado" de "en producción"; un error llega directo a `main` |
| **Trunk-Based Development** | Todos integran en `trunk`/`main` varias veces al día, con ramas de horas o *feature flags* | Equipos con alta madurez de pruebas automatizadas y despliegues muy frecuentes | Exige pruebas muy completas y *feature flags*; poco control para revisiones largas |

En la nube, los tres modelos se apoyan en lo mismo: un repositorio remoto compartido (GitHub), Pull Requests como punto de revisión y un pipeline CI/CD que valida cada rama antes de integrarla. En este proyecto, cada rama de GitFlow se conecta con un entorno: `develop` → staging, `main` → Kubernetes simulado, production y AWS EC2.

---

# 5. Convención de nombres de ramas

Se utilizará la siguiente nomenclatura:

feature/<funcionalidad>
hotfix/<error>


Los nombres deben:

* Estar escritos en minúsculas.
* Utilizar palabras descriptivas.
* Separar palabras mediante `-`.
* Indicar claramente el objetivo del cambio.

Ejemplos:

feature/create-pokemon
feature/delete-pokemon
hotfix/errorcontroller
hotfix/fix-delete-mapping


---

# 6. Convención de commits

Se utilizará una convención basada en Conventional Commits.

Formato:

tipo: descripción

Tipos principales:

  feat      Nueva funcionalidad                
  fix       Corrección de errores              


Ejemplos:

feat: agregar endpoint para eliminar pokemon

fix: corregir mapping de delete por nombre



Los mensajes de commit deben ser claros, breves y describir el cambio realizado.

---

# 7. Flujo de trabajo

El flujo de trabajo definido para el proyecto será:


feature/<funcionalidad>
       ↓
     develop
       ↓
      main


Para desarrollar una nueva funcionalidad:

1. Crear una rama feature/<funcionaliadad> desde develop.
2. Realizar los cambios necesarios.
3. Crear commits descriptivos.
4. Realizar `push` de la rama a GitHub.
5. Crear un Pull Request hacia `develop`.
6. Realizar la revisión del código.
7. Corregir las observaciones realizadas durante la revisión.
8. Aprobar el Pull Request.
9. Realizar el merge hacia `develop`.

Para una corrección urgente:


hotfix/<error>
       ↓
     develop


El hotfix debe ser revisado mediante Pull Request antes de integrarse.

---

# 8. Pull Requests

Todos los cambios realizados mediante ramas `feature` y `hotfix` deben integrarse utilizando Pull Requests.

Cada Pull Request debe contener:

* Título descriptivo.
* Descripción del cambio realizado.
* Rama de origen.
* Rama de destino.
* Revisión por otro integrante del equipo.

No se deben realizar cambios directamente sobre `main`.

---

# 9. Estrategia de revisión

La revisión de código se realizará mediante **Pull Requests de GitHub**.

El integrante que no desarrolló directamente el cambio deberá revisar el Pull Request.

Durante la revisión se verificará:

* Funcionamiento del código.
* Cumplimiento de las convenciones de commits.
* Correcta nomenclatura de ramas.
* Calidad y legibilidad del código.
* Ausencia de errores evidentes.
* Correcta implementación de la funcionalidad.

Si existen observaciones, estas deberán ser corregidas antes de realizar el merge.

---

# 10. Pipeline CI/CD (GitHub Actions)

El pipeline está definido en `.github/workflows/ci-cd.yml` y el despliegue en el workflow reutilizable `.github/workflows/deploy.yml`.

## 10.1 Disparadores

| Evento | Qué se ejecuta |
|---|---|
| Pull Request hacia `develop` o `main` | Build y pruebas, SonarCloud, revisión de dependencias y build + escaneo de la imagen (no se publica ni se despliega) |
| Push / merge a `develop` | Build y pruebas, imagen Docker con escaneo y **despliegue automático en `staging`** (2 réplicas). SonarCloud ya se ejecutó en el PR. |
| Push / merge a `main` | Pipeline completo, **despliegue en `production`** (3 réplicas, Supabase) previa **aprobación manual**, y luego **despliegue en AWS EC2** (2 réplicas, Supabase) |
| Manual (`workflow_dispatch`) | Pipeline completo sobre la rama elegida |

## 10.2 Etapas

```mermaid
flowchart LR
    A[Push / PR] --> Z[0 · Auditoría<br/>Gitleaks + políticas]
    A --> B[1 · Build y pruebas<br/>JUnit + JaCoCo ≥ 80%]
    A --> C[2 · SonarCloud<br/>Quality Gate]
    A --> D[3 · Dependency Review<br/>solo PR]
    Z --> E
    B --> E[4 · Imagen Docker<br/>hadolint · pruebas en contenedor · build · Grype]
    C --> E
    E -->|sin vulnerabilidades críticas| F[Publicar en GHCR y Docker Hub<br/>tag sha-commit]
    F --> K[K8s · Kubernetes + Istio<br/>producción simulada + pruebas de aceptación]
    F -->|develop| G[5 · Deploy staging<br/>Compose + smoke tests]
    K -->|main + aprobación| H[5 · Deploy production<br/>Compose + Supabase + smoke tests]
    H --> I[6 · Deploy AWS EC2<br/>SSH + Compose + smoke tests<br/>+ CloudWatch]
```

### Por qué algunos jobs aparecen como omitidos (skipped)

Un job omitido no es un error: el pipeline ejecuta solo lo que corresponde según el origen del cambio.

| Job omitido | Cuándo | Motivo |
|---|---|---|
| 2 · SonarCloud | Push a `develop` y PRs hacia `develop` | El plan gratuito de SonarCloud solo analiza `main` y los PRs hacia `main` (lo que exige la pauta). Todo cambio pasa el Quality Gate en el PR `develop` → `main`, antes de llegar a producción. |
| 2 · SonarCloud | PRs de Dependabot | GitHub no entrega secrets (el token de Sonar) a Dependabot. Igual pasan pruebas, revisión de dependencias y Grype. |
| 3 · Revisión de dependencias | Push a `develop` / `main` | Compara los cambios de un PR; fuera de un PR no hay con qué comparar. |
| Publicación de la imagen (job 4) | Pull Requests | En un PR la imagen se construye y escanea, pero no se publica hasta que el cambio se integra. |
| 5 · Deploy staging / production | Ramas que no corresponden | Staging solo desde `develop`; production solo desde `main`. |
| K8s · Producción simulada | Pull Requests | El despliegue en Kubernetes usa la imagen publicada, que solo existe después del merge. |
| 6 · Deploy AWS EC2 | Si production no terminó bien | Solo se despliega en AWS lo que pasó production. Si faltan `EC2_HOST`/`EC2_SSH_KEY`, se omite con un aviso. |

| # | Job | Indicador | Qué hace | Bloquea si... |
|---|---|---|---|---|
| 1 | Build y pruebas unitarias | IE2 | `mvn verify`: compila, ejecuta las pruebas JUnit, genera el reporte JaCoCo y verifica la cobertura mínima. Publica los reportes y el JAR como artefactos. | falla una prueba o la cobertura de líneas es menor a 80 % |
| 2 | Análisis SonarCloud | IE3 | Análisis estático (bugs, vulnerabilidades, code smells, security hotspots y cobertura) y espera el resultado del Quality Gate. Corre en cada PR y en cada push a `main`. El plan gratuito de SonarCloud no analiza otras ramas, pero todo lo que entra a `develop` ya pasó el Quality Gate en su PR. | el Quality Gate no se aprueba |
| 3 | Revisión de dependencias | IE3 | En cada PR compara las dependencias nuevas contra la base de vulnerabilidades de GitHub. | se agrega una dependencia con vulnerabilidad alta o crítica |
| 4 | Imagen Docker | IE1, IE3, IE4 | Lint del Dockerfile (hadolint), **pruebas unitarias dentro del contenedor** (etapa `test`), construcción de la imagen, escaneo con Grype, publicación en GHCR (con SBOM y procedencia) y en **Docker Hub**. | hay errores en el Dockerfile, falla una prueba en el contenedor o hay vulnerabilidades críticas con parche disponible |
| K8s | Producción simulada (Kubernetes + Istio) | EFT | Crea un clúster kind, instala Istio y Prometheus, despliega la imagen, ejecuta las pruebas de aceptación vía Istio y verifica las métricas (sección 27). Corre en push a `develop` y `main`. | el despliegue no queda sano, fallan las pruebas de aceptación o el tráfico no se reparte entre réplicas |
| 5 | Deploy staging / production | IE4, IE5 | Levanta el stack completo con Docker Compose usando la imagen publicada, ejecuta smoke tests y una prueba de autorrecuperación, y registra la trazabilidad. | el stack no queda sano o falla algún smoke test |
| 6 | Deploy AWS EC2 | IE4, IE5 | Después de production, copia la configuración a la instancia EC2 por SSH, instala Docker si falta, descarga la imagen exacta desde GHCR, levanta el stack con Docker Compose y ejecuta los smoke tests contra la IP pública. Si los secrets de EC2 no existen, se omite con un aviso. | el stack no queda sano en la instancia o falla algún smoke test |

Cada job depende del anterior (`needs`): si una etapa falla, las siguientes no se ejecutan y la imagen **no** se publica ni se despliega.

---

# 11. Contenerización (Dockerfile)

El `Dockerfile` es **multi-stage**:

1. **build** (`maven:3.9-eclipse-temurin-21`): descarga dependencias (capa cacheada si `pom.xml` no cambia) y compila el JAR.
   * **test** (EFT): parte de `build` y ejecuta `mvn verify` dentro del contenedor. El pipeline la corre con `--target test` (sección 26).
2. **extract**: separa el JAR en capas de Spring Boot (dependencias, loader y código de la aplicación).
3. **runtime** (`eclipse-temurin:21-jre-alpine`): solo JRE y las capas extraídas.

Características:

* La imagen final no contiene JDK, Maven ni código fuente.
* Corre con un **usuario sin privilegios** (UID 10001).
* Tiene un `HEALTHCHECK` sobre `/actuator/health/liveness`.
* La JVM se ajusta a los límites de memoria del contenedor (`MaxRAMPercentage=75`) y se reinicia limpiamente ante un `OutOfMemoryError`.
* Lleva labels OCI (`org.opencontainers.image.revision`, `version`, `created`) con el commit de origen.
* Un `.dockerignore` excluye `.git`, `.env`, `target/` y otros archivos del contexto de build.

Construir y ejecutar solo la imagen:

```bash
docker build -t pokemon-service:local --build-arg GIT_COMMIT=$(git rev-parse HEAD) .
```

---

# 12. Orquestación con Docker Compose

`docker-compose.yml` define el stack completo:

```
             puerto 8080
cliente ───────► gateway (Nginx) ──┬──► app réplica 1 ──┐
                 red frontend      ├──► app réplica 2 ──┼──► db (PostgreSQL 16)
                                   └──► app réplica N ──┘
                                    red backend (interna, sin salida a Internet)
```

| Servicio | Imagen | Rol |
|---|---|---|
| `gateway` | `nginxinc/nginx-unprivileged:1.28-alpine` | Único punto de entrada. Balancea con `least_conn` entre las réplicas, reintenta en otra réplica si una falla, limita la tasa por IP (20 req/s), agrega cabeceras de seguridad y solo expone `health` e `info` del actuator. |
| `app` | `ghcr.io/<repo>:sha-<commit>` o build local | Microservicio. Tiene `APP_REPLICAS` réplicas (2 por defecto) y no publica puertos al host. |
| `db` | `postgres:16-alpine` | Base de datos con volumen persistente. Se inicializa con `schema.sql`. No es accesible desde fuera. |

**Escalabilidad:**

* Las réplicas se definen con `deploy.replicas`. Para escalar en caliente: `docker compose up -d --scale app=3 --wait`.
* Nginx detecta las nuevas réplicas mediante el DNS interno de Docker (`resolve`), sin reiniciarse.
* Cada contenedor tiene límites y reservas de CPU y memoria.
* El pool de conexiones a la base está acotado para que N réplicas no agoten las conexiones de PostgreSQL.

**Disponibilidad:**

* Cada servicio tiene healthcheck. `depends_on: condition: service_healthy` asegura el orden de arranque `db → app → gateway`.
* La política `restart: unless-stopped` reinicia los contenedores caídos.
* El apagado es graceful (`server.shutdown: graceful` y `stop_grace_period`).

**Seguridad de los contenedores:**

* Filesystem de solo lectura (`read_only` con `/tmp` en tmpfs).
* `cap_drop: ALL` y `no-new-privileges`.
* Procesos sin root.
* Red `backend` interna.
* Las credenciales se pasan por variables de entorno, nunca dentro de la imagen.
* Rotación de logs (10 MB × 3).

### Ejecución local

```bash
cp .env.example .env        # editar POSTGRES_PASSWORD
docker compose up -d --build --wait
./scripts/smoke-test.sh     # verificación rápida (requiere curl y jq)
```

* API: http://localhost:8080/api/pokemons
* Swagger: http://localhost:8080/swagger-ui.html
* Salud: http://localhost:8080/actuator/health
* Versión desplegada: http://localhost:8080/actuator/info

Para detener el stack: `docker compose down` (agregar `-v` para borrar también los datos).

---

# 13. Despliegue automático en entorno simulado

El workflow `deploy.yml` usa el runner de GitHub Actions como "servidor cloud" simulado:

1. Inicia sesión en GHCR y descarga la imagen **exacta** que pasó las pruebas y el escaneo (`sha-<commit>`). La imagen no se reconstruye.
2. Genera una contraseña aleatoria para la base de datos (enmascarada en los logs) y la escribe en un `.env` temporal.
3. Ejecuta `docker compose up --no-build --wait`, que espera a que todos los servicios estén sanos.
4. Ejecuta `scripts/smoke-test.sh`, que verifica:
   * la salud del servicio;
   * que el commit expuesto en `/actuator/info` sea el mismo que disparó el pipeline;
   * el CRUD completo de punta a punta, incluida la validación (400) y el 404;
   * que el gateway reparta carga entre todas las réplicas.
5. **Prueba de autorrecuperación:** elimina una réplica, comprueba que la API sigue respondiendo y que Compose restaura el número de réplicas.
6. Publica un resumen del despliegue y los logs de los contenedores como artefacto, y apaga el entorno.

Los entornos `staging` y `production` quedan registrados en **GitHub → Environments / Deployments**, con su historial de despliegues.

**Aprobación manual:** el entorno `production` tiene la regla *Required reviewers*. Cuando el pipeline llega a producción se detiene en *Waiting for review* hasta que un integrante lo aprueba (*Review deployments → Approve and deploy*). Queda registrado quién aprobó y cuándo.

**Base de datos:** `production` usa Supabase (PostgreSQL en la nube) combinando `docker-compose.yml` con `docker-compose.supabase.yml`, que solo cambia las variables de conexión. `staging` usa un PostgreSQL en contenedor con datos desechables, para no ensuciar los datos reales.

## 13.1 Despliegue en AWS EC2

Después de `production`, el job **6 · Deploy AWS EC2** despliega en una instancia real del laboratorio AWS Academy:

| Recurso | Configuración |
|---|---|
| Instancia | `pokemon-server`, Amazon Linux 2023, t3.small, 20 GiB gp3 |
| Red | Elastic IP `52.6.20.105`; security group `pokemon-sg` con los puertos 22 (SSH) y 80 (HTTP) |
| Acceso | Llave `pokemon-key.pem`, guardada solo en el secret `EC2_SSH_KEY` |
| Base de datos | Supabase (proyecto `pokemon-ep2`, Session pooler, región us-east-1) |

Pasos del job:

1. Se conecta por SSH con los secrets `EC2_HOST` y `EC2_SSH_KEY`.
2. Copia a `~/pokemon` los archivos de despliegue (`docker-compose.yml`, `docker-compose.supabase.yml`, `schema.sql`, configuración de Nginx y `scripts/ec2-deploy.sh`).
3. Envía las credenciales de Supabase por stdin (no quedan en los logs ni en el repositorio).
4. `ec2-deploy.sh` instala Docker y Docker Compose si faltan, descarga desde GHCR la imagen **exacta** que pasó las pruebas y el escaneo, y levanta el stack con `docker compose up --wait`.
5. Ejecuta los smoke tests contra `http://52.6.20.105` y registra la trazabilidad en el *Job Summary*.

Revisar el stack directamente en la instancia:

```bash
ssh -i pokemon-key.pem ec2-user@52.6.20.105
cd ~/pokemon
sudo docker compose -f docker-compose.yml -f docker-compose.supabase.yml ps
```

Al cambiar de instancia (nuevo laboratorio) basta con actualizar los secrets `EC2_HOST` y `EC2_SSH_KEY`; el código no cambia.

---

# 14. Trazabilidad y calidad

### Trazabilidad (desde el commit hasta lo desplegado)

| Elemento | Cómo se vincula al commit |
|---|---|
| Imagen Docker | Tag inmutable `sha-<7 caracteres>`, más los tags `develop`/`main`/`latest` |
| Contenido de la imagen | Labels OCI `revision` y `created`, SBOM y attestation de procedencia (build provenance) en GHCR |
| Aplicación en ejecución | `/actuator/info` muestra `commit`, `version` y `environment`. Los smoke tests verifican que coincida con el commit del pipeline. |
| Reportes | Artefactos `test-reports-<sha>`, `pokemon-service-jar-<sha>` y `deploy-logs-<entorno>-<sha>` (30 días) |
| Despliegues | GitHub Environments (quién, cuándo, qué commit) y la tabla en el *Job Summary* de cada ejecución (commit, imagen, digest, réplicas, autor) |
| Cambios de código | GitFlow con Pull Requests y Conventional Commits (secciones 4 a 9) |

### Calidad y seguridad

* **Pruebas automatizadas** (JUnit 5 + Mockito + MockMvc):
  * `PokemonServiceTest`: lógica de negocio, incluidos los casos de "no encontrado".
  * `PokemonControllerTest`: códigos HTTP, validaciones (400), errores 404/500 y formato de respuesta.
* **Política de cobertura:** JaCoCo exige al menos **80 % de líneas** (configurable en `pom.xml`, propiedad `jacoco.minimum.line.coverage`). Se excluyen DTOs, entidades y configuración.
* **Análisis estático:** Quality Gate de SonarCloud obligatorio.
* **Dependencias:**
  * Dependabot revisa cada semana Maven, imágenes Docker, Docker Compose y GitHub Actions, y abre PRs hacia `develop`.
  * Dependency Review bloquea los PRs que agreguen dependencias vulnerables.
* **Cadena de suministro del pipeline:** las acciones de terceros (Docker, Anchore) están fijadas por hash de commit y no por etiqueta, para que nadie pueda cambiar su código sin que se note (Dependabot las mantiene actualizadas). Los valores dinámicos se pasan a los comandos como variables de entorno para evitar inyección de comandos.
* **Imagen:** hadolint para buenas prácticas del Dockerfile y Grype para vulnerabilidades. Las críticas con parche bloquean la publicación; el resto queda como **alerta** en *Security → Code scanning*.
* **Alertas:** cuando un job falla, GitHub notifica por correo al autor del commit. Los hallazgos de seguridad aparecen en la pestaña *Security* y los de SonarCloud en su panel (y como comentario en el PR).
* **Secretos:**
  * Se eliminaron las credenciales por defecto de `application.yml`.
  * Los secretos se gestionan con GitHub Secrets y `.env` (ignorado por Git).
  * Los permisos del `GITHUB_TOKEN` son mínimos, definidos por job.

---

# 15. Configuración necesaria en GitHub

Pasos previos para que el pipeline funcione:

1. **SonarCloud**
   1. Ingresar a https://sonarcloud.io con la cuenta de GitHub e importar el repositorio.
   2. En el proyecto: *Administration → Analysis Method* → desactivar **Automatic Analysis** (el análisis lo hace el pipeline).
   3. *My Account → Security* → generar un token.
   4. En GitHub (*Settings → Secrets and variables → Actions*):
      * **Secret** `SONAR_TOKEN`: el token generado.
      * **Variable** `SONAR_ORGANIZATION`: la key de la organización en SonarCloud.
      * **Variable** `SONAR_PROJECT_KEY`: la key del proyecto (por ejemplo `usuario_Pokemon-Microservicio`).
2. **Dependabot:** en *Settings → Code security* activar *Dependency graph*, *Dependabot alerts* y *Dependabot security updates*. Las actualizaciones de versión se configuran en `.github/dependabot.yml`.
3. **Environments** (*Settings → Environments*): crear `staging` y `production`. En `production` se configuró *Required reviewers* para exigir una aprobación manual antes de desplegar.
4. **Protección de ramas** (*Settings → Rules → Rulesets*) para `main` y `develop`: exigir PR con 1 aprobación, bloquear *force push* y borrado, y exigir que pasen los checks `0 · Auditoría de cumplimiento`, `1 · Build y pruebas unitarias`, `2 · Análisis SonarCloud (Quality Gate)` y `4 · Imagen Docker (build, escaneo, publicación)`.
5. **AWS EC2 (laboratorio AWS Academy)**
   * **Secret** `EC2_HOST`: IP pública de la instancia.
   * **Secret** `EC2_SSH_KEY`: contenido completo de la llave privada `.pem` (desde `-----BEGIN` hasta `-----END`).
   * **Variable** `EC2_USER` (opcional): `ec2-user` en Amazon Linux (valor por defecto) o `ubuntu` en Ubuntu.
   * **Variable** `EC2_APP_REPLICAS` (opcional): réplicas en la instancia (por defecto 2).
   * Security group con entrada **22 (SSH)** y **80 (HTTP)** abiertas. Instancia **x86_64** con al menos **2 GB de RAM** (t3.small o mayor); con 1 GB usar `EC2_APP_REPLICAS=1`.
   * Al cambiar la instancia (nuevo laboratorio) basta con actualizar `EC2_HOST` y `EC2_SSH_KEY`.
   * **Rol IAM `LabInstanceProfile`** asignado a la instancia (*EC2 → Actions → Security → Modify IAM role*): lo usa CloudWatch (sección 20).
   * **Secret** `ALERT_EMAIL` (opcional): correo que recibe las alarmas de CloudWatch.
6. **Docker Hub (EFT):** crear una cuenta en https://hub.docker.com, generar un *Access Token* y guardarlo en los secrets `DOCKERHUB_USERNAME` y `DOCKERHUB_TOKEN`. El repositorio `pokemon-service` se crea solo con el primer push.
7. **Supabase (base de datos en la nube para production y EC2)**
   * Crear el proyecto en https://supabase.com y ejecutar `schema.sql` en el **SQL Editor**.
   * En **Connect → Session pooler** copiar host, usuario y puerto (el pooler funciona por IPv4, la conexión directa no).
   * **Secret** `SUPABASE_DB_URL`: `jdbc:postgresql://<host-del-pooler>:5432/postgres?sslmode=require`
   * **Secret** `SUPABASE_DB_USER`: `postgres.<id-del-proyecto>`
   * **Secret** `SUPABASE_DB_PASSWORD`: la clave de la base.
   * Staging y el entorno local siguen usando PostgreSQL en contenedor (datos de prueba desechables). Si faltan estos secrets, production y EC2 también usan PostgreSQL local y el pipeline lo advierte.

**Resumen de secrets del repositorio:**

| Secret | Para qué sirve |
|---|---|
| `EC2_HOST` | IP pública de la instancia EC2 (a qué servidor se conecta el pipeline) |
| `EC2_SSH_KEY` | Llave privada SSH (`.pem`) para entrar a la instancia sin contraseña |
| `SONAR_TOKEN` | Token de SonarCloud para enviar el análisis y consultar el Quality Gate |
| `SUPABASE_DB_URL` | Dirección JDBC de la base de datos en Supabase |
| `SUPABASE_DB_USER` | Usuario de la base de datos |
| `SUPABASE_DB_PASSWORD` | Contraseña de la base de datos |
| `ALERT_EMAIL` | Correo que recibe las alarmas de CloudWatch (EP3) |
| `DOCKERHUB_USERNAME` | Usuario de Docker Hub donde se publica la imagen (EFT) |
| `DOCKERHUB_TOKEN` | Access Token de Docker Hub (*Account settings → Personal access tokens*, permiso *Read & Write*) |

GitHub guarda los secrets cifrados y los oculta como `***` en los logs. El `GITHUB_TOKEN` (para publicar en GHCR) no se configura: GitHub lo genera en cada ejecución y expira al terminar.

---

# 16. Estructura del repositorio

```
.
├── .github/
│   ├── dependabot.yml          # actualizaciones automáticas de dependencias
│   └── workflows/
│       ├── ci-cd.yml           # pipeline principal
│       └── deploy.yml          # despliegue reutilizable (staging / production)
├── deploy/
│   └── nginx/default.conf      # gateway / balanceador (log de accesos en JSON)
├── k8s/                        # EFT: producción simulada en Kubernetes + Istio
│   ├── kind-cluster.yaml       # clúster kind de 3 nodos
│   ├── namespace.yaml          # namespace con inyección de Istio
│   ├── postgres.yaml           # base de datos del entorno simulado
│   ├── app.yaml                # Deployment, Service, HPA y PodDisruptionBudget
│   └── istio.yaml              # Gateway, VirtualService, DestinationRule y mTLS
├── monitoring/                 # EP3: observabilidad en AWS CloudWatch
│   ├── setup-cloudwatch.sh     # agente, logs, filtros, alarmas y dashboard (idempotente)
│   ├── cloudwatch-agent.json   # métricas de CPU, memoria y disco
│   ├── pokemon-healthcheck.sh  # disponibilidad y uso de las réplicas cada minuto
│   ├── publicar-metricas-cicd.sh # métricas del pipeline (tiempo de despliegue, cobertura)
│   └── dashboard.json          # dashboard Pokemon-DevOps como código
├── scripts/
│   ├── smoke-test.sh           # verificación post-despliegue (bash, usado por el pipeline)
│   ├── smoke-test.ps1          # misma verificación para Windows / PowerShell
│   ├── ec2-deploy.sh           # despliegue en la instancia AWS EC2 (lo ejecuta el job 6)
│   ├── audit-compliance.sh     # EP3: auditoría de políticas de cumplimiento (job 0)
│   └── k8s-deploy.sh           # EFT: despliegue y pruebas en Kubernetes + Istio
├── src/
│   ├── main/java/com/pokemon/  # controller, service, repository, dto, entity, exception
│   └── test/java/com/pokemon/  # PokemonServiceTest, PokemonControllerTest
├── Dockerfile                  # imagen multi-stage
├── .dockerignore
├── docker-compose.yml          # orquestación: gateway + réplicas + PostgreSQL
├── docker-compose.supabase.yml # variante: la app usa la base de Supabase
├── docker-compose.cloudwatch.yml # variante AWS: logs de los contenedores a CloudWatch
├── .gitleaks.toml              # EP3: política de secretos (Gitleaks)
├── .grype.yaml                 # EP3: excepciones documentadas del escaneo de la imagen
├── .env.example                # plantilla de variables (copiar a .env)
├── .gitattributes              # fin de línea LF para scripts y configuración
├── schema.sql                  # tabla, datos iniciales y secuencia
└── pom.xml                     # dependencias, JaCoCo y propiedades de Sonar
```

---

# 17. Ejecución del proyecto sin contenedores

Requisitos: Java 21, Maven y acceso a una base de datos PostgreSQL configurada en `.env` (ver `.env.example`).

```bash
git clone <URL_DEL_REPOSITORIO>
cd <NOMBRE_DEL_REPOSITORIO>
mvn spring-boot:run
```

Ejecutar las pruebas con el reporte de cobertura:

```bash
mvn verify
# reporte HTML: target/site/jacoco/index.html
```

---

# 18. API

La API permite realizar operaciones CRUD sobre Pokémon.

```
GET     /api/pokemons
GET     /api/pokemons/{id}
GET     /api/pokemons/name/{name}
POST    /api/pokemons
PUT     /api/pokemons/{id}
DELETE  /api/pokemons/{id}
DELETE  /api/pokemons/name/{name}
```

La documentación de la API se puede consultar con Swagger/OpenAPI en `/swagger-ui.html` (en AWS: http://52.6.20.105/swagger-ui.html). Los endpoints aparecen agrupados bajo la sección **Pokedex**.

---

# 19. Evaluación Parcial N°3: observabilidad y cumplimiento

La EP3 extiende el pipeline de la EP2 con **monitoreo, métricas y políticas de cumplimiento automatizadas**:

| Punto de la pauta | Implementación | Sección |
|---|---|---|
| 1. Monitoreo (IE1) | AWS CloudWatch: logs de los contenedores, CloudWatch Agent, health check y alarmas | 20 |
| 2. Orquestación en Kubernetes (IE2) | **No aplica:** por indicación del docente este punto no se realiza (Kubernetes no se vio en la asignatura). La orquestación sigue con Docker Compose (secciones 12 y 13). | — |
| 3. Dashboard (IE3) | Dashboard de CloudWatch `Pokemon-DevOps`, definido como código | 21 |
| 4. Políticas de cumplimiento (IE5) | SonarCloud (SonarQube), reglas de protección de ramas, Gitleaks y script de auditoría | 22 |
| 5. Integración y toma de decisiones (IE4) | Este README (secciones 20 a 24) | 24 |
| 6. El pipeline se detiene ante fallas (IE6) | Validaciones bloqueantes en cada etapa | 23 |

```mermaid
flowchart LR
    subgraph GHA["GitHub Actions"]
      P0[0 · Auditoría<br/>Gitleaks + políticas] --> D4
      P1[1 · Pruebas + JaCoCo] --> D4
      P2[2 · SonarCloud<br/>Quality Gate] --> D4
      D4[4 · Imagen + Grype] --> D5[5 · production] --> D6[6 · Deploy EC2]
    end
    subgraph NUBE["AWS"]
      D6 -->|setup-cloudwatch.sh| CW[(CloudWatch)]
      EC2[EC2: gateway + réplicas] -->|logs awslogs| CW
      AG[CloudWatch Agent] -->|CPU, memoria, disco| CW
      HC[Health check cada 1 min] -->|disponibilidad| CW
      D6 -->|tiempo de despliegue, cobertura| CW
      CW --> DB[Dashboard Pokemon-DevOps]
      CW --> AL[Alarmas] --> SNS[Correo SNS]
    end
```

---

# 20. Monitoreo con AWS CloudWatch (IE1)

Todo se configura **automáticamente en cada despliegue a AWS** (job `6 · Deploy AWS EC2`), con el script `monitoring/setup-cloudwatch.sh` que se ejecuta en la instancia. No se usan llaves de AWS: la instancia tiene asignado el rol IAM **`LabInstanceProfile`** del laboratorio, y Docker, el agente y la AWS CLI usan ese rol.

## 20.1 Logs

Los contenedores usan el driver **`awslogs`** de Docker (`docker-compose.cloudwatch.yml`), que envía cada línea de log a CloudWatch Logs:

| Grupo de logs | Contenido | Retención |
|---|---|---|
| `/pokemon/app` | Logs de Spring Boot con nivel (`INFO`, `WARN`, `ERROR`) y clase. Un *stream* por réplica (`pokemon-app-1`, `pokemon-app-2`) | 7 días |
| `/pokemon/gateway` | Accesos de Nginx en **JSON** (método, ruta, status, tiempo de respuesta, réplica que atendió) | 7 días |
| `/pokemon/db` | PostgreSQL local (solo si no se usa Supabase) | 7 días |

Para dejar los logs listos para el análisis se hicieron dos cambios en la aplicación:

* `application.yml`: el patrón de log ahora incluye el **nivel** y la clase (`2026-11-26 10:00:00.123 ERROR [hilo] clase - mensaje`).
* `GlobalExceptionHandler`: los errores 500 se registran como `ERROR` con su stack trace y los 404 como `WARN`.

## 20.2 Métricas

| Métrica (namespace) | Origen | Qué mide |
|---|---|---|
| `cpu_usage_active`, `mem_used_percent`, `used_percent` (`Pokemon/EC2`) | CloudWatch Agent (`monitoring/cloudwatch-agent.json`) | CPU, memoria y disco de la instancia. La memoria no viene por defecto en EC2, por eso se instala el agente. |
| `CPUUtilization` (`AWS/EC2`) | EC2 | CPU de la instancia (métrica nativa) |
| `CPUContenedoresApp`, `MemoriaContenedoresAppMB` (`Pokemon/App`) | Health check (`docker stats`) | Recursos que consumen las réplicas del microservicio |
| `Disponibilidad`, `TiempoRespuestaMs`, `ReplicasSanas` (`Pokemon/App`) | Health check cada minuto (`monitoring/pokemon-healthcheck.sh`, timer de systemd) | Si `/actuator/health` responde 200 (1) o no (0), cuánto tarda y cuántas réplicas están sanas |
| `ErroresApp`, `AdvertenciasApp` (`Pokemon/App`) | Filtros de métricas sobre `/pokemon/app` | Líneas `ERROR` y `WARN` registradas por la aplicación |
| `Peticiones`, `Errores5xx`, `Errores4xx`, `LatenciaGateway` (`Pokemon/App`) | Filtros de métricas sobre `/pokemon/gateway` (JSON) | Tráfico, errores HTTP y latencia de cada petición |

## 20.3 Alarmas

Las alarmas notifican por correo mediante el tema SNS `pokemon-alertas` (correo definido en el secret `ALERT_EMAIL`; hay que confirmar la suscripción la primera vez):

| Alarma | Condición |
|---|---|
| `Pokemon-Disponibilidad` | El health check falla 2 minutos seguidos |
| `Pokemon-Errores5xx` | 5 o más respuestas 5xx en 5 minutos |
| `Pokemon-ErroresApp` | 5 o más líneas `ERROR` en 5 minutos |
| `Pokemon-CPU-Alta` | CPU sobre 80 % durante 10 minutos |
| `Pokemon-Memoria-Alta` | Memoria sobre 85 % durante 10 minutos |

## 20.4 Revisar el monitoreo

* **Consola de AWS:** *CloudWatch → Log groups → `/pokemon/app`* (logs), *All metrics → Pokemon/App* (métricas), *Alarms* y *Dashboards → Pokemon-DevOps*.
* **Logs Insights** (*CloudWatch → Logs Insights*, grupo `/pokemon/app`):

```
fields @timestamp, @logStream, @message
| filter @message like /ERROR/
| sort @timestamp desc
| limit 20
```

* **En la instancia:** `systemctl status pokemon-healthcheck.timer` y `journalctl -u pokemon-healthcheck -n 5` muestran la última medición.

Si la instancia no tiene rol IAM, el script lo advierte en el pipeline y el despliegue continúa con logs locales (no se rompe la entrega).

---

# 21. Dashboard de métricas (IE3)

El dashboard **`Pokemon-DevOps`** está definido como código en `monitoring/dashboard.json`. El pipeline lo crea o actualiza en cada despliegue (`aws cloudwatch put-dashboard`), así cualquier cambio queda versionado en Git.

| Fila | Widgets |
|---|---|
| Valores actuales | Disponibilidad, réplicas sanas, **cobertura de pruebas**, **tiempo de despliegue**, duración del pipeline, **errores de la última hora** |
| Recursos | **CPU** (instancia y réplicas), **memoria** y disco, disponibilidad y tiempo de respuesta |
| Errores y tráfico | **Errores registrados** (ERROR, 5xx, 4xx, WARN), peticiones y latencia p90, estado de las alarmas |
| CI/CD (30 días) | Tiempo de despliegue y duración del pipeline por ejecución; cobertura de líneas y ramas con la línea del mínimo (80 %); resultado de cada despliegue |
| Logs | Tabla con los últimos 20 errores de la aplicación y la réplica que los generó |

**Integración con CI/CD:** al final del job `6 · Deploy AWS EC2`, el pipeline publica en el namespace `Pokemon/CICD` las métricas de esa ejecución (`monitoring/publicar-metricas-cicd.sh`):

| Métrica | Cómo se obtiene |
|---|---|
| `TiempoDespliegue` (s) | Duración del despliegue en EC2: copia de archivos, configuración, `docker compose up` y smoke tests |
| `DuracionPipeline` (min) | Desde que empezó la ejecución hasta el fin del despliegue (incluye la aprobación manual de production) |
| `CoberturaPruebas`, `CoberturaRamas` (%) | Reporte de JaCoCo del job 1 |
| `PruebasTotales` | Pruebas JUnit ejecutadas en el job 1 |
| `DespliegueExitoso` (1/0) | Resultado del job de despliegue |

Los mismos valores quedan en el *Job Summary* de cada ejecución en GitHub Actions.

---

# 22. Políticas de cumplimiento y auditoría automatizada (IE5)

| Política | Herramienta | Dónde se aplica | Qué exige |
|---|---|---|---|
| Calidad y seguridad del código | **SonarCloud** (SonarQube en la nube), Quality Gate | Job 2, en cada PR y en `main` | Sin bugs ni vulnerabilidades nuevas, *security hotspots* revisados, cobertura y duplicación dentro de los umbrales del Quality Gate |
| Cobertura mínima | JaCoCo (`jacoco:check`) | Job 1 | Al menos 80 % de líneas cubiertas |
| Sin secretos en el código | **Gitleaks** (`.gitleaks.toml`) | Job 0 | No puede haber llaves de AWS, tokens, llaves privadas ni contraseñas en los archivos |
| Políticas del repositorio | **Script de auditoría** `scripts/audit-compliance.sh` | Job 0 | Ver tabla siguiente |
| Dependencias seguras | Dependency Review + Dependabot | Job 3 (PR) | Ninguna dependencia nueva con vulnerabilidad alta o crítica |
| Imagen segura | hadolint + Grype | Job 4 | Dockerfile sin errores; sin vulnerabilidades críticas con parche |
| Flujo de cambios controlado | **Reglas de protección de ramas** (*rulesets*) en `main` y `develop` | GitHub | PR obligatorio con 1 aprobación, checks obligatorios en verde, sin *force push* ni borrado de la rama |
| Aprobación de producción | GitHub Environment `production` | Job 5 | Revisión manual antes de desplegar |

**Políticas del script de auditoría** (cada ejecución deja la tabla de resultados en el *Job Summary*):

| Código | Política |
|---|---|
| P1 | No hay archivos `.env`, `.pem`, llaves ni credenciales versionados |
| P2 | `.gitignore` ignora `.env` y `*.pem` |
| P3 | `application.yml` no tiene contraseñas fijas |
| P4 | La imagen final corre con un usuario sin privilegios |
| P5 | Las imágenes base tienen versión fija (sin `:latest`) |
| P6 | La imagen define `HEALTHCHECK` (aviso) |
| P7 | Ningún contenedor corre en modo privilegiado |
| P8 | Solo el gateway publica puertos; app y base de datos quedan en red interna |
| P9 | La cobertura mínima configurada es al menos 80 % |
| P10 | El pipeline no usa `pull_request_target` |
| P11 | Cada workflow define permisos mínimos (`permissions`) |
| P12 | Existen los archivos obligatorios del proyecto |

Ejecutar la auditoría localmente: `bash scripts/audit-compliance.sh`.

---

# 23. Validaciones que detienen el pipeline (IE6)

Cada validación termina el job con error. Como los jobs siguientes dependen de él, **no se construye ni publica la imagen y no se despliega en ningún entorno**: el entorno productivo queda protegido.

| Falla crítica | Quién la detecta | Job que se detiene | Qué queda sin ejecutar |
|---|---|---|---|
| Secreto en el código (llave, token, contraseña) | Gitleaks | 0 · Auditoría | Imagen, publicación y despliegues |
| Política incumplida (p. ej. `.pem` en el repo, contenedor como root) | `audit-compliance.sh` | 0 · Auditoría | Imagen, publicación y despliegues |
| Prueba fallida o cobertura bajo 80 % | JUnit / JaCoCo | 1 · Build y pruebas | Imagen, publicación y despliegues |
| Quality Gate de SonarCloud no aprobado | SonarCloud | 2 · SonarCloud | Imagen, publicación y despliegues |
| Dependencia nueva con vulnerabilidad alta | Dependency Review | 3 · Dependencias | El PR no se puede fusionar (check obligatorio) |
| Vulnerabilidad crítica en la imagen | Grype | 4 · Imagen Docker | Publicación en GHCR y despliegues |
| La aplicación desplegada no funciona | Smoke tests | 5 / 6 · Deploy | Los entornos siguientes (production, EC2) |

Además, las **reglas de protección de ramas** impiden fusionar un PR a `main` o `develop` mientras algún check obligatorio esté en rojo.

## 23.1 Evidencia

Pruebas con Pull Requests que introducen fallas a propósito (#33 y #34, cerrados sin fusionar) y un caso real detectado al integrar la EP3 (#29):

| Prueba | PR | Resultado |
|---|---|---|
| Vulnerabilidad crítica real en la imagen (Tomcat 10.1.61) | [#29](https://github.com/Diego-ptb/Pokemon-Microservicio/pull/29) | Grype detuvo el job 4: la imagen no se publicó ni se desplegó. Se corrigió subiendo `tomcat.version` a 10.1.62. La única crítica restante (CVE-2026-133325, solo clustering TLS-PSK, sin parche publicado) quedó como excepción documentada en `.grype.yaml`. |
| Prueba unitaria que falla | [#33](https://github.com/Diego-ptb/Pokemon-Microservicio/pull/33) | `expected:<999> but was:<404>`: fallan los jobs 1 y 2; imagen y despliegues omitidos |
| Secreto de prueba en el código | [#34](https://github.com/Diego-ptb/Pokemon-Microservicio/pull/34) | Gitleaks (`aws-access-token`, valor `REDACTED` en el log) detiene el job 0; imagen y despliegues omitidos |
| Merge bloqueado por la protección de ramas | #33 y #34 | *Merging is blocked*: faltan checks obligatorios y 1 aprobación (ruleset `proteccion-main-develop`) |

## 23.2 Excepciones documentadas de seguridad

Cuando una vulnerabilidad crítica no aplica al proyecto y todavía no tiene parche publicado, no se desactiva el escaneo: se registra una **excepción explícita** en `.grype.yaml`, con el motivo y cuándo revisarla. Todas las demás vulnerabilidades críticas con parche siguen bloqueando el pipeline.

| CVE | Paquete | Motivo | Revisión |
|---|---|---|---|
| CVE-2026-133325 | `tomcat-embed-core` 10.1.62 | Solo afecta al clustering de Tomcat con TLS 1.3 + clave precompartida; la app usa Tomcat embebido sin clustering (el balanceo lo hace Nginx) | Subir a Tomcat 10.1.63 cuando se publique y borrar la excepción |

## 23.3 Error detectado por el monitoreo

Después del primer despliegue con CloudWatch se activaron las alarmas `Pokemon-ErroresApp` y `Pokemon-Errores5xx`. En la tabla de errores del dashboard (Logs Insights) aparecían líneas `ERROR ... Error no controlado en uri=/favicon.ico`: los navegadores piden `/favicon.ico`, la ruta no existe y la aplicación respondía **500** en vez de **404**. El error existía desde la EP2, pero no era visible sin monitoreo.

Corrección (PR #31): `GlobalExceptionHandler` maneja `NoResourceFoundException` y responde 404 (registrado como `WARN`), con la prueba `unknownPathReturns404`. Tras el despliegue, `/favicon.ico` responde 404 y las alarmas volvieron a **OK**.

---

# 24. Integración en el pipeline y toma de decisiones (IE4)

| Señal | Dónde se ve | Umbral configurado | Acción automática |
|---|---|---|---|
| Secretos / políticas del repo | Job 0 + *Job Summary* | Cualquier hallazgo | Se detiene el pipeline |
| Pruebas y cobertura | Job 1, artefacto `test-reports`, dashboard | < 80 % de líneas | Se detiene el pipeline |
| Calidad del código | SonarCloud y comentario en el PR | Quality Gate | Se detiene el pipeline / no se puede fusionar |
| Vulnerabilidades de la imagen | Job 4, pestaña *Security* | Crítica con parche | No se publica ni se despliega |
| Disponibilidad | Dashboard, alarma | 2 min sin responder | Correo de alarma |
| Errores registrados | Dashboard, Logs Insights, alarmas | 5 en 5 min (ERROR o 5xx) | Correo de alarma |
| CPU / memoria | Dashboard, alarmas | 80 % / 85 % por 10 min | Correo de alarma |
| Tiempo de despliegue y duración del pipeline | Dashboard (30 días), *Job Summary* | — (tendencia) | Se revisa por ejecución |

## 24.1 Cómo usamos estas métricas para tomar decisiones técnicas

Usamos las métricas porque nos permiten tomar decisiones basadas en datos reales y no en suposiciones. Por ejemplo, con el caso del favicon detectamos errores en los registros de CloudWatch y pudimos corregirlos. En el caso de Tomcat, Grype detectó vulnerabilidades que nos llevaron a actualizar su versión para mejorar la seguridad. En ambos casos, la información obtenida nos ayudó a identificar problemas y decidir cómo solucionarlos antes de que afectaran al proyecto.

---

# 25. Evaluación Final Transversal: mapa de la pauta

El EFT integra en un solo repositorio todo lo construido en la EP1, EP2 y EP3, y agrega **pruebas dentro del contenedor, publicación en Docker Hub, Kubernetes e Istio**. Esta tabla indica dónde está cada punto de la pauta.

| Punto de la pauta | Implementación | Dónde |
|---|---|---|
| **1. Branching** (IE1, IE3, IE5) | GitFlow: `main`, `develop`, `feature/*`, `hotfix/*`, `fix/*`, `docs/*`; PR obligatorio con aprobación | Secciones 4 a 9 y 4.1 (comparación de modelos); demo de feature y hotfix en la sección 29 |
| Dockerfile (IE2, IE6) | Multi-stage, imagen JRE Alpine, usuario sin root, healthcheck, labels OCI | `Dockerfile`, sección 11 |
| GitHub Actions (IE4) | Pipeline `ci-cd.yml` (jobs 0 a 6 + K8s) | `.github/workflows/`, sección 10 |
| Construcción de la imagen (IE6) | Job 4 con Buildx, caché y SBOM | Job `4 · Imagen Docker` |
| **Pruebas unitarias dentro del contenedor** (IE7) | Etapa `test` del Dockerfile (`mvn verify` + JaCoCo ≥ 80 %), ejecutada en el job 4 | Sección 26 |
| **Publicación en Docker Hub si las pruebas pasan** (IE7) | Copia de la misma imagen (mismo digest) a Docker Hub | Sección 26 |
| Disparo en push a `develop` y PR a `main` (IE9) | `on: push [main, develop]` y `pull_request [main, develop]` | Sección 10.1 |
| **SonarQube** en cada PR a `main` (IE8) | SonarCloud (SonarQube en la nube) + Quality Gate | Job 2, sección 22 |
| Dependencias y secretos (IE8) | Dependabot, Dependency Review, Gitleaks, Grype | Jobs 0, 3 y 4, sección 22 |
| Interrumpir el despliegue ante fallas críticas (IE9) | Cada control bloquea los jobs siguientes | Sección 23 (PR #29, #33, #34) |
| **Kubernetes** en producción simulada (IE10) | Clúster kind de 3 nodos, Deployment, Service, HPA, PDB | Job `K8s · Producción simulada`, sección 27 |
| **Istio** para redes y métricas (IE12) | Gateway, VirtualService, DestinationRule, mTLS STRICT, Prometheus | `k8s/istio.yaml`, sección 27 |
| **AWS CloudWatch** (IE12) | Logs, métricas, alarmas y dashboard | Secciones 20 y 21 |
| **Pruebas de aceptación antes de producción** (IE13) | Smoke tests en Kubernetes + Istio y en staging; production depende de ellos | Sección 28 |
| **Revisiones y aprobaciones para desplegar** (IE13) | Ruleset con PR + 1 aprobación + checks, y environment `production` con aprobación manual | Secciones 15 y 28 |
| Auditoría automatizada (IE13) | Gitleaks, `audit-compliance.sh`, kubeconform | Sección 22 |
| Commits documentados | Conventional Commits con descripción del cambio y su motivo | Sección 6 |

---

# 26. Pruebas dentro del contenedor y publicación en Docker Hub (IE7)

**Pruebas dentro del contenedor.** El `Dockerfile` tiene una etapa `test` que parte de la etapa de compilación y ejecuta `mvn verify`: las pruebas JUnit y la verificación de cobertura mínima de JaCoCo (80 %) corren dentro del contenedor de Maven. La etapa no forma parte de la imagen final; el job 4 la ejecuta aparte:

```bash
docker build --target test .        # local: falla si alguna prueba falla
```

En el pipeline es el paso **"Ejecutar pruebas unitarias dentro del contenedor"**, antes de construir, escanear y publicar la imagen. Si una prueba falla, el job 4 se detiene y no se publica nada. Las pruebas también corren en el job 1, que genera los reportes de cobertura y la métrica para el dashboard.

**Publicación en Docker Hub.** Después de publicar en GHCR, el paso **"Publicar imagen en Docker Hub"** copia la misma imagen a `docker.io/<usuario>/pokemon-service` con `docker buildx imagetools create`. Al copiar el manifiesto (y no reconstruir), Docker Hub recibe exactamente la imagen que pasó las pruebas y el escaneo, con el mismo digest, SBOM y procedencia. Los tags son los mismos que en GHCR: `sha-<commit>`, la rama y `latest` en `main`.

Orden de las condiciones para publicar:

```
job 0 auditoría ✔ + job 1 pruebas ✔ + job 2 Quality Gate ✔
        └─► job 4: pruebas en contenedor ✔ → build → Grype ✔ → GHCR → Docker Hub
```

Requiere los secrets `DOCKERHUB_USERNAME` y `DOCKERHUB_TOKEN` (un *Access Token* de Docker Hub, no la contraseña). Si no existen, el pipeline lo advierte y continúa.

---

# 27. Kubernetes + Istio: producción simulada (IE10, IE12)

El job **`K8s · Producción simulada (Kubernetes + Istio)`** corre en cada push a `develop` y `main`, después de publicar la imagen:

1. Crea un clúster Kubernetes real con **kind** (*Kubernetes IN Docker*): 1 nodo de control y 2 nodos de trabajo (`k8s/kind-cluster.yaml`).
2. Instala **metrics-server** (para el autoescalado), **Istio** y **Prometheus**.
3. Carga en el clúster la imagen publicada (`ghcr.io/...:sha-<commit>`), así se despliega exactamente lo que se probó.
4. Crea el Secret de la base de datos con una contraseña aleatoria (nunca está en el repo) y despliega PostgreSQL, la aplicación y la configuración de Istio.
5. Ejecuta las **pruebas de aceptación** a través del gateway de Istio y consulta las **métricas de Istio** en Prometheus.
6. Deja todo en el *Job Summary* y destruye el clúster.

```mermaid
flowchart LR
    C[Pruebas de aceptación] --> G[Istio Ingress Gateway]
    G -->|VirtualService: timeouts y reintentos| S[Service pokemon-app]
    S -->|DestinationRule: LEAST_REQUEST + circuit breaker| P1[Pod app + Envoy]
    S --> P2[Pod app + Envoy]
    P1 -->|mTLS| DB[(PostgreSQL + Envoy)]
    P2 -->|mTLS| DB
    HPA[HPA 2 a 5 réplicas] -.CPU 70%.-> S
    P1 -.métricas.-> PR[Prometheus]
    P2 -.métricas.-> PR
```

**Kubernetes (`k8s/app.yaml`, `k8s/postgres.yaml`):**

| Recurso | Configuración | Para qué |
|---|---|---|
| Deployment `pokemon-app` | 2 réplicas, `RollingUpdate` con `maxUnavailable: 0` | Actualizar sin cortes de servicio |
| Probes | `startupProbe`, `livenessProbe` y `readinessProbe` sobre Actuator | Reiniciar réplicas colgadas y enviar tráfico solo a las listas |
| Recursos | `requests` 250m CPU / 384 Mi y `limits` 1 CPU / 768 Mi | Reserva garantizada y tope por réplica |
| `topologySpreadConstraints` | Reparte las réplicas entre nodos | Alta disponibilidad ante la caída de un nodo |
| HPA | 2 a 5 réplicas según CPU (70 %) | Autoescalado horizontal |
| PodDisruptionBudget | Mínimo 1 réplica disponible | Mantenimientos sin caída total |
| `securityContext` | Usuario sin root, sistema de archivos de solo lectura, sin capacidades, seccomp | Endurecimiento de los contenedores |
| Secret `pokemon-db` | Credenciales generadas en el pipeline | Sin contraseñas en el repositorio |

**Istio (`k8s/istio.yaml`):**

| Recurso | Configuración | Para qué |
|---|---|---|
| Gateway | Puerto 80, único punto de entrada | Reemplaza al Nginx de Docker Compose |
| VirtualService | Rutas `/api`, `/actuator`, Swagger; timeout 10 s; 3 reintentos | Tolerancia a fallas de una réplica |
| DestinationRule | Balanceo `LEAST_REQUEST`, límites de conexión, *outlier detection* | Saca del balanceo a la réplica que falla (circuit breaker) |
| PeerAuthentication | mTLS `STRICT` en el namespace | Todo el tráfico entre pods va cifrado y autenticado |
| Prometheus (addon) | Métricas de los sidecars Envoy | Peticiones, códigos HTTP, latencia y réplicas que reciben tráfico |

**Métricas que el job verifica y publica** (consultas PromQL sobre `istio_requests_total` e `istio_request_duration_milliseconds`): total de peticiones, peticiones por réplica (si menos de 2 réplicas reciben tráfico, el job falla), respuestas por código HTTP, latencia p90 y política de seguridad de las conexiones (`mutual_tls`).

**Reproducir en local** (requiere Docker, kind, kubectl e Istio 1.24):

```bash
docker build -t pokemon-service:local .
kind create cluster --config k8s/kind-cluster.yaml
IMAGE_REF=pokemon-service:local ISTIO_DIR=./istio-1.24.2 bash scripts/k8s-deploy.sh
kind delete cluster --name pokemon
```

Los manifiestos se validan en cada ejecución con **kubeconform** (job 0) e **istioctl analyze** (job K8s).

---

# 28. Pruebas de aceptación y aprobaciones antes de producción (IE13)

Antes de llegar a producción, cada cambio pasa por estas barreras, en orden:

| Barrera | Tipo | Si falla |
|---|---|---|
| Pull Request con 1 aprobación y checks obligatorios (ruleset `proteccion-main-develop`) | Revisión humana + automática | No se puede fusionar |
| Jobs 0 a 4 (auditoría, pruebas, Quality Gate, dependencias, pruebas en contenedor, Grype) | Automática | No se publica la imagen |
| **Pruebas de aceptación en Kubernetes + Istio** (`scripts/smoke-test.sh` vía Istio Gateway) | Automática | Production no se habilita (`needs: kubernetes`) |
| Pruebas de aceptación en staging (rama `develop`) | Automática | El cambio no avanza a `main` |
| **Aprobación manual del environment `production`** | Revisión humana | No se despliega |
| Smoke tests en production y en AWS EC2 | Automática | El job falla y queda registrado |

Las pruebas de aceptación verifican, contra la aplicación desplegada: salud (`/actuator/health`), que la versión desplegada sea el commit esperado (`/actuator/info`), el CRUD completo de punta a punta (crear, leer, buscar por nombre, actualizar, validar datos inválidos, eliminar) y el balanceo entre réplicas.

---

# 29. Demostración del flujo de trabajo: feature y hotfix (IE3)

| Flujo | Rama | Pull Requests | Resultado |
|---|---|---|---|
| Nueva característica | `feature/eft-kubernetes-istio` (desde `develop`) | _#_ → `develop`, _#_ `develop` → `main` | Pruebas en contenedor, Docker Hub, Kubernetes e Istio |
| Hotfix | `hotfix/<nombre>` (desde `main`) | _#_ → `main`, _#_ → `develop` | Corrección urgente en producción, llevada también a `develop` |

Comandos del hotfix (GitFlow):

```bash
git checkout main && git pull
git checkout -b hotfix/<nombre>
# corrección + commit
git push -u origin hotfix/<nombre>
# PR hotfix/<nombre> → main (aprobación + checks) y luego PR main → develop
```

---

# 30. Justificación de decisiones técnicas

**¿Por qué Docker Compose y no Kubernetes?**

Usamos Docker Compose porque era suficiente para nuestro proyecto y nos permitía administrar los contenedores de forma sencilla. Kubernetes habría sido una solución más compleja de lo que necesitábamos.

**¿Por qué SonarCloud y Grype?**

Usamos SonarCloud para revisar la calidad y seguridad del código, mientras que Grype nos permitió buscar vulnerabilidades en las imágenes Docker. Ambas herramientas nos ayudan a detectar posibles problemas antes de desplegar la aplicación.

**¿Por qué hay aprobación manual en production y no en staging?**

Porque en producción necesitamos asegurarnos de que los cambios estén correctos antes de desplegarlos. En staging, en cambio, buscamos que las pruebas se realicen de forma más rápida y automática.

**¿Por qué Supabase en production, pero PostgreSQL local en staging?**

Usamos PostgreSQL local en staging para realizar pruebas sin afectar los datos de producción. En producción utilizamos Supabase porque nos facilita la administración de la base de datos y su disponibilidad.

**¿Por qué las contraseñas van en GitHub Secrets?**

Porque así evitamos dejar las contraseñas directamente en el código o en el repositorio. GitHub Secrets permite que el pipeline utilice esas credenciales de forma más segura cuando las necesita.

---

# 31. Declaración de uso de Inteligencia Artificial

Durante esta evaluación se utilizó **Claude (Anthropic)** como asistente en las siguientes partes del trabajo:

* Generación y corrección de los archivos de configuración del pipeline (`ci-cd.yml`, `deploy.yml`), el `Dockerfile`, `docker-compose.yml`, la configuración de Nginx y los scripts de smoke test y despliegue en EC2.
* Creación de pruebas unitarias adicionales (`PokemonControllerTest`) para alcanzar la cobertura mínima.
* Diagnóstico de errores del pipeline (Quality Gate de SonarCloud, vulnerabilidades detectadas por Grype, fallos de los smoke tests y de la conexión SSH).
* Guía paso a paso para configurar SonarCloud, Supabase, la instancia AWS EC2 y los GitHub Secrets.
* Redacción de las secciones técnicas 10 a 18 de este README.

**Validación:** todo el contenido generado fue ejecutado y verificado por el equipo: las pruebas se corrieron localmente (`mvn verify`), el stack se levantó con Docker Compose y se probó con los smoke tests, y el pipeline completo terminó en verde en GitHub Actions, incluido el despliegue en AWS EC2 con Supabase. Los errores que aparecieron se corrigieron y se volvieron a probar.

**Evaluación Parcial N°3:** se utilizó Claude (Anthropic) para:

* Generar la configuración de observabilidad (`docker-compose.cloudwatch.yml`, `monitoring/*`: agente de CloudWatch, health check, filtros de métricas, alarmas y dashboard) y los cambios al job de despliegue en EC2.
* Generar la auditoría de cumplimiento (`scripts/audit-compliance.sh`, `.gitleaks.toml` y el job `0 · Auditoría de cumplimiento`).
* Guía paso a paso para configurar CloudWatch, el rol IAM de la instancia y las reglas de protección de ramas.
* Redacción de las secciones técnicas 19 a 24 de este README, excepto la 24.1.

También se usó para diagnosticar el bloqueo de Grype en Tomcat, el error del favicon detectado por CloudWatch, y para preparar el guion del video y la unión de sus partes.

**Validación (EP3):** cada cambio pasó por Pull Request y por el pipeline completo hasta production y AWS EC2. En AWS se verificó que llegaran los logs a CloudWatch, que las métricas y el dashboard mostraran datos y que las alarmas cambiaran de estado y enviaran correo por SNS. Las políticas se probaron con los PR #33 y #34, que fallaron como se esperaba. Las correcciones (Tomcat y favicon) se comprobaron en un nuevo despliegue.

**Evaluación Final Transversal:** se utilizó Claude (Anthropic) para generar la etapa de pruebas del `Dockerfile`, la publicación en Docker Hub, los manifiestos de Kubernetes e Istio (`k8s/`), el script `scripts/k8s-deploy.sh`, el job `K8s · Producción simulada` y la redacción de las secciones técnicas 4.1 y 25 a 29.

_Pendiente: describir cómo validó el equipo lo generado en el EFT (pipeline en verde con el job K8s, imagen visible en Docker Hub, PR de la feature y del hotfix)._

Las secciones 24.1 (uso de las métricas para decidir), 30 (justificación de decisiones técnicas) y 32 (conclusiones y reflexiones individuales) fueron escritas por el equipo sin apoyo de IA, según lo exige la pauta.

Referencia: Anthropic. (2026). *Claude* [Modelo de lenguaje de gran tamaño]. https://claude.ai

---

# 32. Conclusiones y reflexiones individuales

## 27.1 Evaluación Parcial N°2

### Diego Araya

- **Lo que más costó:** Explicar las dificultades de implementar el cd, los problemas que pasaron en la configuración y como lo solucionamos
- **Lo que aprendí:** El como automatizar permite entender mejor la idea de integración y despliegue continuo, reduciendo la intervención manual
- **Qué mejoraría:** Un sistema de monitoreo de los recursos en AWS, se podría ver el consumo de la CPU, memoria y otros recursos, esto serviría para optimizar recursos

### Leonardo Méndez

- **Lo que más costó:** La configuración de SonarQube
- **Lo que aprendí:** El como las buenas practicas mejora la calidad de nuestro proyecto
- **Qué mejoraría:** Implementar ECS para la orquestación y administración de contenedores

### Cristopher López

- **Lo que más costó:** Docker, su configuración de entorno, las dependencias y errores durante la construcción
- **Lo que aprendí:** El como CI CD permite entender mejor la automatización de las pruebas, construcción de imágenes y el despliegue de aplicaciones
- **Qué mejoraría:** Un balanceador de carga permitiría distribuir las solicitudes entre varias instancias de la aplicacion

## 27.2 Evaluación Parcial N°3

### Diego Araya

Yo estuve más enfocado en la parte del monitoreo con CloudWatch, trabajando con los logs, las alarmas y el dashboard. Lo que más aprendí fue que monitorear una aplicación no es solamente revisar si está funcionando, sino también entender qué está pasando internamente y poder reaccionar cuando aparece algún problema. Un ejemplo claro fue el error del favicon, que logramos encontrar gracias a los registros y corregir para evitar que siguiera generando errores. Como mejora, creo que sería bueno agregar más métricas y tener un monitoreo todavía más detallado para anticiparnos a posibles fallas.

### Leonardo Méndez

En mi caso, me encargué principalmente de trabajar en el pipeline de GitHub Actions y en integrar las distintas etapas para que todo funcionara de forma automática. Durante este proyecto aprendí que no basta con que una aplicación funcione, también es importante tener control sobre lo que pasa después de cada cambio. Algo que me llamó bastante la atención fue el tema del monitoreo, porque gracias a eso pudimos detectar problemas que antes pasaban desapercibidos. Si tuviera que mejorar algo, intentaría automatizar todavía más el proceso y dejar más pruebas para detectar errores antes de llegar a producción.

### Cristopher López

Por mi parte, trabajé principalmente en la parte de seguridad y cumplimiento, implementando controles para revisar que los cambios realmente cumplieran con las reglas del proyecto. Aprendí que no sirve de mucho tener un pipeline automatizado si no tenemos controles que eviten que se suban cambios con errores o vulnerabilidades. Algo que demuestra esto fue lo que pasó con Tomcat, donde Grype detectó una vulnerabilidad y tuvimos que actualizar la versión antes de continuar. Si pudiera mejorar algo, reforzaría todavía más las revisiones de seguridad y buscaría mantener las dependencias siempre actualizadas.