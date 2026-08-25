# Plan de migración a la nube

## Proveedor elegido: **AWS**

Cuenta con bastante documentación y ejemplos de arquitecturas con “contenedor + Postgres"

## Servicios AWS

- Se puede habilita entorno multicuenta de AWS y cuentas especializadas: networking, seguridad, workloads, etc, según el roadmap del cliente.
- Contenedor app, ECS Fargate detrás de Application Load Balancer o AWS EKS. 
- También se sugiere EC2 como fase 1, lift and shift Imágenes, 
- ECR (simplifica IAM en AWS) 
- Base de datos, RDS PostgreSQL 15, 
- Multi-AZ Secretos, Secrets Manager 
- Objetos / media, S3 
- DNS / TLS, Route 53 + ACM en el ALB
- Respaldos DB, Snapshots automáticos RDS 
- CI/CD, GitHub Actions     |

## Migración (usar IAC) - Sólo prueba de dominio (en horas de menor tráfico)

1. Cuenta AWS, VPC, subnets públicas/privadas, security groups mínimos.
2. RDS en privado; restaurar dump desde el VPS actual; preparar scripts para validar conteos, esta bd luego se descarta.
3. Hacer push de imagen a ECR; levantar ECS en staging con secretos reales. No se aceptan push de código hasta la migración final.
4. Habilitar ALB y apuntar a un ingress de prueba (página en manteniento)
5. Cambiar DNS, el dominio debe apuntar al ALB y mostrar la página de prueba temporalmente y luego se hace rollback, con eso se valida el conocimiento de cambio de dominio.

## Migración (usar IAC) - Prueba de BD, mismo día u otro

1. Pasos previos menos el 4 y 5.
2. Pruebas funcionales con la bd actual usando como url la url del balanceador.
3. App en AWS lee/escribe RDS.

## Migración (usar IAC) - Final, mismo día u otro

1. Colocar VPS en solo lectura.
2. Apuntar ALB a ingress final.
3. Cambio final de DNS.
4. Monitorear 48 h; apagar VPS.

## Corte de DNS

1. Bajar TTL a 60s con 24–48 h de anticipación.
2. Cambiar registro al ALB.
3. Verificar `/healthz` y flujos críticos.
4. Mantener VPS listo 24–48 h.

## Costo mensual grueso (orden de magnitud, us-east-1)

RDS Postgres db.t4g.small Multi-AZ, $60–90  
ECS Fargate 0.5 vCPU / 1 GB × 2 tasks, $30–40  
ALB, $20  
NAT Gateway (si privado), $35 + tráfico  
S3 / Secrets / Route53, $5–15  
**Total aproximado**, **$150–200 / mes** 