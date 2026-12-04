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
- BusinessHours es el único calculador operativo previsto. No activar otro motor sobre esos mismos casos.
- No declarar verificados Entitlements, Milestones, Apex, carreras o interfaz sin ejecución real en P11.
- Si Playwright está conectado, conservar su ventana y pestañas actuales. No lanzar Chrome desde CLI.
- Verificación local: npm test, npm run verify y npm run convert. Apex solo en el destino P11 verificado.
- Documentar verificaciones locales, conversión, despliegue, Apex e interfaz por separado en docs/STATUS.md.
- Redacción técnica neutral, sin firmas, atribuciones de elaboración ni relatos internos.

