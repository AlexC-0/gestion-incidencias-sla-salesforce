# Evidencia de la entrega 1

## Ampliación local de entrega 2 · 2026-12-05

La decisión vigente limita el entorno a la cuenta Developer existente y permite desarrollar la entrega 2 sin esperar plataforma. La revisión de recursos se realizó una vez: cuota simultánea 3/3 ocupada y licencias Developer 4/4; p09-validation 4/5, p10-dev y p10-validation 2/2. Procedencia, caducidad y resultados nuevos se conservan en .local/runs/2026-12-05-e2-1796475570845.

El candidato p10-dev se contrastó en lectura y contiene 50 oportunidades, 46 presupuestos, 69 líneas, 6 productos, 7 aplicaciones y 30 filas de evidencia de aplicación. Se consultó el cierre documentado de P10. No se respaldó, borró, desactivó ni sobrescribió ningún entorno. La propuesta incluye límites de restauración histórica; no equivale a una retirada aprobada.

Se implementaron el modelo de ciclos, sus guardas, resolución, pausas, reanudación, reapertura y prioridad. El Flow incorpora las actuaciones y la consulta de ciclos. El runner HTTP añade pausa frente a resolución y dos reaperturas, manteniendo explícitos los pasos secuenciales de preparación.

Resultados ejecutados: npm test, 31 aprobadas; análisis de 8 archivos Apex y 105 XML; contraste parcial Metadata y conversión local correctos. Las regresiones nuevas fallaron primero por ausencia de modelo, acciones y guardas, y aprobaron después de implementarlos. No se presentan estas pruebas como ejecución de la lógica Apex.

P11ResolutionTest prepara fronteras de minuto, resolución puntual y tardía, pausa dentro/fuera de jornada, festivo, fin de semana y horario estacional, permisos, modificación directa, reintentos, versión obsoleta, cambio de prioridad, reasignación, reaperturas sucesivas y rollback de caso/ciclo/evidencia. Sigue sin ejecutarse en Salesforce. Publicación incremental v2, pruebas reales API/interfaz y carreras siguen pendientes. La V1 no está cerrada.

## Revisión previa de 2026-12-05

Repositorio local en main, remoto origin existente y commit base 8b21b268f27bed4c684ed9204d048fb2222e6bdf. Se conserva el cambio previo de .forceignore. No se ejecutan staging, commits ni push en esta revisión.

La consulta actual de autenticaciones, Organization, límites y ScratchOrgInfo confirma un Dev Hub autenticado, tres scratch orgs activas, ninguna P11 y cero plazas simultáneas. La cuota diaria conserva seis disponibles. La evidencia nueva está separada en .local/runs/2026-12-05-1796473485900.

Playwright se conectó a la pestaña existente de Salesforce. Se comprobó visualmente que Dev Hub ya estaba activado; no se modificaron opciones. Esta lectura de configuración corresponde al Dev Hub existente y no acredita una instalación P11 ni demostración funcional de sus actores.

El endpoint UserInfo respondió correctamente con la autenticación inspeccionada. Se utiliza para contrastar la identidad real de cada sesión antes de mutar; no se confunde consultar un registro User con ser ese usuario. Los identificadores y datos personales de la respuesta no se incluyen en materiales publicables.

| Comando o comprobación | Resultado observado | Límite |
| --- | --- | --- |
| npm test | 26 aprobadas, 0 fallidas | Herramientas, contratos y sintaxis locales. |
| npm run verify | 6 archivos Apex y 73 XML correctos | No compila semánticamente en Salesforce. |
| npm run verify:metadata | Aprobado en el subconjunto contrastado | No sustituye Metadata API real. |
| npm run convert | Conversión correcta a una carpeta nueva | No hay despliegue. |
| Publicación de calendario | Metadatos v1 coherentes; fixtures v2 con otro horario y zona aceptados | No se publicó v2 ni se compararon casos persistidos. |
| Permisos estándar | Concesiones explícitas en ambos permission sets; prueba Apex preparada | Acceso efectivo y validez de despliegue pendientes. |
| Evaluación nativa | Se rechazan evidencias incompletas y decisiones de otro orgId | No hay evaluación P11 ejecutada. |
| Resultado de despliegue | Pruebas rechazan Failed, InProgress y éxito parcial | No hay un job de instalación P11. |

Las regresiones nuevas se ejecutaron primero con ausencia de implementación y detectaron los fallos previstos. Se volvieron a ejecutar tras las correcciones y aprobaron. No se registran esas pruebas locales como ejecución Apex, API, interfaz o carreras.

Esta revisión inicial mantenía la entrega 2 condicionada a la aceptación de la primera. Esa planificación está sustituida por el desarrollo local independiente y el uso exclusivo de los recursos existentes descritos en [DEV_HUB.md](DEV_HUB.md).

El alcance editorial actual comprende todos los materiales propios publicables, incluidas instrucciones, nuevas herramientas, pruebas y documentación. Se excluyen .local, .git y dependencias de terceros; se conservan licencias y referencias legítimas. No se afirma revisión de organizaciones o artefactos remotos no inspeccionados.

## Registro inicial de 2026-12-04

Los resultados siguientes se conservan como hechos históricos de la apertura del proyecto. El remoto y el commit existentes hoy se describen en la revisión actual.

Fecha: 2026-12-04. Los identificadores y las salidas íntegras permanecen exclusivamente en .local y no se incluyen en este documento.

### Inspección y recursos

Se verificó la raíz de proyectos antes de crear la carpeta P11. Git se inicializó en main sin remoto ni commits. Se consultó el estado del repositorio anterior y se mantuvo su separación.

Las consultas de Organization, límites del Dev Hub y ScratchOrgInfo acreditan tres organizaciones activas y ninguna plaza disponible. El intento mediante el aprovisionador se detuvo con “Sin cuota disponible: ActiveScratchOrgs”. La cuota diaria estaba disponible. No se intentó resolver el bloqueo eliminando o modificando recursos anteriores.

Las evidencias privadas incluyen initial-inspection.json, resource-check.json, scratch-org-info.json y provision-quota.json. No se generó una vinculación environment.json ficticia.

### Resultados locales

| Comando | Resultado | Alcance |
| --- | --- | --- |
| npm test | 16 aprobadas, 0 fallidas | Controles locales y contratos de configuración. |
| npm run verify | 6 archivos Apex y 73 XML analizados | Sintaxis y formato; no compilación semántica. |
| npm run verify:metadata | Sin elementos desconocidos en el subconjunto contrastado | Esquema parcial, con compatibilidad documentada; no XSD completo. |
| npm run convert | Conversión correcta | Metadata API local; sin organización ni despliegue. |
| Cobertura focalizada guard.cjs | Líneas 100 %, ramas 96,15 %, funciones 100 % | Solo el control de identidad y cuota. |

Las primeras pruebas detectaron la ausencia del servicio y de la protección de evidencia. Las pruebas del control de entorno también fallaron por falta de implementación antes de incorporarla. Los comandos posteriores aprobaron los mismos contratos. No se crearon commits de esos estados.

### Salesforce y demostración pendientes

No existen resultados de despliegue, tests Apex, calendario nativo, capacidades de Entitlements/Milestones o carreras en P11. Tampoco existe una demostración de pantalla. Estos apartados no se sustituyen con una simulación local.

Para la demostración real, conservar por separado: inspección de capacidades; resultado del proceso mínimo y sus CaseMilestone; despliegue y compilación; pruebas Apex; identidades y licencias; creación por interfaz y API; rechazo de entradas no autorizadas; primera respuesta única con contenido y fechas; reasignación sin recálculo; comparación tras nueva política; respuestas paralelas y verificación persistida.

Los scripts de setup y demo utilizan claves o identidades estables y consultas previas. El runner de carreras genera un directorio diferente por ejecución. Las herramientas de guardado conservan versiones previas de las salidas.

### Alcance editorial

La revisión comprende README, AGENTS.md, documentación, configuración, manifiestos, metadatos, clases, triggers, scripts y pruebas propios. Se comprueban redacción técnica neutral y ausencia de firmas, atribuciones, relatos internos, datos privados y credenciales. Las dependencias y sus licencias se conservan. No se afirma revisión de organizaciones, historial o superficies remotas que no se han inspeccionado.
