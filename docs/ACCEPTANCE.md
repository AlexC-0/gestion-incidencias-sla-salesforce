# Aceptación integral V1

Fecha: 2026-12-07, Europe/Madrid. Referencia pública de partida: 3a9dd13f41d1a032440d474b7e9de8f9e18d084e. Los ensayos de esa referencia ya están publicados. Solo la corrección y consolidación posteriores de esta revisión permanecen sin staging, commit ni push.

## Matriz final

config/acceptance-plan.json conserva 18 criterios con referencias concretas, contexto de fuentes y destino y resultado. Son 17 ejecutados y comprobados y uno fallido y corregido; todos tienen remaining vacío. No quedan criterios comprometidos de V1 pendientes de evidencia. readiness indica ready-for-technical-closure; el runner conserva accepted=false y v1=open porque no ejecuta un cierre automático.

| Criterio | Estado | Resultado comprobado y alcance |
| --- | --- | --- |
| Creación, clasificación y asignación | Fallido y corregido | La regresión detectó selección implícita del tipo de ensayo; CREATE fija P11_Operational, conserva claves anteriores y el tipo aislado requiere concesión explícita. Dos pruebas Apex nuevas aprobadas. |
| Primera respuesta autorizada, única y simulada | Ejecutado y comprobado | Respuesta original única, actor/fechas nativos, reintentos y respuesta tardía operativa conservada. |
| Jornada, festivos, zona y precisión temporal | Ejecutado y comprobado | Jornadas, zona, festivos y precisión en Apex y Metadata; pausa positiva real bajo calendario breve explícito. No sustituye a la cohorte Madrid. |
| Resolución con respuesta previa y explicación | Ejecutado y comprobado | Resoluciones puntuales y tardías reales, explicación y respuesta previa; resultado e historia conservados. |
| Pausas, reanudación, calendario conservado y presupuesto cero | Ejecutado y comprobado | 120000 ms consumidos, 180000 excluidos y 480000 restantes; objetivo inicial conservado, nuevo objetivo y resolución puntual. Presupuesto cero en Apex. |
| Reapertura, primera respuesta original y ciclos cerrados | Ejecutado y comprobado | Reapertura por responsable, política vigente del ámbito, respuesta original y ciclos cerrados iguales. |
| Prioridad y reasignación sin reiniciar plazos | Ejecutado y comprobado | Prioridad siguiente ciclo y reasignación sin recálculo; operaciones y conservación comprobadas. |
| Políticas y calendarios versionados e inmutables | Ejecutado y comprobado | V1/v2/Default conservados; Active=v2; versión validation_v3 separada por tipo, snapshots anteriores inmutables. |
| Historial protegido, transacción y fechas de servidor | Ejecutado y comprobado | Rechazos directos y rollback, versión y hechos únicos, fechas servidor y comparación de ciclos resueltos. |
| Objetivos vigentes, tardíos previos y escalados únicos | Ejecutado y comprobado | Hechos únicos de respuesta y resolución en ensayos operativos; además 200 escalados Response autónomos confirmados sin duplicados. Incumplimientos, fechas y ciclos históricos conservados. |
| Permisos mínimos y acceso directo | Ejecutado y comprobado | Tres actores Minimum Access, roles propios, cuatro colas, separación técnica y concesión temporal retirada; no se usa administración como prueba restringida. |
| Concurrencia, reintentos y recuperación | Ejecutado y comprobado | Seis familias con resultado correcto y solapamiento nativo conservador del mismo caso/ciclo. Recuperación real de candidato enlazada, sin duplicados; no prueba de interrupción Batch ni agotamiento. |
| Ámbito, paginación y estado real del procesamiento | Ejecutado y comprobado | Ámbito mínimo, páginas reales de 25 y salud técnica en pantalla; incidencia/recuperación nativa conservada. |
| Evaluación nativa y decisión de arquitectura | Ejecutado y comprobado | Seis contrastes ejecutados antes de instalar; BusinessHours elegido por diferencia observada de precisión de pausa. No se afirma limitación general de Salesforce. |
| Instalación propia reproducible y actores según licencias | Ejecutado y comprobado | Correspondencia histórica demostrada, ámbito 3 portable y 278 archivos inventariados. Nuevo manifiesto Succeeded, 56 Apex y 81 locales; mismo destino y actores, cuatro de cinco licencias; continuidad reinstalada. |
| Volumen y continuidad entre lotes | Ejecutado y comprobado | 200 hechos Response únicos de la cohorte original. Productor Scheduled 09:05:11–09:05:23 UTC y confirmación distinta 09:10:03–09:10:13 UTC, 22/22 lotes cada uno, sin errores; objetivos, propietarios, prioridades y versiones conservados. |
| Cadencia observada y procedencia autónoma de cada hecho | Ejecutado y comprobado | Productor y confirmación Scheduled acreditados con grafo nativo; doce franjas reinstaladas y barridos correctos posteriores a las 09:25 y 09:30 UTC, sin sustituir productores históricos. |
| Recorrido operativo de pantalla con tres identidades | Ejecutado y comprobado | Base publicada: tres actores mínimos en la misma pestaña, diez versiones, dos ciclos, rechazos, prioridad/reasignación y supervisión; nuevos ensayos temporales se identifican como API. |

## Correspondencia y regresión

[SOURCE_PROVENANCE.md](SOURCE_PROVENANCE.md) demuestra que la discrepancia 4103588… frente a 8ada611… procede de 14 representaciones CRLF/LF, con los mismos 272 archivos publicados y sin diferencias de contenido. Se conserva además jsconfig.json, no publicado en esa referencia, y se incluye en el candidato. Los recibos originales no se modificaron.

El nuevo ámbito 3 registra inventarios canónicos y crudos de 278 archivos, con huella 23e0f8eda3ade8136ef65df0d023d36ff6a95d6c60951eafcde3684c2f916d15. Coinciden la regresión local histórica, las fuentes históricas inventariadas y el recibo final de despliegue del 7 de diciembre. Resultado: 81 comprobaciones locales, sintaxis de 17 archivos Apex y 199 XML, estructura parcial de 203 XML, conversión correcta y 56 pruebas Apex aprobadas en las cuatro clases exigidas. El manifiesto terminó Succeeded, con fuentes estables.

## Volumen y continuidad

[VOLUME_ACCEPTANCE.md](VOLUME_ACCEPTANCE.md) registra el productor programado de las 09:05 UTC y la confirmación posterior de las 09:10 UTC: 200 hechos de la cohorte, claves únicas, 22/22 lotes en cada barrido, cero errores y campos originales iguales. El productor creó 202 hechos totales; dos son ajenos a la cohorte. La confirmación no produjo hechos nuevos. Se archivó el grafo antes de detener exclusivamente las franjas de atención para desplegar.

Tras el despliegue, las doce franjas quedaron reinstaladas y se observaron ejecuciones Scheduled correctas de las 09:25 y 09:30 UTC. Los triggers nuevos no sustituyen la procedencia histórica archivada. La comprobación final en vivo también confirma hechos inmutables, objetivos de resolución conservados, tres actores mínimos, roles, cuatro colas, cuatro de cinco licencias utilizadas, Active=v2, calendarios iguales y recursos temporales restaurados.

## Límites conservados

La pausa positiva y el fallo controlado usan tres casos ficticios del ámbito validation_v3; no alteran v1/v2, Default ni la cohorte. La recuperación demuestra un fallo de candidato, no interrupción Batch ni agotamiento de capacidad. La concurrencia acredita solapamiento de métodos nativos del mismo caso/ciclo, sin medir el instante exacto de concesión del bloqueo. El volumen observado no constituye una garantía de capacidad productiva ni de latencia futura.

Las pruebas de interfaz con tres actores mínimos pertenecen a los ensayos publicados del 2026-12-05; no se presentan como una nueva demostración de pantalla. La corrección actual afecta a herramientas y trazabilidad; las fuentes operativas de force-app, salvo la configuración local LWC adicional, conservan su contenido.

## Consulta de evidencia y conclusión

Desde la raíz del repositorio, acceptance -- plan y acceptance -- report validan la matriz y consultan los recibos. No autentican de nuevo Salesforce ni despliegan. La matriz documental se valida con su hash actual separado; actualizarla no exige repetir las pruebas funcionales.

[TECHNICAL_CLOSURE.md](TECHNICAL_CLOSURE.md) es el acta de aptitud para cierre técnico y [PROFESSIONAL_EVIDENCE.md](PROFESSIONAL_EVIDENCE.md) la ficha de evidencia profesional. La V1 está técnicamente apta para cierre, sin pendientes funcionales o de evidencia del alcance comprometido. No se ha ejecutado publicación ni cierre automático.

## Revisión local posterior a la publicación

La matriz conserva sus 18 criterios y contextos históricos. La revisión editorial del 2026-12-10 cambia fuentes y genera una regresión local independiente; no traslada las 56 pruebas Apex ni los 200 hechos autónomos a esas fuentes. acceptance -- local revalida el paquete físico de 89 archivos y 198 miembros, su inventario y los hashes canónico/crudo. El reporte conserva accepted=false y v1=open; la aptitud del acta del 7 de diciembre no implica un nuevo despliegue.
