# Estado de las entregas

Fecha: 2026-12-05, Europe/Madrid. La validación anterior está publicada en 128efb07deeaeaefa22b2ba721e5e45ee1ed0dc8; esta revisión conserva esos resultados y añade ensayos finales. Solo los cambios posteriores a esa referencia permanecen sin staging, commit ni push. La V1 sigue abierta.

## Estados separados

| Área | Implementado | Comprobado localmente | Comprobado en Salesforce | Aceptación pendiente |
| --- | --- | --- | --- | --- |
| Entrega 1 | Creación, clasificación, cuatro colas, toma y primera respuesta | Contratos y análisis correctos | Apex, API idempotente y Flow con agente mínimo; creación operativa separada del tipo de ensayo | Sin pendiente específico; volumen compartido aún abierto |
| Entrega 2 | Resolución, pausas, reanudación, prioridad, reapertura y reasignación | Contratos y guardas correctos | API/pantalla con tres identidades; pausa positiva real de 3 minutos con 2 consumidos, cálculo nativo y resolución puntual; cierres tardíos aislados | Sin pendiente específico; restauración comprobada |
| Entrega 3 | Detector, escalados, lotes, scheduler, incidencias y supervisión | Procedencia, recuperación y regresiones correctas | Franjas autónomas completas; fallo real de candidato y continuidad del sano; trazas nativas de seis familias de carreras | Producción y confirmación programadas de los 200 casos después de su objetivo |
| Entrega 4 | Matriz con cuatro estados, recibos exactos y reproducción | 70 comprobaciones; 17 Apex, 199 XML; contraste parcial de 203 XML; conversión | Manifiesto final Succeeded; 56 pruebas Apex de cuatro clases sin fallos; mismo destino P11 | Observación temporal de volumen; no cierra V1 |
| Preservación | Respaldo delimitado, segunda copia y retirada exclusiva completada | 329 hashes coincidentes en cada copia; ZIP y páginas comprobados | p10-dev retirado en la fase publicada; otros recursos conservados | No repetir retirada ni intervención ajena |
| Contraste nativo | Seis reglas ensayadas antes de instalar el producto | Artefactos y hashes del mismo destino | Cinco soportes observados y diferencia de precisión IsStopped; BusinessHours elegido | No se extrapola a una imposibilidad general de Salesforce |

## Evidencia real por categoría

| Categoría | Resultado y alcance |
| --- | --- |
| Local | 70 comprobaciones aprobadas con fuentes estables; sintaxis 17 Apex y 199 XML; estructura parcial de 203 XML; manifiesto convertido |
| Compilación y despliegue | Succeeded, done y success verdaderos; huella operativa 8ada611cad2f429b32a7f621960a547d678c4418659e307aa73f1f07e82cdd17 idéntica a regresión local; recibos fallidos y anteriores conservados |
| Apex | 56 pruebas sin fallos: P11CaseServiceTest, P11CalendarTest, P11ResolutionTest y P11DeadlineTest |
| API e interfaz publicadas | Cuatro clasificaciones, diez operaciones, dos ciclos, tres actores Minimum Access - Salesforce y doce rechazos directos sin cambios; Flow integrado, historial y supervisión paginada |
| Calendarios/versionado | V1 y Default conservados; v2 independiente con festivo ficticio 2027-01-07; historia y primera respuesta originales preservadas |
| Pausa positiva | Tipo aislado validation_v3; 120000 ms consumidos, 180000 ms excluidos, 480000 ms restantes; objetivo inicial 20:45 y vigente 20:48 UTC; resolución puntual; BusinessHours.diff/addGmt sobre datos persistidos |
| Incidencia real | Barrido Scheduled parcial: 219 candidatos, un fallo DML nativo de candidato y sano producido en el mismo barrido; Batch Completed sin errores; regla inactiva y recuperación enlazada Scheduled de las 20:55 UTC; 22/22 lotes y cero fallos |
| Concurrencia | Seis familias con resultado correcto y solapamiento de métodos nativos observado; 136 logs completos con hashes y contexto. No se afirma medir la concesión exacta del bloqueo |
| Programación | Doce franjas P11 reinstaladas tras el manifiesto final; grafo productor anterior archivado antes de detenerlas. El barrido Scheduled de las 20:55 UTC acredita continuidad posterior |
| Volumen | Cohorte original 200 casos, objetivos/propietarios/prioridades/versiones conservados; aún no vencida el 2026-12-05; no acredita 200 escalados |

## Correcciones de esta revisión

La selección de política puede limitarse a un tipo de registro configurado, sin cambiar Active=v2. CREATE fija el tipo P11_Operational y mantiene huellas de reintento anteriores; el tipo P11_Validation usa únicamente validation_v3. Se corrigieron los intentos fallidos de metadatos de la regla temporal y selección implícita de tipo; las transacciones fallidas permanecen conservadas y las dos regresiones Apex nuevas aprobaron.

La matriz distingue comprobado, limitado, pendiente de observación y fallido corregido, con evidencia y contexto. El reporte conserva esos estados. La huella operativa de ámbito 2 excluye solo la matriz documental y registra su hash separado; mantiene en su ámbito todo código, metadato, configuración restante, herramienta y prueba.

[FINAL_ACCEPTANCE.md](FINAL_ACCEPTANCE.md) contiene los recibos concretos, límites y procedimiento de continuación; [ACCEPTANCE.md](ACCEPTANCE.md) y config/acceptance-plan.json son la matriz coherente. La consulta de un recibo no vuelve a autenticar una sesión.

## Pendiente temporal y conservación

Los 200 casos mantienen respuesta objetivo 2026-12-07 09:00 UTC, lunes 7 a las 10:00 Europe/Madrid; primer minuto de incumplimiento 10:01 Madrid. Después debe completarse un productor Scheduled y otro barrido programado de confirmación. Ejecutar sf:processor -- capture-volume, exigir 200 hechos únicos y procedencia por cada Run__c, cero errores y campos originales iguales. producingRuns y confirmation se registran por separado. No crear otra cohorte, adelantar fechas ni sustituir productores por ejecuciones manuales.

Se conservan organización, tres actores, cuatro de cinco licencias utilizadas, políticas/calendarios publicados y todas las evidencias previas. La asignación temporal del ensayo se retiró y las cuatro trazas propias finalizaron, comprobadas en vivo según su registro privado. No se interviene en P10, P09, respaldos ni Trailhead. Ningún recibo ni runner declara la aceptación global; V1 permanece abierta.
