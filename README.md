# P11 · Gestión de incidencias y compromisos de atención

Gestión de casos ficticios en Salesforce: creación, clasificación, encolado, toma, primera respuesta y ciclo de resolución con pausas, reanudaciones, reaperturas y cambio autorizado de prioridad, detección de vencimientos, escalado interno y supervisión.

**Estado a 2026-12-07:** V1 apta para cierre técnico. Se resolvió la correspondencia de fuentes y se comprobaron los 200 escalados autónomos con confirmación programada posterior. El candidato conserva 81 comprobaciones locales y 56 pruebas Apex aprobadas, manifiesto Succeeded y doce franjas reinstaladas con continuidad observada. La base está publicada en 3a9dd13; solo la corrección y consolidación posteriores permanecen sin staging, commit ni push. Véanse [acta técnica](docs/TECHNICAL_CLOSURE.md), [matriz](docs/ACCEPTANCE.md) y [correspondencia de fuentes](docs/SOURCE_PROVENANCE.md).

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

BusinessHours es la fuente única de objetivos operativos. Los hitos nativos se limitan a casos ficticios del ensayo previo; no hay dos motores por compromiso ni programación por caso. [NATIVE_EVALUATION.md](docs/NATIVE_EVALUATION.md) explica los soportes observados y la diferencia de precisión, sin atribuir limitaciones generales a Salesforce.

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

Las pruebas locales analizan contratos, protecciones, configuración y sintaxis. Las pruebas Apex se ejecutaron en Salesforce P11; su recibo y la aceptación del recorrido operativo se registran por separado en STATUS. La regresión local no sustituye esa ejecución.

## Documentación

- [Matriz integral y procedimientos de aceptación](docs/ACCEPTANCE.md).
- [Alcance y aceptación por entrega](docs/SCOPE.md).
- [Ciclo de resolución y contrato](docs/RESOLUTION.md).
- [Vencimientos, programación, recuperación y pruebas](docs/DEADLINES.md).
- [Contrato API](docs/API.md).
- [Arquitectura y contraste nativo](docs/ARCHITECTURE.md).
- [Instalación](docs/INSTALLATION.md).
- [Recursos existentes](docs/DEV_HUB.md) y [decisión concreta y respaldo delimitado](docs/CAPACITY_DECISION.md).
- [Estado separado de las entregas](docs/STATUS.md).
- [Evidencia fechada](docs/EVIDENCE.md).

El servicio principal está en [P11CaseService](force-app/main/default/classes/P11CaseService.cls), la prueba del ciclo en [P11ResolutionTest](force-app/main/default/classes/P11ResolutionTest.cls) y el despliegue se limita a [manifest/package.xml](manifest/package.xml). .local conserva vínculos y evidencias privadas fuera de Git. Se mantiene la cuenta Developer existente; no se requieren nuevas cuentas ni servicios de pago.
