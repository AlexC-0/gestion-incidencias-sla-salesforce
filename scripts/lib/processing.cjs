'use strict';
const {need}=require('./guard.cjs');
function assertBulkEvidence(cohort,cases,escalations,run,job){
 need(cohort?.project==='P11'&&cohort.caseIds?.length>=200&&new Set(cohort.caseIds).size===cohort.caseIds.length,'Se requiere una cohorte P11 de al menos 200 casos únicos.');
 const ids=new Set(cohort.caseIds);need(cases.length===ids.size&&cases.every(c=>ids.has(c.Id)),'La captura no cubre toda la cohorte.');
 need(run?.Status__c==='Succeeded'&&run.Origin__c==='Scheduled'&&/^08e[A-Za-z0-9]{15}$/.test(run.TriggerId__c||''),'Falta una ejecución programada completa identificada.');
 need(run.JobId__c===job?.Id&&job.Status==='Completed'&&job.NumberOfErrors===0&&job.JobItemsProcessed===job.TotalJobItems&&job.TotalJobItems>=20,'Falta continuidad completa entre los lotes.');
 need(run.Scanned__c>=ids.size&&run.Failures__c===0,'El barrido no acredita revisión completa sin fallos.');
 need(Date.parse(run.Started__c)>=Math.max(...cases.map(c=>Date.parse(c.P11_ResponseDue__c)))+60000,'El barrido debe empezar después de vencer todos los compromisos de la cohorte.');
 const keys=new Set();for(const f of escalations){need(ids.has(f.Case__c)&&f.Kind__c==='Response'&&f.Key__c===f.Case__c+':Response'&&!keys.has(f.Key__c),'Escalado duplicado o ajeno.');keys.add(f.Key__c);need(f.Run__c&&f.DetectedOriginal__c&&f.EscalatedOriginal__c,'Faltan las fechas o procedencia del escalado.');const parent=cases.find(c=>c.Id===f.Case__c),due=Date.parse(parent.P11_ResponseDue__c);need(Date.parse(f.Due__c)===due&&Date.parse(f.BreachEffective__c)===Math.floor(due/60000)*60000+60000&&Math.floor(Date.parse(f.DetectedOriginal__c)/60000)*60000>due&&Date.parse(f.EscalatedOriginal__c)>=Date.parse(f.DetectedOriginal__c),'Frontera, objetivo o fechas del escalado incoherentes.');}
 need(keys.size===ids.size,'Faltan escalados de primera respuesta.');
 const before=new Map(cohort.initial.map(c=>[c.Id,c]));for(const c of cases){const old=before.get(c.Id);need(old&&c.OwnerId===old.OwnerId&&c.Priority===old.Priority&&c.P11_Version__c===old.P11_Version__c,'El ensayo ha cambiado el agregado operativo.');}
 return {cases:ids.size,batches:job.JobItemsProcessed,scheduledRun:run.Id,autonomousExecutionObserved:true,acceptance:'Evidencia parcial de volumen y programación; no cierra aceptación integral.'};
}
module.exports={assertBulkEvidence};
