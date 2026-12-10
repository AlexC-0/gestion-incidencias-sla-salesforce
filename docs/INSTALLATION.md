# Instalación y configuración

## Requisitos y aislamiento

Abrir la raíz de este repositorio. No ejecutar estos pasos desde otro proyecto. Se requieren Node.js 24, Git y Salesforce CLI. Las herramientas Node usan la instalación local de Salesforce CLI; si su ruta difiere de la instalación npm de Windows, definir P11_SF_CLI_JS con su bin/run.js. No se modifican valores predeterminados ni se crean alias.

La definición de scratch org solicita edición Enterprise, ServiceCloud, Entitlements y versionado de procesos. Es una solicitud de configuración; la disponibilidad efectiva y las licencias deben inspeccionarse después de crear el entorno. La capacidad para actores se determina por UserLicense en el destino real; no se extrapola una cuota universal de otra edición ni del Dev Hub. Véase [usuarios de scratch org](https://developer.salesforce.com/docs/platform/sfdx-dev/guide/sfdx-dev-scratch-orgs-users.html).

El 2026-12-05 se revalidó la cuota agotada y se ejecutó la retirada específica autorizada de p10-dev, después de comprobar el respaldo y su segunda copia. Se conservaron p10-validation y p09-validation. La plaza liberada permitió crear la organización de atención propia y vincularla en .local/environment.json. El destino confirmó cinco licencias Salesforce totales y una usada antes de preparar actores. [CAPACITY_DECISION.md](CAPACITY_DECISION.md) conserva límites y resultado; no se autoriza otra retirada.

## Comprobación local

~~~powershell
npm ci
npm test
npm run verify
npm run verify:metadata
npm run convert
npm run acceptance -- local
git diff --check
~~~

verify analiza sintaxis Apex, XML y JavaScript. verify:metadata realiza un contraste parcial contra el esquema incluido en la CLI con campos de compatibilidad documentados; no es una validación completa de Metadata API. convert trabaja primero en una carpeta temporal externa y comprueba el manifiesto expandido, Apex y descriptores, Flows, LWC, objetos, campos y permisos. Solo conserva el paquete en .local/conversions y actualiza el recibo tras validar 89 archivos y 198 miembros. Un fallo conserva la última evidencia válida. acceptance -- local revalida el inventario físico y las huellas canónica/cruda del recibo. Ninguno de estos pasos acredita compilación o ejecución Apex.

Si no hay cuota, revisar la [propuesta sobre recursos existentes](DEV_HUB.md) y continuar el desarrollo local. Solo se permite la cuenta y Dev Hub existentes: no crear cuentas nuevas ni retirar recursos anteriores automáticamente.

## Aprovisionamiento cuando exista cuota

P11_DEV_HUB debe contener la cuenta Dev Hub existente y autenticada explícita. .local/resource-scope.json conserva su ID e identidad real comprobados; se rechaza otro ámbito. No usar un alias como comprobación de autorización.

~~~powershell
$env:P11_DEV_HUB = '<cuenta existente verificada>'
npm run sf:provision
npm run sf:verify
npm run sf:inspect
~~~

El aprovisionador primero verifica identidad y cuota. Si la cuota es cero termina antes de crear recursos. Si existe .local/environment.json, lo contrasta en vivo y conserva el entorno. Si existe un intento pendiente, se detiene para evitar una segunda creación; recuperar el jobId con org resume scratch y comprobar su procedencia antes de completar la vinculación.

La vinculación privada conserva proyecto, orgId, cuenta técnica y userId, Dev Hub y su actor, scratchOrgInfoId y actores funcionales. Se contrastan Organization, User, ScratchOrgInfo, estado activo, organización de origen y CreatedById, y la identidad real de sesión mediante el endpoint UserInfo para cada cuenta vinculada. No se crea esa vinculación con valores inventados. Las autenticaciones pertenecen al almacén privado de la CLI y no se copian al repositorio.

inspect registra en .local capacidades de objetos y campos, accesibilidad y UserLicense. Revisar también el acceso real a Case, BusinessHours, Holiday, Entitlement, CaseMilestone, MilestoneType y SlaProcess. La mera presencia de la opción en el archivo de definición no acredita capacidad.

## Evaluación nativa antes del despliegue operativo

~~~powershell
npm run sf:probe
~~~

La prueba usa exclusivamente la organización de atención vinculada, su manifiesto aislado y datos ficticios. El script comprueba que P11CaseService no esté ya instalado. No deshabilita controles operativos ni elimina recursos. Si un despliegue o asociación falla, conservar su evidencia privada y corregir la causa antes de continuar.

Registrar resultados persistidos y completar los contrastes de la [decisión técnica](ARCHITECTURE.md). La prueba inicial no resuelve por sí sola frontera, pausas, reapertura o historial. El candidato BusinessHours solo podrá desplegarse después de documentar brechas concretas de la alternativa nativa en .local/architecture-decision.json, con project=P11 (identificador técnico), orgId exacto, mode business-hours y reason fundamentado. Si la alternativa nativa cubre las reglas, adaptar el candidato antes de instalarlo. Además se requiere .local/native-compatibility.json del mismo orgId, con resultados supported o gap y detalle verificable para minuteStart, inclusiveBoundary, resolutionOnlyPause, reopeningHistory, versionedCalendar y atomicCompletion. Ningún resultado puede permanecer pending. BusinessHours requiere al menos una brecha constatada; si todo está soportado, adaptar el candidato al motor nativo. Estos archivos solo registran pruebas realizadas, no resultados esperados.

## Despliegue y pruebas Apex

~~~powershell
npm run sf:deploy
~~~

La herramienta verifica destino y procedencia, comprueba la decisión técnica y las huellas de configuraciones publicadas, valida la correspondencia exacta de las publicaciones de calendario con metadatos y ejecuta project deploy start con manifest/package.xml, destino técnico explícito y RunSpecifiedTests para P11CaseServiceTest, P11CalendarTest, P11ResolutionTest y P11DeadlineTest.

Las pruebas Apex consultan el calendario y festivos reales del entorno vinculado con SeeAllData=true. Requieren las cuatro colas, las políticas, los permission sets y el perfil Minimum Access - Salesforce. Crean sus propios usuarios y datos transaccionales de prueba. Esto permite comprobar BusinessHours auténtico; no es una simulación local. Los usuarios de test no equivalen a sesiones operativas de demostración. La prueba minimumProfilesCanReadEverySelectedCaseField recorre exactamente los campos que consulta el servicio para agente y responsable; si falla, corregir la concesión del campo concreto sin conceder edición general ni sustituir el actor por administración.

Si Salesforce no permite ejecutar las pruebas contra la configuración recién desplegada en una sola operación, comprobar y registrar la transacción de metadatos de configuración y realizar el despliegue con pruebas después, siempre usando el manifiesto definido y el mismo destino verificado. No reducir el nivel de prueba para presentar una instalación como aceptada.

El estado vigente de compilación y despliegue se conserva en [STATUS.md](STATUS.md). El resultado se conserva incluso si falla o sigue pendiente; solo Succeeded con done=true y success=true permite registrar configuraciones publicadas. Su estado se documenta separado de conversión y pruebas locales. Si la CLI devuelve ClientTimeoutError, conservar data.id y repetir sf:deploy con el mismo destino y fuentes: consulta ese job mediante report en vez de iniciar otro. El bloqueo privado impide invocaciones simultáneas. Si existe un job pendiente con otras fuentes, resolver primero su estado; no eliminar la evidencia ni iniciar otro para eludirlo. La validación local rechaza BOM en Apex porque el compilador real los interpreta como identificadores.

## Desarrollo local del ciclo de resolución

La falta de instalación no impide implementar y verificar el candidato local. Los nuevos ciclos y actuaciones están descritos en [RESOLUTION.md](RESOLUTION.md). Ejecutar npm test, npm run verify y npm run convert; separar sus resultados de compilación y aceptación reales. No aceptar funcionalidades ni cerrar V1 con análisis sintáctico.

## Actores y datos ficticios

~~~powershell
npm run sf:setup
npm run sf:demo
~~~

setup comprueba primero las licencias efectivas del destino vinculado. El escenario completo requiere capacidad para tres actores propios: dos agentes y un responsable, con licencia Salesforce. La cuenta técnica mantiene su función administrativa y no recibe permisos operativos por este paso. Las identidades se derivan de la organización de atención, usan example.invalid y quedan vinculadas en .local. Antes de crear se comprueban licencias, perfil y procedencia; no se crean actores parciales por falta conocida de licencias. Un bloqueo local impide dos preparaciones simultáneas. Las asignaciones y membresías se consultan antes de insertar, y las identidades existentes solo se recuperan con vínculo o procedencia de un intento de atención registrado.

No se generan contraseñas ni se envían mensajes. org create user autentica las nuevas cuentas mediante el mecanismo del Dev Hub, sin cambiar el destino predeterminado. Las comprobaciones posteriores usan nombres de usuario explícitos y contrastan la identidad de cada sesión.

demo crea cuatro casos con claves estables, uno por clasificación, y realiza toma y primera respuesta simulada del caso de Acceso. Su repetición usa las mismas claves y no duplica hechos. No necesita Account ni Contact porque son opcionales. No crea datos reales. Esta ejecución API secuencial no acredita interfaz ni concurrencia.

## Interfaz

En la conexión de navegador existente, comprobar primero Organization y actor vinculado. Mantener la ventana y las pestañas actuales de Playwright; no abrir Chrome desde CLI. No utilizar una organización de otro proyecto para demostrar esta aplicación.

Abrir la aplicación Gestión de incidencias, la pestaña Alta de incidencia y las listas operativas. Para tomar o responder, abrir Gestión del caso e indicar el Id real del caso consultado. El Flow lee versión y objetivos antes de confirmar y muestra el ciclo vigente, prioridad actual, pausas, resultados y ciclos anteriores. Incluye resolver, pausar, reanudar, reabrir y cambiar prioridad; las restricciones se validan en servidor. No permite introducir la versión manualmente. Un conflicto exige volver a abrir el recorrido y leer de nuevo.

El layout Case-P11 Case está suministrado para asignación a los perfiles de atención mediante Setup después de comprobarlo. No se sobrescriben perfiles compartidos automáticamente. La consulta de objetivos e historial también existe dentro del Flow y no depende de la colocación de acciones rápidas o del layout.

Comprobar el recorrido como agente y responsable y el rechazo de una identidad sin operación; no usar la sesión técnica como única demostración. Si una scratch org exige contraseña para una demostración interactiva, gestionar el acceso únicamente mediante mecanismos privados y conservar la misma conexión de navegador. El acceso se inicializó sin correos ni contraseñas en archivos de proyecto. El cambio de actor usa UI Bridge de un solo uso, verifica la identidad Lightning y conserva la pestaña existente.

## Carreras

~~~powershell
npm run sf:races
~~~

El runner verifica tres sesiones propias con licencias reales y lanza parejas independientes para TAKE, RESPOND, PAUSE frente a RESOLVE y dos REOPEN. Usa claves distintas y la misma versión observada por pareja. El cierre de preparación de reapertura, si hace falta, es secuencial y queda identificado aparte. Comprueba propietario, versión y cantidad de hechos persistidos y conserva respuestas e intervalos en .local/races. No mide el solapamiento interno de las transacciones del servidor: registrar esa limitación al interpretar los resultados. Los pares originales comprobaron estados persistidos; FINAL_ACCEPTANCE añade el ejecutor acceptance-runtime y su evidencia nativa de solapamiento.

## Procesamiento de vencimientos y supervisión

Una vez cumplida la verificación de destino, evaluación nativa, arquitectura, instalación y licencias anteriores, usar `npm run sf:processor -- install`. Repetirlo y comparar los mismos doce IDs registrados. El script asigna P11_Configure, P11_Process y P11_Inspect a la cuenta técnica ya vinculada, sin crear actores; se comprueban cuota de franjas y límites asíncronos. `status` conserva estado privado; `run` solicita un barrido de origen Manual; `stop` detiene solo trabajos de atención registrados y revalidados. No retirar ni abortar otros trabajos.

Abrir Supervisión de compromisos, las listas de ciclos y los escalados; demostrar ámbito agente y responsable y el rechazo de edición directa. La salud técnica no afirma continuidad si no hay ejecución, si falla o si queda antigua.

[DEADLINES.md](DEADLINES.md) contiene expresiones, permisos, recuperación, prueba de 200 casos, captura programada y carreras del procesador. El manifiesto incorpora P11DeadlineTest a las pruebas exigidas. El mecanismo está instalado en el entorno vinculado y ya registró barridos reales; STATUS separa observaciones manuales y programadas. Para actualizar clases con trabajos existentes, detener previamente solo las franjas propias verificadas, conservar evidencias, desplegar y volver a instalar; no cambiar opciones globales para eludir controles.

## Publicación y evidencias

No cambiar políticas, jornadas o festivos publicados. Añadir componentes versionados, incorporarlos al manifiesto y mover P11_Settings.Active únicamente para casos nuevos. Comparar después las instantáneas y objetivos antiguos con los previos a la publicación. La publicación v2 se comprobó en el entorno vinculado: calendarios independientes, v1 conservada y reapertura con v2.

Los archivos .local, .sf, .sfdx, sesiones y salidas privadas están excluidos de Git. Las herramientas conservan una copia privada antes de sustituir un resultado anterior. No ejecutar staging, commits, push ni crear remotos desde estos scripts.

## Regresión y preparación de aceptación integral

Vencimientos y supervisión están publicados en b5fcec7. Usar `npm run acceptance -- plan`, `npm run acceptance -- local` y `npm run acceptance -- report` para obtener un conjunto local reproducible ligado a fuentes. El último comando no consulta Salesforce ni equivale a aceptación. Tras una instalación real, conservar el recibo con project, orgId, huella y fuentes sin cambios, y los resultados de las cuatro clases Apex. Los recibos heredados se conservan sin atribuirlos al candidato actual.

El recorrido API adicional es `npm run sf:lifecycle`; el plan privado permite recuperar la misma clave tras interrupción y --new solo crea otro escenario explícito terminado el anterior. Un bloqueo local residual tras caída requiere comprobar que no haya proceso activo antes de resolverlo; no borrar planes o recibos para forzar repetición.

[ACCEPTANCE.md](ACCEPTANCE.md) detalla evaluación nativa, instalación nueva, publicación v2, interfaz con actores restringidos, carreras y recuperación. La captura de escalado exige procedencia v2 por cada Run__c, trabajos y triggers compatibles de la misma organización, con todas las páginas. Un barrido posterior sin nuevos escalados puede confirmar existencia, pero no se informa como productor.

## Permisos y presentación comprobados

Los actores utilizan Minimum Access - Salesforce y reciben LightningExperienceUser y el permission set operativo de su función. Los roles nativos P11_Supervisor y P11_Agent permiten al responsable actuar sobre los registros del equipo manteniendo sharing. Las listas se comparten solo con esos roles; las técnicas, solo con P11_Supervisor. P11_Inspect concede lectura técnica de los objetos propios y sus campos, sin edición ni permisos operativos; Configure y Process conservan sus responsabilidades separadas.

Flow usa un adaptador de referencias de texto: normaliza únicamente referencias vacías, rechaza identificadores inválidos y llama al mismo servicio transaccional. El API conserva sus Id tipados. Las páginas usan lightning-flow como alojamiento; los comandos y el cálculo siguen en el servicio existente. Las instantáneas completas permanecen protegidas y el Flow presenta política, calendario e historia legibles.

Las peticiones REST que crean o actualizan casos deben incluir Sforce-Auto-Assign:FALSE para conservar el enrutado que decide el servicio. La cohorte proporciona solo campos de entrada; el servidor fija origen, estado y objetivos. Una petición incompatible se rechaza completa; recuperar las mismas claves privadas antes de reintentar. Véase [Assignment Rule Header](https://developer.salesforce.com/docs/platform/api-rest/guide/headers-autoassign.html).


## Continuación del entorno existente

Los ensayos operativos están publicados en 3a9dd13 y el acta del 7 de diciembre en 9219348745f6861cf945c6c0ea424e2e8bca293e. No repetir aprovisionamiento, selección nativa, actores ni prepare-volume para continuar su aceptación. FINAL_ACCEPTANCE documenta scripts/acceptance-runtime.cjs, planes privados y recursos temporales restaurables. La política aislada validation_v3 no altera Active=v2 ni calendarios publicados. Las doce franjas de atención se reinstalan después de cambios del manifiesto y se comprueba su continuidad. Actualizar solo documentación o la matriz de aceptación no exige otro despliegue; sus hashes documentales se registran por separado de la huella operativa. SOURCE_PROVENANCE detalla el ámbito 3, los inventarios por archivo y la auditoría de recibos históricos.


## Correspondencia reproducible de fuentes

SOURCE_PROVENANCE documenta la diferencia CRLF/LF comprobada entre 3a9dd13 y el recibo histórico, más el archivo local adicional conservado. Usar node scripts/source-audit.cjs con la referencia explícita para comparar contra el árbol actual, o indicar su copia privada original como tercer argumento. No modificar recibos anteriores para atribuirles la huella normalizada. Las nuevas regresiones y despliegues incluyen sourceSnapshot con ambos hashes por archivo y deben conservar fuentes estables hasta terminar.
