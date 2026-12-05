# Dev Hub independiente y capacidad para P11

Comprobación de 2026-12-05: solo hay un Dev Hub autenticado; tiene tres scratch orgs activas de tres permitidas y ninguna P11. La cuota diaria tiene seis plazas disponibles, pero no sustituye la cuota simultánea. No se eliminan, desactivan ni reutilizan entornos o actores anteriores.

## Intervención mínima

Se necesita completar el alta y activación de una Developer Edition gratuita independiente y autorizar esa cuenta en Salesforce CLI. El alta requiere datos de identidad, acceso al correo de activación y las verificaciones interactivas que solicite Salesforce. No se inventan esos datos ni se solicitan contraseñas o tokens por mensajería.

1. Acceder al [alta oficial de Developer Edition](https://developer.salesforce.com/signup). Seleccionar la edición gratuita, sin contratar planes ni licencias y sin crear un Playground de formación.
2. Completar el formulario con datos válidos y un nombre de usuario Salesforce único. El username tiene formato de correo y no sustituye la dirección real de recepción del mensaje de activación. Conservar ambos únicamente en los mecanismos privados de acceso.
3. Abrir el mensaje de bienvenida enviado al correo indicado, seguir el enlace y completar contraseña, verificación o CAPTCHA cuando proceda. No copiar el enlace de activación ni credenciales al repositorio o a documentos compartidos.
4. Iniciar sesión en esa organización nueva. En Setup, buscar Dev Hub en Quick Find, entrar en Dev Hub y activar Enable Dev Hub. La activación no se puede deshacer. No cambiar esa opción en ninguna organización anterior.
5. Anotar privadamente el My Domain de la nueva organización. Autorizarla desde la terminal con su URL exacta:

~~~powershell
sf org login web --instance-url 'https://<MyDomain-nuevo>.my.salesforce.com'
~~~

El comando abre una autenticación interactiva. Completarla con la cuenta de la nueva Developer Edition y permitir el acceso de Salesforce CLI. Mantener el navegador del proyecto y su conexión de Playwright; no lanzar instancias alternativas desde automatizaciones. Si se presenta una cuenta anterior, no autorizarla como P11. No añadir flags de alias, --set-default o --set-default-dev-hub.

## Comprobación y continuación

Confirmar desde la raíz P11, usando el username nuevo explícito:

~~~powershell
sf data query --target-org '<username-nuevo>' --query 'SELECT Id, Name, OrganizationType FROM Organization'
sf org list limits --target-org '<username-nuevo>'
$env:P11_DEV_HUB = '<username-nuevo>'
npm run sf:provision
npm run sf:verify
npm run sf:inspect
~~~

Los identificadores permanecen en la vinculación privada .local/environment.json, contrastada contra el registro de scratch org y las identidades reales de las sesiones. No basta con que una cuenta pueda consultar un User: la verificación también consulta el endpoint UserInfo de su propia sesión.

Una vez verificada capacidad gratuita, el aprovisionador solicita una scratch org Enterprise propia para P11. No se despliega sobre la Developer Edition que actúa como Dev Hub. El tipo de edición solicitado no garantiza licencias: inspect y setup comprueban después capacidad para dos agentes y un responsable, sin reducir el conjunto de actores.

A continuación se ejecutan evaluación nativa, decisión técnica, despliegue, Apex, publicación v2, API, interfaz y carreras. La entrega 2 solo comienza después de documentar la aceptación real de la entrega 1. No hace falta otra confirmación para esa continuación cuando se cumpla la condición.

## Referencias oficiales

- [Alta y tipos de entornos gratuitos](https://trailhead.salesforce.com/content/learn/modules/environments-for-developers/explore-available-developer-environments).
- [Activación y límites de Dev Hub](https://developer.salesforce.com/docs/platform/sfdx-dev/guide/sfdx-setup-enable-devhub.html).
- [Autenticación web de Salesforce CLI](https://developer.salesforce.com/docs/platform/salesforce-cli-reference/guide/cli_reference_org_login_web.html).
- [Identidad de la sesión mediante UserInfo](https://help.salesforce.com/s/articleView?id=sf.remoteaccess_using_userinfo_endpoint.htm&language=en_US&type=5).

