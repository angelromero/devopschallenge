# Secretos y superficie expuesta

## Dónde viven

| Entorno | Dónde viven los secretos | Quién puede verlos | Cómo llegan al contenedor |
|---|---|---|---|
| Local | Archivo `.env` (no versionado) | Quien tenga el laptop / disco | `env_file: .env` en Compose |
| CI (tests) | Variables `env:` del workflow | Quienes lean el workflow (valores de CI no son prod) | Inyectadas por el runner |
| Staging / Prod | GitHub Actions **Secrets** + archivo en el servidor `/etc/reservas/<env>.env` (permisos root:deploy 640) | Admins del repo + operadores con acceso al host | En simulate: no se envían. En SSH: `--env-file` en `docker run` |
| Imagen Docker | **No deben vivir ahí** | — | `.dockerignore` excluye `.env`; build no recibe secretos |

## Secretos concretos

- `SECRET_KEY` (Django)
- `DB_PASSWORD` / `POSTGRES_PASSWORD`
- (Futuro) claves SSH de deploy, tokens de registry si no usas `GITHUB_TOKEN`

## Superficie que cerramos

- Eliminado `/debug/config` (filtraba el entorno completo).
- Postgres ya no publica `5432` al host por defecto.
- Gunicorn no se publica al host; solo nginx en `8080`.
- Contenedor de app corre como uid 10001, no root.
- `DEBUG` default `false`.

## Superficie que queda abierta a propósito / deuda

- API sin autenticación (era así en el base). Mitigar con auth es el siguiente paso de producto.
- Upload con `csrf_exempt` (acoplado a lo anterior).
- Compose local sin TLS (aceptable en laptop; en prod el proxy debería terminar HTTPS).

## Rotación

1. Generar nuevo valor.
2. Actualizar GitHub Secret o `/etc/reservas/<env>.env`.
3. Redesplegar (mismo tag o nuevo) para que el proceso lea el nuevo env.
4. Revocar el valor anterior.
