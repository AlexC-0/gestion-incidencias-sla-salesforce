# Estado de las entregas

Fecha: 2026-12-05, Europe/Madrid. main local y remoto contrastados en lectura: b5fcec76acecc3349f4b4eb418557a0388082855. Las entregas 1–3 están publicadas en esa referencia; continúan pendientes de aceptación en Salesforce. Los cambios de entrega 4 permanecen locales, sin staging, commit ni push. La V1 sigue abierta.

## Estados separados

| Área | Implementación / preparación | Comprobación local | Salesforce P11 / aceptación |
| --- | --- | --- | --- |
| Entrega 1 | Creación, clasificación, toma y primera respuesta publicadas | Contratos, configuración, sintaxis y conversión | Sin compilación o ejecución; pendiente |
| Entrega 2 | Ciclos, resolución, pausas, reapertura y prioridad publicados | Contratos y guardas declaradas | Apex y recorrido real pendientes |
| Entrega 3 | Detector, escalados, lotes, scheduler y supervisión publicados | Implementación revisada; captura corregida en entrega 4 | API, carreras e interfaz pendientes; autonomía no demostrada |
| Entrega 4 | Procedencia v2, regresión integral, recorrido API de dos ciclos y matriz de 18 criterios | 53 comprobaciones; análisis de 17 Apex y 183 XML; contraste parcial y conversión | Preparación disponible; aceptación no completada |
| Recursos | Cuenta y Dev Hub existentes conservados | Sin .local/environment.json P11 | Sin despliegue P11; no se retiraron entornos |
| Respaldo de capacidad | Exportación delimitada de p10-dev autorizada y preparada fuera de ambos proyectos | 562 filas, páginas completas, ZIP y hashes comprobados con límites | Lectura real P10 exclusivamente; no valida P11 ni libera capacidad |

## Corrección de evidencias

El defecto permitía atribuir autonomía a escalados manuales al presentar otro barrido programado. La captura v2 recupera los Run__c reales y sus trabajos/clases/triggers nativos de la misma organización y cuenta verificadas. Rechaza productores manuales, desconocidos o fallidos, fechas fuera del intervalo y trabajos o triggers incompatibles. Contrasta también disparos suficientes y terminación del ScheduledApex. Recupera todas las referencias y páginas, sin límite de últimas ejecuciones.

producingRuns y confirmation separan generación y barrido posterior; una repetición puede producir cero hechos y confirmar los anteriores. Los artefactos viejos sin procedencia v2 no acreditan autonomía. Las regresiones reprodujeron el defecto antes de la corrección y pasan después. Son pruebas del validador local, no ejecuciones de scheduler.

Los recibos nuevos de despliegue vinculan project, orgId y fuentes anteriores a la operación. Si cambian las fuentes, no se acredita correspondencia. El recorrido sf:lifecycle conserva solicitudes, claves y plan ligado a fuentes, verifica dos ciclos y tres identidades y compara historia y objetivos; está preparado, no ejecutado.

## Verificaciones y resultados

| Fase | Resultado real |
| --- | --- |
| Implementación y preparación | Revisadas mediante matriz y referencias existentes |
| Regresión local | 53 comprobaciones aprobadas; no lógica Apex ejecutada |
| Sintaxis / XML | 17 archivos Apex y 183 XML analizados |
| Estructura Metadata | 187 XML contrastados con esquema parcial; no XSD completo |
| Conversión | Manifiesto convertido sin despliegue |
| Compilación y despliegue P11 | No ejecutados |
| Pruebas Apex P11 | Preparadas, no ejecutadas |
| API P11 | Herramientas preparadas, no ejecutadas |
| Interfaz P11 | Sin demostración |
| Concurrencia real | Sin evidencia de solapamiento en servidor |
| Scheduler autónomo | Sin observación real; llamada manual y test no lo acreditan |

npm run acceptance -- local conserva resultados de cada fase local y huella de fuentes en una ejecución privada nueva. report mantiene V1 abierta y no vuelve a contrastar sesiones ni acepta Salesforce. [ACCEPTANCE.md](ACCEPTANCE.md) contiene la matriz criterio → implementación → evidencia → resultado → pendiente y los procedimientos reproducibles.

## Respaldo y bloqueos concretos

El respaldo privado p10-dev contiene fuentes, configuración nativa, 562 filas comerciales y sus referencias autorizadas, 13 páginas de JSON original y verificaciones SHA-256 de 329 archivos. Las 253 solicitudes se recuperaron en dos páginas. No había archivos o adjuntos que descargar. Los límites incluyen 34 entradas de catálogo con padres no recuperables, un perfil de usuario de sistema y referencias a historia nativa no exportada; no existe prueba de restauración idéntica de historia protegida. [CAPACITY_DECISION.md](CAPACITY_DECISION.md) detalla contenido y consecuencias.

No hay destino P11 vinculado. El inventario histórico registró tres scratch orgs activas de tres; no se reconsultó capacidad sin un indicio nuevo de cambio. La verificación y respaldo de p10-dev fueron de lectura y no liberaron capacidad. p10-validation, P09 y el Playground se conservaron. No se solicitan nuevas cuentas, Dev Hubs ni servicios de pago.

La decisión mínima pendiente sobre capacidad requiere autorización específica de retirada del recurso exacto y aceptación de las pérdidas y límites del respaldo; esa autorización no se ha concedido ni ejecutado. Si se necesita conservar la historia viva, debe mantenerse el destino o demostrarse antes su restauración. Tras capacidad confirmada, preparar P11 propio, completar el contraste nativo y ejecutar todas las fases reales. La arquitectura sigue provisional y V1 no se cierra.
