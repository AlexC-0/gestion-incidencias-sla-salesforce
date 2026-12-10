'use strict';
const {isDeepStrictEqual}=require('node:util');
const {need}=require('./guard.cjs');
const {canonicalId}=require('./salesforce-id.cjs');
const fullId=(value,prefix='')=>typeof value==='string'&&new RegExp('^'+prefix+'[A-Za-z0-9]{'+(18-prefix.length)+'}$').test(value);
function instant(value,label){const n=typeof value==='string'&&/^\d{4}-\d{2}-\d{2}T/.test(value)?Date.parse(value):NaN;need(Number.isFinite(n),'Fecha ausente o inválida: '+label);return n;}
const minute=n=>Math.floor(n/60000)*60000,second=n=>Math.floor(n/1000);
function index(rows,label){need(Array.isArray(rows),'Falta procedencia: '+label);const result=new Map();for(const row of rows){need(fullId(row.Id)&&!result.has(row.Id),'Identidad ausente o duplicada: '+label);result.set(row.Id,row);}return result;}
function assertBulkEvidence(cohort,cases,escalations,confirmationRun,confirmationJob,provenance){
 need(cohort?.project==='P11'&&fullId(cohort.orgId,'00D')&&fullId(cohort.technicalUserId,'005'),'Falta el ámbito verificado de la cohorte.');
 need(cohort.caseIds?.length>=200&&new Set(cohort.caseIds).size===cohort.caseIds.length&&cohort.caseIds.every(x=>fullId(x,'500')),'Se requieren al menos 200 casos únicos.');
 const ids=new Set(cohort.caseIds),current=index(cases,'casos'),initial=index(cohort.initial,'casos iniciales');
 need(current.size===ids.size&&initial.size===ids.size&&[...current.keys()].every(id=>ids.has(id))&&[...initial.keys()].every(id=>ids.has(id)),'La captura no cubre toda la cohorte.');
 need(provenance?.schemaVersion===2&&provenance.scope?.project==='P11'&&provenance.scope.orgId===cohort.orgId&&provenance.scope.technicalUserId===cohort.technicalUserId,'Falta procedencia de la misma organización y cuenta técnica.');
 const runs=index(provenance.runs,'ejecuciones'),jobs=index(provenance.jobs,'trabajos'),triggers=index(provenance.triggers,'triggers'),classes=index(provenance.classes,'clases');
 need(isDeepStrictEqual(runs.get(confirmationRun?.Id),confirmationRun)&&isDeepStrictEqual(jobs.get(confirmationJob?.Id),confirmationJob),'El barrido de confirmación no coincide con la procedencia recuperada.');
 const nativeClass=name=>{const rows=[...classes.values()].filter(c=>c.Name===name&&c.NamespacePrefix==null);need(rows.length===1&&fullId(rows[0].Id,'01p'),'Identidad de clase no comprobada: '+name);return rows[0].Id;};
 const batchClass=nativeClass('P11DeadlineBatch'),scheduleClass=nativeClass('P11DeadlineSchedule'),verified=new Map(),user=cohort.technicalUserId;
 function verifyRun(id){
  if(verified.has(id))return verified.get(id);
  const run=runs.get(id);need(run&&run.Status__c==='Succeeded'&&run.Origin__c==='Scheduled'&&run.Failures__c===0&&run.OwnerId===user&&run.CreatedById===user,'Ejecución productora desconocida, manual, fallida o de otra identidad.');
  need(Number.isInteger(run.Scanned__c)&&run.Scanned__c>=1&&Number.isInteger(run.Escalations__c)&&run.Escalations__c>=0,'Contadores de ejecución incoherentes.');
  const start=instant(run.Started__c,'inicio del barrido'),end=instant(run.Completed__c,'fin del barrido');need(start<=end,'Intervalo de ejecución incoherente.');
  const job=jobs.get(canonicalId(run.JobId__c));need(job&&fullId(job.Id,'707')&&job.JobType==='BatchApex'&&job.ApexClassId===batchClass&&job.CreatedById===user&&job.Status==='Completed'&&job.NumberOfErrors===0&&Number.isInteger(job.TotalJobItems)&&job.TotalJobItems===Math.ceil(run.Scanned__c/10)&&job.JobItemsProcessed===job.TotalJobItems,'Trabajo Batch incompatible, incompleto o fallido.');
  const created=instant(job.CreatedDate,'creación Batch'),completed=instant(job.CompletedDate,'fin Batch');need(second(created)>=second(start)&&second(created)<=second(end)&&second(completed)>=second(end),'Fechas Batch incompatibles con la ejecución.');
  const trigger=triggers.get(run.TriggerId__c);need(trigger&&fullId(trigger.Id,'08e')&&trigger.OwnerId===user&&trigger.CronJobDetail?.JobType==='7'&&Number.isInteger(trigger.TimesTriggered)&&trigger.TimesTriggered>=1,'Falta evidencia nativa del trigger utilizado.');
  new Intl.DateTimeFormat('en',{timeZone:trigger.TimeZoneSidKey});
  const name=trigger.CronJobDetail.Name,match=/^P11_ESCALATION_(\d{2})$/.exec(name||'');need(match&&Number(match[1])<60&&Number(match[1])%5===0&&trigger.CronExpression==='0 '+Number(match[1])+' * * * ?'&&typeof trigger.TimeZoneSidKey==='string','Trigger o expresión incompatible con la programación registrada.');
  need(instant(trigger.StartTime,'alta del trigger')<=start&&instant(trigger.PreviousFireTime,'disparo observado')>=instant(trigger.StartTime,'alta del trigger'),'Fechas del trigger incompatibles.');
  const scheduled=[...jobs.values()].filter(j=>j.JobType==='ScheduledApex'&&j.CronTriggerId===trigger.Id&&j.ApexClassId===scheduleClass&&j.CreatedById===user&&['Queued','Completed'].includes(j.Status)&&j.NumberOfErrors===0&&second(instant(j.CreatedDate,'alta Scheduled'))<=second(start)&&(j.Status!=='Completed'||second(instant(j.CompletedDate,'fin Scheduled'))>=second(start)));
  need(scheduled.length>=1,'Falta el trabajo ScheduledApex de la clase y trigger.');
  if(job.ParentJobId!=null)need(scheduled.some(j=>j.Id===job.ParentJobId),'El padre del Batch no corresponde a su programador.');
  const proof={run,job,trigger,start,end,created};verified.set(id,proof);return proof;
 }
 const confirmation=verifyRun(confirmationRun.Id);need(confirmation.run.Scanned__c>=ids.size&&confirmation.job.TotalJobItems>=20,'Falta continuidad completa entre lotes de la cohorte.');
 need(confirmation.start>=Math.max(...cases.map(c=>instant(c.P11_ResponseDue__c,'objetivo de respuesta')))+60000,'La confirmación debe empezar después del minuto inclusivo de todos los objetivos.');
 const keys=new Set(),counts=new Map();
 for(const fact of escalations){
  need(ids.has(fact.Case__c)&&fact.Kind__c==='Response'&&fact.Key__c===fact.Case__c+':Response'&&!keys.has(fact.Key__c),'Escalado duplicado o ajeno.');keys.add(fact.Key__c);
  const proof=verifyRun(fact.Run__c),parent=current.get(fact.Case__c),due=instant(parent.P11_ResponseDue__c,'objetivo del caso'),detected=instant(fact.DetectedOriginal__c,'detección'),escalated=instant(fact.EscalatedOriginal__c,'escalado');
  need(instant(fact.Due__c,'objetivo del hecho')===due&&instant(fact.BreachEffective__c,'incumplimiento')===minute(due)+60000&&minute(detected)>due&&instant(fact.DetectedEffective__c,'detección efectiva')===minute(detected)&&instant(fact.EscalatedEffective__c,'escalado efectivo')===minute(escalated),'Objetivo, frontera o fechas efectivas incoherentes.');
  need(detected>=proof.start&&escalated>=detected&&escalated<=proof.end&&second(detected)>=second(proof.created)&&proof.end<=confirmation.end,'Fechas del hecho fuera de la ejecución que lo produjo o posteriores a la confirmación.');
  counts.set(fact.Run__c,(counts.get(fact.Run__c)||0)+1);
 }
 need(keys.size===ids.size,'Faltan escalados de primera respuesta.');
 const byTrigger=new Map();for(const proof of verified.values())byTrigger.set(proof.trigger.Id,(byTrigger.get(proof.trigger.Id)||0)+1);for(const [id,count] of byTrigger)need(triggers.get(id).TimesTriggered>=count,'El trigger no acredita suficientes disparos para las ejecuciones distintas.');
 for(const [id,count] of counts)need(verified.get(id).run.Escalations__c>=count,'Se atribuyen más hechos a una ejecución que los registrados por ella.');
 for(const row of cases){const before=initial.get(row.Id);need(row.OwnerId===before.OwnerId&&row.Priority===before.Priority&&row.P11_Version__c===before.P11_Version__c&&instant(row.P11_ResponseDue__c,'objetivo actual')===instant(before.P11_ResponseDue__c,'objetivo inicial'),'El ensayo ha cambiado el agregado operativo o su objetivo.');}
 return {schemaVersion:2,cases:ids.size,autonomousExecutionObserved:true,producingRuns:[...counts].map(([runId,cohortEscalationsProduced])=>({runId,jobId:verified.get(runId).job.Id,triggerId:verified.get(runId).trigger.Id,cohortEscalationsProduced})),confirmation:{runId:confirmation.run.Id,jobId:confirmation.job.Id,batches:confirmation.job.JobItemsProcessed,cohortEscalationsProduced:counts.get(confirmation.run.Id)||0},acceptance:'Evidencia parcial de generación autónoma y continuidad; no cierra aceptación integral.'};
}
function assertFinalVolumeEvidence(...args){const result=assertBulkEvidence(...args),confirmation=args[3],provenance=args[5];need(result.confirmation.cohortEscalationsProduced===0,'Falta un barrido programado posterior de confirmación sin producir hechos de la cohorte.');for(const producer of result.producingRuns){const run=provenance.runs.find(r=>r.Id===producer.runId);need(producer.runId!==confirmation.Id&&instant(run.Completed__c,'fin del productor')<instant(confirmation.Started__c,'inicio de confirmación'),'La confirmación debe ser posterior al fin de todos los productores.');}return{...result,finalVolumeVerified:true,acceptance:'Volumen autónomo y confirmación posterior comprobados; la aceptación global se contrasta en la matriz.'};}
module.exports={assertBulkEvidence,assertFinalVolumeEvidence};
