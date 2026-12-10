# Aceptación final y registro de ensayos

Estado actual a 2026-12-07: V1 apta para cierre técnico. SOURCE_PROVENANCE resuelve la correspondencia histórica y VOLUME_ACCEPTANCE acredita los 200 escalados y la confirmación posterior. TECHNICAL_CLOSURE recoge el acta; STATUS y ACCEPTANCE son el estado y la matriz actuales.

## Registro histórico de ensayos del 2026-12-05

Los ensayos siguientes se publicaron en 3a9dd13 sobre la base 128efb0. Sus cifras y pendientes describen esa fecha; los dos pendientes posteriores ya se resolvieron el 2026-12-07. Se conservan sin atribuirlos al nuevo recibo ni presentarlos como cambios exclusivamente locales.

## Fuentes y destino

Todos los ensayos usan exclusivamente la organización de atención vinculada y las tres identidades operativas mínimas existentes. No se recrearon organización, actores ni cohorte. El contraste nativo previo, v1, v2, Default y los respaldos ajenos se conservan. La ventana de proyectos permanece conectada sin abrir otra sesión de navegador.

El despliegue A habilitó el fallo controlado y está conservado en .local/acceptance-final/deployment-stage-A.json, huella ea3ecae1947a5035cea0536c477598c7f4999ace67734d3a6a01a8c276ea54f4. El despliegue de esa fecha restauró la regla inactiva: .local/closing/original-deployment.json, huella 8ada611cad2f429b32a7f621960a547d678c4418659e307aa73f1f07e82cdd17, Succeeded, fuentes sin cambios, 56 pruebas Apex aprobadas en las cuatro clases exigidas. Ambos recibos corresponden al mismo destino verificado; no se atribuyen los ensayos previos a una única instalación posterior.

La regresión final del candidato aprobó 70 comprobaciones locales, sintaxis de 17 archivos Apex y 199 XML, estructura parcial de 203 XML y conversión del manifiesto. El control parcial de estructura no sustituye la compilación real. La huella operativa de ámbito 2 incluye código, metadatos, herramientas, tests y configuración; excluye solamente config/acceptance-plan.json, cuyo contenido documental tiene hash separado. Los recibos heredados se conservan sin reinterpretarlos con el nuevo ámbito. Una actualización únicamente documental de la matriz no requiere otro despliegue.

## Pausa positiva de tiempo laborable

El tipo de registro P11_Validation selecciona expresamente P11_Settings.P11_Validation y validation_v3; el tipo operativo P11_Operational mantiene la selección Active=v2. CREATE fija el tipo operativo disponible y conserva las claves de reintento anteriores. La selección por tipo también rige la reapertura, sin recalcular el ciclo anterior. Las pruebas nuevas comprueban mezcla de tipos, reintento y reapertura aislada. El tipo no puede editarse para eludir los comandos.

La versión de ensayo usa respuesta de 2 minutos y resolución de 10 minutos, con P11_Validation_v3: Europe/Madrid, siete días 00:00–23:59, sin festivos. Ese último minuto diario está cerrado; el ensayo no atraviesa medianoche. No cambia v1/v2, Default ni el calendario de los 200 casos. Es el mismo motor BusinessHours y el mismo servicio transaccional.

Tres casos ficticios se crearon juntos a las 20:35 UTC mediante la identidad agente A y marcas reales de servidor. En el caso de pausa, la primera respuesta precedió a PAUSE: consumo previo 120000 ms, pausa efectiva 20:37–20:40 UTC, exclusión 180000 ms y presupuesto restante 480000 ms. El objetivo inicial 20:45 UTC permanece; el vigente pasa a 20:48 UTC. RESOLVE terminó puntual y conservó respuesta, actor, hechos y objetivo inicial.

Los recibos pause-active, pause-resumed y pause-result, dentro de .local/acceptance-final, contienen los datos persistidos. pause-native-arithmetic.json conserva aserciones de BusinessHours.diff y addGmt sobre esas fechas persistidas: no usa un calculador alternativo ni un reloj aportado por cliente. El permiso de visibilidad temporal no concede CRUD adicional; su asignación exacta se retira al terminar. Las políticas y calendario publicados permanecen disponibles para explicar la historia.

## Fallo real y recuperación

La regla nativa P11_ControlledRecovery restringe únicamente el escalado Response del caso ficticio con clave p11_acceptance_recovery_20261205 y tipo P11_Validation. Su activación temporal en el despliegue A provocó FIELD_CUSTOM_VALIDATION_EXCEPTION durante el DML real del procesador. No hay un bypass, escritura manual de registros técnicos ni inyección privada de test.

recovery-partial-result.json y recovery-partial-native-proof.json conservan el barrido Scheduled parcial: 219 candidatos revisados, uno fallido, candidato sano con escalado en la misma ejecución y Batch Completed sin errores nativos. Los campos protegidos de ambos casos permanecieron iguales. La incidencia identifica un fallo de candidato; no demuestra interrupción del Batch ni falta de capacidad. El grafo productor se archivó antes de detener únicamente las franjas de atención para restaurar la regla mediante el manifiesto principal.

La recuperación observada consta en recovery-result.json y recovery-recovered-native-proof.json: el barrido Scheduled de las 20:55 UTC terminó Succeeded, 219 candidatos y 22/22 lotes, cero fallos y cero errores Batch. Produjo tres hechos: respuesta y resolución del recuperado y resolución del sano; la respuesta sana original procede del barrido parcial de las 20:40 UTC y permanece idéntica. Hubo otra incidencia real a las 20:45 UTC: Recovered.Previous enlaza esa incidencia más reciente del mismo candidato, sin atribuir el enlace a la primera. Cada compromiso conserva un único escalado.

final-verification.json comprueba en vivo la regla inactiva, la asignación temporal retirada, las cuatro TraceFlags finalizadas, los tres casos de ensayo y el caso de carreras cerrados mediante comandos. Las dos respuestas y resoluciones tardías conservan sus resultados e incumplimientos. Los tres actores mantienen perfil mínimo, roles, cuatro colas y permisos propios; siguen usadas cuatro de cinco licencias. Las doce franjas están instaladas y el barrido posterior al despliegue acredita continuidad. No se repiten ni eliminan hechos para limpiar el ensayo.

## Concurrencia nativa

concurrency-native-result.json separa resultado correcto y solapamiento observado. Las seis familias cumplen ambos: TAKE (~384 ms), RESPOND (~161 ms), PAUSE/RESOLVE (~263 ms), dos REOPEN (~192 ms), procesador/PAUSE (~161–209 ms) y procesador/RESOLVE (~23 ms). En las carreras con procesador, ocho reintentos de la misma clave conservan una sola actuación compatible; se comprueban versiones, ciclos cerrados, primera respuesta y unicidad.

Se conservaron 136 logs nativos completos, aproximadamente 28 MB, en .local/acceptance-final/logs, con hash de cada cuerpo. El índice vincula ApexLog, actor, zona, RequestIdentifier, duración y fechas. Las solicitudes conservan su identificador nativo, clave y contexto de despliegue. El análisis correlaciona caso, ciclo, operación y ejecución del procesador.

La medida usa los tramos nativos P11CaseService.execute y P11DeadlineProcessor.detect: EXECUTION_STARTED/FINISHED, hora del usuario y contador de nanosegundos. Exige cuerpos completos y una intersección conservadora descontando un milisegundo por borde; rechaza truncamiento y tiempos incompatibles. Los intervalos de cliente no son su evidencia. No mide el instante exacto de adquisición del bloqueo. No se introdujeron esperas artificiales en servidor. Formato de referencia: [Debug Log Details](https://developer.salesforce.com/docs/platform/apex-dev/references/apex-dev/apex-debugging-system-log-console.html). Las trazas propias temporales se finalizaron conservando las ajenas.

## Cohorte, productores y confirmación

baseline.json y final-verification.json contrastan la cohorte existente de 200 contra sus campos persistidos. El objetivo real de respuesta continúa en 2026-12-07 09:00 UTC, lunes 7 a las 10:00 Europe/Madrid. El primer minuto tardío es 10:01 Madrid. A fecha de esta revisión todavía no ha llegado; cero escalados de esa cohorte no acredita su producción.

Los productores Scheduled de los dos casos breves no sustituyen los productores pendientes de esos 200 casos. Tras el vencimiento, esperar un Batch programado productor completo y otro barrido programado posterior de confirmación, sin modificar fechas. Ejecutar desde la raíz del repositorio:

~~~powershell
npm run sf:verify
npm run sf:processor -- status
npm run sf:processor -- capture-volume
~~~

La captura recupera todas las referencias Run__c de los 200 hechos y contrasta sus Batch, ScheduledApex y CronTrigger reales, clase, propietario, fechas, errores, lotes y campos originales. producingRuns y confirmation tienen funciones distintas; el último barrido correcto no sustituye al productor. No volver a ejecutar prepare-volume.

## Herramientas de observación

scripts/acceptance-runtime.cjs utiliza exclusivamente el vínculo privado del entorno. Los planes conservados impiden recrear ensayos terminados. El orden realizado fue trial-prepare, traces-on, trial-pause, races, recovery-partial, trial-resume, traces-capture, analyze-traces y traces-off; los comandos de pausa se ejecutan solamente después de sus minutos reales. El reloj local sirve únicamente para programar la llamada; la autoridad de los resultados es el servidor.

Para finalizar un ensayo existente: recovery-recovered, recovery-finish y trial-restore-permission. El cambio de activación de la regla exige manifiesto principal y regresión; el ejecutor no permite un bypass operativo ni cambia el calendario. No reactivar una regla restaurada para repetir evidencias ya completas. Conservar los recibos anteriores y no reproducir este procedimiento contra otro proyecto.

## Conclusión

La matriz estructurada y ACCEPTANCE distinguen comprobaciones reales, correcciones, limitaciones y observación pendiente. La pausa laborable positiva, el fallo de candidato y las carreras tienen evidencias operativas independientes de los tests deterministas. La aceptación global sigue abierta hasta observar y confirmar los 200 escalados autónomos después de su objetivo real.
