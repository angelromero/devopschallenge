# Respaldos y restauración de PostgreSQL

## Mecanismo

- Herramienta: `pg_dump` formato custom (`-Fc`) + `pg_restore`.
- Scripts: `scripts/backup.sh` y `scripts/restore.sh`.
- Salida local: directorio `backups/` (gitignored).

## Objetivos declarados

| Métrica | Valor propuesto | Notas |
|---|---|---|
| **RPO** (pérdida máxima de datos) | 24 horas | Un respaldo diario automatizable con cron/`systemd timer`. Se puede bajar a 1h si el negocio lo pide. |
| **RTO** (tiempo máximo de recuperación) | ≤ 30 minutos | Para el volumen demo (decenas de filas) es segundos. Con cientos de MB sigue siendo minutos en un VPS modesto. |

Estos números son el contrato operativo que ofrecemos con esta solución simple.
No son un SLA firmado: son lo que el mecanismo actual puede sostener con honestidad.

## Cómo probarlo

```bash
docker compose up --build -d
docker compose exec web python scripts/seed_demo.py
./scripts/backup.sh
# Anota el path que imprime, luego:
./scripts/restore.sh backups/reservas_<timestamp>.dump
docker compose exec web python manage.py shell -c "from reservas.models import Reserva; print(Reserva.objects.count())"
```

## Evidencia

Tras correr el procedimiento en tu máquina, pega aquí (o en `docs/evidencia/`)
la salida real:

```
# Fecha:
# Comando backup:
# Duración backup (s):
# Tamaño dump (bytes):
# Comando restore:
# Duración restore (s):
# Conteo reservas antes/después:
```

Hay una plantilla en `docs/evidencia/RESTORE_LOG.md`. El checklist de entrega
pide restauración real: ejecuta los comandos y completa ese archivo antes de
enviar el correo de cierre.
