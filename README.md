# Yieldsoft

Yieldsoft es una aplicación web para analizar, organizar y seguir inversiones inmobiliarias en alquiler. El proyecto combina una API Laravel con una interfaz React y una base de datos MariaDB. La aplicación se ha diseñado con un criterio práctico: que los datos sean claros, que las reglas importantes estén protegidas en backend y BBDD, y que el código pueda entenderse y mantenerse por otra persona.

## Estructura del proyecto

```text
backend/   API Laravel, modelos, políticas, servicios, migraciones, auditorías y comandos.
frontend/  Aplicación React, páginas, componentes, hooks, servicios de comunicación e iconos.
deploy/    Configuración de Caddy y scripts de apoyo para producción.
docs/      Documentación técnica consolidada del proyecto.
```

## Documentación principal

La documentación se ha concentrado en pocos archivos para evitar duplicidades y notas sueltas de versiones anteriores.

| Documento | Contenido |
| --- | --- |
| `docs/00_INDICE.md` | Orden recomendado de lectura. |
| `docs/01_ARQUITECTURA_GENERAL.md` | Visión general, stack, responsabilidades y flujo de datos. |
| `docs/02_MODELO_BBDD.md` | Modelo relacional, entidades principales y reglas de integridad. |
| `docs/03_BACKEND.md` | Organización de Laravel, servicios, requests, policies y seguridad. |
| `docs/04_FRONTEND.md` | Estructura de React, componentes, hooks, servicios e interfaz. |
| `docs/05_PRUEBAS_Y_AUDITORIAS.md` | Tests automatizados, auditorías SQL y criterio de validación. |
| `docs/06_DESPLIEGUE_Y_ENTREGA.md` | Despliegue, healthchecks y entrega limpia sin datos demo. |
| `docs/07_TESTING_EJECUTABLE.md` | Runner de testing reproducible y quality gate backend. |
| `docs/08_GUIA_DEFENSA_ACADEMICA.md` | Guía para explicar decisiones técnicas, calidad y despliegue en la defensa. |


## Quality gate de entrega

Antes de dar una versión por cerrada se recomienda ejecutar:

```bash
cat VERSION.txt
bash scripts/audit-v146-frontend-syntax-notifications.sh
bash scripts/audit-v145-frontend-maintainability.sh
bash scripts/audit-v144-1-final-audit-closure.sh
bash scripts/audit-v144-final-validation-legacy-cleanup.sh
bash scripts/audit-v143-security-validation.sh
bash scripts/audit-v142-delivery-hygiene.sh
bash scripts/audit-v141-testing-files.sh
sh scripts/test-backend.sh
```

La auditoría v146 comprueba las notificaciones de tareas próximas a vencer y la limpieza frontend añadida. La auditoría v145 comprueba el quality gate frontend portable. La auditoría v144.1 comprueba el cierre final de validaciones, ausencia de compatibilidad token por cabecera heredada, Apache seguro y tests basados en cookie real. La auditoría v144 comprueba el cierre de validaciones finales, seguridad de imágenes, share links y limpieza legacy. La auditoría v143 comprueba el hardening de seguridad y validaciones. La auditoría v142 mantiene la comprobación de documentación final, guía de defensa, scripts de testing, lockfiles y metadata principal sin referencias legacy de entrega.

## Puesta en marcha en producción

Producción se levanta con Docker Compose y un fichero `.env.production` específico:

```bash
cp .env.production.example .env.production

docker compose --env-file .env.production -f docker-compose.prod.yml build

docker compose --env-file .env.production -f docker-compose.prod.yml up -d

docker compose --env-file .env.production -f docker-compose.prod.yml exec backend php artisan migrate --force
```

Los healthchecks básicos son:

```bash
curl https://app.yieldsoft.net/api/healthz/live && echo ""
curl https://app.yieldsoft.net/api/healthz/ready && echo ""
curl https://app.yieldsoft.net/api/healthz && echo ""
```

## Pruebas automatizadas

El backend tiene una suite de pruebas ejecutable en un entorno aislado con MariaDB efímera:

```bash
sh scripts/test-backend.sh
```

Ese flujo no usa la BBDD de producción. Está pensado para comprobar reglas críticas antes de entregar o modificar código.

## Entrega limpia

La aplicación puede dejarse como instalación nueva, sin datos demo y con una única cuenta administradora, mediante:

```bash
docker compose --env-file .env.production -f docker-compose.prod.yml exec backend php artisan yieldsoft:prepare-empty-delivery \
  --force \
  --admin-name="Administrador Yieldsoft" \
  --admin-username="admin" \
  --admin-email="admin@yieldsoft.net" \
  --admin-password="cambia_esta_password_segura"
```

Este comando debe ejecutarse solo cuando se quiera entregar la aplicación virgen. Durante la fase de pruebas conviene mantener datos de trabajo para revisar navegación y regresiones.


## Frontend y notificaciones v146

La versión `v146_frontend_syntax_notifications_polish` mejora la limpieza del editor de inversiones con componentes base de formulario y añade una alerta automática de campana para tareas pendientes que vencen en los próximos 2 días. La alerta de tareas vencidas se mantiene separada para evitar duplicados y conservar una lectura clara.

## Hardening v144.2

La versión `v144_2_final_audit_test_alignment` cierra la auditoría final: elimina compatibilidad residual de token por cabecera, mantiene `.htaccess` limpio y alinea los tests para comprobar autenticación y validación como responsabilidades separadas.

## Hardening v144

La versión `v144_final_validation_legacy_cleanup` mantiene el hardening de v143.3 y cierra los puntos finos restantes: seguridad específica para imágenes de inversión, caducidad por defecto en nuevos share links, validaciones de seguimientos reales, rangos económicos alineados en frontend/backend y limpieza de referencias legacy en documentación/configuración.
