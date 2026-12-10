# Evidencia de las funcionalidades

## Corrección local de mensajes y comparación XML · 2026-12-10

Base revisada: d4746e39baba6ba42acc4d3202260dcf6de44655, main y remoto esperado; árbol inicial limpio. Resultado actual: 92 pruebas, análisis de 17 archivos Apex/199 XML y contraste parcial de 203 XML; conversión auténtica de 89 archivos/198 miembros y aceptación local correctas. La regresión reprodujo primero la aceptación indebida del intercambio Help/SubjectInput; tras corregirlo, la copia reordenada se rechaza y el orden original pasa. Un fallo conserva paquete y recibo válidos anteriores; CRLF/LF y concesiones independientes reordenadas siguen siendo equivalentes.

Se corrigen siete mensajes Apex y el errorMessage del ensayo de recuperación, conservando condiciones, permisos, claves, códigos y regla inactiva. STATUS registra por separado los comandos y la evidencia privada de esta corrección. Los resultados siguientes pertenecen a revisiones anteriores: se mantienen los 18 criterios, recibos, huellas y fecha de las 56 pruebas Apex históricas. No se ejecutó Salesforce ni se desplegó este árbol.


## Revisión editorial anterior publicada en d4746e3 · 2026-12-10

Base revisada: 9219348745f6861cf945c6c0ea424e2e8bca293e, main y origin del repositorio esperado; árbol inicial limpio. Esta revisión ejecuta 88 pruebas locales, sintaxis de 17 Apex/199 XML, control parcial de 203 XML y conversión física validada de 89 archivos/198 miembros. Las regresiones nuevas cubren paquetes incompletos, conservación de evidencia válida, aceptación local e identificación segura de datos ficticios. STATUS separa cada comprobación y LOCAL_REVIEW detalla etiquetas actuales frente a las observadas históricamente.

Los 81 resultados locales, 56 Apex, 18 criterios y 200 escalados del cierre técnico del 7 de diciembre siguen ligados a sus fuentes y recibos originales, publicados en la base indicada. No se ejecutan Salesforce, despliegue, interfaz ni producción autónoma en esta revisión; los logs nuevos permanecen privados en .local/editorial-review. La retirada específica de capacidad del 5 de diciembre es un antecedente concluido, sin autorización vigente ni nuevas operaciones.


## Consolidación y aptitud para cierre · 2026-12-07

La referencia pública 3a9dd13 contiene los ensayos del 2026-12-05. La auditoría por archivo reproduce la discrepancia de 14 finales CRLF/LF y demuestra contenido publicado equivalente; conserva un archivo LWC adicional. Los nuevos recibos de ámbito 3 inventarían 278 archivos con hashes canónicos/crudos: 81 comprobaciones locales y 56 Apex aprobadas, manifiesto Succeeded y fuentes coincidentes.

Los 200 escalados Response de la cohorte original fueron producidos por Scheduled a las 09:05:11–09:05:23 UTC y confirmados por otro barrido a las 09:10:03–09:10:13. Cada trabajo completó 22 lotes, sin errores. Casos y hechos permanecen iguales. Tras el nuevo despliegue se reinstalaron doce franjas y se observaron barridos correctos a las 09:25 y 09:30 UTC.

SOURCE_PROVENANCE, VOLUME_ACCEPTANCE y TECHNICAL_CLOSURE detallan correspondencia, procedencia y conclusión. La matriz tiene 18 criterios completos y readiness=ready-for-technical-closure, sin pendientes técnicos. Los registros históricos siguientes conservan sus propios contextos y fechas.


## Registro histórico publicado: consolidación del 2026-12-05

Los resultados operativos anteriores están publicados en 128efb07deeaeaefa22b2ba721e5e45ee1ed0dc8. Los apartados históricos que siguen describen sus respectivos estados de ejecución; no representan los pendientes actuales. Esta revisión añade 70 comprobaciones locales, 17 Apex/199 XML, estructura parcial de 203 XML, conversión y un manifiesto final Succeeded con 56 pruebas Apex de las cuatro clases. La huella exacta y los contextos de ensayo/restauración están en [FINAL_ACCEPTANCE.md](FINAL_ACCEPTANCE.md).

La pausa positiva excluyó 3 minutos laborables reales después de 2 consumidos; el objetivo inicial permanece y el restante se contrastó con BusinessHours nativo. El fallo DML controlado de un candidato produjo una ejecución Scheduled parcial y permitió al sano continuar; la recuperación y restauración se documentan separadas. Seis familias de carreras tienen resultado correcto y solapamiento nativo observado con 136 logs completos y hashes; no se deduce de los intervalos del cliente.

La cohorte original de 200 conserva el objetivo del lunes 7 de diciembre a las 10:00 Madrid y continúa pendiente de producción/confirmación autónomas después de las 10:01. Los productores de los casos breves no sustituyen esa evidencia. La matriz ya no etiqueta todos los criterios como preparación; V1 sigue abierta.


## Registro histórico: capacidad y contraste real · 2026-12-05

Referencia de partida: fec929ffac1546fde4ef33221234fd52c7e839d7. El respaldo delimitado del entorno anterior se revalidó contra el destino vivo: identidad/procedencia, 562 filas, configuración y contenidos de metadatos coincidentes. Dos copias privadas verifican los 329 archivos y ZIP sin discrepancias; permanecen los límites de catálogo e historia nativa descritos en CAPACITY_DECISION.

La retirada específica autorizada de p10-dev quedó confirmada por eliminación de su registro activo y estado Deleted de su procedencia. La cuota pasó de cero a una plaza libre y se conservaron p10-validation y p09-validation activos con sesiones comprobadas. No se modificaron repositorios, autenticaciones ni valores predeterminados. La plaza se utilizó para el entorno propio de atención; Organization, cuenta técnica, Dev Hub y creador quedaron vinculados y contrastados. Cinco licencias Salesforce totales y una usada antes de actores.

El manifiesto nativo terminó Succeeded y produjo los dos hitos esperados. Los seis contrastes adicionales se ejecutaron en el mismo destino antes del despliegue operativo, con datos ficticios y marcas de servidor. Se preservaron inicio al minuto, frontera inclusiva, hitos históricos al reabrir/cambiar versión y rollback de terminaciones. IsStopped desplazó el objetivo abierto 41 segundos, frente a los 60 entre sus marcas efectivas de minuto; la respuesta completada quedó idéntica. La decisión mantiene BusinessHours como única autoridad operativa. [NATIVE_EVALUATION.md](NATIVE_EVALUATION.md) contiene el procedimiento y sus límites.

La lectura real de BusinessHoursSettings confirmó la jornada Madrid lunes–viernes 09:00–17:00 y la asociación exclusiva de los dos festivos de atención v1. Default mantiene su semana y zona anteriores. Regresión local: 53 pruebas, 17 Apex, 183 XML, contraste parcial de 187 XML y conversión correctos. Esta comprobación local no ejecuta la lógica Apex. La evidencia de compilación y aceptación vigente se registra en STATUS y ACCEPTANCE, separada de estos ensayos nativos.

## Registro histórico: validación operativa real publicada · 2026-12-05

El manifiesto final quedó Succeeded con 54 pruebas Apex de las cuatro clases y huella igual a las fuentes verificadas. Regresión local final: 64 comprobaciones; 17 Apex, 190 XML, contraste parcial de 194 XML y conversión. Los fallos previos permanecen privados y no se confunden con recibos correctos.

Se prepararon tres actores Minimum Access - Salesforce sin duplicar identidades, asignaciones ni colas al repetir. Cuatro de cinco licencias utilizadas. Se comprobaron cuatro categorías API, reintentos, diez operaciones con dos ciclos, doce rechazos directos sin cambios y pares de clientes paralelos con resultados compatibles. El solapamiento interno y la recuperación operativa siguen pendientes.

La publicación v2 conservó todos los componentes v1 y Default. Metadata API recuperó ambas jornadas y sus asociaciones exclusivas; v2 incorpora el festivo ficticio 2027-01-07. Casos y ciclos anteriores conservan sus instantáneas, objetivos y primera respuesta; la reapertura usa v2.

En la pestaña original de proyectos, tres identidades mínimas completaron creación, toma, respuesta, pausa/reanudación, resolución, prioridad, reapertura y reasignación. Se observó el rechazo de reapertura por agente, la paginación real de supervisión y la salud técnica del responsable. La comparación final confirmó diez versiones, dos ciclos resueltos y todos los campos persistidos y hechos anteriores intactos; las fórmulas de contexto se identifican aparte.

Dos franjas finales autónomas a las 19:40 y 19:45 UTC completaron 22 lotes cada una sin errores sobre más de 200 ciclos; la cohorte de 200 conserva sus objetivos. La generación de sus escalados requiere el vencimiento real del 2026-12-07 10:00 Madrid y un barrido programado posterior de confirmación. STATUS y ACCEPTANCE conservan esa espera y los demás pendientes; V1 sigue abierta.

## Registro histórico: corrección de evidencias y preparación de Aceptación integral · 2026-12-05

main local y remoto se contrastaron en b5fcec76acecc3349f4b4eb418557a0388082855. Las funcionalidades operativas están publicadas; los cambios de esta fase no se han enviado ni preparado en staging. La matriz vigente está en [ACCEPTANCE.md](ACCEPTANCE.md) y el estado en [STATUS.md](STATUS.md).

Ocho regresiones nuevas reprodujeron la aceptación incorrecta de procedencias manuales, desconocidas o incoherentes y la ausencia de separación productor/confirmación. Dos regresiones posteriores detectaron contadores de disparos y ScheduledApex terminado antes de la ejecución. Se corrigieron y aprobaron. La captura recupera ahora todos los IDs referenciados, trabajos Batch y ScheduledApex, clases y triggers nativos, identidad/organización y fechas. No se presentan fixtures locales como observación autónoma.

Resultado local: 53 comprobaciones; análisis de 17 archivos Apex y 183 XML; estructura parcial de 187 XML y conversión correcta. El nuevo ejecutor de aceptación conserva logs y huella de fuentes; la matriz cubre 18 criterios. Compilación, Apex, API, interfaz, carreras y scheduler reales de atención siguen sin ejecutarse. No hay vínculo de atención y no se reconsultó cuota sin indicio de cambio.

Se verificó y respaldó en lectura el candidato p10-dev, tras autorización específica del alcance delimitado. La copia privada externa contiene fuentes del cierre, Metadata API Succeeded, 562 filas comerciales y referencias autorizadas. Se comprobaron todas las páginas, incluidos 253 P10_Request en dos páginas, y 13 páginas de JSON original con valores coincidentes. ZIP legibles, 76 JSON analizados y 329 huellas SHA-256 sin discrepancias. El inventario de archivos y adjuntos fue cero.

La integridad identificó 34 PricebookEntry con 68 referencias a 17 productos y dos listas no recuperados por queryAll; ninguna línea de oportunidad o presupuesto del grafo las utiliza. Queda una referencia de perfil AutomatedProcess no recuperada y 34 referencias a OpportunityHistory fuera del alcance exportado. Los diagnósticos se conservan. No se promete restauración idéntica ni importación de historia protegida. No se modificaron datos, actores o permisos del entorno anterior ni se retiró ningún entorno.

La revisión editorial abarca todos los materiales propios publicables y conserva licencias y referencias legítimas. Los datos e IDs privados del respaldo no se incorporan al repositorio. La V1 sigue abierta. Los apartados posteriores describen observaciones históricas, no la publicación o aceptación actuales.

## Registro histórico de Vencimientos y supervisión · 2026-12-05

Estado anterior a su publicación posterior en b5fcec7; las referencias y cantidades siguientes se conservan como hechos fechados.

main local y remoto contrastados en lectura: 7a905c298ae3d699f84c3e129a59be27bbc0d02a. El ciclo de resolución está en esa referencia; la detección de vencimientos y supervisión permanece sin staging, commit ni push. No existe vínculo privado de organización propia. No se ha repetido el inventario ni ejecutado retirada, desactivación o reutilización de entornos anteriores.

Se implementaron detector, hecho único de escalado, programación de conjunto, lotes y recuperación, permisos técnicos separados y supervisión con listas y Flow. Las tres comprobaciones iniciales de ausencia de recursos nuevos fallaron antes de implementar. Después se ampliaron los contratos de persistencia, permisos y evidencias.

Resultados locales: 39 comprobaciones aprobadas; análisis gramatical de 17 archivos Apex y 183 XML; contraste parcial de 187 XML y conversión del manifiesto correctos. La llamada de estado técnico sin vínculo fue rechazada antes de acceder a Salesforce. No se registran estos resultados como lógica Apex ejecutada.

P11DeadlineTest contiene 16 escenarios preparados. El test de locator con 200 casos no equivale a veinte transacciones Batch reales. scripts/processor.cjs prepara cohorte, instalación idempotente y captura que exige origen Scheduled, continuidad y escalados únicos; scripts/processor-races.cjs conserva intervalos y resultados sin afirmar solapamiento interno. Ninguno se ha ejecutado contra el destino propio.

Apex, API, carreras reales, interfaz, asociaciones nativas de festivos y demostración autónoma permanecen pendientes. El alcance editorial incluye todos los archivos propios publicables, instrucciones, plantillas, scripts y metadatos; se conservan licencias y referencias legítimas. [STATUS.md](STATUS.md) es el estado vigente; los apartados posteriores conservan observaciones históricas con sus cantidades originales.

## Ampliación local de Ciclo de resolución · 2026-12-05

La decisión vigente limita el entorno a la cuenta Developer existente y permite desarrollar el ciclo de resolución sin esperar plataforma. La revisión de recursos se realizó una vez: cuota simultánea 3/3 ocupada y licencias Developer 4/4; p09-validation 4/5, p10-dev y p10-validation 2/2. Procedencia, caducidad y resultados nuevos se conservan en .local/runs/2026-12-05-e2-1796475570845.

El candidato p10-dev se contrastó en lectura y contiene 50 oportunidades, 46 presupuestos, 69 líneas, 6 productos, 7 aplicaciones y 30 filas de evidencia de aplicación. Se consultó el cierre documentado del entorno anterior. No se respaldó, borró, desactivó ni sobrescribió ningún entorno. La propuesta incluye límites de restauración histórica; no equivale a una retirada aprobada.

Se implementaron el modelo de ciclos, sus guardas, resolución, pausas, reanudación, reapertura y prioridad. El Flow incorpora las actuaciones y la consulta de ciclos. El runner HTTP añade pausa frente a resolución y dos reaperturas, manteniendo explícitos los pasos secuenciales de preparación.

Resultados ejecutados: npm test, 31 aprobadas; análisis de 8 archivos Apex y 105 XML; contraste parcial Metadata y conversión local correctos. Las regresiones nuevas fallaron primero por ausencia de modelo, acciones y guardas, y aprobaron después de implementarlos. No se presentan estas pruebas como ejecución de la lógica Apex.

P11ResolutionTest prepara fronteras de minuto, resolución puntual y tardía, pausa dentro/fuera de jornada, festivo, fin de semana y horario estacional, permisos, modificación directa, reintentos, versión obsoleta, cambio de prioridad, reasignación, reaperturas sucesivas y rollback de caso/ciclo/evidencia. Sigue sin ejecutarse en Salesforce. Publicación incremental v2, pruebas reales API/interfaz y carreras siguen pendientes. La V1 no está cerrada.

## Revisión previa de 2026-12-05

Repositorio local en main, remoto origin existente y commit base 8b21b268f27bed4c684ed9204d048fb2222e6bdf. Se conserva el cambio previo de .forceignore. No se ejecutan staging, commits ni push en esta revisión.

La consulta actual de autenticaciones, Organization, límites y ScratchOrgInfo confirma un Dev Hub autenticado, tres scratch orgs activas, ninguna de este proyecto y cero plazas simultáneas. La cuota diaria conserva seis disponibles. La evidencia nueva está separada en .local/runs/2026-12-05-1796473485900.

Playwright se conectó a la pestaña existente de Salesforce. Se comprobó visualmente que Dev Hub ya estaba activado; no se modificaron opciones. Esta lectura de configuración corresponde al Dev Hub existente y no acredita una instalación de atención ni demostración funcional de sus actores.

El endpoint UserInfo respondió correctamente con la autenticación inspeccionada. Se utiliza para contrastar la identidad real de cada sesión antes de mutar; no se confunde consultar un registro User con ser ese usuario. Los identificadores y datos personales de la respuesta no se incluyen en materiales publicables.

| Comando o comprobación | Resultado observado | Límite |
| --- | --- | --- |
| npm test | 26 aprobadas, 0 fallidas | Herramientas, contratos y sintaxis locales. |
| npm run verify | 6 archivos Apex y 73 XML correctos | No compila semánticamente en Salesforce. |
| npm run verify:metadata | Aprobado en el subconjunto contrastado | No sustituye Metadata API real. |
| npm run convert | Conversión correcta a una carpeta nueva | No hay despliegue. |
| Publicación de calendario | Metadatos v1 coherentes; fixtures v2 con otro horario y zona aceptados | No se publicó v2 ni se compararon casos persistidos. |
| Permisos estándar | Concesiones explícitas en ambos permission sets; prueba Apex preparada | Acceso efectivo y validez de despliegue pendientes. |
| Evaluación nativa | Se rechazan evidencias incompletas y decisiones de otro orgId | No hay evaluación de atención ejecutada. |
| Resultado de despliegue | Pruebas rechazan Failed, InProgress y éxito parcial | No hay un job de instalación del servicio. |

Las regresiones nuevas se ejecutaron primero con ausencia de implementación y detectaron los fallos previstos. Se volvieron a ejecutar tras las correcciones y aprobaron. No se registran esas pruebas locales como ejecución Apex, API, interfaz o carreras.

Esta revisión inicial mantenía el ciclo de resolución condicionado a la aceptación del alta y la primera respuesta. Esa planificación está sustituida por el desarrollo local independiente y el uso exclusivo de los recursos existentes descritos en [DEV_HUB.md](DEV_HUB.md).

El alcance editorial actual comprende todos los materiales propios publicables, incluidas instrucciones, nuevas herramientas, pruebas y documentación. Se excluyen .local, .git y dependencias de terceros; se conservan licencias y referencias legítimas. No se afirma revisión de organizaciones o artefactos remotos no inspeccionados.

## Registro inicial de 2026-12-04

Los resultados siguientes se conservan como hechos históricos de la apertura del proyecto. El remoto y el commit existentes hoy se describen en la revisión actual.

Fecha: 2026-12-04. Los identificadores y las salidas íntegras permanecen exclusivamente en .local y no se incluyen en este documento.

### Inspección y recursos

Se verificó la raíz de proyectos antes de crear la carpeta del repositorio. Git se inicializó en main sin remoto ni commits. Se consultó el estado del repositorio anterior y se mantuvo su separación.

Las consultas de Organization, límites del Dev Hub y ScratchOrgInfo acreditan tres organizaciones activas y ninguna plaza disponible. El intento mediante el aprovisionador se detuvo con “Sin cuota disponible: ActiveScratchOrgs”. La cuota diaria estaba disponible. No se intentó resolver el bloqueo eliminando o modificando recursos anteriores.

Las evidencias privadas incluyen initial-inspection.json, resource-check.json, scratch-org-info.json y provision-quota.json. No se generó una vinculación environment.json ficticia.

### Resultados locales

| Comando | Resultado | Alcance |
| --- | --- | --- |
| npm test | 16 aprobadas, 0 fallidas | Controles locales y contratos de configuración. |
| npm run verify | 6 archivos Apex y 73 XML analizados | Sintaxis y formato; no compilación semántica. |
| npm run verify:metadata | Sin elementos desconocidos en el subconjunto contrastado | Esquema parcial, con compatibilidad documentada; no XSD completo. |
| npm run convert | Conversión correcta | Metadata API local; sin organización ni despliegue. |
| Cobertura focalizada guard.cjs | Líneas 100 %, ramas 96,15 %, funciones 100 % | Solo el control de identidad y cuota. |

Las primeras pruebas detectaron la ausencia del servicio y de la protección de evidencia. Las pruebas del control de entorno también fallaron por falta de implementación antes de incorporarla. Los comandos posteriores aprobaron los mismos contratos. No se crearon commits de esos estados.

### Salesforce y demostración pendientes

No existen resultados de despliegue, tests Apex, calendario nativo, capacidades de Entitlements/Milestones o carreras del servicio. Tampoco existe una demostración de pantalla. Estos apartados no se sustituyen con una simulación local.

Para la demostración real, conservar por separado: inspección de capacidades; resultado del proceso mínimo y sus CaseMilestone; despliegue y compilación; pruebas Apex; identidades y licencias; creación por interfaz y API; rechazo de entradas no autorizadas; primera respuesta única con contenido y fechas; reasignación sin recálculo; comparación tras nueva política; respuestas paralelas y verificación persistida.

Los scripts de setup y demo utilizan claves o identidades estables y consultas previas. El runner de carreras genera un directorio diferente por ejecución. Las herramientas de guardado conservan versiones previas de las salidas.

### Alcance editorial

La revisión comprende README, AGENTS.md, documentación, configuración, manifiestos, metadatos, clases, triggers, scripts y pruebas propios. Se comprueban redacción técnica neutral y ausencia de firmas, atribuciones, relatos internos, datos privados y credenciales. Las dependencias y sus licencias se conservan. No se afirma revisión de organizaciones, historial o superficies remotas que no se han inspeccionado.
