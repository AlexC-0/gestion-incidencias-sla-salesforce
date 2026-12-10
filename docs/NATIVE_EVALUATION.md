# Contraste nativo previo

Ejecución real: 2026-12-05, destino de atención propio, antes de instalar los triggers. Resultados y artefactos con hashes en .local/native-compatibility.json; decisión en .local/architecture-decision.json. El ensayo básico del manifiesto terminó Succeeded y produjo dos CaseMilestone asociados. Los errores anteriores permanecen conservados y no cuentan como brechas.

## Preparación reproducible

Verificar la organización y sesión con sf:verify. No ejecutar el ensayo después de instalar P11CaseService: las guardas operativas impiden mezclar motores. Usar únicamente Account, Entitlement y Case ficticios propios, nombres históricos de la sonda nativa, con una consulta previa para recuperar la preparación existente y evitar duplicarla.

1. Ejecutar sf:probe: instala configuración, calendario y dos MilestoneType; después el proceso P11_Probe. La primera creación omite VersionMaster; una repetición recupera la versión 1 y utiliza su ID nativo de 15 caracteres en la copia privada del XML. No versionar ese valor. El campo de entrada se expresa Case.CreatedDate. SlaStartDate se asigna con el minuto del servidor al insertar el caso de prueba.
2. Para contrastes breves, crear desde Setup otro proceso aislado `P11 Native Short` (nombre histórico del ensayo), Case, inactivo inicialmente. Recuperar su definición por Metadata API. La definición obtenida contiene entryStartDateField Case.CreatedDate, salida Case.IsClosed equals true y el VersionMaster generado.
3. Crear Case.P11_ProbeStart__c de tipo DateTime y permiso P11_NativeProbe exclusivamente sobre ese campo, asignado solo a la cuenta técnica vinculada. Confirmar acceso antes de ejecutar Apex anónimo. No conceder acceso a actores operativos ni trasladar ese permiso a otros entornos.
4. Crear MilestoneType P11_Probe_RecurringResolution con recurrenceType recursIndependently. Configurar el proceso de ensayo con entrada Case.P11_ProbeStart__c, calendario Default 24 horas previamente leído, respuesta de 1 minuto con criterio ISBLANK(SuppliedName), y resolución recurrente de 3 minutos con NOT(IsClosed). useCriteriaStartTime=false en ambos. Activar después de incorporar hitos.
5. Crear cinco casos de ensayo: Boundary, Pause, History, Version y Atomic. Su inicio procede de System.now y Datetime.newInstance((original.getTime()/60000L)*60000L), asignado en servidor. No aceptar fechas de cliente ni utilizar Test.setCreatedDate en estas demostraciones.

El calendario Default no se modifica: se contrastó su semana completa 00:00–00:00 y su zona. Permite observar minutos laborables reales durante el fin de semana. El proceso de versión 2 utiliza P11_Madrid_v1, para comprobar un calendario distinto con sus días no laborables.

## Ejecuciones y resultados

| Regla | Procedimiento y observación |
| --- | --- |
| Inicio | Consultar P11_ProbeStart__c, SlaStartDate y los diez StartDate/TargetDate. Todos los inicios coinciden con el minuto de servidor. |
| Inclusión | Esperar el minuto real del objetivo de respuesta Boundary. Capturar System.now original, obtener su minuto efectivo y exigir que sea igual a TargetDate antes de actualizar CompletionDate. Se observó CompletionDate igual al objetivo e IsViolated=false. Si se pierde esa ventana, dejar el ensayo pendiente y preparar otro caso; no retroceder fechas. |
| Pausa | Completar primero la respuesta Pause, guardar todos sus campos, marcar SuppliedName e IsStopped=true. Capturar StopStartDate y ambos objetivos. Reanudar en otra transacción real, sin modificar fechas. La resolución desplazó su objetivo de 16:41:00Z a 16:41:41Z; la respuesta permaneció idéntica. StopStartDate era 16:38:37Z, por lo que la reanudación nativa implica 16:39:18Z: 41 segundos originales frente a 60 entre sus minutos efectivos. |
| Reapertura | Completar respuesta y resolución History, cerrar y reabrir. La recurrencia crea otro hito y conserva los anteriores. Actualizar solo el campo de Case no reinicia SlaStartDate. Se comprobó después que actualizar StartDate del hito abierto con el nuevo minuto del servidor recalcula su objetivo de tres minutos y conserva sin cambios los hitos ya completados y la respuesta única. |
| Versiones | Crear versión 2 del proceso con el VersionMaster recuperado y calendario Madrid. Completar y cerrar Version, capturar sus hitos, crear otro Entitlement con la versión 2 y reabrir con esa asociación. Los hitos cerrados conservan IDs, inicio, objetivo y terminación; el nuevo objetivo queda el lunes laborable bajo Madrid. |
| Transacción | Dentro de un savepoint, completar los hitos Atomic, cerrar Case e intentar insertar Account sin Name. Capturar el DmlException y hacer rollback. Las aserciones reales confirman Case New y cero hitos completados. |

Las horas Z son UTC y describen evidencias históricas del ensayo; no son datos que deban escribirse al reproducirlo. La repetición debe utilizar siempre su propio reloj de servidor y objetivos recién creados.

## Alcance de la decisión

Describe del destino confirmó TargetDate e IsViolated no editables en CaseMilestone, StopStartDate no editable en Case, y StartDate/CompletionDate editables en CaseMilestone. El mecanismo IsStopped probado conserva segundos originales y produce objetivos con segundos. Esa diferencia concreta justifica conservar BusinessHours como autoridad única de los compromisos operativos con precisión de minuto. No demuestra una imposibilidad general de Salesforce ni excluye complementos alternativos; inicio, frontera, conservación histórica, versiones y atomicidad tuvieron soporte con los complementos ensayados.

Los casos del ensayo mantienen hitos nativos exclusivamente propios y no reciben el motor operativo. Las pruebas de lógica, permisos, API, interfaz y scheduler del producto se registran por separado y siguen siendo necesarias para aceptar V1.
