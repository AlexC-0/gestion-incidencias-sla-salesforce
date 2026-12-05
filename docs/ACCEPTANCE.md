# Preparación de aceptación integral V1

Fecha: 2026-12-05. Las entregas 1–3 están publicadas en main hasta b5fcec76acecc3349f4b4eb418557a0388082855. Esta preparación de entrega 4 no equivale a aceptación. No hay organización P11 vinculada; la compilación, ejecución y aceptación funcional siguen pendientes.

## Matriz de aceptación

La versión estructurada y comprobable por herramienta es config/acceptance-plan.json. «Local» significa contrato, formato o herramienta; no comportamiento Apex ejecutado.

| Criterio | Implementación | Evidencia disponible o preparada | Resultado real | Pendiente |
| --- | --- | --- | --- | --- |
| Creación, clasificación y asignación | P11CaseService, trigger Case y cuatro colas | Contratos locales; P11CaseServiceTest; sf:demo | Contratos locales correctos | DML/API y Flow reales |
| Primera respuesta autorizada y única | Servicio y API estricta | Apex preparado, demo API y evidencia de servidor | Sin ejecución P11 | Actor mínimo, fechas y repetición reales |
| Jornada, festivos, zona y minuto inclusivo | BusinessHours, snapshots y políticas v1 | Contratos de publicación; P11CalendarTest | Configuración local coherente | Asociaciones reales Holiday–BusinessHours y ejecución nativa |
| Resolución con respuesta previa y explicación | Servicio y ciclo persistente | P11ResolutionTest; sf:lifecycle | Preparado, no ejecutado | Puntualidad, actor y transacción en plataforma |
| Pausas y presupuesto cero | Consumo consolidado, diff y addGmt/nextStartDate | Apex de festivo, fin de semana, horario estacional y cero | Sintaxis y contrato locales | Ejecución y calendario aplicado reales |
| Reapertura y ciclos anteriores | Nuevo ciclo con política vigente | Apex y comparación de ciclos en sf:lifecycle | Preparado | Preservación persistida y permisos reales |
| Prioridad y reasignación | Prioridad para siguiente ciclo; sin reinicio | P11ResolutionTest y sf:lifecycle | Preparado | Comparación de objetivos antes/después |
| Políticas y calendarios versionados | Componentes inmutables y publicación incremental | Fixtures locales y procedimiento inferior | Fixtures correctos | Publicación v2 y regresión de casos v1 |
| Historia, fechas y escritura protegidas | Guardas exactas y savepoints | Apex de modificación directa y rollback | Contratos locales correctos | CRUD/FLS/sharing, rechazo directo y atomicidad reales |
| Vencimientos y unicidad | Objetivos originales/vigentes, clave persistente por compromiso | P11DeadlineTest y contrato de captura corregido | Validador local correcto | Detección tardía, pausas, historia y reintentos reales |
| Permisos efectivos | Agente, responsable y técnico separados | Apex preparado y recorridos con tres sesiones | Declaración y contrato locales | Acceso directo e interfaz con perfiles mínimos |
| Concurrencia y recuperación | Bloqueos, versión, recibos y aislamiento por candidato | sf:races, sf:processor-races y Apex | Herramientas preparadas | Solapamiento real del servidor y recuperación observada |
| Supervisión y estado técnico | Listas y Flow de lectura paginada | P11Supervision y Apex preparado | XML y referencias correctos | Ámbitos reales, paginación y estados fallido/inexistente |
| Evaluación nativa | Proceso mínimo y seis criterios de compatibilidad | sf:probe y procedimientos siguientes | Sin evaluación P11 | Contraste completo antes de decidir arquitectura |
| Instalación reproducible y licencias | Procedencia privada, manifiesto, setup idempotente | Guardas y recibos vinculados a destino/fuentes | Herramientas locales correctas | Instalación nueva, cuota y actores disponibles |
| Volumen y continuidad | QueryLocator, scope 10 y cohorte de 200 | Locator Apex preparado y captura por referencias | Sin lote real | Al menos veinte transacciones Batch completas |
| Programación y escalado autónomo | Doce franjas, Run y trigger protegidos | Captura v2 con Run/Batch/ScheduledApex/CronTrigger | Regresiones del validador correctas | Varias franjas reales, procedencia y retrasos observados |
| Recorrido de pantalla | Crear, atender y supervisar mediante Flow | Páginas y navegación preparadas | Metadatos locales correctos | Navegador como agente, responsable y rechazo técnico |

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

1. Disponer de capacidad confirmada en el Dev Hub existente. No reutilizar P09, P10 o el Playground. No retirar recursos con la autorización del respaldo. Si no hay cambio de capacidad, continuar localmente.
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

## Contraste nativo pendiente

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

Crear tres P11_Policy.v2_High/Medium/Low con Version__c v2. Como ensayo de calendario, definir P11_Madrid_v2, Europe/Madrid, lunes a viernes 10:00–18:00; conservar 60/480, 240/960 y 480/1920 minutos de respuesta/resolución. Cada CalendarSnapshot debe nombrar ese calendario, su jornada, precisión minute-floor y frontera effective <= due. Crear festivos con nombres nuevos P11 DEMO v2, incluso si coinciden sus fechas; asociarlos exclusivamente al nuevo calendario. No añadir asociaciones a un Holiday v1 publicado, porque eso cambiaría su componente histórico. No convertir v2 en calendario predeterminado global.

Añadir los tres registros al manifiesto y conservar todos los componentes anteriores. Incluir la nueva jornada y festivos en BusinessHoursSettings. Cambiar únicamente P11_Settings.Active a v2 para la selección futura. Ejecutar validación de políticas, regresión local y conversión antes del despliegue del mismo manifiesto. El control de huellas debe seguir aceptando v1 intacta. Esta configuración es un procedimiento de ensayo, no una publicación realizada.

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

## Decisión pendiente

No hay pruebas reales P11 de compilación, Apex, API, interfaz, concurrencia ni scheduler. El respaldo delimitado del candidato de capacidad no autoriza su retirada y tiene límites documentados en CAPACITY_DECISION. Preparación y aceptación permanecen separadas; V1 no se cierra.
