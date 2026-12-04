# Evidencia de la entrega 1

Fecha: 2026-12-04. Los identificadores y las salidas íntegras permanecen exclusivamente en .local y no se incluyen en este documento.

## Inspección y recursos

Se verificó la raíz de proyectos antes de crear la carpeta P11. Git se inicializó en main sin remoto ni commits. Se consultó el estado del repositorio anterior y se mantuvo su separación.

Las consultas de Organization, límites del Dev Hub y ScratchOrgInfo acreditan tres organizaciones activas y ninguna plaza disponible. El intento mediante el aprovisionador se detuvo con “Sin cuota disponible: ActiveScratchOrgs”. La cuota diaria estaba disponible. No se intentó resolver el bloqueo eliminando o modificando recursos anteriores.

Las evidencias privadas incluyen initial-inspection.json, resource-check.json, scratch-org-info.json y provision-quota.json. No se generó una vinculación environment.json ficticia.

## Resultados locales

| Comando | Resultado | Alcance |
| --- | --- | --- |
| npm test | 16 aprobadas, 0 fallidas | Controles locales y contratos de configuración. |
| npm run verify | 6 archivos Apex y 73 XML analizados | Sintaxis y formato; no compilación semántica. |
| npm run verify:metadata | Sin elementos desconocidos en el subconjunto contrastado | Esquema parcial, con compatibilidad documentada; no XSD completo. |
| npm run convert | Conversión correcta | Metadata API local; sin organización ni despliegue. |
| Cobertura focalizada guard.cjs | Líneas 100 %, ramas 96,15 %, funciones 100 % | Solo el control de identidad y cuota. |

Las primeras pruebas detectaron la ausencia del servicio y de la protección de evidencia. Las pruebas del control de entorno también fallaron por falta de implementación antes de incorporarla. Los comandos posteriores aprobaron los mismos contratos. No se crearon commits de esos estados.

## Salesforce y demostración pendientes

No existen resultados de despliegue, tests Apex, calendario nativo, capacidades de Entitlements/Milestones o carreras en P11. Tampoco existe una demostración de pantalla. Estos apartados no se sustituyen con una simulación local.

Para la demostración real, conservar por separado: inspección de capacidades; resultado del proceso mínimo y sus CaseMilestone; despliegue y compilación; pruebas Apex; identidades y licencias; creación por interfaz y API; rechazo de entradas no autorizadas; primera respuesta única con contenido y fechas; reasignación sin recálculo; comparación tras nueva política; respuestas paralelas y verificación persistida.

Los scripts de setup y demo utilizan claves o identidades estables y consultas previas. El runner de carreras genera un directorio diferente por ejecución. Las herramientas de guardado conservan versiones previas de las salidas.

## Alcance editorial

La revisión comprende README, AGENTS.md, documentación, configuración, manifiestos, metadatos, clases, triggers, scripts y pruebas propios. Se comprueban redacción técnica neutral y ausencia de firmas, atribuciones, relatos internos, datos privados y credenciales. Las dependencias y sus licencias se conservan. No se afirma revisión de organizaciones, historial o superficies remotas que no se han inspeccionado.

