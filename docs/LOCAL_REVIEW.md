# Revisión editorial y validación local

Fecha: 2026-12-10, Europe/Madrid. Repositorio: AlexC-0/gestion-incidencias-sla-salesforce. Rama main; remoto origin=https://github.com/AlexC-0/gestion-incidencias-sla-salesforce.git; HEAD inicial 9219348745f6861cf945c6c0ea424e2e8bca293e. Árbol inicial limpio. Trabajo exclusivamente local, sin acceso a organizaciones, despliegue ni operaciones de publicación.

## Textos actuales e historia observada

| Superficie | Texto observado en la demostración histórica | Texto de las fuentes actuales |
| --- | --- | --- |
| Aplicación | P11 · Atención | Gestión de incidencias |
| Alta | P11 · Crear caso | Alta de incidencia |
| Gestión | P11 · Atender caso | Gestión del caso |
| Supervisión | P11 · Supervisión | Supervisión de compromisos |
| Casos ficticios nuevos | P11 DEMO y descripción del escenario | Incidencia ficticia: y descripción del escenario |

La tabla cita literales históricos por su función de trazabilidad. No es una nueva observación de interfaz. Se actualizan aplicación, Flows, pestañas, páginas, etiquetas de permisos, listas, roles, colas, objetos y mensajes de ejecución. Los nombres API y los permisos efectivos permanecen. p11Flow sigue alojando los mismos Flows con lightning-flow, sin persistencia ni cálculo adicionales. Las entrevistas conservan {!$Flow.CurrentDateTime}.

## Compatibilidad de los datos ficticios

- demo conserva las claves p11_demo_* y consulta el asunto previo por la clave ligada al actor. Una repetición con el asunto histórico conserva la carga original para no cambiar el hash de intención. Un asunto ajeno se rechaza; los casos nuevos usan texto funcional.
- processor-races ya usaba P11 DEMO como filtro de seguridad. Ahora reconoce además Incidencia ficticia:, exige una clave de creación ligada a un actor operativo vinculado y mantiene primera respuesta y versión requeridas. La prueba simulada rechaza asunto ajeno, clave de otro actor y respuesta ausente antes de guardar solicitudes o lanzar clientes.
- native-probe reconoce Ensayo ficticio de hitos nativos y el literal anterior P11 DEMO Native Probe al recuperar Account, Entitlement y Case. Conserva relaciones padre, rechazo de ambigüedad y condición de inserción solo en ausencia. La simulación del código generado repite la búsqueda sobre datos anteriores, nuevos y almacén vacío, sin duplicados. No equivale a ejecutar Apex ni permite repetir la sonda tras instalar el servicio.
- lifecycle conserva los comandos ya guardados en el plan privado, sus claves y la recuperación de intentos; las fuentes nuevas no reescriben planes previos. races, processor y los demás generadores usan textos funcionales en escenarios nuevos. No se recrea la cohorte histórica.

## Excepciones conservadas por función

Los prefijos de autonuméricos instalados identifican hechos y ciclos históricos; cambiarlos exige migración. Los nombres P11_Madrid_v1, P11_Madrid_v2, P11_Validation_v3, festivos P11 DEMO y etiquetas de políticas publicadas forman parte de instantáneas, búsquedas, huellas y publicaciones inmutables: se conservan íntegros. También se mantienen nombres API, nombres de trabajo registrados, valor técnico project=P11, organización vinculada y claves idempotentes. Los nombres de archivos que expresan contratos API o componentes instalados no se renombran. Las etiquetas nuevas no cambian los registros ya demostrados ni sus recibos.

## Conversión verificable

El conversor anterior podía devolver éxito con package.xml como único archivo. Los recibos originales se conservan como antecedentes y no acreditan contenido físico completo. La conversión actual usa un temporal externo al repositorio, porque .local está excluido por .forceignore; añadir root-dir manteniendo esa salida no resolvía el defecto.

Se exige la expansión exacta del manifiesto, sus 198 miembros y 89 archivos físicos. Se comparan fuentes Apex y descriptores, los tres Flows, LWC, objetos y todos sus campos, tipos, listas, reglas, permisos y demás metadatos. El recibo nuevo contiene inventario de tamaños y SHA-256, más instantánea canónica/cruda de fuentes estables. La normalización histórica CRLF/LF no se altera. lwc/jsconfig.json sigue inventariado en fuentes aunque no sea un miembro desplegable del bundle.

Solo tras validar el temporal y la copia final se conserva el paquete y se actualiza conversion-result.json. Un fallo no sustituye el recibo válido anterior. acceptance -- local exige además un recibo validado de sus mismas fuentes, revalida el paquete y compara su inventario completo; un código de salida cero por sí solo no basta.

## Procedencia y límites

El acta de aptitud técnica del 2026-12-07 se publicó en 9219348745f6861cf945c6c0ea424e2e8bca293e. Conserva 81 comprobaciones locales, 56 pruebas Apex, 18 criterios y 200 escalados autónomos de sus fuentes históricas. Los ensayos anteriores de 3a9dd13 y los recibos de ámbito 2/3 permanecen intactos. SOURCE_PROVENANCE mantiene las diferencias canónicas y crudas, incluidos los 14 archivos que diferían solo en CRLF/LF.

Esta revisión cambia fuentes y genera sus propios recibos locales. No acredita nuevamente compilación Apex, interfaz, carreras ni continuidad programada. Las evidencias privadas históricas no se revalidan en Salesforce durante esta ejecución; STATUS separa los resultados reproducidos de esas referencias.

La retirada específica de p10-dev del 2026-12-05 pertenece a su operación original. No se accede a respaldos externos ni a entornos o proyectos vecinos. No hay autorización vigente de retirada.
