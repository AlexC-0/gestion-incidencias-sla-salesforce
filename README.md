# P11 · Gestión de incidencias y compromisos de atención

Gestión de casos ficticios en Salesforce: creación, clasificación, encolado, toma, primera respuesta y ciclo de resolución con pausas, reanudaciones, reaperturas y cambio autorizado de prioridad, detección de vencimientos, escalado interno y supervisión.

**Estado a 2026-12-05:** entregas 1–3 publicadas hasta b5fcec7; siguen pendientes de aceptación en Salesforce. La entrega 4 corrige procedencia de evidencias y prepara la regresión integral con 53 comprobaciones locales. Sus cambios permanecen locales. Compilación semántica, ejecución y aceptación en Salesforce pendientes por falta de un destino P11 propio. La arquitectura continúa provisional en los aspectos nativos sin contrastar. La V1 no está cerrada.

## Recorrido implementado

- Case, cuatro colas, listas operativas y Flows de pantalla colocados en la aplicación Lightning.
- Autorización en servidor, acceso a registros y campos, bloqueo Case → ciclo, versión observada e idempotencia.
- Primera respuesta única y simulada, sin comunicaciones reales.
- Ciclos persistentes de resolución con política, calendario, objetivos, actores, fechas y resultados históricos.
- Pausas posteriores a la respuesta, justificadas y anteriores al incumplimiento; reanudación que conserva consumo y excluye solo tiempo laborable.
- Resolución puntual o tardía y reapertura por responsable con un ciclo nuevo. Primera respuesta y ciclos anteriores permanecen inmutables.
- Reasignación sin recálculo y cambio de prioridad que afecta al siguiente ciclo.
- Escalados inmutables y únicos por compromiso, con política, calendario y marcas de incumplimiento, detección y escalado.
- Barrido por lotes, doce franjas horarias separadas cinco minutos, reintentos y registro de fallos y recuperación.
- Listas y Flow de supervisión paginada, salud del procesamiento y separación entre ejecución manual y programada.

BusinessHours sigue siendo el único calculador candidato. No hay otro motor de plazos ni programación por caso. La evaluación nativa sigue pendiente y no se presenta esa ausencia de prueba como una limitación demostrada de Salesforce.

## Verificación local

~~~powershell
npm ci
npm test
npm run verify
npm run verify:metadata
npm run convert
npm run acceptance -- local
npm run acceptance -- report
~~~

Las pruebas locales analizan contratos, protecciones, configuración y sintaxis. Las pruebas Apex preparadas no se ejecutan localmente y no acreditan todavía el comportamiento de BusinessHours en P11.

## Documentación

- [Matriz integral y procedimientos de aceptación](docs/ACCEPTANCE.md).
- [Alcance y aceptación por entrega](docs/SCOPE.md).
- [Ciclo de resolución y contrato](docs/RESOLUTION.md).
- [Vencimientos, programación, recuperación y pruebas](docs/DEADLINES.md).
- [Contrato API](docs/API.md).
- [Arquitectura provisional](docs/ARCHITECTURE.md).
- [Instalación](docs/INSTALLATION.md).
- [Recursos existentes](docs/DEV_HUB.md) y [decisión concreta y respaldo delimitado](docs/CAPACITY_DECISION.md).
- [Estado separado de las tres entregas](docs/STATUS.md).
- [Evidencia fechada](docs/EVIDENCE.md).

El servicio principal está en [P11CaseService](force-app/main/default/classes/P11CaseService.cls), la prueba del ciclo en [P11ResolutionTest](force-app/main/default/classes/P11ResolutionTest.cls) y el despliegue se limita a [manifest/package.xml](manifest/package.xml). .local conserva vínculos y evidencias privadas fuera de Git. Se mantiene la cuenta Developer existente; no se requieren nuevas cuentas ni servicios de pago.
