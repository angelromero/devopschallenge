# Hallazgos del repositorio base

1   `SECRET_KEY` hardcodeada en `settings.py`, ahora exige variable de entorno  
2   `DEBUG = True` fijo, `DEBUG` desde env; default `false`  
3   `ALLOWED_HOSTS = ["*"]`, lista desde env  
4   Endpoint `/debug/config` filtraba todo `os.environ`,eliminado de URLs y views  
5   Compose usaba `python:3.12` + `runserver` + bind-mount, Dockerfile prod + gunicorn  
6   Sin reverse proxy, nginx en compose (puerto 8080)  
7   Puerto 5432 publicado al host, DB solo en red interna  
8   Password `postgres/postgres` en compose  `.env` + `.env.example`  
9   `Django` sin versión en `requirements.txt`   
10   Logs solo a archivo , se agregó logs vía stdout  
11   `healthz` no chequeaba la bd  
12   Upload con `@csrf_exempt` y sin auth                   no resolví del todo**: documentado; requiere diseño de auth de producto 
13   `seed.py` genera 1.000.000 de reservas                 el script; añadí `seed_demo.py` para demos rápidas  
14   Deploy manual (`git pull`) sin pipeline                GitHub Actions CI/CD + rollback  
15   README sin guía de secretos / ambientes                README + docs                                                         

## Priorización

Primero cerré fugas que pueden filtrar secretos o dejar la app abierta
(`SECRET_KEY`, debug endpoint, `DEBUG`/`ALLOWED_HOSTS`). Después empaquetado
y compose (lo que más pesa en “¿corre en máquina limpia?”). Luego pipeline
y backup. Auth de la API quedó fuera: es un cambio de producto, no solo DevOps.