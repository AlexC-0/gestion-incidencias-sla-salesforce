# Arquitectura y capacidades

Fecha de revisión: 2026-12-05. Estado de decisión: provisional; sin organización P11 disponible para contrastar capacidades.

## Base nativa y complemento

Case conserva el caso comercial de atención. Group y GroupMember implementan colas y pertenencia directa. BusinessHours y Holiday definen jornada y exclusiones. Las listas y los Flows de pantalla son el acceso principal; las páginas de aplicación colocan los Flows en la navegación.

Apex implementa autorización y acceso, integridad de escrituras, bloqueo del caso, comparación de versiones, idempotencia, cálculo con BusinessHours, detección por lotes y registro atómico de hechos. No hay LWC, integraciones ni trabajos programados por caso. P11_ResolutionCycle__c conserva los ciclos y P11_Evidence__c las transiciones inmutables.

La clasificación se realiza en el trigger before insert, común a Flow, REST operativo y creación nativa Case. No depende de activar assignmentRuleHeader ni de marcar una casilla de pantalla. Se sobrescribe el propietario entrante con la cola de la categoría; General es el respaldo explícito. No se crean reglas de asignación competidoras.

## Entitlements y Milestones

La documentación confirma APIs de procesos, hitos y horas laborables. Esto no acredita disponibilidad, licencias o comportamiento en un entorno concreto.

La carpeta native-probe contiene un proceso mínimo con dos hitos y un manifiesto propio. scripts/native-probe.cjs lo copia a .local/native-probe y lo despliega únicamente después de verificar la procedencia P11. Crea o recupera un Account, Entitlement y Case ficticios, y consulta los dos CaseMilestone producidos. Debe ejecutarse antes de instalar los triggers operativos. Su repetición no elimina los recursos de prueba.

Brechas por comprobar, sin declarar que la plataforma las incumpla:

| Regla | Contraste pendiente |
| --- | --- |
| Inicio truncado al minuto | Comparar SlaStartDate, StartDate y TargetDate persistidos. |
| Cumplimiento inclusivo | Contrastar actuación efectiva en el objetivo y 59 segundos después con el estado nativo. |
| Pausa exclusiva de resolución | Comprobar criterios por hito y evitar detener primera respuesta. |
| Reapertura y ciclos | Preservar el hito original de respuesta y los ciclos anteriores. |
| Versionado y calendario | Comprobar selección, permanencia de objetivos y asociaciones históricas. |
| Evidencia transaccional | Comprobar terminación del hito y evento propio en una misma transacción. |

El despliegue exige también .local/native-compatibility.json ligado al mismo orgId: seis resultados supported o gap, cada uno con detalle verificable. Un estado pending impide confirmar la arquitectura y el candidato BusinessHours requiere al menos una brecha constatada. La prueba preparada cubre asociación y comportamiento inicial. Las demás filas requieren ensayos adicionales antes de confirmar o cambiar la decisión. Si las capacidades nativas cubren las reglas, debe adaptarse el candidato local para emplearlas antes de activar el recorrido; no se justificaría mantener un calculador alternativo por mera falta de inspección.

## Fuente autoritativa del candidato

En el candidato local, el objetivo de primera respuesta es Case.P11_ResponseDue__c y el de resolución vigente es P11_ResolutionCycle__c.Due__c. Case.P11_ResolutionDue__c conserva la referencia inicial del primer ciclo. Todos proceden de BusinessHours; las pausas consolidan diff y reanudan con el presupuesto restante mediante addGmt o nextStartDate para presupuesto cero. Ningún Case operativo admite EntitlementId ni edición de campos SLA nativos, por lo que un mismo caso no ejecuta dos motores. El proceso de prueba queda limitado a su caso ficticio previo a la instalación.

El inicio original se toma de System.now durante la creación válida en servidor, después de validar configuración. CreatedDate permanece como marca independiente de la plataforma. El inicio efectivo y las actuaciones se truncan mediante epoch a múltiplos de 60000 ms. El actor no puede aportar fechas por API. El reloj sustituible es privado y solo accesible a las pruebas Apex.

El hecho de primera respuesta conserva fecha original, fecha efectiva, actor, contenido y comparación efectiva menor o igual que el objetivo. Un cumplimiento tardío queda registrado como tardío aunque todavía no se haya ejecutado ningún proceso de vencimientos.

## Integridad, autorización y concurrencia

P11_Agent permite crear, consultar el ámbito autorizado, tomar desde una cola propia y responder casos propios. P11_Supervisor permite además consultar el equipo y reasignar, con motivo, a colas P11 o agentes activos con permiso y pertenencia P11. P11_Configure concede identificación funcional de configuración y lectura de Setup; la publicación de metadatos utiliza el proceso técnico de despliegue. Este permiso no concede operaciones ni edición general.

El acceso efectivo depende también de CRUD, FLS y sharing. Los campos estándar consultados tienen concesiones explícitas en los permission sets y una prueba Apex recorre el contrato de consulta desde los perfiles mínimos. La validación local de XML no demuestra que esas concesiones sean desplegables o efectivas en P11. Case tiene modelo privado. La consulta del servicio ejecuta with sharing y comprueba los campos pertinentes. Solo se admite pertenencia directa a las colas; los grupos anidados no se interpretan como membresía operativa.

Cada comando de cambio bloquea Case con FOR UPDATE y después el ciclo vigente con FOR UPDATE, revalida ámbito y estado y compara la versión observada. Una versión obsoleta produce un conflicto con indicación de actualizar. Las solicitudes se identifican con la combinación de actor y clave y una huella del contenido. Una clave reutilizada con otra intención se rechaza; una repetición exacta devuelve el estado actual sin repetir el hecho.

Los triggers de caso, ciclo y evidencia comparan las filas exactas autorizadas en memoria; no existe un interruptor público de escritura. La evidencia de creación solo puede derivarse de Trigger.new en el after insert de Case. La evidencia solo admite inserción desde el servicio, y no admite actualización o borrado. Se bloquea el borrado de Case para evitar cascadas. El servicio revierte al savepoint si falla cualquier parte, incluso si un Flow captura el fallo mediante un conector.

## Versiones y límites

P11_Settings.Active elige la versión para casos nuevos. Las tres políticas de una versión deben usar el mismo calendario. El caso guarda la política serializada, el calendario publicado, los campos observados de BusinessHours y la colección de Holidays observada, además de ambos objetivos. Un cambio de cola o propietario no recalcula nada.

El despliegue conserva huellas de componentes publicados, rechaza cambiar o retirar los anteriores y permite añadir nuevas versiones. Las instantáneas de casos no se reconstruyen en las acciones. Madrid y 09:00–17:00 permanecen en la configuración v1, no como restricciones fijas del código: otra versión puede definir otros días, intervalo y zona conservando la precisión de un minuto. El despliegue solo fija las huellas después de un estado final Succeeded confirmado; las operaciones fallidas o pendientes conservan su diagnóstico privado. La asociación completa Holiday–BusinessHours y la ausencia de cambios administrativos externos requieren contraste de Metadata API en P11: la colección de Holidays observada no sustituye por sí sola la prueba de esa asociación. Antes del despliegue, la publicación se contrasta con las jornadas y asociaciones exactas de BusinessHoursSettings. En ejecución, se compara la jornada con los días, horas y zona de la instantánea, y los festivos declarados se sondean con BusinessHours.isWithin dentro del tramo de trabajo en la zona del calendario. La lectura posterior de las asociaciones desplegadas sigue pendiente en P11.

Los permisos administrativos técnicos de la plataforma permiten cambiar metadatos fuera de este recorrido. No se afirma protección frente a la sustitución administrativa del propio código o de sus controles. La configuración operativa publicada debe gestionarse mediante versiones y el despliegue comprobado.

## Continuidad

La entrega 2 está implementada en el candidato local: resolución, pausas, reanudación, reapertura y cambio autorizado de prioridad. [RESOLUTION.md](RESOLUTION.md) define estado, consumo, frontera, conservación y transacción. Su compilación y aceptación siguen pendientes; la capacidad local de desarrollo no depende de haber aceptado la entrega 1. Los ciclos resueltos no se actualizan: cada reapertura crea otro registro y conserva primera respuesta e historial.

El candidato de la entrega 3 incorpora P11DeadlineProcessor, P11DeadlineBatch y P11DeadlineSchedule. El barrido recorre ciclos P11 mediante QueryLocator sin límite global, revalida bajo Case → ciclo y registra P11_Escalation__c sin modificar el agregado operativo. La identidad única distingue primera respuesta original y resolución por ciclo. P11_ProcessingRun__c, P11_ProcessingAttempt__c y P11_Processor__c conservan ejecución, recuperación y procedencia de la programación. Doce trabajos horarios persiguen una cadencia conjunta de cinco minutos; la instalación es idempotente y se limita a IDs propios revalidados. [DEADLINES.md](DEADLINES.md) detalla transacciones, permisos, fallos, supervisión y límites. No hay demostración autónoma ni compilación real todavía.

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
