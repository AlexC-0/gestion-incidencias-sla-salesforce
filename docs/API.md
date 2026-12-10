# Contrato API operativo

Endpoint: POST /services/apexrest/p11/v1/cases/. Requiere una sesión del actor de atención y acceso a la clase P11CaseApi. No admite marcas temporales aportadas por el cliente. La deserialización es estricta.

## Crear

~~~json
{
  "operation": "CREATE",
  "requestKey": "demo_create_0001",
  "subject": "Incidencia ficticia: acceso",
  "description": "Incidencia ficticia.",
  "category": "Acceso",
  "priority": "High"
}
~~~

accountId y contactId son opcionales. La clave admite de 8 a 80 caracteres alfanuméricos, guion o guion bajo. Se vincula al actor en servidor. La respuesta incluye caseId, version, responseDue, resolutionDue, policy, calendar, history, message, cycleSummary, cycleHistory, currentPriority y currentResolutionDue. history es texto de evidencia con contenido escapado para presentación.

## Consultar y actuar

| Operación | Entradas adicionales | Restricción |
| --- | --- | --- |
| READ | caseId | Ámbito operativo accesible. Devuelve versión y objetivos. |
| TAKE | caseId, expectedVersion, requestKey | Miembro directo de la cola propietaria. |
| RESPOND | caseId, expectedVersion, requestKey, content | Propietario o responsable; una sola primera respuesta. |
| REASSIGN | caseId, expectedVersion, requestKey, content, newOwnerId | Responsable; motivo y destino de atención autorizado. |
| RESOLVE | caseId, expectedVersion, requestKey, content | Propietario o responsable; primera respuesta previa. |
| PAUSE | caseId, expectedVersion, requestKey, content, pauseReason | Propietario o responsable; ciclo activo y no incumplido. |
| RESUME | caseId, expectedVersion, requestKey | Propietario o responsable; pausa activa. content es opcional. |
| REOPEN | caseId, expectedVersion, requestKey, content | Responsable; caso resuelto; crea otro ciclo. |
| CHANGE_PRIORITY | caseId, expectedVersion, requestKey, content, newPriority | Responsable; High, Medium o Low distintos de la prioridad actual. |

pauseReason admite PendingCustomer e InternalDependency. Las operaciones usan la versión global de Case: incluye los cambios del ciclo en la misma transacción. Cambiar prioridad conserva el presupuesto y política del ciclo actual; se usa la nueva prioridad al reabrir. Reasignar nunca reinicia objetivos. RESOLVE durante una pausa cierra también esa pausa atómicamente.

El identificador del caso y la versión se obtienen mediante CREATE o READ. No se deben inventar IDs ni versiones. El reloj procede del servidor, después del bloqueo para una actuación sobre caso existente. La jornada y zona se leen de la política publicada del caso; el cambio de calendario para nuevas versiones no altera la convención temporal. La validación de publicación no añade otro calculador de plazos.

El código HTTP 409 indica versión obsoleta; debe renovarse la lectura. Los errores funcionales utilizan 422 y las solicitudes mal formadas 400. Una repetición exacta usa la misma clave, versión y contenido originales. Si la operación ya estaba registrada, devuelve el estado actual sin duplicar hechos. Una clave con otra intención se rechaza. Si se desconoce el resultado de una petición, no se debe generar otra clave para reintentarla.

La creación estándar de Case también ejecuta el trigger y admite lotes de 200 registros. Requiere P11_CreateKey__c y campos de entrada permitidos; el propietario entrante se sustituye por la cola de clasificación. La unicidad evita crear dos casos para la misma clave. El reintento mediante DML estándar puede devolver DUPLICATE_VALUE; el endpoint operativo proporciona la recuperación idempotente. No se admite PATCH ni DELETE como sustituto de las acciones.

Todos los ejemplos y datos de demostración son ficticios. El contenido de RESPOND es una simulación: no genera email, mensajes ni llamadas.

## Supervisión y procesamiento

El endpoint operativo mantiene el contrato anterior y no incorpora fechas de procesamiento ni acciones para fabricar escalados. La lectura paginada P11Supervision es invocable desde el Flow de supervisión: entradas view y cursorId, salidas content, nextCursor y hasMore. view admite RESPONSE, ACTIVE, PAUSED, BREACHED y ESCALATIONS; PROCESSING, RUNS y FAILURES exigen responsable. El cursor es de lectura, no una versión de escritura. Cada consulta valida permisos y ámbito de registros.

La gestión técnica se realiza mediante scripts/processor.cjs y los métodos acotados de P11DeadlineProcessor, con el destino explícito y verificado. Instalar, detener y solicitar barrido requieren P11_Process más P11_Configure y cuenta vinculada al registro; Batch y Scheduled comprueban además su contexto y procedencia. No aceptan un reloj, objetivos ni registros de hechos del cliente. El origen Manual se diferencia de Scheduled. Las claves, resultados observados y marcas temporales se describen en [DEADLINES.md](DEADLINES.md).

## Captura de evidencias v2 y demostración integral

La captura técnica de volumen usa schemaVersion 2 y conserva las ejecuciones realmente referenciadas por Run__c, sus trabajos Batch y ScheduledApex, CronTrigger y clases nativas de la misma organización y cuenta técnica verificadas. producingRuns identifica productores; confirmation identifica el barrido posterior y cuántos hechos de la cohorte produjo realmente, incluso cero. Los resultados sin esta procedencia no acreditan autonomía. Una ejecución manual no se convierte en programada por presentar otro barrido correcto.

`npm run sf:lifecycle` prepara y ejecuta, solo en destino verificado, un recorrido API de diez operaciones y dos ciclos con tres identidades. Conserva solicitudes y claves antes de enviar y compara fechas originales, objetivos y ciclos cerrados. Su plan lleva huella de fuentes y exclusión mutua local. Repetir recupera el mismo escenario; --new requiere haber terminado y conserva el plan anterior en historia privada. El resultado es API secuencial, no interfaz, concurrencia ni scheduler. Su ejecución histórica se documenta en FINAL_ACCEPTANCE; esta revisión local no lo vuelve a ejecutar.

## Revisión local de textos

El ejemplo de alta y los generadores nuevos usan nombres funcionales. Los nombres API, endpoint, claves, expectedVersion, bloqueo Case → ciclo y autorización por actor se conservan. La compatibilidad con asuntos históricos se limita a recuperar la misma carga y a comprobar procedencia; no permite operar sobre casos ajenos. [LOCAL_REVIEW.md](LOCAL_REVIEW.md) documenta las excepciones.
