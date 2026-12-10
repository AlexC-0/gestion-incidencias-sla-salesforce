'use strict';
const {need}=require('./guard.cjs');
const prefix='Incidencia ficticia: ';
const nativeName='Ensayo ficticio de hitos nativos';
const legacyNativeName='P11 DEMO Native Probe';
function demoSubject(category,previous){const current=prefix+category;need(!previous||[current,'P11 DEMO '+category].includes(previous),'La clave de demostración pertenece a otro contenido.');return previous||current;}
function assertFixture(row,actors){need(typeof row.Subject==='string'&&(row.Subject.startsWith(prefix)||row.Subject.startsWith('P11 DEMO '))&&actors.some(a=>row.P11_CreateKey__c?.startsWith(a.userId+':')),'Use un caso ficticio vinculado.');}
function assertRaceFixture(row,actors){assertFixture(row,actors);need(row.P11_Version__c&&row.P11_ResponseEffective__c,'Use un caso ficticio vinculado con primera respuesta ya registrada.');}
function nativeProbeCode(processId){need(/^[A-Za-z0-9]{15,18}$/.test(processId),'Proceso nativo inválido.');return `Set<String> names=new Set<String>{'${nativeName}','${legacyNativeName}'};
List<Account> accounts=[SELECT Id FROM Account WHERE Name IN :names];System.assert(accounts.size()<=1);Account account=accounts.isEmpty()?new Account(Name='${nativeName}'):accounts[0];if(account.Id==null)insert account;
List<Entitlement> entitlements=[SELECT Id FROM Entitlement WHERE Name IN :names AND AccountId=:account.Id];System.assert(entitlements.size()<=1);Entitlement entitlement=entitlements.isEmpty()?new Entitlement(Name='${nativeName}',AccountId=account.Id,SlaProcessId='${processId}',StartDate=Date.today().addDays(-1),EndDate=Date.today().addDays(30)):entitlements[0];if(entitlement.Id==null)insert entitlement;
List<Case> cases=[SELECT Id FROM Case WHERE Subject IN :names AND EntitlementId=:entitlement.Id AND AccountId=:account.Id];System.assert(cases.size()<=1);if(cases.isEmpty()){Datetime original=System.now();Datetime effective=Datetime.newInstance((original.getTime()/60000L)*60000L);insert new Case(Subject='${nativeName}',Description='Comprobación de proceso e hitos nativos con datos ficticios.',Origin='Web',Status='New',EntitlementId=entitlement.Id,AccountId=account.Id,BusinessHoursId=[SELECT Id FROM BusinessHours WHERE Name='P11_Madrid_v1'].Id,SlaStartDate=effective);} `;}
module.exports={prefix,nativeName,legacyNativeName,demoSubject,assertFixture,assertRaceFixture,nativeProbeCode};
