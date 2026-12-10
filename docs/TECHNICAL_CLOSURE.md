# Acta de aptitud para cierre técnico V1

Fecha: 2026-12-07, Europe/Madrid. Resultado: **V1 apta para cierre técnico**. Los 18 criterios comprometidos disponen de evidencia adecuada a su alcance; no quedan fallos ni observaciones pendientes. El acta quedó publicada posteriormente en `9219348745f6861cf945c6c0ea424e2e8bca293e`. La revisión local del 2026-12-10 se registra en [LOCAL_REVIEW.md](LOCAL_REVIEW.md) y no reabre ni repite los ensayos históricos.

## Funcionalidades aceptadas

Creación y clasificación en cuatro colas; toma y primera respuesta simulada única; resolución con explicación; pausas y reanudaciones con presupuesto laborable; reapertura autorizada con nuevo ciclo; prioridad futura y reasignación sin reiniciar plazos; políticas y calendarios versionados; hechos inmutables; vencimientos, escalado interno, barrido por lotes, recuperación y supervisión paginada mediante listas y Flows.

El servidor comprueba identidad, permisos, sharing, campos, versión, bloqueo Case→ciclo e idempotencia. Estado, ciclo y evidencia se confirman juntos. Los tres actores reales usan Minimum Access - Salesforce y roles propios; la cuenta técnica conserva funciones separadas. Cuatro de cinco licencias Salesforce utilizadas, sin actores nuevos.

## Decisiones y preservación

BusinessHours es la autoridad única después de seis contrastes nativos en el mismo destino. La diferencia observada de precisión de pausa justifica la decisión dentro de las reglas V1, sin inferir una imposibilidad general de Salesforce. Se mantienen v1/v2, sus calendarios y festivos independientes, Default, instantáneas y ciclos cerrados. La política breve de ensayo está aislada por tipo de registro.

Se conservaron organización, actores, cohorte y todos los recibos anteriores. No se intervino en otros proyectos, respaldos o recursos ajenos. La retirada anterior de capacidad no se repitió. No hubo staging, commits, push, releases ni pull requests.

## Evidencia determinante

| Área | Resultado |
| --- | --- |
| Correspondencia histórica | 272 archivos publicados; 14 diferencias exclusivas CRLF/LF; huellas originales reproducidas; archivo local adicional conservado |
| Candidato final | Ámbito 3, 278 archivos con inventario canónico/crudo; huella 23e0f8eda3ade8136ef65df0d023d36ff6a95d6c60951eafcde3684c2f916d15 |
| Local | 81 comprobaciones aprobadas; 17 Apex/199 XML; estructura parcial de 203 XML; conversión correcta |
| Salesforce | Manifiesto principal Succeeded, 56 Apex aprobadas de cuatro clases, fuentes sin cambios |
| API e interfaz | Recorridos publicados con tres actores mínimos, permisos efectivos e historia conservada |
| Pausa positiva | 2 minutos consumidos, 3 excluidos, 8 restantes; objetivo inicial conservado y resolución puntual |
| Recuperación | Fallo real de candidato, continuación del sano, recuperación Scheduled enlazada y cero duplicados; regla y concesión temporal restauradas |
| Concurrencia | Seis familias con resultado correcto y solapamiento nativo observado; 136 logs completos con hashes |
| Volumen | 200 hechos Response únicos; productor 10:05:11–10:05:23 Madrid y confirmación 10:10:03–10:10:13; 22/22 lotes cada uno, cero errores |
| Continuidad final | Doce franjas reinstaladas; barridos Scheduled correctos de las 10:25 y 10:30 Madrid; cohorte y hechos iguales |

## Contexto y límites

La base de los ensayos anteriores es 3a9dd13. SOURCE_PROVENANCE conserva el puente hacia los recibos de ámbito 2 y documenta el ámbito 3; no se reinterpretan sus hashes. Las nuevas pruebas y el despliegue corresponden a las fuentes posteriores inventariadas. La matriz conserva por criterio sus contextos originales y actuales de destino y fuentes.

No se envían comunicaciones reales. La validación usa datos ficticios en un entorno temporal, no acredita uso productivo ni una carga superior a la observada. La recuperación no demuestra interrupción o capacidad agotada; las trazas no identifican la concesión exacta del bloqueo. La prueba de representaciones LF/CRLF no equivale a ejecutar la suite nativamente en Linux. Estos límites no dejan incumplido ningún criterio comprometido de V1.

El respaldo íntegro de los resultados permanece privado en .local/closing, con fuentes originales, recibos intactos, auditoría por archivo, captura de volumen y comprobación final posterior a la reinstalación. Los grafos productores archivados no se sustituyen por triggers nuevos.

## Conclusión

Procede el cierre técnico de V1 por resultados reales y correspondencia acreditada. readiness=ready-for-technical-closure expresa esa aptitud; v1=open y accepted=false en el runner preservan la separación entre comprobación y un cierre administrativo automático. No quedan pendientes técnicos. Las nuevas fuentes revisadas requieren validación en plataforma antes de atribuirles estos resultados; staging, commit y push siguen siendo manuales.
