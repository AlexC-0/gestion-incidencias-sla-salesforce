# Estado de las entregas

Fecha: 2026-12-05, Europe/Madrid. Referencia de partida fec929ffac1546fde4ef33221234fd52c7e839d7. Los cambios permanecen locales, sin staging, commit ni push. La V1 sigue abierta.

## Estados separados

| Área | Implementado | Comprobado localmente | Comprobado en Salesforce | Aceptación pendiente |
| --- | --- | --- | --- | --- |
| Entrega 1 | Creación, clasificación, cuatro colas, toma y primera respuesta | Contratos y análisis correctos | Apex, API repetida y creación/toma/respuesta en Flow con agente mínimo | Revisión integral y ensayos temporales operativos |
| Entrega 2 | Resolución, pausas, reanudación, prioridad, reapertura y reasignación | Contratos y guardas correctos | Apex; diez operaciones API; diez versiones y dos ciclos resueltos en pantalla con tres identidades | Exclusión positiva de pausa laborable observada fuera de tests y revisión integral |
| Entrega 3 | Detector, escalados, lotes, scheduler, incidencias y supervisión | Procedencia y regresiones correctas | Apex, barridos manuales completos; dos franjas autónomas con 22 lotes cada una; supervisión y paginación en pantalla | Escalados de los 200 casos tras vencimiento, recuperación real y solapamiento interno |
| Entrega 4 | Matriz, recibos vinculados, conservación histórica y reproducción | 64 comprobaciones, 17 Apex, 190 XML, contraste parcial de 194 XML y conversión | Manifiesto Succeeded, 54 pruebas Apex de cuatro clases sin fallos, API, interfaz y referencias nativas | Criterios temporales y de concurrencia restantes; no cierra V1 |
| Preservación | Respaldo delimitado, segunda copia y retirada exclusiva autorizada | 329 hashes coincidentes en cada copia; ZIP y páginas comprobados | p10-dev retirado; p10-validation y p09-validation conservados activos; P11 propio creado | Se conservan los límites de restauración conocidos |
| Contraste nativo | Seis reglas ensayadas antes de instalar el producto | Artefactos y hashes vinculados al mismo destino | Cinco soportes observados y diferencia de precisión de IsStopped; BusinessHours elegido como única autoridad operativa | No se extrapola el ensayo a una imposibilidad general de Salesforce |

## Instalación, identidad y correcciones

P11 dispone de organización Enterprise propia con ServiceCloud y Entitlements en el único Dev Hub existente. Se verificaron cinco licencias Salesforce totales y cuatro utilizadas: cuenta técnica, dos agentes y responsable. Los tres actores usan Minimum Access - Salesforce; identidad real de sesión, procedencia, perfil, rol y jerarquía están vinculados privadamente. Una segunda preparación conservó las mismas identidades, asignaciones y pertenencias directas a cuatro colas por actor.

Los roles nativos P11_Supervisor y P11_Agent permiten la actuación sobre el equipo con sharing. Las listas se comparten solo con roles P11 y excluyen casos sin versión operativa. P11_Inspect ofrece lectura técnica del modelo propio; no concede operación ni edición. Configure y Process mantienen sus funciones separadas. No se añadió un servicio de escritura sin sharing para eludir accesos.

Los intentos fallidos de despliegue y ejecución se conservaron. Se corrigieron BOM en Apex, restricciones de lookup no admitidas, fórmulas Text, columnas y audiencia de listas, layout, plantilla AppPage, recursos y navegación Flow, campos obligatorios de permisos, dependencias de ViewSetup y errores de compilación Apex. Los tests con SeeAllData aíslan sus fixtures de los casos operativos existentes y conservan sharing y USER_MODE; el lote productivo continúa sin filtro de prueba.

La prueba de pantalla detectó referencias de texto vacías que Flow no podía convertir a Id y contenido opcional vacío normalizado por DML. La entrada Flow normaliza referencias vacías, rechaza identificadores inválidos y llama al mismo servicio. El contenido vacío se normaliza antes de calcular la huella y preparar la evidencia exacta. Las guardas de hechos no se relajaron. El API mantiene sus identificadores tipados y rechaza relojes o campos ajenos al contrato.

El alojamiento anterior dejaba vacías las páginas del destino. Un componente mínimo usa el componente público lightning-flow para presentar los tres Flows existentes; no calcula objetivos ni contiene operaciones alternativas. La pantalla muestra política, calendario e historia legibles; las instantáneas completas y el API se conservan. Se comprobó el recorrido integrado en la aplicación P11.

Las peticiones REST fijan Sforce-Auto-Assign:FALSE para conservar el enrutado decidido en servidor. La cohorte solo suministra campos de entrada. Los rechazos previos se revirtieron completos y se recuperó la misma clave de cohorte, sin duplicados.

Database.executeBatch devolvió referencias de 15 caracteres. Las nuevas ejecuciones se convierten primero a Id para persistir 18. El lector conserva referencias históricas originales y calcula su representación canónica para buscar el trabajo nativo exacto; no sustituye productores, clases, propietarios ni fechas. Dos regresiones locales y aserciones Apex cubren este comportamiento.

## Evidencia real por categoría

| Categoría | Resultado y alcance |
| --- | --- |
| Local | 64 comprobaciones aprobadas con fuentes estables; sintaxis de 17 archivos Apex y 190 XML; contraste parcial de 194 XML; manifiesto convertido |
| Compilación y despliegue | Último manifiesto operativo Succeeded, done y success verdaderos; huella idéntica a las fuentes y regresión local; recibos anteriores conservados |
| Apex | 54 pruebas, cero fallos, en P11CaseServiceTest, P11CalendarTest, P11ResolutionTest y P11DeadlineTest |
| Calendarios | Metadata API recuperó jornadas, zonas y asociaciones de ambas versiones. V1 y Default conservan sus componentes; v2 añade el festivo ficticio 2027-01-07 |
| Versionado | Caso activo v1 conserva calendario y objetivo; ciclo cerrado conserva hechos y primera respuesta; reapertura y nuevos casos toman v2. Pausa/reanudación comprobadas con ambos calendarios fuera de jornada |
| API | Cuatro clasificaciones, toma/respuesta y repetición idempotente; recorrido de diez operaciones con tres actores y dos ciclos; comparación de objetivos, respuesta e historia |
| Permisos directos | Doce rechazos reales de acceso/actuaciones ajenas, reapertura/prioridad sin permiso, escrituras o borrado de hechos y operación técnica. Comparación íntegra antes/después sin cambios |
| Pantalla | Creación; toma con y sin texto opcional; primera respuesta; pausa/reanudación; resolución; rechazo de reapertura por agente; prioridad/reapertura/reasignación por responsable; resolución por segundo agente. Diez versiones y dos ciclos del caso principal confirmados en datos |
| Historia de pantalla | Todos los campos persistidos del ciclo cerrado, hechos anteriores y primera respuesta permanecen iguales. CurrentPriority y Exceeded son fórmulas de consulta y se distinguen de los hechos almacenados |
| Supervisión | Dos páginas reales de 25 casos del agente; estado técnico del responsable muestra 12/12 franjas, origen Scheduled, trabajo Completed y revisión real. Apex cubre ámbitos, estados y paginación adicional |
| Clientes paralelos | Toma, respuesta, pausa frente a resolución y dos reaperturas: un único resultado compatible por versión e historia conservada. No se instrumentó el solapamiento interno del servidor |
| Procesador frente a actuación | Dos lanzamientos/capturas: RESOLVE y PAUSE frente a barridos manuales completos, con estados y referencias reales. No prueban coincidencia de los bloqueos ni producción autónoma |
| Scheduler final | Dos franjas reales, 19:40 y 19:45 UTC: trabajos nativos Completed, 22/22 lotes por barrido, cero errores y cohorte sin cambios. No produjeron escalados aún no vencidos |
| Volumen | 200 casos ficticios High, claves únicas, fechas de servidor y objetivos conservados. El objetivo de respuesta es 2026-12-07 10:00 Europe/Madrid; generación y confirmación de 200 escalados siguen pendientes |

Los artefactos permanecen en .local: deploy-result.json, acceptance/local-latest.json, native-compatibility.json, architecture-decision.json, demo-result.json, lifecycle, races, processor-races y acceptance. Los recibos de API preparados durante cambios de fuentes tienen contexto temporal separado; no se atribuyen a una única instalación inmutable. El recibo final de despliegue sí está vinculado exactamente al candidato actual.

## Preservación y próximos pasos

CAPACITY_DECISION registra las 562 filas, configuración, páginas completas y límites del respaldo P10. Dos copias privadas permanecen fuera de los repositorios; sus ubicaciones exactas e identidad están en .local/capacity-release/retirement-pointer.json. Se conservó la referencia de cierre y no se modificaron fuentes versionadas P10. La retirada completada no se repite ni autoriza otros recursos.

La programación P11 queda instalada. Después del minuto inclusivo del lunes 7 de diciembre a las 10:00 Madrid, observar una ejecución productora completa y otro barrido programado de confirmación, y ejecutar sf:processor -- capture-volume. No adelantar fechas ni sustituir productores por el último barrido. Conservar también los objetivos de resolución y las pausas de los demás casos ficticios.

Quedan pendientes la generación autónoma de los 200 escalados, una incidencia parcial con recuperación real fuera de tests, la acreditación de solapamiento interno en carreras y las actuaciones temporales reales que aún requieren jornada o vencimiento. Apex cubre escenarios controlados; esos resultados no sustituyen observaciones operativas. La matriz ACCEPTANCE mantiene separados ejecución, evidencia, resultado y pendiente. V1 no se cierra.
