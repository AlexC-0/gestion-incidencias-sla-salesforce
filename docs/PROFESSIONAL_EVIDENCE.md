# Ficha de evidencia profesional

**Proyecto:** gestión de incidencias y compromisos de atención en Salesforce. **Hito:** V1 técnicamente apta para cierre a 2026-12-07. **Ámbito:** entorno propio de validación, datos ficticios y cuenta/Dev Hub existentes.

## Problema y solución

Controlar primera respuesta y resolución con tiempo laborable, pausas, reaperturas, políticas versionadas y supervisión sin perder hechos históricos. La solución combina Case, colas, roles, permission sets, listas y Flows con un servicio Apex transaccional. BusinessHours calcula objetivos; un procesador por lotes detecta incumplimientos y crea escalados internos únicos.

## Capacidades demostradas

Autorización y acceso en servidor; bloqueo y versiones; reintentos idempotentes; conservación de primera respuesta y ciclos resueltos; publicación incremental de calendarios; integridad de hechos; recuperación por candidato; programación y supervisión; regresión reproducible y trazabilidad de fuentes y despliegues.

## Resultados verificables

- 81 comprobaciones locales y 56 pruebas Apex aprobadas; manifiesto final Succeeded y 278 archivos inventariados vinculados a las mismas fuentes.
- Tres actores Minimum Access - Salesforce en recorridos API y pantalla publicados, con rechazos de acceso directo e historia conservada.
- Pausa operativa con 2 minutos consumidos y 3 laborables excluidos, presupuesto restante nativo comprobado y resolución puntual.
- Fallo real controlado de candidato con continuación de otro, recuperación programada enlazada y ausencia de duplicados.
- Seis familias de carreras con solapamiento nativo del mismo caso/ciclo y resultados compatibles.
- 200 escalados autónomos de la cohorte original, confirmados por otro barrido programado; 22 lotes completos y cero errores en cada ejecución.
- V1/v2 y Default conservados; doce franjas reinstaladas con continuidad posterior observada.

## Evidencia revisable y límites

[Acta técnica](TECHNICAL_CLOSURE.md), [matriz de aceptación](ACCEPTANCE.md), [correspondencia de fuentes](SOURCE_PROVENANCE.md) y [volumen autónomo](VOLUME_ACCEPTANCE.md) vinculan hechos, contexto y resultados. Los identificadores, datos, sesiones y salidas íntegras permanecen privados.

No se acredita un servicio productivo, comunicaciones reales, carga ilimitada, latencia garantizada, interrupción Batch, capacidad agotada ni el instante exacto de adquisición de un bloqueo. Los seis contrastes nativos justifican una decisión para las reglas ensayadas, sin generalizar limitaciones de plataforma. No hay infraestructura externa ni un segundo calculador por compromiso.

La ficha conserva resultados históricos del 7 de diciembre publicados en 9219348745f6861cf945c6c0ea424e2e8bca293e. La revisión local del 10 de diciembre tiene fuentes y recibos propios; no vuelve a acreditar Apex, interfaz ni autonomía. Véase [LOCAL_REVIEW.md](LOCAL_REVIEW.md).
