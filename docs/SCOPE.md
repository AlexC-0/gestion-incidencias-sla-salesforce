# Alcance y criterios de aceptación

## Entrega 1

El recorrido previsto crea un caso ficticio con asunto, descripción, categoría y prioridad; lo encola, permite su toma por un agente autorizado y registra una primera respuesta expresa. Cuenta y contacto son opcionales; si se indican, deben ser accesibles y el contacto debe pertenecer a la cuenta.

| Categoría | Cola |
| --- | --- |
| Acceso | P11_Acceso |
| Incidencia técnica | P11_Tecnica |
| Consulta | P11_Consulta |
| General / sin clasificación | P11_General |

General es una opción explícita para el respaldo. Los valores desconocidos no se aceptan mediante la lista restringida de categorías.

| Prioridad visible | Valor API estándar | Respuesta | Resolución inicial |
| --- | --- | --- | --- |
| Alta | High | 60 min | 480 min |
| Normal | Medium | 240 min | 960 min |
| Baja | Low | 480 min | 1920 min |

Son minutos laborables de lunes a viernes de 09:00 a 17:00, Europe/Madrid. Los días 2026-12-08 y 2027-01-06 están identificados expresamente como festivos ficticios de demostración. La marca original de servidor se conserva y el instante efectivo se trunca al minuto. La igualdad con el objetivo cumple. Esta convención está escrita en el candidato y requiere prueba contra el calendario y los hitos reales.

## Matriz de aceptación

“Preparado” significa que existe código o prueba local, no que la función esté aceptada en Salesforce.

| Criterio | Preparación local | Verificación P11 |
| --- | --- | --- |
| Creación válida e inválida; coherencia cuenta/contacto | Servicio, trigger, Flow y pruebas Apex | Pendiente |
| Clasificación, tres colas y respaldo | Metadatos, trigger y prueba de 200 casos | Pendiente |
| Encolado por interfaz y API | Mismo trigger; Flow y endpoint REST | Pendiente; invocar un Flow en Apex no acredita uso de pantalla |
| Lectura efectiva de campos estándar con acceso mínimo | Concesiones explícitas y prueba Apex del contrato completo | Pendiente de despliegue y ejecución con ambos roles |
| Toma autorizada y rechazo ajeno | Sharing, membresía, permiso, bloqueo y pruebas | Pendiente |
| Versión obsoleta y reintento exacto | Servicio y pruebas Apex | Pendiente |
| Primera respuesta con contenido, actor y fecha | Servicio y evidencia transaccional | Pendiente |
| Duplicados y modificación directa de hechos | Triggers y pruebas Apex | Pendiente |
| Casos propios, colas y primera respuesta pendiente | Siete listas y navegación de Flows | Pendiente |
| Supervisión y reasignación con motivo | Permiso separado y comando | Pendiente |
| Objetivos y evidencia visibles | Flows y layout suministrado | Pendiente |
| Dentro/fuera de jornada, cierre, fin de semana, festivo | Pruebas contra BusinessHours preparadas | Pendiente |
| Otra zona horaria, verano/invierno, minuto y frontera | Pruebas Apex preparadas | Pendiente |
| Versión nueva sin alterar instantáneas anteriores | Puntero de selección, jornada versionada, asociaciones y huellas de publicación | Pendiente de publicación real v2 y comparación persistida |
| Fallos sin hechos parciales | Savepoint, all-or-none y pruebas de rechazo | Pendiente |
| Carreras de toma y respuesta | Runner con solicitudes paralelas | No ejecutado; las pruebas secuenciales no acreditan simultaneidad |
| Entitlements y Milestones reales | Proceso mínimo y runner separado | No ejecutado |

La entrega 2 solo empieza tras superar y documentar esta matriz en P11. Mientras falte el entorno o la evidencia real, permanece pendiente aunque haya preparación local adicional.

## V1 posterior

No se consideran implementadas la acción de resolución, las pausas, la reanudación, los ciclos de reapertura, los vencimientos ni el escalado. La resolución exigirá explicación y primera respuesta previa. Solo resolución podrá pausarse, después de la respuesta y antes de incumplir, por información pendiente del cliente o dependencia interna. Las pausas no podrán solaparse y reanudar conservará consumo. El incumplimiento persistirá aunque haya acciones posteriores.

Las reasignaciones no alterarán los plazos; cambiar prioridad no sustituirá la política del ciclo. Solo el responsable podrá reabrir, con motivo, creando otro ciclo con política vigente y conservando los hechos anteriores. La publicación requerirá nuevas versiones. Los casos existentes conservarán la configuración aplicada.

Quedan fuera de alcance uso productivo, comunicaciones reales, garantías, devoluciones, reparaciones, portales, IA, integraciones y facturación. No hay aceptación final de V1.
