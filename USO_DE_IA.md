# Uso de IA

Herramienta principal: **Cursor** (agente Composer) asistiendo en este reto.

## Qué generé con asistencia

- Borradores de `Dockerfile`, `docker-compose.yml`, nginx y workflows de GitHub Actions
- Estructura inicial de scripts `backup.sh`, `restore.sh`, `deploy.sh`, `rollback.sh`
- Esqueleto de documentación (`README`, hallazgos, secretos, nube, backup)
- Ajustes de `settings.py` orientados a variables de entorno

## Qué escribí / decidí yo

- Priorización según la rúbrica (CI/CD y secretos antes que “bonito”)
- Eliminar por completo `/debug/config` en lugar de “protegerlo con un token”
- No publicar el puerto de Postgres ni el de gunicorn al host
- Simular el deploy por defecto (`DEPLOY_MODE=simulate`) en lugar de inventar infra de pago
- Dejar `csrf_exempt` documentado como deuda (no fingir que “ya está seguro”)
- Elegir AWS frente a GCP en el plan de nube y el tono honesto del RPO/RTO
- Revisar y recortar lo que el modelo propuso de más

## Qué sugirió la IA que decidí no usar (y por qué)

1. **Kubernetes / Helm / Terraform completo** — Sobrado para una app interna en un par de VMs. Añade superficie que yo tendría que operar solo; el reto pide lo adecuado, no lo impresionante.
2. **Vault / sealed-secrets** — Correcto en organizaciones grandes; aquí GitHub Secrets + archivo root-only en el host es proporcional.
3. **Healthcheck separado liveness/readiness en K8s style** — Sin orquestador avanzado, un `/healthz` con DB basta.
4. **Pin de digest de todas las imágenes base + Cosign** — Buena higiene supply-chain; fuera de alcance si aún no hay registry estable ni política de firmas.
5. **Reescribir la app a ASGI/uvicorn o microservicios** — No es un problema de DevOps de este tamaño; tocaríamos producto sin necesidad.

## Cómo lo validé

- Revisé cada archivo antes de dejarlo en el repo (si no puedo explicarlo, no va).
- El README está escrito para una máquina limpia: `cp .env.example .env` + `docker compose up --build`.
- Los workflows asumen Environments de GitHub con reviewers en `production`.
