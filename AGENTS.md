# Instrucciones del proyecto P11

- Este repositorio corresponde exclusivamente a P11. No reutilizar organizaciones, datos ni actores de proyectos anteriores.
- Leer docs/INSTALLATION.md y verificar el vínculo privado en .local/environment.json contra Organization, User y ScratchOrgInfo antes de mutar Salesforce.
- Usar destinos explícitos. No cambiar valores predeterminados ni reasignar alias.
- No ejecutar staging, commits, push, releases, pull requests ni crear remotos.
- Desplegar únicamente manifest/package.xml; la prueba nativa previa usa su manifiesto aislado generado en .local/native-probe.
- Conservar evidencias y resultados privados en .local; nunca versionar credenciales, sesiones o identificadores privados.
- Usar datos ficticios. La primera respuesta es simulada y no envía comunicaciones.
- Mantener autorizaciones, acceso a registros y campos, bloqueo Case, versión observada e idempotencia en cada escritura.
- No permitir edición directa de objetivos, hechos, propietarios ni historial para eludir los comandos.
- Conservar política y calendario aplicados como instantáneas inmutables. Publicar nuevas versiones sin sustituir las anteriores.
- BusinessHours es el calculador candidato; confirmarlo tras la evaluación nativa. No activar dos calculadores sobre un compromiso.
- Exigir resultados nativos completos del mismo destino y estado final Succeeded antes de registrar una instalación.
- Verificar la identidad real de sesión y todos los campos consultados con perfiles de acceso mínimo.
- Desarrollar localmente las entregas 2, 3 y la preparación de aceptación aunque las anteriores sigan pendientes de validación en plataforma. Exigir pruebas reales para aceptar funcionalidades y cerrar la V1.
- Utilizar solo la cuenta Developer y Dev Hub existentes. No solicitar nuevas cuentas, Dev Hub, servicios o licencias de pago.
- No retirar, desactivar ni sobrescribir entornos anteriores; cualquier retirada requiere propuesta, respaldo verificado con límites y autorización específica sobre el recurso exacto. La autorización del respaldo no autoriza la retirada.
- Bloquear primero Case y después el ciclo. Mantener estado, ciclo y evidencia en la misma transacción; los ciclos resueltos no se reescriben.
- No declarar verificados Entitlements, Milestones, Apex, carreras o interfaz sin ejecución real en P11.
- Si Playwright está conectado, conservar su ventana y pestañas actuales. No lanzar Chrome desde CLI.
- Verificación local: npm test, npm run verify y npm run convert. Apex solo en el destino P11 verificado.
- Documentar verificaciones locales, conversión, despliegue, Apex e interfaz por separado en docs/STATUS.md.
- Redacción técnica neutral, sin firmas, atribuciones de elaboración ni relatos internos.

- No ejecutar la propuesta de retirada de p10-dev. Revisar capacidad solo ante un indicio nuevo de cambio; no repetir inventarios como sustitución del desarrollo.
- Registrar escalados únicos separados por primera respuesta original y ciclo de resolución; nunca reescribir ciclos resueltos para detectar incumplimientos.
- Conservar la precisión de minuto y frontera inclusiva. Comparar Due__c del ciclo; excluir pausas del vencimiento por tiempo.
- El procesador técnico exige P11_Process y cuenta vinculada. Instalar, detener o lanzar manualmente requiere también P11_Configure; gestionar solo trabajos registrados P11.
- Distinguir origen Manual y Scheduled. No presentar test, encolado o petición manual como demostración autónoma. Observar estado asíncrono, fallos y continuidad real antes de aceptar.
- Mantener la detección separada del scheduler y del calculador. QueryLocator sin límite global, revalidación Case → ciclo, recuperación por candidato y hechos inmutables.
- Mantener supervisión con sharing, campos autorizados y ámbito operativo. Sin ejecución o con fallo no equivale a sistema al día.

- Capturar procedencia por los IDs realmente referenciados por hechos, sin límites de últimas ejecuciones. Separar productor y barrido de confirmación; un Id de trigger no es por sí solo evidencia.
- Vincular cada recibo de despliegue a project P11, orgId, huella de fuentes y ausencia de cambios durante la operación. Conservar recibos heredados sin aceptarlos para otras fuentes.
- Mantener la matriz config/acceptance-plan.json y docs/ACCEPTANCE.md; diferenciar preparación de aceptación. El ejecutor local no despliega ni cierra V1.
- La preparación autorizada de respaldo de p10-dev es exclusivamente de lectura y se almacena fuera de P11; no importar sus datos, identidades o configuración a este proyecto.
