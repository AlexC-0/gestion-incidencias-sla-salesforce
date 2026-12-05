# Estado de las entregas

Fecha: 2026-12-05, Europe/Madrid. main local y main remoto contrastados en lectura: 7a905c298ae3d699f84c3e129a59be27bbc0d02a, correspondiente a los ciclos de la entrega 2. La entrega 3 permanece en el árbol de trabajo, sin staging, commit ni push. La V1 sigue abierta.

## Estados separados

| Área | Implementado | Comprobado localmente | Comprobado en Salesforce | Aceptación |
| --- | --- | --- | --- | --- |
| Entrega 1 | Candidato de creación, clasificación, toma y primera respuesta | Contratos, configuración, sintaxis y conversión | Sin destino P11; no compilado ni ejecutado | Pendiente |
| Entrega 2 | Ciclos, resolución, pausas, reanudación, reapertura, prioridad e interfaz Flow | Contratos, protección declarada, sintaxis y conversión | Pruebas Apex preparadas, sin ejecución P11 | Pendiente |
| Entrega 3 | Detector, escalados únicos, lotes, programación, recuperación y supervisión | 39 comprobaciones, gramática Apex, XML, estructura parcial y conversión | Apex, API, carreras, interfaz y scheduler autónomo pendientes | Pendiente |
| Recursos | Se mantiene la cuenta y Dev Hub existentes | No existe .local/environment.json | No se ha repetido inventario de capacidad en esta entrega | Ningún entorno anterior modificado |

## Implementación de la entrega 3

Primera respuesta original y resolución por ciclo se revisan de manera independiente. Se usa el objetivo vigente de cada ciclo, se excluyen pausas del vencimiento por tiempo y se detectan actuaciones tardías ya registradas y ciclos antiguos. El escalado es un hecho inmutable separado con identidad única persistente y marcas de objetivo, incumplimiento, detección y escalado. Conserva las versiones, política, calendario y contexto observados, sin modificar propietario, prioridad ni ciclos históricos.

El procesamiento usa QueryLocator sin límite global y lotes de 10; relee bajo Case → ciclo, aísla fallos por candidato y reintenta en el siguiente barrido. Conserva incidencias y recuperaciones, estado de ejecución y errores asíncronos. La programación candidata son doce franjas horarias separadas cinco minutos, con IDs propios registrados e instalación idempotente. El coste del barrido de todo el historial y la cadencia efectiva requieren medición real.

La aplicación incorpora listas y un Flow de supervisión paginada, con contexto operativo y lectura de salud restringida al responsable. Los permisos técnicos se separan de los de atención. El origen Manual o Scheduled impide atribuir funcionamiento autónomo a una llamada directa.

## Comprobaciones ejecutadas

npm test: 39 aprobadas, 0 fallidas. npm run verify: 17 archivos Apex y 183 XML analizados. npm run verify:metadata: 187 XML contrastados con el esquema parcial disponible. npm run convert: manifiesto convertido en una carpeta privada nueva, sin despliegue. Las cantidades describen el candidato local; no son resultados de compilación semántica ni ejecución Apex.

La invocación de estado técnico sin vínculo P11 se rechaza antes de consultar o mutar Salesforce. P11DeadlineTest prepara 16 escenarios; el contrato local de evidencias rechaza origen manual, ejecución incompleta, errores, falta de escalados, duplicados, cambios operativos y frontera temporal incoherente. No se ha ejecutado el ensayo de volumen.

## Recursos y bloqueos

No existe un destino P11 vinculado. El inventario de capacidad realizado durante la entrega 2 se conserva como evidencia histórica: tres scratch orgs activas de tres y licencias limitadas en las organizaciones existentes. No hay motivo nuevo para repetirlo en esta fase y no se presenta como consulta renovada. No se ha ejecutado la propuesta sobre p10-dev, ni se ha reutilizado el Playground. No se solicitan cuentas, Dev Hubs o servicios de pago.

La ausencia de destino mantiene pendientes compilación, instalación del manifiesto, evaluación nativa completa, despliegue y pruebas Apex, publicación incremental v2, calendario y asociaciones reales de festivos, permisos efectivos, API, carreras, recorrido de pantalla, volumen entre lotes y demostración autónoma del scheduler. La arquitectura continúa provisional en los puntos sin contrastar. No se acepta una funcionalidad por sintaxis o conversión local.

## Próximo paso

Cuando exista capacidad confirmada en el Dev Hub existente, preparar o verificar exclusivamente un destino propio P11 conforme a INSTALLATION. Ejecutar el contraste nativo y decidir la arquitectura antes del despliegue; después validar las tres entregas, actores con licencias reales, calendario versionado, continuidad y programación observada. El desarrollo local puede continuar mientras la aceptación de entregas anteriores permanece abierta. [DEADLINES.md](DEADLINES.md) contiene los procedimientos reproducibles y sus límites.
