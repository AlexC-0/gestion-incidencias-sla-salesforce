# Correspondencia de fuentes y recibos

Fecha: 2026-12-07. Referencia pública contrastada: 3a9dd13f41d1a032440d474b7e9de8f9e18d084e. Los recibos originales y una copia privada exacta de todas las fuentes locales se conservaron antes de corregir las herramientas.

## Causa comprobada

La auditoría reproduce la huella de los 272 archivos operativos publicados: 4103588d71b9d9d17d85b4debce8a5acc6a33c15ad18e8ca2d76393acf8d101d. Sobre los mismos 272 archivos, sus bytes locales originales reproducen exactamente 8ada611cad2f429b32a7f621960a547d678c4418659e307aa73f1f07e82cdd17, la huella registrada tanto por la regresión local como por el despliegue del 2026-12-05.

Hay 14 diferencias de representación CRLF/LF. No hay diferencias adicionales de contenido en los archivos publicados; rutas y orden coinciden. El ajuste core.autocrlf=true y las reglas de texto explican la normalización observada al publicar. La conclusión se basa en los bytes de cada archivo y en ambas huellas reproducidas, no solo en esa configuración.

| Archivo | CRLF locales originales | CRLF publicados | Contenido igual al convertir solo CRLF a LF |
| --- | --- | --- | --- |
| force-app/main/default/triggers/P11EscalationTrigger.trigger | 3 | 0 | Sí |
| force-app/main/default/triggers/P11ProcessingAttemptTrigger.trigger | 3 | 0 | Sí |
| force-app/main/default/triggers/P11ProcessingRunTrigger.trigger | 3 | 0 | Sí |
| force-app/main/default/triggers/P11ProcessorTrigger.trigger | 3 | 0 | Sí |
| native-probe/.forceignore | 1 | 0 | Sí |
| scripts/acceptance.cjs | 1 | 0 | Sí |
| scripts/lib/acceptance.cjs | 1 | 0 | Sí |
| scripts/lib/processing-provenance.cjs | 1 | 0 | Sí |
| scripts/lib/processing.cjs | 1 | 0 | Sí |
| scripts/lib/query-pages.cjs | 1 | 0 | Sí |
| scripts/lib/source.cjs | 1 | 0 | Sí |
| test/acceptance.test.cjs | 1 | 0 | Sí |
| test/deadlines.test.cjs | 2 | 0 | Sí |
| test/query-pages.test.cjs | 1 | 0 | Sí |

Existe además force-app/main/default/lwc/jsconfig.json, no publicado en esa referencia. Es configuración de herramientas LWC, con referencias a typings locales; permanece incluido en el candidato y en su huella. La huella completa local original, contando ese archivo, es 99a4f840702187f3e99ae631f6da2b06d84076cfdc29d1db1cdec0efca549796. No se elimina ni se oculta para forzar coincidencias. Comparar el subconjunto publicado reconstruye el recibo histórico; no atribuye ese archivo adicional al despliegue anterior.

## Reproducción

Desde la raíz del repositorio, con la copia privada original conservada:

~~~powershell
node scripts/source-audit.cjs 3a9dd13f41d1a032440d474b7e9de8f9e18d084e .local/closing/original-source
~~~

Sin el tercer argumento compara esa referencia con el árbol actual. Es una lectura Git sin staging ni cambios de historial. La salida completa queda en .local/closing/source-audit.json, con hash crudo por archivo, líneas CRLF, diferencias normalizadas, faltantes y adicionales. original-source-snapshot.json conserva la lista original, original-deployment.json y original-local-regression.json los recibos intactos. Las fuentes del recibo anterior se reconstruyen con una huella coincidente; sus recibos originales no contenían inventario completo. Los nuevos recibos sí lo conservan.

## Huella portable de ámbito 3

Se mantiene el ámbito: todos los archivos de force-app, manifest, native-probe, config, scripts y test, más package.json, package-lock.json y sfdx-project.json. Solo config/acceptance-plan.json se separa como documento con hash propio; conserva la excepción explícita del ámbito 2. Se incluyen archivos adicionales dentro de ese ámbito, incluido jsconfig.json.

Las rutas se convierten a POSIX y se ordenan por punto de código, sin depender de locale ni del orden del sistema de archivos. Se rechazan rutas ambiguas y colisiones. Para UTF-8 válido sin NUL se convierte únicamente CRLF a LF. BOM, espacios, Unicode, CR aislado y contenido permanecen significativos. Los bytes binarios o UTF-8 inválido se conservan exactos.

Cada inventario nuevo registra sha256 canónico y rawSha256 por archivo, digest agregado canónico y rawDigest, además de hashes documental canónico y crudo. La regresión y el despliegue comprueban que no cambie ninguna de las dos representaciones durante su ejecución. El ámbito 3 no se aplica retroactivamente a recibos del ámbito 2: la auditoría histórica y los nuevos recibos se consultan por separado.

Las regresiones contrastan entradas LF/CRLF, rutas y orden Windows/POSIX, contenido real, archivos adicionales, binarios, BOM, Unicode y rechazo de ambigüedades. No equivalen a afirmar una ejecución nativa de la suite en otro sistema operativo. La validación final de fuentes, manifiesto y pruebas se registra en STATUS y TECHNICAL_CLOSURE.

## Fuentes de la revisión local del 10 de diciembre

La base revisada es 9219348745f6861cf945c6c0ea424e2e8bca293e. Las etiquetas, generadores y conversión corregidos cambian la huella operativa; los recibos de 81 comprobaciones locales y 56 Apex no se atribuyen al árbol actual. Los recibos locales nuevos conservan los mismos algoritmos canónico/crudo de ámbito 3, sin modificar inventarios, bytes ni hashes históricos. La matriz conserva por separado sus hashes documentales y sus 18 criterios históricos. El paquete físico nuevo exige 89 archivos y 198 miembros; los recibos antiguos de conversión no prueban ese contenido. [LOCAL_REVIEW.md](LOCAL_REVIEW.md) delimita esta revisión.
