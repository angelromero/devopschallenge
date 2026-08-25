# Evidencia de restauración

Completar después de correr backup + restore de verdad.

## Entorno

- Fecha (UTC): 2026-08-24T15:27:09Z
- Host / OS: Darwin 25.5.0 (arm64)
- Versión `docker compose`: Docker Compose version v5.1.3

## Backup

```text
Iniciando respaldo -> /Users/kebox/pruebatecnica/devops-challenge/backups/reservas_20260824T152709Z.dump
Respaldo OK
  archivo: /Users/kebox/pruebatecnica/devops-challenge/backups/reservas_20260824T152709Z.dump
  bytes:   37878
  segundos: 0
```

- Archivo: `backups/reservas_20260824T152709Z.dump`
- Duración (s): < 1 (reloj a segundos enteros)
- Tamaño (bytes): 37878

## Restore

```text
Restaurando backups/reservas_20260824T152709Z.dump en base 'reservas'...
Restauración OK en 0 segundos.
```

- Duración (s): < 1
- Conteo `Reserva` antes: 20
- Conteo `Reserva` después: 20

## Conclusión

¿Quedaron los datos recuperados? **sí**

RPO/RTO aplicables a esta corrida: con este volumen el restore es sub-segundo.
Para el contrato operativo del servicio usamos **RPO 24 h** / **RTO ≤ 30 min**
(ver `docs/BACKUP.md`), que cubre crecimientos y un dump diario automatizable.
