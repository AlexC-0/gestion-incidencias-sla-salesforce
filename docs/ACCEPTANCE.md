# Preparación de aceptación integral V1

Fecha: 2026-12-05. Referencia de partida fec929ffac1546fde4ef33221234fd52c7e839d7. P11 dispone de organización propia verificada tras la preservación de P10 y retirada específica autorizada de p10-dev. La evaluación nativa está ejecutada; la aceptación operativa se conserva separada y V1 sigue abierta.

## Matriz de aceptación

La versión estructurada y comprobable por herramienta es config/acceptance-plan.json. «Local» significa contrato, formato o herramienta; no comportamiento Apex ejecutado.

| Criterio | Ejecución y evidencia privada | Resultado real | Pendiente de aceptación |
| --- | --- | --- | --- |
| Creación, clasificación y asignación | Apex; demo-result; UI y cohorte | Cuatro colas por API, creación Flow, 200 casos válidos | Revisión integral |
| Primera respuesta autorizada y única | Apex; API; ui-result; rechazos directos | Fechas de servidor, actor mínimo, una respuesta original, reintento sin duplicado | Actuaciones tardías reales y revisión |
| Jornada, festivos, zona y minuto inclusivo | P11CalendarTest; seis ensayos nativos; calendars-v2-native | Calendarios nativos, horario estacional, fronteras y asociaciones comprobados | Demostración operativa temporal adicional |
| Resolución con respuesta previa y explicación | P11ResolutionTest; lifecycle y UI | Dos ciclos resueltos en API y pantalla; actor, resultado e historia | Resolución operativa tardía observada |
| Pausas y presupuesto cero | Apex; UI y versiones | Calendario nativo y cero en Apex; pausa real fuera de jornada excluye cero | Exclusión positiva de pausa laborable en operación |
| Reapertura y ciclos anteriores | Apex; versions-result; ui-result | Responsable abre nuevo ciclo y conserva campos persistidos, hechos y respuesta | Revisión integral |
| Prioridad y reasignación | Apex; lifecycle; UI de tres actores | Objetivo vigente conservado; nueva prioridad en ciclo siguiente | Revisión integral |
| Políticas y calendarios versionados | Publicación real v2, recuperación Metadata y comparación v1 | V1 y Default intactos; v2 independiente con festivo adicional; reapertura v2 | Revisión de resultados |
| Historia, fechas y escritura protegidas | Apex de rollback; permissions-result y ui-result | Doce rechazos directos; versiones e historia íntegras; guardas activas | Revisión integral |
| Vencimientos y unicidad | P11DeadlineTest; cohorte pendiente | Fronteras, resolución histórica, pausas y repetición comprobadas en Apex | Hechos operativos tras vencimiento y unicidad en sucesivos barridos |
| Permisos efectivos | Tres sesiones mínimas; Apex; API y UI | Agentes y responsable diferenciados; operación técnica denegada por API | Revisión integral; administración no equivale a perfil mínimo |
| Concurrencia y recuperación | races y processor-races; Apex | Estados compatibles y hechos únicos tras clientes paralelos; recuperación controlada en Apex | Solapamiento interno y recuperación de incidencia real |
| Supervisión y estado técnico | Apex; dos páginas de agente y salud de responsable | Paginación de 25, ámbito y 12/12 franjas observados | Incidencia/recuperación operativa y revisión |
| Evaluación nativa | native-compatibility; NATIVE_EVALUATION | Seis reglas reales antes de instalar: cinco soportes y diferencia de pausa | Revisión de la decisión y aceptación integral |
| Instalación reproducible y licencias | deploy-result; preparaciones repetidas; binding y cuotas | Manifiesto Succeeded; 54 Apex; tres actores mínimos; cuatro de cinco licencias usadas | Revisión de reproducción completa en otro destino disponible |
| Volumen y continuidad | cohort; scheduler-observation y scheduler-scan-result | 200 casos; dos barridos finales con 22/22 lotes, cero errores, cohorte íntegra | 200 escalados producidos y confirmados tras objetivo real |
| Programación y escalado autónomo | Run/Batch/ScheduledApex/CronTrigger y propietario/clase reales | Dos franjas finales autónomas, 19:40 y 19:45 UTC, completas | Productores de escalados y barrido posterior; retrasos y recuperación |
| Recorrido de pantalla | ui-result y capturas por actor | Diez versiones, dos ciclos, tres actores mínimos y rechazo de agente en la misma pestaña | Revisión integral y escenarios temporales restantes |

Los 18 criterios del plan estructurado conservan el estado conservador de aceptación pendiente. La tabla anterior registra comprobaciones ya ejecutadas; esa etiqueta del plan no significa que el destino siga ausente ni que no haya compilación. Ningún recibo ni runner local cierra V1 automáticamente.

## Regresión local reproducible

Desde la raíz P11:

~~~powershell
npm ci
npm run acceptance -- plan
npm run acceptance -- local
npm run acceptance -- report
~~~

local ejecuta tests, análisis sintáctico/XML, contraste parcial Metadata y conversión, en ese orden. Conserva cada salida en una ejecución privada nueva y vincula el resultado a una huella SHA-256 de fuentes, configuración, herramientas y pruebas. Si los archivos cambian durante las comprobaciones, no acredita el conjunto. report no despliega, no consulta organizaciones ni acepta V1. Un recibo local de otras fuentes queda obsoleto.

La compilación registrada exige resultado final Succeeded, project P11, mismo orgId, huella de fuentes y ausencia de cambios durante despliegue. Los recibos heredados sin vínculo se conservan, pero no se aceptan como prueba del candidato actual. Las cuatro clases Apex exigidas deben constar en los resultados; un contador genérico de tests no acredita su ejecución. La lectura de un recibo no vuelve a verificar en vivo la sesión.

## Secuencia de instalación y demostración

1. Disponer de capacidad confirmada en el Dev Hub existente. No reutilizar P09, P10 o el Playground. La retirada específica de p10-dev ya quedó completada bajo autorización posterior; no se repite ni autoriza retirar otros recursos. Si no hay cambio de capacidad, continuar localmente.
2. Preparar o verificar exclusivamente el destino propio P11 conforme a INSTALLATION. Ejecutar sf:verify y sf:inspect; contrastar identidad, procedencia, licencias y permisos. Las inspecciones se conservan en .local.
3. Antes de instalar controles operativos, ejecutar sf:probe. Su resultado solo acredita asociación inicial y dos hitos; completar los seis contrastes de la tabla siguiente. Mantener pending hasta tener evidencia real. La arquitectura continúa provisional.
4. Registrar la decisión del mismo destino. Si las capacidades nativas cubren las reglas, adaptar el candidato a ellas; no inventar una brecha para pasar la guarda ni activar dos calculadores.
5. Instalar exclusivamente manifest/package.xml mediante sf:deploy y sus cuatro clases Apex. Conservar respuesta íntegra y ámbito de fuentes. No sustituir un resultado pendiente por éxito.
6. Ejecutar sf:setup con licencias reales para dos agentes y responsable. Repetir y comparar identidades/asignaciones/colas sin duplicar. La cuenta técnica no sustituye a los actores restringidos.
7. Ejecutar sf:demo para clasificación, toma y primera respuesta. Ejecutar sf:lifecycle para diez operaciones, dos ciclos y tres identidades. El plan guarda solicitudes antes de enviarlas y conserva la misma clave tras interrupción. Un plan de otras fuentes o destino se rechaza; --new solo abre otro escenario si el anterior terminó, conservándolo en historia privada.
8. Repetir el recorrido en las pestañas actuales de la conexión de navegador existente: crear, listas, atender, pausa/reanudación, resolución, prioridad, reapertura, reasignación y supervisión. Conservar evidencias por actor. No abrir otra ventana Chrome ni presentar API como demostración de interfaz.
9. Preparar y comprobar publicación incremental; después ejecutar los runners de carreras y la recuperación, conservando evidencias anteriores.
10. Instalar la programación dos veces, comparar sus doce IDs y observar varias franjas. Crear cohorte y capturar generación autónoma y continuidad según DEADLINES. No usar fechas operativas artificiales ni espera activa. La v1 conserva sus plazos reales; no se ha añadido una política de plazos breves en esta fase.

~~~powershell
npm run sf:verify
npm run sf:inspect
npm run sf:probe
# Completar contraste nativo y decisión antes del despliegue.
npm run sf:deploy
npm run sf:setup
npm run sf:demo
npm run sf:lifecycle
npm run sf:races
npm run sf:processor -- install
npm run sf:processor -- install
npm run sf:processor -- prepare-volume
# Capturar después del objetivo real y de una ejecución programada completa.
npm run sf:processor -- capture-volume
~~~

## Procedimiento de contraste nativo ejecutado

| Regla | Ensayo y evidencia exigidos |
| --- | --- |
| Inicio al minuto | Capturar marca original de servidor, SlaStartDate, StartDate y TargetDate; comparar en horario y fuera de él sin fechas inventadas. |
| Frontera inclusiva | Actuaciones reales en el minuto objetivo y en el siguiente; conservar CompletionDate, estado nativo y fecha efectiva contractual. |
| Pausa exclusiva de resolución | Responder, pausar y reanudar; comprobar que respuesta permanece original y únicamente resolución excluye tiempo laborable. |
| Reapertura e historia | Resolver y reabrir; conservar hito original de respuesta y resultados/fechas del ciclo cerrado. |
| Política y calendario versionados | Publicar otra versión, probar nuevos casos y reaperturas y comprobar objetivos y calendario de ciclos antiguos. Recuperar asociaciones nativas de festivos. |
| Terminación transaccional | Comprobar actuación, estado, ciclo y evidencia juntos, con un fallo controlado de prueba; no inferirlo de una captura de pantalla. |

Los seis resultados requieren supported o gap respaldado por capturas del mismo orgId. El detalle escrito y la sintaxis no sustituyen el ensayo. La colección global de Holiday y un sondeo local no prueban todas las asociaciones reales.

## Publicación incremental reproducible

Conservar v1 íntegra y capturar, mediante el destino explícito verificado, Case, todos sus ciclos, objetivos, versiones, políticas, calendarios y primera respuesta de un caso activo y otro resuelto. Guardar JSON y hashes privados antes de cambiar configuración.

Crear tres P11_Policy.v2_High/Medium/Low con Version__c v2. El ensayo publicado define P11_Madrid_v2, Europe/Madrid, lunes a viernes 09:00–17:00 y añade el festivo ficticio 2027-01-07; conservar 60/480, 240/960 y 480/1920 minutos de respuesta/resolución. Cada CalendarSnapshot debe nombrar ese calendario, su jornada, precisión minute-floor y frontera effective <= due. Crear festivos con nombres nuevos P11 DEMO v2, incluso si coinciden sus fechas; asociarlos exclusivamente al nuevo calendario. No añadir asociaciones a un Holiday v1 publicado, porque eso cambiaría su componente histórico. No convertir v2 en calendario predeterminado global.

Añadir los tres registros al manifiesto y conservar todos los componentes anteriores. Incluir la nueva jornada y festivos en BusinessHoursSettings. Cambiar únicamente P11_Settings.Active a v2 para la selección futura. Ejecutar validación de políticas, regresión local y conversión antes del despliegue del mismo manifiesto. El control de huellas debe seguir aceptando v1 intacta. La publicación se realizó con el manifiesto y sus cuatro clases Apex. Los componentes v1 conservan sus huellas; ambas jornadas y asociaciones se recuperaron de Metadata API.

Después del despliegue, recuperar Metadata y verificar jornada, zona y asociaciones de ambas versiones. Crear otro caso: debe tomar v2. Atender el caso v1 activo: conserva política, calendario y objetivos del ciclo. Reabrir el resuelto: conserva respuesta original y ciclo cerrado y abre otro con v2/prioridad vigente. Comparar los JSON históricos y sus hashes. Cambiar prioridad o reasignar no recalcula el ciclo existente. Ejecutar también pausa/reanudación sobre el calendario original y el nuevo. No declarar resuelta la brecha de festivos por las pruebas de fixtures.

## Acceso directo y permisos mínimos

Conservar snapshots antes y después y usar exclusivamente casos P11 DEMO. Como agente A, intentar READ/RESPOND/RESOLVE sobre un caso tomado por B y REOPEN/CHANGE_PRIORITY sin permiso de responsable; comprobar rechazo y ausencia de nueva versión o evidencia. El endpoint operativo devuelve 422 para restricciones funcionales y 409 para conflicto de versión; el mero código HTTP no sustituye la comparación persistida.

Desde la sesión restringida, intentar PATCH directo de Subject en Case y escritura de un campo protegido con su valor actual: debe rechazarse sin cambios. Intentar crear o modificar evidencia/ciclo/escalado por sObject debe fallar. No introducir fechas ficticias para preparar el rechazo. Probar también el borrado sobre datos ficticios protegidos y comparar que siguen presentes. Los tests Apex de guardas cubren el intento con contexto que alcanza el trigger; el rechazo previo por CRUD/FLS no acredita por sí solo esa guarda.

Como responsable, comprobar acceso del equipo y las actuaciones autorizadas, sin recibir escritura general de fechas o hechos. Como identidad exclusivamente técnica, comprobar que no puede atender casos con los comandos operativos. Usar cuentas mínimas y sesiones identificadas; una sesión administrativa no es evidencia equivalente. Si una operación prohibida se acepta, detener el ensayo, conservar la evidencia y corregir el defecto antes de continuar.

## Concurrencia, recuperación y procedencia

Los runners lanzan clientes en paralelo; hace falta correlacionar solicitudes y tiempos del servidor para aceptar solapamiento real. Comprobar pausa frente al procesador antes y después del objetivo, resolución puntual/tardía durante selección, dos peticiones con misma versión y repetición con misma clave. El estado leído antes de bloquear no es autoridad. Comparar ciclos históricos, contadores y unicidad persistida tras cada ensayo.

Los fallos privados de prueba permiten ejercitar rollback y recuperación en Apex. En plataforma, observar una ejecución parcial y el siguiente barrido correcto con incidencia/recuperación enlazadas; no marcar un registro correcto como fallido mediante edición directa. No alterar propietarios, prioridad, fechas protegidas ni permisos para facilitar el resultado. Si no se puede provocar un fallo de forma controlada y autorizada, ese ensayo permanece pendiente.

La captura corregida recupera por Id todas las ejecuciones realmente referenciadas por escalados. Contrasta organización/cuenta, Run, Batch, clase nativa, ScheduledApex.CronTriggerId, propietario, expresión y fechas de CronTrigger. No utiliza las últimas veinte ejecuciones como procedencia. Los ScheduledApex recurrentes pueden permanecer Queued; el Batch productor debe estar Completed sin errores. Las marcas de auditoría nativas se comparan al segundo por su precisión; las marcas contractuales originales y efectivas del hecho se comprueban exactamente dentro de la ejecución productora.

Un barrido posterior puede confirmar los 200 hechos sin producir ninguno. producingRuns y confirmation se informan por separado. Falta de procedencia, ejecución manual, fallida o desconocida y fechas incompatibles rechazan la demostración autónoma. Los JSON antiguos sin la procedencia v2 no se reutilizan como aceptación. Si Salesforce ya retiró trabajos históricos y no se conserva su evidencia nativa válida, el ensayo queda pendiente; no se sustituye por un Id con formato correcto.

Fuentes de los contratos de trabajos: [AsyncApexJob](https://developer.salesforce.com/docs/platform/object-reference/references/standard-objects/object-asyncapexjob.html), [CronTrigger](https://developer.salesforce.com/docs/platform/object-reference/references/standard-objects/object-crontrigger.html) y [estado Queued en trabajos recurrentes](https://help.salesforce.com/s/articleView?id=000383866&language=en_US&type=1).

## Conclusión de aceptación

La capacidad está resuelta, la decisión nativa está fundamentada y el producto está compilado e instalado en P11 propio. Hay 64 comprobaciones locales, 54 pruebas Apex sin fallos, recorridos API y pantalla con perfiles mínimos, publicación v2 y dos franjas autónomas completas con 22 lotes cada una.

La V1 permanece abierta: faltan los escalados de volumen tras el objetivo del 2026-12-07 10:00 Madrid y un barrido programado posterior, la recuperación de una incidencia operativa, la prueba de solapamiento interno en servidor y ensayos temporales operativos adicionales. Conservar las fechas y programación preparadas; no falsificar vencimientos ni reutilizar resultados de otro destino.
