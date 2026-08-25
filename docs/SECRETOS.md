# Secretos y superficie expuesta

## Secretos concretos

- `SECRET_KEY` (Django)
- `DB_PASSWORD` / `POSTGRES_PASSWORD`
- (Futuro) claves SSH de deploy, tokens de registry si no usas `GITHUB_TOKEN`

## Se corrigió

- Eliminado `/debug/config` (filtraba el entorno completo).
- Postgres ya no publica `5432` al host por defecto.
- Gunicorn no se publica al host; solo nginx en `8080`.
- Contenedor de app corre como uid 10001, no root.
- `DEBUG` default `false`.

## Pendiente

- API sin autenticación (era así en el base). Mitigar con auth en una siguiente versión.
- Compose local sin TLS (aceptable en laptop; en prod el proxy debería terminar HTTPS).

## Rotación

1. Generar nuevo valor.
2. Actualizar GitHub Secret o `/etc/reservas/<env>.env`.
3. Redesplegar (mismo tag o nuevo) para que el proceso lea el nuevo env.
4. Revocar el valor anterior.

