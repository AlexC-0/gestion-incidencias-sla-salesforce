# Recursos de la cuenta existente

Decisión vigente: utilizar exclusivamente la cuenta Salesforce Developer y su Dev Hub existentes. No se requieren nuevas cuentas Developer, nuevos Dev Hub, servicios ni licencias de pago. La recomendación anterior de alta independiente queda sustituida.

## Estado vigente de capacidad

La retirada exclusiva de p10-dev y el respaldo en dos copias ya quedaron completados en la base publicada 128efb0. La aplicación dispone de su organización propia vinculada, tres actores mínimos y cuatro de cinco licencias Salesforce usadas. No repetir retirada, aprovisionamiento ni selección de entorno. CAPACITY_DECISION y STATUS documentan el resultado; los apartados siguientes son el registro histórico anterior a esa operación y no describen un bloqueo actual.

## Revisión histórica acotada de 2026-12-05

| Recurso | Uso comprobado | Caducidad | Licencias Salesforce |
| --- | --- | --- | --- |
| Cuenta Developer / Dev Hub existente | Tres scratch orgs activas de tres; ninguna de este proyecto | Sin caducidad de scratch org | 4 ocupadas de 4 |
| p09-validation | del entorno de validación conservado Validation V1 | 2027-01-02 | 4 ocupadas de 5 |
| p10-dev | del entorno anterior, entorno original; proyecto documentado como cerrado | 2027-01-02 | 2 ocupadas de 2 |
| p10-validation | del entorno anterior, validación posterior de cierre | 2027-01-03 | 2 ocupadas de 2 |

La cuota diaria tiene seis plazas disponibles; no sustituye la cuota simultánea agotada. Los registros de procedencia, IDs y autenticaciones se conservan solo en .local/runs/2026-12-05-e2-1796475570845. No se adopta una organización por su alias.

El único candidato planteado para evaluar retirada es p10-dev. Se conserva p10-validation como instalación posterior con aceptación documentada. El cierre técnico del proyecto no demuestra por sí solo ausencia de uso actual: la decisión requiere valorar el contenido existente y sus respaldos.

## Propuesta histórica de retirada, sin ejecución

p10-dev contiene, según la inspección histórica anterior al respaldo: 50 Opportunity, 46 Quote, 69 QuoteLineItem, 6 Product2, 7 P10_Application__c y 30 P10_ApplicationItem__c. No se han inventariado íntegramente adjuntos, todos los objetos auxiliares ni todo el contenido binario. La preparación posterior del respaldo delimitado y sus resultados están en [CAPACITY_DECISION.md](CAPACITY_DECISION.md). En aquel momento no se había autorizado ni ejecutado la retirada; su finalización el 2026-12-05 consta en CAPACITY_DECISION.

Antes de considerar la retirada:

1. Fijar en el proyecto del entorno anterior la revisión de fuentes correspondiente a su cierre, el manifiesto, los cambios locales si existen, definición de scratch org, configuración de permisos y scripts de instalación. Conservar también las evidencias privadas y sus huellas, sin exportar sesiones ni tokens.
2. Exportar por lectura todos los objetos del grafo: Account, Contact, Opportunity, OpportunityLineItem, Quote, QuoteLineItem, Product2, Pricebook2, PricebookEntry, P10_Request__c, P10_Application__c y P10_ApplicationItem__c; añadir campos personalizados, claves persistentes, versiones, usuarios referenciados, recibos y evidencias. La exportación debe recuperar todas las páginas queryAll/nextRecordsUrl con campos obtenidos de describe; un límite de 200 filas o la primera página no constituye respaldo completo.
3. Inventariar ContentDocumentLink y archivos adjuntos asociados; respaldar metadatos y binarios cuando existan. Preservar el mapa de IDs y relaciones, recuentos, valores decimales originales, fechas y hashes de cada archivo. Guardarlo dentro del espacio privado del entorno anterior de retirada, separado del entorno de atención.
4. Verificar que se pueden leer íntegramente los archivos exportados, que sus recuentos concuerdan con la plataforma y que sus relaciones e importes son coherentes. El respaldo debe conservar el historial como evidencia consultable aunque se retire la organización temporal.
5. Documentar explícitamente la recuperación funcional: aprovisionar en el mismo Dev Hub una scratch org del entorno anterior propia con su definición y procedencia nuevas, desplegar su manifest/package.xml, preparar sus identidades y catálogo idempotente y repetir sus pruebas. Los IDs y autenticaciones serían nuevos; no se trasladan al entorno actual.
6. Tratar la recuperación de hechos históricos como un problema separado. Los triggers del entorno anterior protegen recibos y evidencias y no hay un importador histórico autorizado verificado para reinsertarlos. El sembrado ordinario reconstruye configuración y catálogo, no los 46 presupuestos ni sus decisiones y aplicaciones. No se promete una restauración idéntica. Si se exige conservar ese historial dentro de Salesforce, no retirar hasta diseñar y verificar su restauración, o mantener la organización hasta su caducidad natural.
7. Solo después de comprobar el respaldo y aceptar expresamente las consecuencias de la retirada podrá prepararse una solicitud de borrado del ID exacto comprobado. No se incluye aquí una orden de borrado ejecutable y no se cambian actividad, propietarios, alias ni recursos anteriores.

Esta propuesta no es una autorización ni un respaldo completado. Mientras no se resuelva, la implementación local continúa y la aceptación en Salesforce permanece pendiente.

## Aprovisionamiento de atención si se libera capacidad

.local/resource-scope.json vincula el ID, usuario técnico e identidad real del Dev Hub existente comprobado. Los scripts rechazan otro Dev Hub. La vinculación es privada; no se construye a partir de un nombre o de valores de ejemplo.

~~~powershell
$env:P11_DEV_HUB = '<cuenta existente verificada>'
npm run sf:provision
npm run sf:verify
npm run sf:inspect
~~~

La creación exige cuota real y conserva cualquier intento pendiente para impedir duplicados. Después se comprobarán las licencias efectivas de la scratch org de atención antes de crear actores. Las licencias de otros entornos no se trasladan, ni se presuponen plazas nuevas en la cuenta Developer. El escenario de validación conserva dos agentes y un responsable cuando la capacidad comprobada lo permita; si no, se declarará la limitación sin presentar administración como prueba de permisos restringidos.

## Registro histórico de Aceptación integral

Se verificó en lectura la procedencia exacta de p10-dev y se preparó el respaldo delimitado autorizado fuera de los repositorios. No se modifica la cuota simultánea con una exportación de lectura. El contenido, hashes, relaciones no recuperables y límites de restauración se registran en [CAPACITY_DECISION.md](CAPACITY_DECISION.md). Este estado previo quedó superado por la retirada específica del 2026-12-05; no constituye una autorización vigente.
