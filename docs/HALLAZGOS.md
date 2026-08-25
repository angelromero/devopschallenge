# Hallazgos

1 `SECRET_KEY` hardcodeada en `settings.py`, ahora exige variable de entorno  
2 `DEBUG = True` fijo, `DEBUG` desde env; default `false`  
3 `ALLOWED_HOSTS = ["*"]`, lista desde env  
4 Endpoint `/debug/config` filtraba todo `os.environ`,eliminado de URLs y views  
5 Compose usaba `python:3.12` + `runserver` + bind-mount, Dockerfile prod + gunicorn  
6 Sin reverse proxy, nginx en compose (puerto 8080)  
7 Puerto 5432 publicado al host, DB solo en red interna  
8 Password `postgres/postgres` en compose  `.env` + `.env.example`  
9 `Django` sin versión en `requirements.txt`   
10 Logs solo a archivo , se agregó logs vía stdout  
11 `healthz` no chequeaba la bd  

## Priorización

Primero corregí secretos expuestos
(`SECRET_KEY`, debug endpoint, `DEBUG`/`ALLOWED_HOSTS`). Después empaquetado
y compose (lo que más pesa en “¿corre en máquina limpia?”). Luego pipeline

## No corregí:

- Endpoint como adjuntos no está asegurado (sin autorización), cualquiera los pueden invocar

