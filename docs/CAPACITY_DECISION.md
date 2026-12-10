# Decisión de capacidad y respaldo previo

Fecha: 2026-12-05. Retirada completada exclusivamente de p10-dev, instalación original del entorno anterior, tras la autorización específica y las comprobaciones previas. Se mantiene p10-validation. La identidad técnica, organización, Dev Hub, registro activo de creación, creador y caducidad se contrastaron en lectura antes y después del respaldo. La caducidad registrada es 2027-01-02. El cierre fuente corresponde a 21279c9f5c85bd9c12b389dd253ebc784dbc9b7e; no había cambios de fuentes versionadas pendientes en aquel repositorio.

## Contenido delimitado y respaldado

| Objeto | Filas exportadas y contrastadas |
| --- | ---: |
| Account | 1 |
| Contact | 0 |
| Opportunity | 50 |
| OpportunityLineItem | 59 |
| Quote | 46 |
| QuoteLineItem | 69 |
| Product2 | 6 |
| Pricebook2 | 1 |
| PricebookEntry | 40 |
| P10_Request__c | 253 |
| P10_Application__c | 7 |
| P10_ApplicationItem__c | 30 |
| Total del grafo comercial autorizado | 562 |
| Attachment / Document / ContentDocument / ContentVersion | 0 en cada objeto |
| ContentDocumentLink del grafo | 0 |

El respaldo se conserva en un directorio privado de respaldos p10-dev, fuera de ambos repositorios, con acceso local restringido. Su ubicación exacta e identidad de destino quedan en la evidencia privada, sin incorporar datos ni identificadores del entorno anterior al repositorio actual.

Se recuperaron fuentes del commit y configuración nativa por Metadata API con estado Succeeded y 58 entradas ZIP. Se comprobaron CRC y extracción de ambos ZIP. Las consultas recuperaron todas las páginas; las 253 solicitudes requieren dos. Una segunda lectura del mismo grafo coincide con la exportación y conserva 13 páginas de JSON original, incluidos sus lexemas decimales. Se guardaron referencias necesarias de 9 identidades, 4 permisos del entorno anterior, 4 asignaciones, 1 grupo, 5 miembros, 2 perfiles y 84 comparticiones de oportunidades. No se exportaron contraseñas, sesiones, tokens ni almacenes de autenticación.

El inventario SHA-256 verifica 329 archivos sin discrepancias; se comprobaron 76 JSON de datos, páginas, esquemas y metadatos. La guía privada RESTORE.md y verify-hashes.cjs permiten inspeccionar contenido y repetir su comprobación. Estos resultados no constituyen una prueba de restauración.

## Límites encontrados

34 PricebookEntry conservan 68 referencias a 17 Product2 y 2 Pricebook2 que la cuenta técnica no recuperó ni mediante queryAll. Ninguna de las 59 líneas de oportunidad ni de las 69 líneas de presupuesto utiliza esas 34 entradas. Se conservan las entradas y los IDs de sus padres no recuperables, sin inventar sus datos ni afirmar que se conoce la causa de su ausencia.

El usuario de sistema AutomatedProcess referencia un perfil no devuelto por la consulta. Los perfiles de actores funcionales quedan mapeados; no se trata ese usuario de sistema como una identidad importable. Además, 34 Opportunity.LastAmountChangedHistoryId apuntan a historia nativa fuera del alcance comercial delimitado; no se exportó OpportunityHistory. Se conservan los diagnósticos iniciales y finales y estas exclusiones.

No se incluyen papelera, objetos fuera del grafo autorizado ni trazas privadas potencialmente sensibles. Las lecturas sucesivas no forman una instantánea transaccional global. La aprobación específica del respaldo delimitado resolvió el rechazo automático inicial de una exportación más amplia. La retirada se autorizó posteriormente sobre el recurso exacto y se ejecutó después de esta revalidación; el respaldo delimitado y su alcance se conservaron. No se ha modificado funcionalmente del entorno anterior ni se han reasignado identidades o permisos.

## Reconstrucción y consecuencias

La reconstrucción funcional exige una nueva organización del entorno anterior propia, definición y procedencia nuevas, despliegue exclusivo de su manifiesto, actores según licencias reales, catálogo idempotente y pruebas de aceptación. Los IDs y autenticaciones nuevos se mantienen separados del entorno de atención. Las comparticiones derivadas y usuarios de sistema deben generarse en su nuevo destino.

La restauración histórica es otra operación: las guardas del entorno anterior impiden insertar de forma ordinaria solicitudes, decisiones y aplicaciones protegidas. No existe un importador histórico autorizado y validado que recupere idénticos los 46 presupuestos, 253 solicitudes, 7 aplicaciones y 30 filas de aplicación. El respaldo conserva esos hechos como evidencia consultable; el sembrado no los repone. Tampoco se promete restaurar referencias cuyos padres o historia nativa no se incluyeron o no fueron recuperables.

La retirada autorizada del recurso exacto quedó completada el 2026-12-05 a las 16:55 Europe/Madrid. Antes de ejecutarla se volvieron a contrastar identidad, procedencia, caducidad, las 562 filas, configuración y contenido de los ZIP. No aparecieron cambios ni pérdidas adicionales relevantes. Una segunda copia privada verifica los mismos 329 hashes sin discrepancias; ambas copias permanecen fuera de los repositorios con acceso restringido.

La cuota activa pasó de cero a una plaza libre. El registro retirado figura eliminado y no permanece en ActiveScratchOrg. Se conservaron y contrastaron activos p10-validation y p09-validation, sus sesiones, repositorios, fuentes y evidencias. No se modificaron autenticaciones locales ni destinos predeterminados. La operación no se repite y no autoriza otra retirada.

Con la plaza liberada se creó el entorno propio de atención, separado del Dev Hub y de los demás proyectos. Su vinculación real, registro creador y licencias se conservan en .local/environment.json y .local/capabilities.json. No se importaron datos del entorno anterior. La ubicación exacta de las dos copias y el acta de retirada están referenciadas en .local/capacity-release/retirement-pointer.json; los materiales publicables omiten rutas e identidades privadas.

La reconstrucción futura no promete identidad histórica: el respaldo preserva evidencia consultable, con los límites anteriores, y p10-validation no se presenta como copia equivalente del historial retirado.
