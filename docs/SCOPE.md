# Alcance y criterios de aceptación

## Entrega 1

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

| Entrega | Alcance conservado | Comprobación actual | Pendiente |
| --- | --- | --- | --- |
| 1 | Creación válida/inválida, cuenta/contacto, clasificación, colas, toma, primera respuesta y fechas | Apex, cuatro categorías API, repetición y Flow con agente mínimo | Sin pendiente específico; volumen compartido abierto |
| 2 | Resolución, explicación, pausas, consumo, presupuesto cero, reapertura, prioridad, reasignación e historia transaccional | Apex, API/pantalla con tres actores; pausa positiva y cierres tardíos aislados; v2 e historia | Sin pendiente específico; restauración comprobada |
| 3 | Vencimientos, escalado único por respuesta/ciclo, lotes, recuperación, programación y supervisión | Apex, franjas autónomas, fallo real de candidato, recuperación y solapamiento nativo de seis familias | 200 hechos autónomos y confirmación tras vencimiento |
| 4 | Matriz, regresión con huella, recibos exactos y procedencia productor/confirmación | 70 locales; 56 Apex; compilación, API, pantalla y trazas nativas | Aceptación integral; V1 abierta |

El desarrollo local puede continuar mientras se completan validaciones de entregas anteriores. La aceptación exige pruebas reales adecuadas al criterio; análisis sintáctico, fixtures o llamadas manuales no sustituyen interfaz, concurrencia ni autonomía.

La siguiente captura de volumen requiere esperar el objetivo real del lunes 7 de diciembre a las 10:00 Madrid, completar su minuto inclusivo y observar generación autónoma y otro barrido programado de confirmación. La cohorte y sus objetivos se conservan. No crear otra cohorte ni alterar relojes o hechos para superar la espera.

La preservación y retirada específica de capacidad ya se completaron según CAPACITY_DECISION. Las dos copias y evidencias P10 permanecen separadas; no se autoriza otra retirada.

## Exclusiones

Quedan fuera de alcance uso productivo, comunicaciones reales, garantías, devoluciones, reparaciones, portales, IA, integraciones y facturación. No hay aceptación final de V1.


La versión aislada validation_v3 usa un tipo de registro explícito y un calendario de siete días 00:00–23:59, exclusivamente para tres casos ficticios del ensayo final. No cambia los compromisos de v1/v2 ni el de la cohorte. FINAL_ACCEPTANCE registra los resultados y la restauración.
