# Estado de las entregas

Fecha de comprobación: 2026-12-05, Europe/Madrid.

## Repositorio y cambios conservados

Repositorio gestion-incidencias-sla-salesforce, rama main, remoto origin configurado y commit base 8b21b268f27bed4c684ed9204d048fb2222e6bdf publicado. Las correcciones de esta revisión son locales, sin staging, commits ni push. Se conserva el cambio previo de .forceignore que excluye jsconfig.json y .eslintrc.json.

La afirmación inicial “sin remoto ni commits” correspondía al arranque del 2026-12-04 y ya no describe el estado actual.

## Recursos comprobados en vivo

Un único Dev Hub autenticado, identidad consultada y tres registros activos de ScratchOrgInfo. ActiveScratchOrgs: máximo 3, restantes 0. DailyScratchOrgs: máximo 6, restantes 6. No existe P11 entre esos registros ni vinculación privada environment.json.

Playwright se conectó a la pestaña existente de Salesforce. En esa misma sesión se abrió Setup → Dev Hub y se comprobó que la opción ya está activada. No se cambiaron sus ajustes ni se abrieron otras ventanas. La conexión a ese Dev Hub no constituye un destino P11.

El endpoint de identidad UserInfo se consultó en modo lectura con una autenticación existente y respondió correctamente. Esto comprueba el mecanismo de identificación, no permisos operativos ni licencias de actores P11.

## Preparación local corregida

- Los permission sets de agente y responsable declaran lectura de los campos estándar que consulta el servicio, incluidos los campos SLA. Solo Subject y Priority de las nuevas concesiones permiten escritura de entrada; los controles de servidor siguen rechazando modificaciones directas del caso.
- Se añade una prueba Apex que verifica todos los campos de la consulta desde ambos perfiles mínimos antes de crear un caso. Su ejecución real sigue pendiente.
- La validación Apex compara jornada, días y zona con la versión publicada y deja de fijarlos a Madrid y 09:00–17:00. El calendario v1 conserva sus valores originales.
- El validador local de publicación contrasta calendario, fechas, festivos y asociaciones exactas. No calcula objetivos ni sustituye BusinessHours.
- El despliegue conserva sus errores y estados en evidencia privada y solo registra publicación si Salesforce devuelve done=true, success=true y Succeeded.
- La arquitectura requiere una evaluación nativa del mismo orgId para las seis reglas de compatibilidad. Asociar dos hitos o escribir un motivo no satisface ese control.
- Antes de mutar se contrasta la identidad real de las sesiones técnica, Dev Hub y actores con la vinculación privada.

## Comprobaciones locales

npm test: 26 pruebas aprobadas, sin fallos. Cubren guardas de raíz, cuota, identidad y sesión; publicación de calendarios y asociaciones; estado de despliegue y evaluación nativa; contratos de metadatos y sintaxis.

npm run verify: cuatro clases y dos triggers analizados; 73 XML bien formados. npm run verify:metadata: contraste estructural parcial aprobado. Estos análisis no resuelven tipos ni referencias como el compilador de Salesforce.

La conversión de manifest/package.xml a Metadata API se ejecutó correctamente y se conserva en una carpeta nueva de .local/conversions. Los resultados de la revisión inicial del 2026-12-04 se mantienen como históricos privados.

## Compilación y despliegue

No ejecutados en Salesforce: falta una organización P11. La arquitectura continúa provisional. No hay un resultado de compilación semántica, instalación o evaluación nativa que permita declarar completada la entrega 1.

## Pruebas Apex, API, interfaz y concurrencia

Las pruebas Apex están preparadas, incluidas las nuevas comprobaciones de FLS y configuración versionada. Ninguna se ha ejecutado en P11.

No se han ejecutado demostración API, creación por pantalla, publicación v2 con comparación persistida ni carreras reales. La conexión de Playwright y la lectura de Setup no acreditan esas pruebas. Los tres actores previstos siguen siendo dos agentes y un responsable, con licencias pendientes de comprobación en P11.

## Entrega 1

Preparación local corregida; aceptación real pendiente. Faltan evaluación nativa completa, arquitectura fundamentada, compilación, despliegue, Apex, calendario real, actores y permisos efectivos, API, interfaz, conservación tras publicación v2 y solicitudes paralelas con verificación persistida.

## Entrega 2

No iniciada funcionalmente: su precondición es la aceptación real de la entrega 1. Se conserva el diseño de resolución, pausas, reanudaciones, reapertura y prioridad por ciclo. No se declaran implementadas esas acciones, los vencimientos programados ni el escalado de la entrega 3.

## Intervención imprescindible y siguiente paso

Completar alta, activación y autenticación de una Developer Edition gratuita independiente como nuevo Dev Hub, según [el procedimiento exacto](DEV_HUB.md). No se retiran recursos anteriores ni se contratan servicios. En cuanto exista esa autenticación con cuota, procede aprovisionar P11 y continuar automáticamente con las comprobaciones; la entrega 2 continuará sin otra confirmación cuando la primera quede aceptada.

