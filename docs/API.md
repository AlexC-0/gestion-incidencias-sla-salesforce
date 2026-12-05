# Contrato API operativo

Endpoint: POST /services/apexrest/p11/v1/cases/. Requiere una sesión del actor P11 y acceso a la clase P11CaseApi. No admite marcas temporales aportadas por el cliente. La deserialización es estricta.

## Crear

~~~json
{
  "operation": "CREATE",
  "requestKey": "demo_create_0001",
  "subject": "P11 DEMO acceso",
  "description": "Incidencia ficticia.",
  "category": "Acceso",
  "priority": "High"
}
~~~

accountId y contactId son opcionales. La clave admite de 8 a 80 caracteres alfanuméricos, guion o guion bajo. Se vincula al actor en servidor. La respuesta incluye caseId, version, responseDue, resolutionDue, policy, calendar, history y message. history es texto de evidencia con contenido escapado para presentación.

## Consultar y actuar

| Operación | Entradas adicionales | Restricción |
| --- | --- | --- |
| READ | caseId | Ámbito operativo accesible. Devuelve versión y objetivos. |
| TAKE | caseId, expectedVersion, requestKey | Miembro directo de la cola propietaria. |
| RESPOND | caseId, expectedVersion, requestKey, content | Propietario o responsable; una sola primera respuesta. |
| REASSIGN | caseId, expectedVersion, requestKey, content, newOwnerId | Responsable; motivo y destino P11 autorizado. |

El identificador del caso y la versión se obtienen mediante CREATE o READ. No se deben inventar IDs ni versiones. El reloj procede del servidor, después del bloqueo para una actuación sobre caso existente. La jornada y zona se leen de la política publicada del caso; el cambio de calendario para nuevas versiones no altera la convención temporal. La validación de publicación no añade otro calculador de plazos.

El código HTTP 409 indica versión obsoleta; debe renovarse la lectura. Los errores funcionales utilizan 422 y las solicitudes mal formadas 400. Una repetición exacta usa la misma clave, versión y contenido originales. Si la operación ya estaba registrada, devuelve el estado actual sin duplicar hechos. Una clave con otra intención se rechaza. Si se desconoce el resultado de una petición, no se debe generar otra clave para reintentarla.

La creación estándar de Case también ejecuta el trigger y admite lotes de 200 registros. Requiere P11_CreateKey__c y campos de entrada permitidos; el propietario entrante se sustituye por la cola de clasificación. La unicidad evita crear dos casos para la misma clave. El reintento mediante DML estándar puede devolver DUPLICATE_VALUE; el endpoint operativo proporciona la recuperación idempotente. No se admite PATCH ni DELETE como sustituto de las acciones.

Todos los ejemplos y datos de demostración son ficticios. El contenido de RESPOND es una simulación: no genera email, mensajes ni llamadas.
