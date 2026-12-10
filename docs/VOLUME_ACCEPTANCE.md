# Aceptación de volumen autónomo

Fecha: 2026-12-07, Europe/Madrid. Se utilizó exclusivamente la cohorte original de 200 casos, sin recrearla ni cambiar relojes, objetivos o campos operativos.

## Tiempo y resultados

El reloj HTTP nativo observado a las 09:03:20 GMT confirmó el día y hora reales de Salesforce. Los 200 objetivos persistidos eran 2026-12-07 09:00 UTC, lunes 7 a las 10:00 Madrid; primer minuto tardío 10:01 Madrid. El barrido del minuto objetivo no produjo hechos, de acuerdo con la frontera inclusiva.

| Función | Inicio UTC | Fin UTC | Estado | Candidatos revisados | Hechos de la cohorte | Lotes | Errores/fallos |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Productor Scheduled | 09:05:11 | 09:05:23 | Succeeded / Batch Completed | 219 | 200 | 22/22 | 0 |
| Confirmación Scheduled posterior | 09:10:03 | 09:10:13 | Succeeded / Batch Completed | 219 | 0 | 22/22 | 0 |

Se recuperaron 200 escalados Response con claves únicas, uno por caso. El productor registró 202 escalados totales: 200 de la cohorte y dos ajenos, que no se cuentan como parte del ensayo. La confirmación posterior no produjo escalados. Los hechos vinculan exactamente su Run__c productor, no la última ejecución disponible.

Objetivos, propietarios, prioridades y versiones de los 200 casos coinciden con la instantánea original. Fechas del hecho, primer minuto de incumplimiento y marcas efectivas concuerdan con el objetivo y el intervalo productor. Se comprobaron los lotes completos y ausencia de errores en ambos trabajos.

## Procedencia y conservación

La captura recupera todas las referencias exactas de los hechos, Run, Batch, clases propias, ScheduledApex y CronTrigger reales de la misma organización y cuenta técnica verificadas. Contrasta propietario, clases, expresión, zona, disparos y fechas; recupera todas las páginas y conserva sus respuestas originales. producingRuns y confirmation están separados en el resultado.

Los artefactos íntegros están en .local/closing/volume-capture: volume.json, result.json, provenance-pages.json y state.json. volume-reference.json identifica su origen privado y contexto de fuentes. No se incluyen identidades, IDs de casos ni sesiones en documentos públicos. La captura superó assertFinalVolumeEvidence, que exige un barrido independiente iniciado después de finalizar todos los productores y sin hechos nuevos de la cohorte.

Este grafo se archivó antes de detener exclusivamente las franjas de atención para obtener el nuevo recibo de despliegue. Los triggers reinstalados posteriormente no se presentan como productores históricos. No se sustituyeron productores por barridos manuales ni se editaron hechos para completar el ensayo.

## Reproducción de la comprobación

La observación se realizó mediante sf:verify, sf:processor -- status y sf:processor -- capture-volume. La cohorte y los recibos se conservan; no repetir prepare-volume. El validador puro puede comprobar el paquete archivado sin escribir en Salesforce:

~~~javascript
const fs = require('node:fs');
const { assertFinalVolumeEvidence } = require('./scripts/lib/processing.cjs');
const v = JSON.parse(fs.readFileSync('.local/closing/volume-capture/volume.json'));
assertFinalVolumeEvidence(v.cohort, v.cases, v.facts, v.run, v.job, v.provenance);
~~~

Una captura nueva requiere todavía procedencia nativa recuperable de sus productores. Si la plataforma ha retirado registros históricos, conservar y verificar el archivo original; no reemplazar su procedencia por los nuevos triggers. La aceptación global y su correspondencia final de fuentes están en TECHNICAL_CLOSURE.
