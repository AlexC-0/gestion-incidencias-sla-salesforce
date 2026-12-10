# Alcance y criterios de aceptación

## Alta y primera respuesta

El recorrido previsto crea un caso ficticio con asunto, descripción, categoría y prioridad; lo encola, permite su toma por un agente autorizado y registra una primera respuesta expresa. Cuenta y contacto son opcionales; si se indican, deben ser accesibles y el contacto debe pertenecer a la cuenta.

| Categoría | Cola |
| --- | --- |
| Acceso | P11_Acceso |
| Incidencia técnica | P11_Tecnica |
| Consulta | P11_Consulta |
| General / sin clasificación | P11_General |

General es una opción explícita para el respaldo. Los valores desconocidos no se aceptan mediante la lista restringida de categorías.

| Prioridad visible | Valor API estándar | Respuesta | Resolución inicial |
| --- | --- | --- | --- |
| Alta | High | 60 min | 480 min |
| Normal | Medium | 240 min | 960 min |
| Baja | Low | 480 min | 1920 min |

Son minutos laborables de lunes a viernes de 09:00 a 17:00, Europe/Madrid. Los días 2026-12-08 y 2027-01-06 están identificados expresamente como festivos ficticios de demostración. La marca original de servidor se conserva y el instante efectivo se trunca al minuto. La igualdad con el objetivo cumple. Esta convención se comprobó en calendario nativo y pruebas Apex; los ensayos operativos temporales se registran por separado.

## Estado de ejecución y planificación

La matriz vigente de 18 criterios está en [ACCEPTANCE.md](ACCEPTANCE.md). [STATUS.md](STATUS.md) separa implementación, comprobación local, Salesforce y aceptación. La selección vigente es v2: conserva las prioridades y jornada anteriores y añade el festivo ficticio 2027-01-07 a su calendario independiente. V1 permanece publicada e inmutable para sus ciclos.

| Funcionalidad | Alcance conservado | Comprobación actual | Pendiente |
| --- | --- | --- | --- |
| Alta y primera respuesta | Creación válida/inválida, cuenta/contacto, clasificación, colas, toma, primera respuesta y fechas | Apex, cuatro categorías API, repetición y Flow con agente mínimo | Ninguno |
| Ciclo de resolución | Resolución, explicación, pausas, consumo, presupuesto cero, reapertura, prioridad, reasignación e historia transaccional | Apex, API/pantalla con tres actores; pausa positiva y cierres tardíos aislados; v2 e historia | Ninguno |
| Vencimientos y supervisión | Vencimientos, escalado único por respuesta/ciclo, lotes, recuperación, programación y supervisión | Apex, franjas autónomas, fallo real de candidato, recuperación y solapamiento nativo de seis familias | Ninguno; 200 hechos y confirmación comprobados |
| Aceptación integral | Matriz, regresión con huella, recibos exactos y procedencia productor/confirmación | 81 locales; 56 Apex; fuentes coincidentes, API, pantalla y trazas nativas | Ninguno; apta para cierre técnico |

El desarrollo local puede continuar mientras se completan validaciones de funcionalidades anteriores. La aceptación exige pruebas reales adecuadas al criterio; análisis sintáctico, fixtures o llamadas manuales no sustituyen interfaz, concurrencia ni autonomía.

La captura del 2026-12-07 comprobó 200 escalados autónomos y un barrido programado posterior de confirmación, después del objetivo real y sin alterar casos. VOLUME_ACCEPTANCE conserva ambos grafos separados. No crear otra cohorte ni adelantar fechas para repetir evidencias.

La preservación y retirada específica de capacidad ya se completaron según CAPACITY_DECISION. Las dos copias y evidencias del entorno anterior permanecen separadas; no se autoriza otra retirada.

## Exclusiones

Quedan fuera de alcance uso productivo, comunicaciones reales, garantías, devoluciones, reparaciones, portales, IA, integraciones y facturación. La aceptación técnica del alcance comprometido está documentada en TECHNICAL_CLOSURE; no acredita uso productivo.


La versión aislada validation_v3 usa un tipo de registro explícito y un calendario de siete días 00:00–23:59, exclusivamente para tres casos ficticios del ensayo final. No cambia los compromisos de v1/v2 ni el de la cohorte. FINAL_ACCEPTANCE registra los resultados y la restauración.
