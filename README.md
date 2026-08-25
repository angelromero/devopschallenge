# Reservas — DevOps challenge

Aplicación Django interna (propiedades y reservas) con PostgreSQL.
Este repositorio deja el proyecto listo para levantar en local con un comando,
publicar imagen vía CI y desplegar con aprobación manual a producción.

## Requisitos

- Docker Desktop / Engine con Compose v2
- (Opcional) Python 3.12 si quieres correr tests fuera de Docker

## Arranque en máquina limpia

```bash
cp .env.example .env
# Edita .env y cambia SECRET_KEY y las passwords

docker compose up --build
# Si tu instalación no tiene el plugin: docker-compose up --build
```

La app queda detrás de nginx en **http://localhost:8080**

Endpoints:

- `GET /healthz` — liveness + chequeo de DB
- `GET /propiedades`
- `GET /propiedades/<id>/reservas`
- `POST /reservas/<id>/adjuntos` (multipart, campo `archivo`)

Datos de prueba pequeños:

```bash
docker compose exec web python scripts/seed_demo.py
```

El script `scripts/seed.py` original genera ~1M reservas; úsalo solo si quieres
probar volumen (tarda mucho).

Tests:

```bash
docker compose exec web python manage.py test
```

Detener:

```bash
docker compose down
```

## Empaquetado (producción)

- `Dockerfile` multi-stage, usuario `appuser` (uid 10001), gunicorn.
- No se copian `.env` ni secretos a la imagen (ver `.dockerignore`).
- Capas: dependencias antes del código para aprovechar caché.
- Entrypoint espera Postgres, migra y corre `collectstatic`.

Decisiones no obvias: ver sección [Decisiones](#decisiones).

## Estrategia de ramas

Modelo **trunk-based** simple (una sola rama larga: `main`). No usamos GitFlow
(`develop` / `release/*` / `hotfix/*`): para un equipo pequeño y un solo artefacto
desplegable añade fricción sin ganar mucho.

```text
feature/… ──PR──► main ──CI──► CD
                      │
                      ├─► staging (automático)
                      └─► production (aprobación manual)
```

| Rama / flujo | Uso |
|---|---|
| `main` | Única rama protegida. Lo que entra aquí puede ir a staging/prod. |
| `feature/<tema>` o `fix/<tema>` | Trabajo diario. Se abre desde `main` y vuelve con PR. |
| Pull request | Obligatoria para mergear. Dispara **CI** (lint + tests). |
| Tags de imagen | No versionamos con tags git de release; el CD publica `sha-<commit>` en GHCR. |

Reglas prácticas:

1. Nadie pushea directo a `main` (en GitHub: branch protection + require PR).
2. CI en verde antes de mergear.
3. Tras el merge a `main`, CD construye la imagen y despliega staging; producción espera aprobación.
4. Hotfix: rama corta desde `main` → PR → mismo pipeline (no hay rama `hotfix` aparte).
5. Rollback: workflow `Rollback` con un `sha-*` anterior; no se “reverte” con otra rama de larga duración.

Alternativa descartada: **GitFlow**. Útil con varios releases en paralelo o equipos grandes;
aquí solo hay `main` + entornos staging/prod, así que el entorno (no la rama) separa lo que
está validado de lo que está en producción.

## Pipeline (GitHub Actions)

| Workflow | Qué hace |
|---|---|
| `CI` | ruff + tests contra PostgreSQL real |
| `CD` | build → push a GHCR → deploy staging → deploy producción (aprobación) |
| `Rollback` | redespliega un tag ya publicado, sin rebuild |

### Configuración en GitHub

1. Crear Environments `staging` y `production`.
2. En `production`, activar **Required reviewers** (aprobación manual).
3. (Opcional) Variable de repositorio `DEPLOY_MODE=ssh` y secrets
   `SSH_HOST`, `SSH_USER`, `SSH_KEY` para despliegue real.
4. Por defecto `DEPLOY_MODE=simulate`: el job imprime los comandos que ejecutaría.

Migraciones: el contenedor las aplica al arrancar (`RUN_MIGRATE=true`).
Si fallan, el contenedor no queda healthy y se puede hacer rollback al tag anterior.

## Respaldos

```bash
./scripts/backup.sh
./scripts/restore.sh backups/reservas_YYYYMMDDTHHMMSSZ.dump
```

Evidencia de restauración, RPO y RTO: [docs/BACKUP.md](docs/BACKUP.md).

## Secretos

Dónde viven y cómo llegan al contenedor: [docs/SECRETOS.md](docs/SECRETOS.md).

## Hallazgos del repo base

Qué estaba mal y qué hicimos: [docs/HALLAZGOS.md](docs/HALLAZGOS.md).

## Plan de migración a la nube

Una página: [docs/MIGRACION_NUBE.md](docs/MIGRACION_NUBE.md).

## Uso de IA

Declaración: [USO_DE_IA.md](USO_DE_IA.md).

## Decisiones

Seis elecciones, con la alternativa descartada, en lenguaje no técnico:

1. **Imagen propia vs. `python` + bind-mount**  
   Elegimos construir una imagen con gunicorn. La alternativa (montar el código y usar `runserver`) es cómoda en la laptop, pero no representa producción: no hay control de versión de dependencias en la imagen, corre como root y el servidor de desarrollo no está pensado para carga real.

2. **Nginx delante de la app vs. exponer gunicorn directo**  
   Elegimos un reverse proxy. Descarta servir la app en el puerto 8000 abierto: el proxy centraliza TLS/headers en el futuro, sirve estáticos y evita exponer el proceso de aplicación.

3. **GHCR + tags por commit vs. rebuild en cada servidor**  
   Publicamos la imagen al registry de GitHub y desplegamos por tag. Descarta hacer `git pull` + build en cada máquina: el mismo artefacto va a staging y prod, y el rollback es “correr el tag anterior”, no recompilar.

4. **Aprobación manual solo en producción vs. todo automático**  
   Staging se despliega solo; producción espera un humano. Descarta automatizar prod al 100%: un error en `main` no debe llegar solo a usuarios internos sin una mirada.

5. **`pg_dump` lógico vs. snapshots del disco**  
   Elegimos respaldos lógicos con restauración probada. Los snapshots de volumen son rápidos, pero en este tamaño de app suman complejidad de proveedor y no demuestran tan fácil “sí, restauré y volvió la data”. Declaramos RPO/RTO en `docs/BACKUP.md`.

6. **Trunk-based (`main` + PRs) vs. GitFlow**  
   Una sola rama larga y features cortas por PR. Descarta `develop`/`release/*`: aquí staging y producción ya separan “qué está validado” de “qué ven los usuarios”; otra capa de ramas solo alarga el camino al deploy.
## Qué prioricé / qué quedó fuera

Prioricé: seguridad básica (secretos, debug), empaquetado reproducible, compose usable, pipeline con staging/prod/rollback, backup con restauración, y documentación clara.

Quedó fuera a propósito (siguiente iteración):

- Autenticación real en la API y quitar `csrf_exempt` del upload
- TLS terminado en el proxy local
- Monitoreo/alertas (Prometheus/Grafana o SaaS)
- Infra como código del VPS (Terraform/Ansible)
- Seed de 1M filas en CI (demasiado caro e innecesario para el pipeline)
