# Instrucciones del proyecto P11

- Este repositorio corresponde exclusivamente a P11. No reutilizar organizaciones, datos ni actores de proyectos anteriores.
- Leer docs/INSTALLATION.md y verificar el vínculo privado en .local/environment.json contra Organization, User y ScratchOrgInfo antes de mutar Salesforce.
- Usar destinos explícitos. No cambiar valores predeterminados ni reasignar alias.
- No ejecutar staging, commits, push, releases, pull requests ni crear remotos.
- Desplegar únicamente manifest/package.xml; la prueba nativa previa usa su manifiesto aislado generado en .local/native-probe.
- Conservar evidencias y resultados privados en .local; nunca versionar credenciales, sesiones o identificadores privados.
- Usar datos ficticios. La primera respuesta es simulada y no envía comunicaciones.
- Mantener autorizaciones, acceso a registros y campos, bloqueo Case, versión observada e idempotencia en cada escritura.
- No permitir edición directa de objetivos, hechos, propietarios ni historial para eludir los comandos.
- Conservar política y calendario aplicados como instantáneas inmutables. Publicar nuevas versiones sin sustituir las anteriores.
- BusinessHours es la fuente única de objetivos elegida tras el contraste real de precisión de pausa nativa. Mantener los seis resultados y sus evidencias; no activar dos calculadores sobre un compromiso.
- Exigir resultados nativos completos del mismo destino y estado final Succeeded antes de registrar una instalación.
- Verificar la identidad real de sesión y todos los campos consultados con perfiles de acceso mínimo.
- Desarrollar localmente las entregas 2, 3 y la preparación de aceptación aunque las anteriores sigan pendientes de validación en plataforma. Exigir pruebas reales para aceptar funcionalidades y cerrar la V1.
- Utilizar solo la cuenta Developer y Dev Hub existentes. No solicitar nuevas cuentas, Dev Hub, servicios o licencias de pago.
- No retirar, desactivar ni sobrescribir entornos anteriores; cualquier retirada requiere propuesta, respaldo verificado con límites y autorización específica sobre el recurso exacto. La autorización vigente de retirada se limita a p10-dev y a sus condiciones documentadas.
- Bloquear primero Case y después el ciclo. Mantener estado, ciclo y evidencia en la misma transacción; los ciclos resueltos no se reescriben.
- No declarar verificados Entitlements, Milestones, Apex, carreras o interfaz sin ejecución real en P11.
- Si Playwright está conectado, conservar exclusivamente su ventana de proyectos y pestaña actual. No lanzar Chrome desde CLI, crear conexiones o ventanas adicionales ni utilizar la ventana de formación. Identificar la ventana existente antes de actuar.
- Verificación local: npm test, npm run verify y npm run convert. Apex solo en el destino P11 verificado.
- Documentar verificaciones locales, conversión, despliegue, Apex e interfaz por separado en docs/STATUS.md.
- Redacción técnica neutral, sin firmas, atribuciones de elaboración ni relatos internos.

- Está autorizada exclusivamente la retirada de p10-dev cuando siga siendo necesaria y tras revalidar identidad, contenido, integridad y dos copias privadas del respaldo. Conservar p10-validation, p09-validation, repositorios y evidencias. No repetir una retirada completada ni solicitar de nuevo esa misma aprobación si se cumplen las condiciones.
- Comprobar cuota e intentos pendientes antes de crear P11. Usar una plaza libre si ya existe; no retirar otro entorno si la operación autorizada no libera capacidad.
- Registrar escalados únicos separados por primera respuesta original y ciclo de resolución; nunca reescribir ciclos resueltos para detectar incumplimientos.
- Conservar la precisión de minuto y frontera inclusiva. Comparar Due__c del ciclo; excluir pausas del vencimiento por tiempo.
- El procesador técnico exige P11_Process y cuenta vinculada. Instalar, detener o lanzar manualmente requiere también P11_Configure; gestionar solo trabajos registrados P11.
- Distinguir origen Manual y Scheduled. No presentar test, encolado o petición manual como demostración autónoma. Observar estado asíncrono, fallos y continuidad real antes de aceptar.
- Mantener la detección separada del scheduler y del calculador. QueryLocator sin límite global, revalidación Case → ciclo, recuperación por candidato y hechos inmutables.
- Mantener supervisión con sharing, campos autorizados y ámbito operativo. Sin ejecución o con fallo no equivale a sistema al día.

- Capturar procedencia por los IDs realmente referenciados por hechos, sin límites de últimas ejecuciones. Separar productor y barrido de confirmación; un Id de trigger no es por sí solo evidencia.
- Vincular cada recibo de despliegue a project P11, orgId, huella de fuentes y ausencia de cambios durante la operación. Conservar recibos heredados sin aceptarlos para otras fuentes.
- Mantener la matriz config/acceptance-plan.json y docs/ACCEPTANCE.md; diferenciar preparación de aceptación. El ejecutor local no despliega ni cierra V1.
- La preparación autorizada de respaldo de p10-dev es exclusivamente de lectura y se almacena fuera de P11; no importar sus datos, identidades o configuración a este proyecto.

- Preservar políticas v1 y v2 publicadas y sus calendarios/festivos independientes. La v2 añade el festivo ficticio 2027-01-07; no cambiar componentes v1 ni Default.
- Los tests con SeeAllData aíslan únicamente sus fixtures al consultar calendarios nativos. Los filtros privados de prueba no son entradas operativas ni eluden sharing o USER_MODE.
- Mantener la conversión de referencias vacías en la entrada Flow; el API conserva identificadores tipados. La presentación legible no sustituye las instantáneas históricas.
- Usar lightning-flow para alojar los recorridos; no añadir otro calculador ni persistencia en la capa de presentación.


- La retirada exclusiva de p10-dev ya está completada. No repetirla ni retirar otros recursos. Conservar organización, actores y cohorte P11 existentes.
- Mantener Active=v2 y la selección explícita P11_Operational en CREATE. P11_Validation limita la política breve a sus casos ficticios; no reasignar tipos ni recalcular historia.
- P11_ControlledRecovery debe permanecer inactiva tras el ensayo. Conservar sus incidencias reales y recuperación enlazada; retirar solo la asignación temporal registrada P11_TrialCreate y finalizar únicamente las trazas propias.
- Acreditar solapamiento con logs nativos completos y solicitudes correlacionadas; conservar hashes, actor, zona y márgenes de precisión. No añadir esperas artificiales en servidor.
- La matriz documental usa estados comprobado, limitado, pendiente de observación o fallido corregido con evidencia y contexto. Excluye únicamente config/acceptance-plan.json del agregado operativo y conserva sus hashes documentales separados.
- La cohorte existente vence el 2026-12-07 a las 10:00 Europe/Madrid; primer minuto tardío 10:01. Exigir productores Scheduled completos y confirmación posterior para aceptar volumen; no adelantar fechas ni sustituir productores por barridos manuales.


- La referencia de partida publicada para el cierre es 3a9dd13. Conservar recibos y fuentes originales; la auditoría histórica de ámbito 2 reconstruye sus bytes sin sustituir sus hashes.
- La huella de ámbito 3 ordena rutas POSIX y normaliza únicamente CRLF a LF en UTF-8 válido sin NUL. Conserva BOM, espacios, Unicode, CR aislado y bytes binarios. Registrar inventario canónico/crudo por archivo y comprobar estabilidad durante pruebas y despliegue.
- Incluir archivos adicionales dentro del ámbito, incluido lwc/jsconfig.json. No eliminar ni ignorar archivos para forzar correspondencia.
- La captura final de volumen exige un barrido Scheduled posterior a todos los productores que no produzca hechos de la cohorte. Archivar el grafo nativo antes de detener franjas propias por un despliegue.
- readiness=ready-for-technical-closure exige todos los criterios comprobados o corregidos, con evidencia y sin pendientes. El reporte conserva accepted=false y V1 abierta; el acta expresa aptitud técnica sin publicar ni ejecutar un cierre automático.
