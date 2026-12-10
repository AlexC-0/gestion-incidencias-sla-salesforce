# Arquitectura y capacidades

Fecha de revisión: 2026-12-05. Estado de decisión: contraste nativo ejecutado en el destino de atención propio; BusinessHours elegido como fuente única de objetivos por la diferencia de precisión observada en la pausa nativa. La aceptación del recorrido operativo se registra separadamente.

## Base nativa y complemento

Case conserva el caso comercial de atención. Group y GroupMember implementan colas y pertenencia directa. BusinessHours y Holiday definen jornada y exclusiones. Las listas y los Flows de pantalla son el acceso principal; las páginas de aplicación colocan los Flows en la navegación.

Apex implementa autorización y acceso, integridad de escrituras, bloqueo del caso, comparación de versiones, idempotencia, cálculo con BusinessHours, detección por lotes y registro atómico de hechos. Un LWC mínimo aloja lightning-flow y limita la selección a los tres recorridos operativos. No calcula objetivos, no llama a otro servicio de escritura y no añade integraciones ni trabajos por caso. P11_ResolutionCycle__c conserva los ciclos y P11_Evidence__c las transiciones inmutables.

La clasificación se realiza en el trigger before insert, común a Flow, REST operativo y creación nativa Case. No depende de activar assignmentRuleHeader ni de marcar una casilla de pantalla. Se sobrescribe el propietario entrante con la cola de la categoría; General es el respaldo explícito. No se crean reglas de asignación competidoras.

## Entitlements y Milestones

La documentación confirma APIs de procesos, hitos y horas laborables. Esto no acredita disponibilidad, licencias o comportamiento en un entorno concreto.

La carpeta native-probe contiene un proceso mínimo con dos hitos y un manifiesto propio. scripts/native-probe.cjs lo copia a .local/native-probe y lo despliega únicamente después de verificar la procedencia del entorno vinculado. Crea o recupera un Account, Entitlement y Case ficticios, y consulta los dos CaseMilestone producidos. Debe ejecutarse antes de instalar los triggers operativos. Su repetición no elimina los recursos de prueba.

Contraste real del 2026-12-05 en la organización de atención vinculada, antes de instalar los triggers operativos:

| Regla | Resultado observado |
| --- | --- |
| Inicio truncado al minuto | Soportado mediante campo DateTime propio, escrito con el minuto del servidor: diez hitos iniciales conservan ese inicio. |
| Frontera inclusiva | CompletionDate efectiva igual al objetivo durante su minuto real conserva IsViolated=false. Una respuesta con fecha original posterior sin normalización aparece tardía; exige normalización en servidor. |
| Pausa exclusiva de resolución | La respuesta ya completada permanece igual. El objetivo abierto se desplaza 41 segundos originales frente a los 60 segundos entre marcas efectivas de minuto. Es la brecha observada de precisión de IsStopped. |
| Reapertura histórica | La recurrencia independiente conserva respuesta y hitos completados. Actualizar StartDate del hito abierto con el nuevo minuto del servidor recalcula su objetivo sin alterar hitos cerrados; actualizar solo el campo de Case no reinicia SlaStartDate. |
| Versionado y calendario | Cambiar a un Entitlement de versión 2 con calendario Madrid conserva los hitos completados del calendario anterior y genera el nuevo objetivo laborable del lunes. |
| Terminación transaccional | Tras completar hitos y cerrar Case, un fallo DML forzado y rollback revierten ambas escrituras. Aserciones reales confirman estado inicial y cero terminaciones persistidas. |

La prueba de pausa usa un proceso aislado con jornada nativa 24 horas, para medir tiempo laborable real sin adelantar el reloj. StopStartDate y TargetDate no admiten actualización según describe del propio destino; StartDate y CompletionDate sí. La diferencia se refiere al mecanismo IsStopped probado, no a una imposibilidad general de Salesforce ni a ausencia de extensibilidad. Los errores iniciales de despliegue no se utilizan como brechas funcionales.

La decisión mantiene BusinessHours como única fuente de objetivos operativos para conservar el contrato de minuto en todas las pausas, reanudaciones y resultados. No se asignan Entitlements a casos operativos; los hitos nativos quedan en los casos ficticios del ensayo. Los restantes soportes nativos requieren los complementos indicados y no se presentan como fallos de plataforma.

.local/native-compatibility.json conserva los seis resultados del mismo orgId, artefactos y hashes; .local/architecture-decision.json registra la razón. El despliegue sigue exigiendo ambas guardas y estado final Succeeded. Los ensayos y errores previos permanecen privados. La prueba básica separa configuración/hitos de la creación del proceso: el primer proceso omite VersionMaster y las repeticiones usan el ID de 15 caracteres de su versión inicial, recuperado en vivo. El calendario Default incluido en BusinessHoursSettings conserva exactamente la jornada y zona observadas, sin cambiar cuál es el predeterminado.

## Fuente autoritativa operativa

En el diseño elegido, el objetivo de primera respuesta es Case.P11_ResponseDue__c y el de resolución vigente es P11_ResolutionCycle__c.Due__c. Case.P11_ResolutionDue__c conserva la referencia inicial del primer ciclo. Todos proceden de BusinessHours; las pausas consolidan diff y reanudan con el presupuesto restante mediante addGmt o nextStartDate para presupuesto cero. Ningún Case operativo admite EntitlementId ni edición de campos SLA nativos, por lo que un mismo caso no ejecuta dos motores. El proceso de prueba queda limitado a su caso ficticio previo a la instalación.

El inicio original se toma de System.now durante la creación válida en servidor, después de validar configuración. CreatedDate permanece como marca independiente de la plataforma. El inicio efectivo y las actuaciones se truncan mediante epoch a múltiplos de 60000 ms. El actor no puede aportar fechas por API. El reloj sustituible es privado y solo accesible a las pruebas Apex.

El hecho de primera respuesta conserva fecha original, fecha efectiva, actor, contenido y comparación efectiva menor o igual que el objetivo. Un cumplimiento tardío queda registrado como tardío aunque todavía no se haya ejecutado ningún proceso de vencimientos.

## Integridad, autorización y concurrencia

P11_Agent permite crear, consultar el ámbito autorizado, tomar desde una cola propia y responder casos propios. P11_Supervisor permite además consultar el equipo y reasignar, con motivo, a colas de atención o agentes activos con permiso y pertenencia a sus colas. P11_Configure concede identificación funcional de configuración y lectura de Setup; la publicación de metadatos utiliza el proceso técnico de despliegue. Este permiso no concede operaciones ni edición general.

El acceso efectivo depende también de CRUD, FLS y sharing. Los campos estándar consultados tienen concesiones explícitas en los permission sets y una prueba Apex recorre el contrato de consulta desde los perfiles mínimos. La validación local de XML no demuestra que esas concesiones sean desplegables o efectivas en Salesforce. Case tiene modelo privado. La consulta del servicio ejecuta with sharing y comprueba los campos pertinentes. Solo se admite pertenencia directa a las colas; los grupos anidados no se interpretan como membresía operativa.

Cada comando de cambio bloquea Case con FOR UPDATE y después el ciclo vigente con FOR UPDATE, revalida ámbito y estado y compara la versión observada. Una versión obsoleta produce un conflicto con indicación de actualizar. Las solicitudes se identifican con la combinación de actor y clave y una huella del contenido. Una clave reutilizada con otra intención se rechaza; una repetición exacta devuelve el estado actual sin repetir el hecho.

Los triggers de caso, ciclo y evidencia comparan las filas exactas autorizadas en memoria; no existe un interruptor público de escritura. La evidencia de creación solo puede derivarse de Trigger.new en el after insert de Case. La evidencia solo admite inserción desde el servicio, y no admite actualización o borrado. Se bloquea el borrado de Case para evitar cascadas. El servicio revierte al savepoint si falla cualquier parte, incluso si un Flow captura el fallo mediante un conector.

## Versiones y límites

P11_Settings.Active elige la versión para casos nuevos. Las tres políticas de una versión deben usar el mismo calendario. El caso guarda la política serializada, el calendario publicado, los campos observados de BusinessHours y la colección de Holidays observada, además de ambos objetivos. Un cambio de cola o propietario no recalcula nada.

El despliegue conserva huellas de componentes publicados, rechaza cambiar o retirar los anteriores y permite añadir nuevas versiones. Las instantáneas de casos no se reconstruyen en las acciones. Madrid y 09:00–17:00 permanecen en la configuración v1, no como restricciones fijas del código: otra versión puede definir otros días, intervalo y zona conservando la precisión de un minuto. El despliegue solo fija las huellas después de un estado final Succeeded confirmado; las operaciones fallidas o pendientes conservan su diagnóstico privado. La lectura real de BusinessHoursSettings confirmó la asociación exclusiva de los festivos v1 a P11_Madrid_v1; se conserva en .local/calendar-native-before-operational.json. La colección global de Holiday por sí sola no acredita esa asociación, y la ausencia de cambios administrativos externos requiere controles posteriores. Antes del despliegue, la publicación se contrasta con las jornadas y asociaciones exactas de BusinessHoursSettings. En ejecución, se compara la jornada con los días, horas y zona de la instantánea, y los festivos declarados se sondean con BusinessHours.isWithin dentro del tramo de trabajo en la zona del calendario. La lectura tras el ensayo nativo confirmó las asociaciones; debe repetirse después de publicaciones posteriores.

Los permisos administrativos técnicos de la plataforma permiten cambiar metadatos fuera de este recorrido. No se afirma protección frente a la sustitución administrativa del propio código o de sus controles. La configuración operativa publicada debe gestionarse mediante versiones y el despliegue comprobado.

## Continuidad

El ciclo de resolución está implementado, compilado y probado en el entorno vinculado: resolución, pausas, reanudación, reapertura y cambio autorizado de prioridad. [RESOLUTION.md](RESOLUTION.md) define estado, consumo, frontera, conservación y transacción. Su aceptación se desglosa en ACCEPTANCE; la capacidad local de desarrollo no depende de haber aceptado el alta y la primera respuesta. Los ciclos resueltos no se actualizan: cada reapertura crea otro registro y conserva primera respuesta e historial.

El candidato de vencimientos y supervisión incorpora P11DeadlineProcessor, P11DeadlineBatch y P11DeadlineSchedule. El barrido recorre ciclos de atención mediante QueryLocator sin límite global, revalida bajo Case → ciclo y registra P11_Escalation__c sin modificar el agregado operativo. La identidad única distingue primera respuesta original y resolución por ciclo. P11_ProcessingRun__c, P11_ProcessingAttempt__c y P11_Processor__c conservan ejecución, recuperación y procedencia de la programación. Doce trabajos horarios persiguen una cadencia conjunta de cinco minutos; la instalación es idempotente y se limita a IDs propios revalidados. [DEADLINES.md](DEADLINES.md) detalla transacciones, permisos, fallos, supervisión y límites. La compilación histórica y la demostración autónoma constan separadamente en STATUS.

## Recursos existentes

Se utiliza exclusivamente la cuenta Developer y Dev Hub existentes. El ámbito de cuenta es privado y se contrasta antes de mutar. No se crean cuentas alternativas ni se retiran entornos anteriores sin respaldo y autorización específica. Las licencias de cada destino se comprueban antes de planificar actores; la evidencia administrativa no acredita permisos restringidos.

## Referencias oficiales consultadas

- [BusinessHours](https://developer.salesforce.com/docs/platform/apex-ref/references/apex-ref/apex-classes-businesshours.html).
- [EntitlementProcess](https://developer.salesforce.com/docs/platform/api-metadata/references/meta-types/metadata-entitlementprocess.html).
- [BusinessHoursSettings](https://developer.salesforce.com/docs/platform/api-metadata/references/meta-types/metadata-businesshourssettings.html).
- [Comportamiento de parada y reanudación de hitos](https://help.salesforce.com/s/articleView?id=sf.entitlements_milestones_timer_behavior.htm&language=en_US&type=5).
- [Estructura de FlexiPage desde API 49](https://developer.salesforce.com/blogs/2020/06/learn-moar-sample-gallery-updates-for-summer-20).

## Evidencias y aceptación integral

La captura v2 valida procedencia de cada escalado, no solo el origen del barrido seleccionado. Recupera ejecuciones por referencias exactas y todas las páginas, incluidos productores anteriores. Vincula organización y cuenta técnica, Run, Batch terminado sin errores, clases nativas y ScheduledApex.CronTriggerId con el CronTrigger real, su propietario, expresión y disparos. Contrasta marcas del hecho dentro de su ejecución. Productores y confirmación posterior quedan separados; los artefactos antiguos sin ese grafo no se aceptan como demostración autónoma. Los trabajos nativos históricos pueden desaparecer por retención: la falta de procedencia deja el criterio pendiente, no se sustituye por formato de ID.

Los recibos nuevos de despliegue incluyen orgId, project y huella de fuentes anterior a la operación. Si las fuentes cambian, se conserva el resultado pero no se publica como correspondencia acreditada. El reporte distingue comprobación local, conversión, compilación registrada y pruebas reales pendientes. [ACCEPTANCE.md](ACCEPTANCE.md) y config/acceptance-plan.json son la matriz integral; la herramienta local no acepta V1.

## Contraste de instalación y presentación

La instalación real corrigió dependencias y restricciones de Metadata API sin retirar guardas ni clases de prueba. Los perfiles mínimos requieren LightningExperienceUser. La jerarquía nativa de atención permite la actuación del responsable con sharing; no se añadió un escritor sin sharing. P11_Inspect separa lectura técnica de Configure y Process.

La entrada Flow adapta referencias vacías y conserva el servicio transaccional único; las instantáneas completas siguen almacenadas y el API mantiene su contrato. El alojamiento directo anterior no renderizó contenido en estas páginas; se comprobó el componente público lightning-flow integrado en la aplicación. Esta observación del destino no se presenta como una limitación general de Salesforce.

Los campos de fórmula CurrentPriority y Exceeded muestran contexto de consulta; no son hechos históricos persistidos. Las comparaciones de integridad conservan todos los campos almacenados del ciclo cerrado y las evidencias, y verifican aparte las fórmulas contra su definición.


La selección por tipo de registro permite un ámbito publicado explícito sin otro motor: P11_Validation usa su registro de Settings y la versión validation_v3, mientras CREATE fija P11_Operational y Active=v2. Reapertura conserva ese ámbito y toma su política vigente; los ciclos anteriores son inmutables. FINAL_ACCEPTANCE documenta el ensayo y sus límites.


La huella de fuentes usa el ámbito 3 documentado en SOURCE_PROVENANCE: normalización exclusiva de CRLF/LF, rutas POSIX ordenadas e inventario canónico/crudo. La comparación histórica acredita equivalencia de contenido de 3a9dd13 y los 272 archivos del recibo anterior, separando el archivo local adicional. Los nuevos recibos no reinterpretan los históricos. No cambian el servicio transaccional, los calendarios ni el calculador por esta corrección de herramientas.
