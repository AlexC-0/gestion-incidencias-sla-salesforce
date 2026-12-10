# Vencimientos, escalado y supervisión

Estado: detección de vencimientos y supervisión compiladas y probada en el entorno vinculado; volumen autónomo y confirmación posterior comprobados el 2026-12-07. La aceptación integral corrige la captura de procedencias. Se conserva el modelo y los avances de las alta y resolución.

## Identidad y tiempo

P11_Escalation__c es un hecho independiente e inmutable. Key__c es texto único y external ID: `CaseId:Response` para la primera respuesta original y `CaseId:CycleId:Resolution` para cada resolución. El primer ciclo permite revisar la respuesta original aunque existan reaperturas. Consultar antes de insertar evita trabajo repetido; la restricción persistente y el bloqueo del padre refuerzan la unicidad.

La respuesta usa Case.P11_ResponseDue__c. Cada resolución usa exclusivamente P11_ResolutionCycle__c.Due__c, actualizado al reanudar. El objetivo inicial del caso no gobierna ciclos posteriores. Se detectan ausencia tras el objetivo, respuesta efectiva tardía ya registrada, resolución activa vencida y ciclos resueltos tarde, incluidos ciclos anteriores al actual. Un ciclo pausado no vence por el mero paso del tiempo.

La fecha efectiva se trunca al minuto mediante epoch. Cumplir en el objetivo, incluidos sus 59 segundos siguientes, es puntual. El primer instante efectivo de incumplimiento es el comienzo del minuto posterior al que contiene el objetivo. La comparación del detector es efectiva > objetivo. Las fórmulas de listas comparan NOW con objetivo + un minuto, sobre objetivos de precisión de minuto; únicamente muestran el resultado de comparar un objetivo existente, sin calcular otro plazo.

El escalado conserva objetivo contractual, BreachEffective, detección original y efectiva y escalado original y efectivo. Las marcas originales proceden del reloj de servidor; CreatedDate conserva además la auditoría de plataforma. El escalado original se toma inmediatamente antes de insertar el hecho en la misma transacción, sin envío externo. ActionOriginal y ActionEffective contienen la actuación tardía si ya existía al detectar. Outcome distingue Missing y LateAction como observaciones históricas; una actuación posterior no reescribe esa observación.

Se conservan política y calendario completos, versión de política, versiones observadas de caso y ciclo, prioridad y propietario al detectar, estado y número de ciclo. La consulta muestra también propietario y prioridad actuales. El actor técnico queda identificado en el contexto. Una detección posterior de un ciclo cerrado crea este hecho separado: nunca actualiza su resolución, fecha, resultado, política o calendario.

## Procesamiento y transacción

P11DeadlineBatch selecciona todos los ciclos de atención mediante QueryLocator, sin LIMIT global, ordenados por caso e Id. Este recorrido completo incluye históricos, pausas, registros ya escalados y candidatos que antes fallaron y ahora requieren confirmar recuperación. Evita perder candidatos por un cursor temporal, por un objetivo que cambió al reanudar o por un filtro que excluyera un registro recuperado. Su coste crece con el historial; medir selectividad, duración y consumo real antes de aceptar volumen. No existe política de archivo que elimine hechos.

El scope de producción es 10. Cada candidato se vuelve a leer, bloqueando primero Case y después el ciclo. Se revalidan pertenencia, versión existente, estado, marcas y objetivo dentro de la transacción. Los campos seleccionados por el locator no se usan como autoridad para decidir. Un candidato pausado o atendido antes de adquirir los bloqueos se clasifica por el estado revalidado.

El detector no modifica Case ni el ciclo: registra observaciones sobre versiones concretas de ese agregado. Por eso no incrementa sus versiones operativas ni invalida una pantalla solo por añadir un escalado. El hecho, sus instantáneas y las versiones observadas se confirman juntos bajo los bloqueos. Cada escritura técnica se compara con una fila exacta autorizada en memoria; los triggers rechazan inserciones fabricadas, modificaciones y borrados directos. Las ejecuciones y el registro técnico admiten solo sus actualizaciones exactas autorizadas.

Un savepoint por candidato permite revertir hechos parciales y continuar con los siguientes. Se liberan los savepoints. Bloqueos, colisiones únicas y fallos transitorios de prueba se distinguen de configuración incoherente. P11_ProcessingAttempt__c conserva intentos fallidos y recuperaciones como hechos inmutables: clave ejecución/ciclo para fallo y clave del fallo previo para recuperación. El intento recuperado referencia el fallo anterior; no lo sustituye. Si tampoco se puede guardar el detalle, la ejecución conserva los candidatos afectados y queda parcial.

El siguiente barrido reintenta los candidatos; no hay cadena automática indefinida ni espera activa. Los errores de configuración requieren corregir su causa mediante el procedimiento técnico apropiado. Los fallos no capturables de una transacción se observan también en AsyncApexJob.NumberOfErrors. finish marca Partial si hubo errores; no los convierte en éxito. Una ejecución terminal sin cierre confirmado se marca Failed en el siguiente lanzamiento. Si no puede finalizar el trabajo, la salud muestra su estado asíncrono y la ausencia de finalización correcta. Una ejecución activa impide encolar otra bajo el bloqueo del registro P11_Processor__c. La indisponibilidad de plazas Batch produce Deferred y reintento en otra franja.

## Programación y permisos

La gramática documentada de Scheduled Apex no permite incrementos en minutos y cada trabajo admite una ejecución por hora. La implementación instala doce trabajos horarios, en minutos 00, 05, 10, ..., 55: `0 M * * * ?`. Son franjas de conjunto, sin trabajos por caso. El objetivo agregado es cinco minutos, sujeto a cola, carga y disponibilidad; no es una garantía de puntualidad. Los horarios usan la zona de la cuenta técnica y la continuidad en cambios estacionales requiere demostración real.

El límite documentado es 100 trabajos programados. Se comprueba antes de instalar las franjas que faltan. El script conserva también REST limits, incluida la cuota asíncrona compartida. Doce franjas generan 288 oportunidades de lanzamiento al día; cada barrido añade transacciones de Batch según el número de ciclos y su scope. No se presupone que una cuota mínima disponible garantice toda la jornada. Las observaciones de continuidad y consumo se limitan a los ensayos históricos documentados en STATUS.

P11_Process delimita la ejecución técnica y no concede atención ni edición general. Instalar, detener o solicitar un barrido manual exige además P11_Configure. scripts/processor.cjs verifica en vivo la organización, procedencia y cuenta técnica antes de asignar esos dos permisos de atención a la identidad técnica ya vinculada; no crea usuarios. Las licencias de actores siguen comprobándose antes de preparar agentes y responsable. No se presenta la sesión técnica como prueba de permisos mínimos.

El procesador usa sin sharing un ámbito técnico explícito: exclusivamente ciclos cuyo padre tiene versión operativa del servicio. La detección vuelve a comprobar ese vínculo. Es una lectura de sistema deliberada y autorizada por P11_Process y por la cuenta propietaria del registro técnico; no una API de edición general. Las entradas Batch comprueban contexto Batch, trabajo real, clase, creador y ejecución activa. La entrada Scheduled exige contexto Scheduled y un trigger registrado. El barrido manual usa el reloj del servidor y no acepta fechas ni hechos aportados. El reloj y los fallos inyectables de prueba son privados.

Los nombres `P11_ESCALATION_MM` se vinculan a los IDs devueltos por System.schedule, cuenta técnica y expresión exacta en Jobs__c. Un nombre coincidente sin ese vínculo produce conflicto. Repetir install conserva los mismos trabajos válidos. stop actúa sobre las franjas registradas y revalidadas; un barrido ya en curso puede terminar. No modifica trabajos ajenos. El instalador revierte sus cambios ante un fallo. No reasigna alias ni valores globales.

Origen Manual y Scheduled y TriggerId quedan separados en cada ejecución. Un test de scheduler, una petición manual o el simple encolado de un batch no acreditan funcionamiento autónomo real.

Fuentes: [Apex Scheduler](https://developer.salesforce.com/docs/platform/apex-dev/references/apex-dev/apex-scheduler.html), [Batch Apex](https://developer.salesforce.com/docs/platform/apex-dev/references/apex-dev/apex-batch-interface.html), [CronTrigger](https://developer.salesforce.com/docs/platform/field-reference/references/field-reference/salesforce-field-reference-crontrigger.html). Son límites documentados, pendientes de contraste en el destino.

## Supervisión

La aplicación incorpora listas de ciclos activos, pausados y con objetivo superado, primera respuesta superada, escalados y ejecuciones. La pestaña Supervisión ejecuta un Flow de lectura con páginas de 25 registros y cursor devuelto por servidor. Incluye primera respuesta pendiente, activos, pausas, incumplimientos, escalados y, para responsable, salud, ejecuciones e incidencias. Las páginas sucesivas se leen en transacciones separadas y no constituyen una instantánea global congelada.

P11Supervision usa sharing, USER_MODE y el ámbito de propietario propio o cola de atención de pertenencia directa para agentes. El responsable consulta el equipo con sus permisos de lectura. Las listas nativas respetan sharing y CRUD/FLS. Los campos de evidencia son solo lectura. Las vistas presentan caso, propietario, prioridad actual, política aplicada, ciclo, estado y objetivo; el escalado añade detección y escalado originales y efectivos. El Flow expresa las fechas en UTC y las listas nativas usan la presentación de Salesforce. Ejecuciones e incidencias se muestran con textos operativos, sin exponer la serialización interna. Objetivo superado no significa que exista un escalado registrado. La vista de salud lee registros técnicos mediante una fachada limitada al responsable, sin devolver autoridad de escritura ni sesiones. Nunca ejecutado, detenido, incompleto, antiguo, diferido y fallido se muestran expresamente. Un barrido correcto solo acredita su propia revisión, no ausencia de cambios posteriores.

## Procedimiento de validación pendiente

Tras verificar el destino propio, evaluación nativa, arquitectura, despliegue y licencias según INSTALLATION:

~~~powershell
npm run sf:processor -- install
npm run sf:processor -- install
npm run sf:processor -- status
npm run sf:processor -- run
~~~

Comparar las doce identidades y expresiones entre instalaciones, conservar límites, comprobar rechazo de agente/responsable sin permiso técnico y registrar que run es una solicitud manual. Revisar AsyncApexJob hasta terminación mediante capturas sucesivas, sin sondeo indefinido. No usar fechas operativas artificiales.

Para volumen y continuidad reales:

~~~powershell
npm run sf:processor -- prepare-volume
npm run sf:processor -- capture-volume
~~~

prepare-volume crea 200 casos ficticios High con el agente vinculado, en una operación allOrNone. Conserva claves e intento privado para recuperar una respuesta perdida sin duplicar la cohorte. capture-volume debe ejecutarse después del objetivo real de respuesta, del minuto inclusivo y de un barrido autónomo completo. Antes de ese momento rechaza la aceptación y conserva la captura. Exige 200 escalados únicos, objetivos y fechas coherentes, propietario/prioridad/versión operativa conservados, al menos veinte lotes de confirmación completos y ningún error. Cada hecho se vincula a su Run__c real y a trabajos Batch y ScheduledApex y CronTrigger nativos compatibles, de la misma organización y cuenta verificadas. Recupera todas las referencias y páginas, no las últimas veinte ejecuciones. producingRuns informa productores y confirmation el barrido de confirmación: una repetición puede producir cero escalados sin atribuirse los anteriores. Ejecuciones manuales, fallidas, desconocidas o fechas fuera de intervalo rechazan la demostración. Los artefactos heredados sin procedencia v2 no acreditan autonomía. Esta comprobación local del validador tampoco acredita una ejecución real ni acepta por sí sola el resto de V1. Los datos no se borran.

Preparar por separado un caso ficticio de atención activo y con primera respuesta; lanzar el procesador frente a PAUSE y, en otro caso, frente a RESOLVE:

~~~powershell
npm run sf:processor-races -- launch <CaseId> PAUSE
npm run sf:processor-races -- capture <directorio-devuelto>
npm run sf:processor-races -- launch <otro-CaseId> RESOLVE
~~~

El runner guarda intervalos cliente, respuestas, objetivos, versiones, escalados y ejecuciones. El lanzamiento técnico solo encola; puede no solaparse con la actuación. Se exige observar el procesamiento efectivo y acreditar el solapamiento antes de aceptar carreras reales. La mera simultaneidad de clientes no lo demuestra. Una pausa tardía debe rechazarse; una pausa válida obtenida antes del bloqueo debe excluir ese ciclo del vencimiento. Si una resolución puntual gana el bloqueo, no se registra incumplimiento; si es tardía, permanece un único escalado.

P11DeadlineTest prepara 16 escenarios, con reloj privado para fronteras, respuesta puntual/tardía antes y después de detectar, ciclos activos, pausas, reanudación, calendario conservado, presupuesto cero, ciclos antiguos/reapertura, repetición, reversión y recuperación, aislamiento de configuración fallida, permisos, protección, instalador y entrada Scheduled. El locator se contrasta con 200 casos. Un test distinto ejercita una transacción Batch con un subconjunto aislado privado; no simula que 200 casos atravesaron realmente veinte transacciones. Los barridos operativos de 22 lotes acreditan continuidad real; los 200 hechos y su confirmación se documentan en VOLUME_ACCEPTANCE. Los tests usan un registro y nombres de trabajos aislados por el usuario ficticio de prueba, sin gestionar las franjas operativas existentes. Dependen del calendario nativo de atención y se ejecutaron correctamente dentro de las cuatro clases exigidas. La prueba Scheduled en test tampoco es demostración autónoma.

Se comprobaron asociaciones reales de ambas versiones, publicación v2, compilación, Apex, acceso mínimo, API, interfaz y dos franjas autónomas con 22 lotes cada una. Los 200 escalados tras su objetivo real y su confirmación programada están comprobados en VOLUME_ACCEPTANCE. FINAL_ACCEPTANCE registra el solapamiento nativo de carreras y la incidencia/recuperación operativa de candidatos breves aislados. El detector no modifica ni sustituye el calculador BusinessHours.

## Registro previo y captura final

La cohorte mantiene 200 casos High con objetivo de respuesta 2026-12-07 10:00 Europe/Madrid. Dos barridos finales programados, a las 19:40 y 19:45 UTC del 2026-12-05, completaron 22 transacciones cada uno sin errores. La cohorte conserva propietario, prioridad, versión y objetivo. Los barridos manuales anteriores están identificados como Manual y no acreditan autonomía.

Los IDs Batch se persisten en formato de 18 caracteres. La lectura admite también referencias históricas de 15 mediante su representación canónica y conserva el dato original; exige el trabajo nativo exacto, su clase, propietario, estado, fechas y trigger. Una programación retirada cuya procedencia ya no pueda recuperarse no sustituye a otra válida.

Después del minuto inclusivo del objetivo, observar una ejecución productora y otro barrido programado completo. Ejecutar capture-volume sin modificar fechas ni crear otra cohorte. La captura completa debe identificar todos los productores y separar la confirmación posterior. Hasta entonces, el escaneo autónomo y la continuidad están comprobados, la generación de 200 escalados no.


## Captura final del 2026-12-07

Productor Scheduled 09:05:11–09:05:23 UTC: 200 hechos de cohorte entre 202 totales, 219 candidatos y 22/22 lotes. Confirmación independiente 09:10:03–09:10:13 UTC: cero hechos nuevos y 22/22 lotes. Ambos sin errores. El grafo se archivó antes de reinstalar las franjas propias; hubo continuidad posterior a las 09:25 y 09:30 UTC. VOLUME_ACCEPTANCE detalla la evidencia y TECHNICAL_CLOSURE la conclusión de aptitud. Los párrafos anteriores conservan el procedimiento y observaciones de sus fases previas.
