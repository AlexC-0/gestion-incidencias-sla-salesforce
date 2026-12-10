'use strict';
const {test}=require('node:test'),a=require('node:assert/strict'),fs=require('node:fs');
const {parseXml}=require('../scripts/verify.cjs');
const root='force-app/main/default/',read=file=>fs.readFileSync(root+file,'utf8');
test('los textos recibidos por usuarios y operadores describen el requisito sin numeración interna',()=>{
 const expected={
  'classes/P11CaseApi.cls':['Solicitud de incidencia no válida. Compruebe los datos de entrada.'],
  'triggers/P11CaseTrigger.trigger':['Los casos y sus evidencias deben conservarse.'],
  'classes/P11CaseService.cls':['Faltan las cuatro colas de atención.','No hay un único calendario publicado activo.'],
  'classes/P11DeadlineProcessor.cls':['Se requiere permiso técnico de procesamiento.','No hay cuota de programación suficiente para las doce franjas.','La ejecución no es la activa del registro de procesamiento.']
 };
 for(const [file,messages]of Object.entries(expected))for(const message of messages)a.ok(read(file).includes(message),file+': falta el mensaje funcional');
 for(const dir of ['classes','triggers'])for(const file of fs.readdirSync(root+dir).filter(f=>/\.(cls|trigger)$/.test(f)&&!f.endsWith('Test.cls'))){
  for(const match of read(dir+'/'+file).matchAll(/'((?:\\.|[^'\\])*)'/g)){
   // La identidad del registro técnico es una clave persistida, no un mensaje.
   if(file==='P11DeadlineProcessor.cls'&&match[1]==='P11')continue;
   a.doesNotMatch(match[1],/\bP\d+\b/,file+': numeración interna en texto de ejecución');
  }
 }
 const rule=parseXml(read('objects/P11_Escalation__c/validationRules/P11_ControlledRecovery.validationRule-meta.xml'),'recovery');
 a.equal(rule.getElementsByTagName('errorMessage')[0].textContent,'Rechazo nativo controlado del candidato de recuperación.');
 a.equal(rule.getElementsByTagName('active')[0].textContent,'false');
});
test('los consumidores conservan respuesta REST, estados HTTP, diagnóstico y clave histórica',()=>{
 const api=read('classes/P11CaseApi.cls');a.match(api,/@RestResource\(urlMapping='\/p11\/v1\/cases\/\*'\)/);a.match(api,/statusCode=200/);a.match(api,/startsWith\('Conflicto:'\)\?409:422/);a.match(api,/statusCode=400/);a.match(api,/new Map<String,String>\{'message'=>ex.getMessage\(\)\}/);
 const fallback=JSON.parse(api.match(/Blob\.valueOf\('(\{"message":"[^']+"\})'\)/)[1]);a.deepEqual(Object.keys(fallback),['message']);
 const processor=read('classes/P11DeadlineProcessor.cls');a.match(processor,/check\(FeatureManagement.checkPermission\('P11_Process'\)/);a.match(processor,/check\(config.ActiveRun__c==runId,/);a.match(processor,/Test\.isRunningTest\(\)\?'P11_TEST_'\+UserInfo.getUserId\(\):'P11'/);
 a.match(processor,/getDmlStatusCode\(0\)/);
 const recovery=fs.readFileSync('scripts/acceptance-runtime/recovery.cjs','utf8');a.match(recovery,/Code__c==='FIELD_CUSTOM_VALIDATION_EXCEPTION'/);
 const rule=read('objects/P11_Escalation__c/validationRules/P11_ControlledRecovery.validationRule-meta.xml');a.match(rule,/:p11_acceptance_recovery_20261205/);a.match(rule,/<fullName>P11_ControlledRecovery<\/fullName>/);
 a.match(read('flows/P11_WorkCase.flow-meta.xml'),/<name>message<\/name>/);a.match(read('flows/P11_CreateCase.flow-meta.xml'),/\{!\$Flow.FaultMessage\}/);
});
