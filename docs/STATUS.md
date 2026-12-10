# Estado de validación

Revisión local: 2026-12-10, Europe/Madrid. Base publicada de esta corrección: `d4746e39baba6ba42acc4d3202260dcf6de44655`. La revisión editorial anterior partió de `9219348745f6861cf945c6c0ea424e2e8bca293e`. El acta histórica de aptitud técnica corresponde al 2026-12-07; los ensayos previos están publicados en `3a9dd13`. La tabla siguiente conserva los resultados históricos, no acredita estas fuentes nuevas en Salesforce.

## Resultados históricos del 7 de diciembre

| Área | Implementado | Comprobado localmente | Comprobado en Salesforce | Pendiente técnico |
| --- | --- | --- | --- | --- |
| Alta y primera respuesta | Creación, clasificación, colas, toma y primera respuesta | Contratos y análisis correctos | Apex y recorridos API/pantalla con agente mínimo; fechas e idempotencia | Ninguno |
| Ciclo de resolución | Resolución, pausas, reanudación, prioridad, reapertura y reasignación | Guardas y contratos correctos | Pausa positiva, cierres puntuales/tardíos, tres actores e historia; calendarios v1/v2 | Ninguno |
| Vencimientos y supervisión | Vencimientos, escalados, lotes, recuperación y supervisión | Procedencia y confirmación posterior exigidas | 200 hechos autónomos y confirmación posterior, 22/22 lotes y cero errores; seis familias de carreras nativas; recuperación enlazada | Ninguno |
| Aceptación integral | Matriz, fuentes reproducibles y recibos exactos | 81 pruebas; 17 Apex/199 XML; estructura parcial de 203 XML; conversión | Manifiesto final Succeeded, 56 Apex; actores existentes; continuidad reinstalada | Ninguno |

## Correspondencia de fuentes

La discrepancia histórica se reproduce por archivo: 14 diferencias CRLF/LF entre los mismos 272 archivos publicados y los bytes del recibo anterior, sin diferencias de contenido. El jsconfig.json adicional se conserva y se incluye. SOURCE_PROVENANCE documenta el análisis y los hashes originales intactos.

El candidato de ámbito 3 tiene 278 archivos y huella 23e0f8eda3ade8136ef65df0d023d36ff6a95d6c60951eafcde3684c2f916d15. Regresión local, inventarios canónicos/crudos y recibo de despliegue coinciden, con fuentes sin cambios durante las operaciones. El manifiesto terminó Succeeded y las cuatro clases exigidas aprobaron 56 pruebas. La matriz documental se valida por separado con su hash actual.

## Volumen y restauración

Objetivo persistido: lunes 7 a las 10:00 Madrid; primer minuto tardío 10:01. Productor Scheduled 10:05:11–10:05:23; confirmación Scheduled 10:10:03–10:10:13. Son 200 hechos únicos de la cohorte, de 202 hechos totales del productor; confirmación con cero nuevos. Ambos completaron 22/22 lotes, sin errores, y los 200 casos conservan objetivos, propietarios, prioridades y versiones.

El grafo se archivó antes de detener solo las franjas de atención para el nuevo manifiesto. Las doce quedaron reinstaladas; se observaron barridos correctos de las 10:25 y 10:30 Madrid. La lectura final confirma hechos inmutables y objetivos de resolución iguales. No se sustituyen productores por triggers nuevos.

Tres actores mínimos, roles y cuatro colas por actor permanecen; cuatro de cinco licencias utilizadas. Active=v2, calendarios e historia están conservados, la regla temporal está inactiva y no hay concesión temporal ni trazas propias activas. No se recrearon organización, actores o cohorte ni se intervino en recursos ajenos.

## Aceptación y límites

Los 18 criterios están completos: 17 comprobados y uno corregido. TECHNICAL_CLOSURE conserva decisiones, resultados y límites; PROFESSIONAL_EVIDENCE resume la evidencia profesional. La interfaz se acredita con los ensayos publicados del 2026-12-05; esta revisión no los presenta como una nueva sesión de pantalla. La concurrencia no mide la concesión exacta del bloqueo y la recuperación se limita a candidato; no se acredita uso productivo ni carga superior a la observada.

readiness=ready-for-technical-closure indica aptitud técnica. El runner conserva v1=open y accepted=false; no ejecuta publicación ni cierre administrativo. No quedan pendientes técnicos del alcance V1.

## Revisión local anterior publicada en d4746e3

Árbol inicial limpio en main, remoto origin del repositorio AlexC-0/gestion-incidencias-sla-salesforce y HEAD 9219348745f6861cf945c6c0ea424e2e8bca293e. Las etiquetas actuales y los generadores nuevos se describen en [LOCAL_REVIEW.md](LOCAL_REVIEW.md). La demostración histórica conserva sus textos originales.

| Comprobación | Resultado local |
| --- | --- |
| Dependencias | npm ci completado; cero vulnerabilidades informadas |
| Pruebas | 88 aprobadas: 81 de procedencia histórica y 7 regresiones nuevas; ejecución local de las fuentes revisadas |
| Sintaxis | 17 archivos Apex y 199 XML analizados; no equivale a compilación |
| Estructura | 203 XML contrastados parcialmente contra el esquema local de la CLI |
| Conversión | Temporal externo; validación física de 89 archivos y 198 miembros; recibo con inventario de tamaños y SHA-256 |
| Regresiones de conversión | Rechazo de solo manifiesto, descriptor ausente, Flow vacío, campo eliminado y permisos alterados; última evidencia válida conservada |
| Datos simulados | processor-races rechaza casos ajenos; sonda reconoce registros anteriores sin duplicados; demo conserva la carga idempotente antigua |
| Aceptación local | Exige recibo validado de las mismas fuentes e inventario físico intacto; resultado y logs en .local/acceptance/local-latest.json |
| Documentación y contratos | Comparación de metadatos con la base y comprobación de enlaces locales, anclas, etiquetas y ejemplo JSON; evidencia en .local/editorial-review/audit.json |
| Diff | git diff --check; sin errores de espacios |

Los logs reproducibles, inventario de comandos y las huellas canónica/cruda de aquella revisión se conservan en .local/editorial-review. .local/conversion-result.json apunta únicamente al último paquete validado. Los recibos originales permanecen en su lugar o en la historia privada; los nuevos no sustituyen sus hashes.

Despliegue: no ejecutado. Apex: no ejecutado en Salesforce durante esta revisión. Interfaz: no ejecutada; sus etiquetas nuevas se verifican en fuentes y paquete, sin atribuirles la sesión histórica. Carreras y continuidad Scheduled: no repetidas en plataforma. Esas comprobaciones requieren el destino verificado y evidencias privadas correspondientes a estas fuentes. No se accedió a organizaciones, respaldos externos ni proyectos vecinos.

La aptitud del acta del 7 de diciembre permanece como resultado histórico. No acredita instalación de este árbol revisado; accepted=false y V1 abierta se conservan.

Resultado reproducido de acceptance -- local: success=true, unchangedDuringChecks=true, cuatro pasos con salida cero y conversion.validated=true (89 archivos, 198 miembros). Huella canónica de la revisión anterior: e08fbd38f9e29a7b09624a154cf0a53e635fc5ebad0f1aa15ea57c09dbb27dac; cruda: 09b54a0d7a93e97760230792d9abfeabd608911600aa1d8db31ba1a4359ae420. Las diferencias de representación siguen registrándose por archivo; no se sustituyen hashes anteriores. Los 11 enlaces externos conservan sus URL, sin comprobación de red en esta revisión local. No existen enlaces Markdown internos con fragmento de ancla; se verificaron sus destinos de archivo y las expresiones de fecha de las entrevistas.

## Corrección de mensajes y orden XML sobre d4746e3 · 2026-12-10

Superficie comprobada: raíz de gestion-incidencias-sla-salesforce, rama main, origin=https://github.com/AlexC-0/gestion-incidencias-sla-salesforce.git y HEAD d4746e39baba6ba42acc4d3202260dcf6de44655; árbol inicial limpio.

Se sustituyen siete mensajes de ejecución por requisitos funcionales y el errorMessage del ensayo de recuperación. La regla permanece inactiva y conserva su fórmula y clave histórica. Los consumidores REST conservan message, 200/400/409/422 y el prefijo Conflicto:; Flow presenta message o FaultMessage, y recuperación sigue leyendo FIELD_CUSTOM_VALIDATION_EXCEPTION. No había consumidores que comparasen los ocho textos antiguos.

El comparador conserva el orden de campos de pantalla, opciones y secuencias de presentación. Agrupa propiedades de nombres distintos y solo ordena colecciones independientes expresamente enumeradas, como concesiones y definiciones referenciadas por nombre. Mantiene equivalencia XML CRLF/LF, atributos y concesiones independientes reordenadas.

| Comprobación actual | Resultado reproducido |
| --- | --- |
| npm ci | Correcto; cero vulnerabilidades informadas |
| npm test | 92 pruebas aprobadas; cuatro nuevas sobre los textos, consumidores, orden y equivalencias XML |
| npm run verify | 17 archivos Apex y 199 XML analizados; no equivale a compilación |
| npm run verify:metadata | Control parcial de 203 XML correcto |
| npm run convert | Paquete auténtico aceptado: 89 archivos y 198 miembros |
| Copia reordenada | Rechazada al intercambiar Help y SubjectInput en P11_CreateCase, conservando 89 archivos y 198 miembros |
| Orden original restaurado | Copia aceptada de nuevo; inventario idéntico al original |
| Fallo de conversión | No cambia los bytes del paquete ni del recibo válidos anteriores |
| npm run acceptance -- local | success=true, unchangedDuringChecks=true, cuatro pasos con salida cero; conversión validada con 89 archivos y 198 miembros |
| git diff --check | Correcto |
| Contratos | Auditoría contra la base: siete cambios de literal, lógica y demás literales intactos; fórmula y estado inactivo conservados |

Evidencia privada de esta corrección: .local/runtime-order-review/1796913631255/result.json, source-snapshot.json, audit.json, validated-conversion.json, local-acceptance.json y package-order-proof.json. Las copias de prueba se conservan en .local/conversion-tests con directorios únicos. Los recibos originales y los de la revisión anterior no se sobrescriben.

Huella canónica actual: 2988fd397eee20c74d70cec2fb5886a5f2007a32a1524230f7cf8a15a6b0f579. Huella cruda actual: 54c4431408b6f618dda7f9db8652d7d4c7072d09da122893d72b362bd68e9875. Inventario de ámbito 3: 283 archivos, con ambos hashes por archivo y fuentes estables durante las comprobaciones. Se conserva el algoritmo y la distinción CRLF/LF; las huellas anteriores siguen documentadas en su apartado histórico.

Los 18 criterios y sus referencias no cambian. Las 56 pruebas Apex del despliegue final del 2026-12-07 conservan su fecha y recibos; no se atribuyen a estas fuentes. Despliegue, Apex en Salesforce e interfaz: no ejecutados en esta corrección. La validación en plataforma permanece pendiente para el árbol actual. No hubo acceso a organizaciones; accepted=false y V1 abierta se conservan.
