# Aceptación integral V1

Fecha: 2026-12-05, Europe/Madrid. La base operativa está publicada en 128efb07deeaeaefa22b2ba721e5e45ee1ed0dc8. La revisión posterior conserva organización, actores y cohorte P11. V1 permanece abierta.

## Matriz de aceptación

config/acceptance-plan.json contiene los mismos 18 criterios, resultado, estado, referencias concretas de evidencia privada y contexto de fuentes/destino. La palabra comprobado se limita al alcance descrito; ningún runner declara aceptación global.

| Criterio | Estado | Resultado y alcance real | Pendiente |
| --- | --- | --- | --- |
| Creación, clasificación y asignación | Fallido y corregido | La regresión detectó selección implícita del tipo de ensayo; CREATE fija P11_Operational, conserva claves anteriores y el tipo aislado requiere concesión explícita. Dos pruebas Apex nuevas aprobadas. | — |
| Primera respuesta autorizada, única y simulada | Ejecutado y comprobado | Respuesta original única, actor/fechas nativos, reintentos y respuesta tardía operativa conservada. | — |
| Jornada, festivos, zona y precisión temporal | Ejecutado y comprobado | Jornadas, zona, festivos y precisión en Apex y Metadata; pausa positiva real bajo calendario breve explícito. No sustituye a la cohorte Madrid. | — |
| Resolución con respuesta previa y explicación | Ejecutado y comprobado | Resoluciones puntuales y tardías reales, explicación y respuesta previa; resultado e historia conservados. | — |
| Pausas, reanudación, calendario conservado y presupuesto cero | Ejecutado y comprobado | 120000 ms consumidos, 180000 excluidos y 480000 restantes; objetivo inicial conservado, nuevo objetivo y resolución puntual. Presupuesto cero en Apex. | — |
| Reapertura, primera respuesta original y ciclos cerrados | Ejecutado y comprobado | Reapertura por responsable, política vigente del ámbito, respuesta original y ciclos cerrados iguales. | — |
| Prioridad y reasignación sin reiniciar plazos | Ejecutado y comprobado | Prioridad siguiente ciclo y reasignación sin recálculo; operaciones y conservación comprobadas. | — |
| Políticas y calendarios versionados e inmutables | Ejecutado y comprobado | V1/v2/Default conservados; Active=v2; versión validation_v3 separada por tipo, snapshots anteriores inmutables. | — |
| Historial protegido, transacción y fechas de servidor | Ejecutado y comprobado | Rechazos directos y rollback, versión y hechos únicos, fechas servidor y comparación de ciclos resueltos. | — |
| Objetivos vigentes, tardíos previos y escalados únicos | Ejecutado con limitaciones | Hechos operativos de respuesta y resolución en dos casos breves, repetición sin duplicados y hechos tardíos conservados; la cohorte de 200 aún no vence. | Producción y confirmación de los 200 después del vencimiento. |
| Permisos mínimos y acceso directo | Ejecutado y comprobado | Tres actores Minimum Access, roles propios, cuatro colas, separación técnica y concesión temporal retirada; no se usa administración como prueba restringida. | — |
| Concurrencia, reintentos y recuperación | Ejecutado y comprobado | Seis familias con resultado correcto y solapamiento nativo conservador del mismo caso/ciclo. Recuperación real de candidato enlazada, sin duplicados; no prueba de interrupción Batch ni agotamiento. | — |
| Ámbito, paginación y estado real del procesamiento | Ejecutado y comprobado | Ámbito mínimo, páginas reales de 25 y salud técnica en pantalla; incidencia/recuperación nativa conservada. | — |
| Evaluación nativa y decisión de arquitectura | Ejecutado y comprobado | Seis contrastes ejecutados antes de instalar; BusinessHours elegido por diferencia observada de precisión de pausa. No se afirma limitación general de Salesforce. | — |
| Instalación propia reproducible y actores según licencias | Ejecutado y comprobado | Manifiesto explícito del mismo P11 con 56 Apex, 70 locales, exactitud de fuentes y procedencia; actores existentes conservados, cuatro de cinco licencias. No se recrea otro destino. | — |
| Volumen y continuidad entre lotes | Pendiente de observación | Cohorte original de 200 y objetivos iguales; barridos de 22 lotes correctos ya observados, pero cero escalados de cohorte antes del vencimiento. | Producción y confirmación de los 200 después del vencimiento. |
| Cadencia observada y procedencia autónoma de cada hecho | Ejecutado con limitaciones | Doce franjas reinstaladas; parcial y recuperación Scheduled reales, 22/22 lotes y grafo nativo. Los productores breves no sustituyen productores/confirmación de los 200. | Producción y confirmación de los 200 después del vencimiento. |
| Recorrido operativo de pantalla con tres identidades | Ejecutado y comprobado | Base publicada: tres actores mínimos en la misma pestaña, diez versiones, dos ciclos, rechazos, prioridad/reasignación y supervisión; nuevos ensayos temporales se identifican como API. | — |

Son 14 criterios ejecutados y comprobados, uno fallido y corregido, dos ejecutados con limitaciones y uno pendiente de observación. Los tres criterios incompletos comparten la misma observación temporal de volumen; no se han cerrado. Los ensayos de fallo y recuperación se limitan a un candidato, sin afirmar interrupción de trabajo o falta de capacidad. La concurrencia acredita intervalos nativos de método del mismo caso/ciclo, sin identificar el instante exacto de concesión del bloqueo.

## Evidencia y contexto

[FINAL_ACCEPTANCE.md](FINAL_ACCEPTANCE.md) detalla dos contextos distintos del mismo destino: despliegue A para el ensayo con regla activa, y manifiesto final con regla restaurada inactiva. El último está Succeeded, con 56 pruebas Apex aprobadas y huella igual a la regresión local: 70 comprobaciones, 17 Apex, 199 XML, estructura parcial de 203 XML y conversión. API, permisos, interfaz, calendario y seis contrastes nativos de la base publicada se conservan como evidencia anterior; no se reetiquetan como nuevas ejecuciones.

La pausa positiva registra 2 minutos consumidos y 3 excluidos, presupuesto restante 8 minutos y objetivo 20:45→20:48 UTC. La recuperación de las 20:55 UTC enlaza la incidencia anterior, termina 22/22 lotes con cero errores y conserva un único escalado por compromiso. Seis familias de carreras tienen resultado correcto y solapamiento nativo observado; 136 logs completos con hashes, solicitudes, actor y RequestIdentifier permiten revisar la correlación. Los recursos temporales se restauran y sus comprobaciones permanecen privadas.

## Continuación y reproducción

Desde la raíz P11, para verificar la matriz y consultar recibos existentes:

~~~powershell
npm run acceptance -- plan
npm run acceptance -- report
~~~

report valida referencias y estados, distingue recibo local, despliegue, Apex e interfaz y conserva accepted=false y v1=open. No consulta ni autentica Salesforce. La evidencia de compilación exige project P11, mismo orgId, huella operativa exacta, fuentes sin cambios, Succeeded y las cuatro clases Apex. Los recibos heredados quedan conservados sin atribuirlos a fuentes distintas.

Si cambia código, metadatos o herramientas, ejecutar acceptance -- local, detener solo las franjas P11 necesarias, sf:deploy con el manifiesto principal y destino explícito, y reinstalar/comprobar la programación. INSTALLATION describe identificación y permisos; no repetir aprovisionamiento ni evaluación nativa en un entorno ya válido. Una actualización únicamente documental no exige desplegar o repetir pruebas funcionales: la matriz tiene hash separado y el ámbito operativo 2 excluye solamente ese archivo.

El ensayo final es recuperable con scripts/acceptance-runtime.cjs y sus planes privados. No se recrean casos, actores o evidencias terminadas. No reactivar la regla de fallo restaurada ni repetir concesiones temporales para obtener otra captura. Las políticas y calendarios publicados se mantienen para explicar la historia. Los procedimientos de publicación y capacidades nativas se conservan en INSTALLATION, ARCHITECTURE y NATIVE_EVALUATION.

## Productores, confirmación y pendiente exacto

La cohorte existente vence el lunes 7 de diciembre de 2026 a las 10:00 Europe/Madrid (09:00 UTC). Su minuto objetivo es inclusivo; el primer minuto tardío comienza a las 10:01 Madrid. Debe completarse un productor Scheduled de los 200 escalados y después otro barrido Scheduled de confirmación. Ejecutar sf:processor -- capture-volume solamente entonces.

La captura recupera todas las referencias Run__c y sus Batch, ScheduledApex y CronTrigger reales, cuenta técnica, clases, fechas, errores, lotes y páginas. Exige 200 claves únicas y campos originales iguales. producingRuns identifica quién creó cada hecho; confirmation es el barrido posterior que confirma sin volver a producirlo. Un Id de trigger o el último barrido correcto no sustituye al productor. Evidencia ausente, manual, desconocida o incompatible mantiene el criterio pendiente.

Los productores Scheduled de los dos casos breves ya están acreditados y separados de esa cohorte. No adelantar fechas ni alterar objetivos, propietarios, prioridades o versiones. No recrear prepare-volume ni mantener una espera bloqueante hasta el lunes.

## Conclusión de aceptación

La implementación, compilación, pruebas Apex, recorrido con permisos mínimos, pausa positiva, recuperación de candidato y concurrencia nativa tienen resultados reales. La V1 no puede cerrarse todavía: faltan la producción y confirmación autónomas de los 200 casos después de su vencimiento. La ausencia actual de esos hechos es una condición temporal concreta, no un fallo de cuota ni una falta de implementación local.
