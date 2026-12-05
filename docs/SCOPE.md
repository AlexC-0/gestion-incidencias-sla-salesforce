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

## Entrega 2 implementada localmente

La implementación local no depende de disponer de un entorno Salesforce ni de haber aceptado la primera entrega. La aceptación de ambas y el cierre de V1 sí requieren comprobaciones reales.

| Criterio | Implementado | Comprobación local | Salesforce / aceptación |
| --- | --- | --- | --- |
| Resolución con respuesta previa, explicación, actor, fechas y resultado | Servicio, ciclo y Flow | Sintaxis y contrato | Apex puntual/tardío preparado; pendiente |
| Pausa justificada, sin solapamiento ni incumplimiento | Servicio y evidencia | Protección y esquema | Fin de jornada, festivo, fin de semana y rechazos preparados; pendiente |
| Reanudar conserva consumo y excluye tiempo laborable | BusinessHours sobre el calendario del ciclo | No se simula el calendario nativo | Apex preparado; pendiente |
| Resolver durante pausa cierra su intervalo atómicamente | Servicio y detalle histórico | Sintaxis | Pendiente |
| Reabrir exige responsable y motivo y conserva hechos | Servicio y clave única | Modelo y acceso declarado | Reaperturas sucesivas preparadas; pendiente |
| Prioridad no altera ciclo y afecta al siguiente | Servicio y Flow | Contrato y campos protegidos | Cambio en caso abierto y cerrado preparado; pendiente |
| Reasignar no recalcula plazos | Servicio | Sintaxis | Prueba Apex preparada; pendiente |
| Actuación, caso, ciclo y evidencia atómicos | Savepoint y tres triggers | Contratos de protección | Fallo de evidencia inyectado en test; pendiente de ejecución |
| Reintentos y conflictos | Versión global, claves y huellas | Contratos | Runner paralelo ampliado; no ejecutado |
| Política y calendario versionados | Snapshots por ciclo y publicación inmutable | Fixtures de validación de configuración | Publicación incremental v2 y regresión real pendientes |
| Ciclo vigente, pausas y resultados históricos visibles | Flow de atención | XML y referencias | Demostración de pantalla pendiente |

## Entrega 3 publicada, pendiente de aceptación

| Criterio | Implementación | Verificación real / aceptación |
| --- | --- | --- |
| Primera respuesta original y resolución por ciclo | Detector revalida objetivos y reconoce actuaciones tardías previas | Apex y API pendientes |
| Pausas, reanudaciones y ciclos anteriores | Due__c vigente, pausas excluidas y hechos históricos separados | Calendario y escenario de reapertura pendientes |
| Un escalado por compromiso | Clave persistente única, bloqueo de padre y registro inmutable | Reintentos y concurrencia real pendientes |
| Lotes y recuperación | QueryLocator completo, scope 10, incidencias, recuperación y estado asíncrono | Volumen de 200 y continuidad API preparados, no ejecutados |
| Programación idempotente | Doce franjas horarias propias, objetivo conjunto de cinco minutos | Cuotas, instalación repetida y cadencia autónoma pendientes |
| Supervisión | Listas y Flow paginado, estado técnico y permisos separados | CRUD/FLS/sharing y recorrido de pantalla pendientes |

No se aceptan estas funciones por la comprobación local. La arquitectura sigue provisional y no se programa por caso. [DEADLINES.md](DEADLINES.md) recoge contrato y procedimientos.

## Entrega 4: preparación integral

Se corrige el defecto de atribución autónoma: los hechos exigen procedencias reales recuperadas por Id, organización/identidad coherentes, trabajos y triggers compatibles y fechas dentro de la ejecución productora. Se separan generación y confirmación posterior. Se preparan recorrido API de dos ciclos, regresión local con huella de fuentes, recibos de despliegue vinculados y matriz de 18 criterios. Las comprobaciones locales no aceptan la lógica Salesforce.

[ACCEPTANCE.md](ACCEPTANCE.md) registra criterio → implementación → evidencia → resultado → pendiente y procedimientos completos. El respaldo delimitado de capacidad se conserva fuera de P11, con límites explícitos y sin retirada. Preparación y aceptación son estados distintos; V1 continúa abierta.

## Exclusiones

Quedan fuera de alcance uso productivo, comunicaciones reales, garantías, devoluciones, reparaciones, portales, IA, integraciones y facturación. No hay aceptación final de V1.
