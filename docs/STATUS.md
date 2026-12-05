# Estado de las entregas

Fecha de comprobación: 2026-12-05, Europe/Madrid. Rama main, remoto origin existente y referencia base 6e11b7d. Los cambios de esta fase permanecen locales, sin staging, commits ni push.

## Estados separados

| Área | Implementado | Comprobado localmente | Comprobado en Salesforce | Aceptación |
| --- | --- | --- | --- | --- |
| Entrega 1 | Candidato de creación, clasificación, toma y primera respuesta | Contratos, configuración, sintaxis y conversión | Sin destino P11; no compilado ni ejecutado | Pendiente |
| Entrega 2 | Ciclos, resolución, pausas, reanudación, reapertura, prioridad e interfaz Flow | Contratos, protección declarada, sintaxis y conversión | Sin destino P11; pruebas Apex preparadas | Pendiente |
| Recursos | Restricción privada a cuenta existente | Guarda que rechaza otro Dev Hub | Procedencia, cuotas y licencias actuales leídas | No se retiró ningún recurso |

## Capacidad y cuenta existente

Una revisión de autenticaciones y registros concretos del Dev Hub confirma ActiveScratchOrgs 3/3 ocupadas; DailyScratchOrgs 6 disponibles. No hay organización P11. La cuenta Developer tiene 4/4 licencias Salesforce ocupadas; p09-validation 4/5, p10-dev 2/2 y p10-validation 2/2. No se presuponen usuarios adicionales ni se usa administración como prueba de permisos restringidos.

Solo se utiliza esta cuenta y su Dev Hub. .local/resource-scope.json fija su identidad comprobada y los scripts rechazan otro. No se solicitan nuevas cuentas ni servicios de pago. La propuesta, sin ejecución, sobre p10-dev y el respaldo necesario está en [DEV_HUB.md](DEV_HUB.md).

## Desarrollo de la entrega 2

Se añade P11_ResolutionCycle__c con clave única, estado y snapshots. La creación del caso inicia el primer ciclo en el mismo agregado transaccional. Resolver exige primera respuesta y explicación, conserva ambas fechas y actor y registra resultado puntual o tardío. Pausar exige motivo cerrado, justificación y ausencia de incumplimiento; reanudar conserva consumo y excluye exclusivamente tiempo laborable. Resolver durante una pausa la finaliza atómicamente.

Reabrir exige responsable y motivo, crea otro ciclo con política vigente y preserva primera respuesta y ciclos resueltos. El cambio autorizado de prioridad conserva la política abierta y afecta a la siguiente reapertura. Reasignar no recalcula objetivos. Los ciclos resueltos, sus datos y las evidencias quedan protegidos contra edición directa y borrado.

Se mantiene bloqueo Case → ciclo, versión global observada e idempotencia. Flow muestra ciclo vigente, prioridad actual, objetivos e historial e incorpora las cinco actuaciones nuevas. No hay LWC, segundo motor ni programación por caso.

## Comprobaciones ejecutadas

npm test: 31 comprobaciones locales aprobadas. npm run verify: cinco clases y tres triggers analizados; 105 XML bien formados. El contraste parcial de Metadata se ha ejecutado y la conversión del manifiesto es correcta. Estos resultados no equivalen a compilación semántica ni pruebas Apex.

P11ResolutionTest contiene escenarios de respuesta previa, explicación, permisos, frontera de minuto, resolución tardía, pausa duplicada y tardía, reanudación, fin de semana, festivo, horario estacional, reapertura sucesiva, cambio de prioridad, reasignación, versión obsoleta, modificación directa y reversión del agregado ante fallo de evidencia. Está preparado, no ejecutado.

El runner HTTP queda ampliado a toma, respuesta, pausa frente a resolución y dos reaperturas concurrentes, con verificación de hechos persistidos y ciclo anterior. Los pasos de preparación y cierre secuencial se identifican aparte. No se han ejecutado esas carreras ni demostración de interfaz.

## Pendientes concretos

No se ha realizado compilación semántica, despliegue, evaluación nativa completa, pruebas Apex, publicación incremental v2, pruebas operativas API, interfaz ni concurrencia en P11. La arquitectura continúa provisional en los puntos no contrastados. El snapshot de calendario conserva información publicada y observada; la correspondencia real de todas las asociaciones debe validarse en plataforma.

La entrega 2 puede seguir desarrollándose localmente mientras termina la validación de la primera. Para aceptar funcionalidades y cerrar la V1 se exige la validación real. Vencimientos programados y escalado completo siguen en la entrega 3. La V1 permanece abierta.
