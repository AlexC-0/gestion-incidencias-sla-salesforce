# P11 · Gestión de incidencias y compromisos de atención

Primera entrega de un recorrido Salesforce con casos ficticios: crear, clasificar, encolar, tomar, consultar objetivos y registrar una primera respuesta simulada con evidencia histórica.

**Estado a 2026-12-05:** implementación local preparada. No existe una organización P11 vinculada ni un despliegue verificado. El Dev Hub inspeccionado tiene las tres plazas de scratch org ocupadas. La entrega funcional en Salesforce y la V1 permanecen abiertas.

## Componentes

- Case, cuatro colas, listas, dos Flows de pantalla y una aplicación Lightning con navegación propia.
- Servicio Apex con permisos funcionales, acceso al registro y campos, bloqueo, versión observada y claves persistentes.
- Primera respuesta única y evidencia inmutable en la misma transacción; sin envío de mensajes.
- Política v1 de tres prioridades, Business Hours de Madrid y dos festivos ficticios.
- Instantáneas de política y calendario y objetivos persistidos por caso.
- Preparación de entorno, actores, demostración API y solicitudes paralelas con destinos explícitos.

Las correcciones actuales incluyen permisos explícitos de campos estándar, verificación de identidad real de sesión, validación de calendario publicado y confirmación de estado final de despliegue. Pasan 26 pruebas locales; todavía no acreditan permisos ni ejecución Apex en Salesforce.

El calculador operativo candidato es BusinessHours. La prueba separada de Entitlements y Milestones debe ejecutarse antes de confirmar la arquitectura; no se ha comprobado su disponibilidad en P11.

## Verificación local

Requisitos: Node.js 24 y Salesforce CLI. Las versiones exactas de dependencias de desarrollo están en package-lock.json.

~~~powershell
npm ci
npm test
npm run verify
npm run convert
~~~

Las pruebas locales comprueban herramientas, contratos de configuración y sintaxis. No ejecutan Apex ni simulan la validación del calendario Salesforce.

## Documentación

- [Alcance y aceptación](docs/SCOPE.md).
- [Decisión técnica y capacidades pendientes](docs/ARCHITECTURE.md).
- [Instalación y datos ficticios](docs/INSTALLATION.md).
- [Alta de un Dev Hub independiente cuando no hay cuota](docs/DEV_HUB.md).
- [Resultados, limitaciones y siguiente entrega](docs/STATUS.md).
- [Comprobaciones y demostración](docs/EVIDENCE.md).
- [Contrato API](docs/API.md).

El código principal está en [P11CaseService](force-app/main/default/classes/P11CaseService.cls), los Flows en force-app/main/default/flows y el contenido desplegable en [manifest/package.xml](manifest/package.xml). Las evidencias privadas y la vinculación del entorno se conservan exclusivamente en .local, excluido de Git. El repositorio tiene remoto origin y el commit base 8b21b26 publicado. Las correcciones actuales permanecen locales, sin staging, commits ni push.
