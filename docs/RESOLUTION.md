# Ciclo de resolución · Ciclo de resolución

## Estado y autoridad

P11_ResolutionCycle__c depende de Case mediante master-detail. Case.P11_ActiveCycle__c apunta al ciclo vigente o al último resuelto. La clave CaseId:número es única. La versión de Case es el token de concurrencia de todo el agregado; la versión del ciclo registra su última actuación. No se escriben los ciclos por API genérica.

Los estados son Active, Paused y Resolved. Cada ciclo conserva política y calendario completos, ID de BusinessHours, presupuesto en milisegundos laborables, consumo consolidado, tiempo de pausa excluido, objetivo inicial y objetivo vigente, fechas originales y efectivas y resultado. Case.P11_ResolutionDue__c conserva el objetivo inicial del primer ciclo; currentResolutionDue devuelve el del ciclo vigente.

BusinessHours.addGmt, diff y nextStartDate son las únicas operaciones de calendario. No existe un calculador paralelo en JavaScript. Los instantes efectivos se truncan al minuto y las marcas originales proceden del servidor. Una actuación cumple si su instante efectivo es menor o igual al objetivo. Esta convención se comprobó en las pruebas Apex del mismo destino verificado. Las pausas reales de esta sesión ocurrieron fuera de jornada; las exclusiones positivas de tiempo laborable están cubiertas por Apex y su demostración operativa temporal sigue separada.

## Actuaciones

| Operación | Condiciones y resultado |
| --- | --- |
| RESOLVE | Propietario o responsable; primera respuesta y explicación obligatorias. Registra actor y ambas fechas, compara con el objetivo vigente, conserva incumplimiento y cierra ciclo y Case. |
| PAUSE | Propietario o responsable; primera respuesta previa, ciclo activo, sin incumplimiento y tiempo consumido dentro del presupuesto. Exige motivo cerrado y justificación. No permite otra pausa simultánea. |
| RESUME | Propietario o responsable; pausa activa. Consolida únicamente BusinessHours.diff de la pausa y calcula el objetivo desde el instante efectivo con el presupuesto restante. |
| REOPEN | Responsable, Case y ciclo resueltos, motivo obligatorio. Lee la política vigente de la prioridad actual y crea el ciclo siguiente; no modifica el anterior ni la primera respuesta. |
| CHANGE_PRIORITY | Responsable, otra prioridad válida y motivo. Puede actuar también sobre un Case resuelto. Conserva la política y los objetivos del ciclo actual; la nueva prioridad se usa en la siguiente reapertura. |
| REASSIGN | Responsable, destino de atención autorizado y motivo. No cambia objetivos, presupuesto, política o calendario. |

Los motivos de pausa admitidos son PendingCustomer (información pendiente del cliente) e InternalDependency (dependencia interna). Los demás valores se rechazan en servidor.

## Consumo y pausas

Al pausar se suma al consumo consolidado el tiempo laborable entre el comienzo del tramo activo y el instante efectivo de pausa. Mientras el ciclo está pausado no se consume presupuesto. Reanudar conserva ese consumo, suma el tiempo laborable excluido y abre otro tramo activo. El objetivo inicial no cambia y el objetivo vigente queda registrado junto con el anterior en evidencia.

Se admite pausar en la frontera exacta del objetivo si aún no hay incumplimiento; puede quedar presupuesto cero. En ese caso reanudar usa nextStartDate como frontera efectiva sin conceder minutos adicionales. La prueba preparada debe contrastarlo con el calendario nativo.

Resolver durante una pausa la finaliza dentro de la misma transacción: consolida el intervalo excluido, reanuda en el instante efectivo y resuelve sin añadir consumo por ese tramo de duración cero. La evidencia RESOLVE conserva el comienzo de la pausa y sus totales; no es una pausa abierta olvidada.

La bandera Breached__c es persistente. Se reconoce un objetivo superado en una actuación válida y nunca se limpia por pausar, reasignar, cambiar prioridad o resolver. Intentar una pausa tardía se rechaza sin hechos parciales; el objetivo original permite reconocer después el incumplimiento. El candidato de vencimientos y supervisión registra el incumplimiento en un hecho independiente e inmutable; no necesita actualizar esa bandera ni reescribir ciclos cerrados. Véase [DEADLINES.md](DEADLINES.md).

## Transacción y protección

El servicio bloquea primero Case y después el ciclo. Revalida permiso, ámbito, estado y versión dentro de la transacción. La clave persistente incluye actor y huella de todos los parámetros relevantes, incluidos motivo de pausa y nueva prioridad. Un reintento exacto recupera el resultado sin duplicar hechos; una pantalla obsoleta recibe conflicto.

Estado de Case, ciclo y evidencia se confirman juntos. El savepoint revierte cualquier fallo, también si Flow captura el error. El trigger de ciclos compara filas exactas propuestas por el servicio, sin interruptor público. Prohíbe modificación o borrado genéricos; los ciclos resueltos no se vuelven a escribir. La prueba de fallo de evidencia usa una inyección privada accesible solo a tests y no constituye una API operativa.

Los eventos guardan ciclo, contenido, actor, fecha original, fecha efectiva, versión y detalle de transición: estados, objetivos antes/después, comienzo y motivo de pausa, consumo, tiempo excluido, incumplimiento y prioridad. Los intervalos históricos no se sustituyen al iniciar una pausa posterior.

## Interfaz y límites de aceptación

Gestión del caso incorpora las nuevas operaciones, entradas de motivo/prioridad y consulta del ciclo vigente y de todos los ciclos anteriores. El consumo mostrado es consolidado al pausar o resolver, no un contador programado. El motivo y la resolución quedan accesibles en historial. Los controles de servidor son obligatorios aunque la pantalla muestre una operación no permitida para un actor.

La implementación está compilada y probada en el entorno vinculado: 56 pruebas Apex, recorrido API y pantalla con perfiles mínimos, publicación v2 y pausa laborable positiva. La concurrencia dispone de correlación de solicitudes y trazas nativas, separada de los pasos secuenciales de preparación. FINAL_ACCEPTANCE y ACCEPTANCE delimitan resultados, contexto y el criterio de volumen confirmado el 7 de diciembre; V1 sigue abierta.
