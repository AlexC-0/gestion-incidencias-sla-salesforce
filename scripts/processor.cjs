'use strict';
require('./lib/root.cjs').assertRoot();
const fs=require('node:fs'),crypto=require('node:crypto');const {sf,query,one,save,verify}=require('./lib/sf.cjs');const {need}=require('./lib/guard.cjs');
const root='processor';
function body(response){const r=response.result?.body||response.result;return typeof r==='string'?JSON.parse(r):r;}
function apex(b,code,label){const file=root+'/'+Date.now()+'-'+crypto.randomUUID()+'-'+label+'.apex';fs.mkdirSync('.local/'+root,{recursive:true});fs.writeFileSync('.local/'+file,code,'utf8');verify();const r=sf(['apex','run','--target-org',b.technical.username,'--file','.local/'+file],{allowFailure:true});save(file+'.json',r);need(r.status===0&&r.result?.success===true,'Operación técnica sin confirmación completa. Revisar evidencia privada.');return r;}
function main(){
 const mode=process.argv[2];need(['install','stop','run','status','prepare-volume','capture-volume'].includes(mode),'Use install, stop, run, status, prepare-volume o capture-volume.');
 const b=verify(),t=b.technical.username,stamp=root+'/'+new Date().toISOString().replaceAll(':','-')+'-'+crypto.randomUUID();
 if(mode==='install'){
  // Assign only the bounded P11 permission sets to the already bound technical identity.
  for(const name of ['P11_Configure','P11_Process','P11_Inspect']){const p=one(t,"SELECT Id FROM PermissionSet WHERE Name='"+name+"'");if(query(t,"SELECT Id FROM PermissionSetAssignment WHERE AssigneeId='"+b.technical.userId+"' AND PermissionSetId='"+p.Id+"'").length===0){verify();sf(['data','create','record','--target-org',t,'--sobject','PermissionSetAssignment','--values','AssigneeId='+b.technical.userId+' PermissionSetId='+p.Id]);}}
  const limits=body(sf(['api','request','rest','/services/data/v66.0/limits','--target-org',t]));save(stamp+'/limits.json',limits);
  need(limits?.DailyAsyncApexExecutions?.Remaining>0,'Sin cuota asíncrona disponible.');apex(b,'List<Id> jobs=P11DeadlineProcessor.install();System.assertEquals(12,jobs.size());','install');
 }else if(mode==='stop')apex(b,'P11DeadlineProcessor.stop();','stop');
 else if(mode==='run')apex(b,'Id runId=P11DeadlineProcessor.requestSweep();System.assertNotEquals(null,runId);','manual');
 else if(mode==='prepare-volume'){
  need(!fs.existsSync('.local/processor/cohort.json'),'Existe una cohorte registrada. Conservarla y capturar sus resultados antes de preparar otra.');
  const actor=b.actors.find(x=>x.role==='agent-a');need(actor,'Falta el agente vinculado.');
  const pendingPath='.local/processor/cohort-pending.json';const pending=fs.existsSync(pendingPath)?JSON.parse(fs.readFileSync(pendingPath,'utf8')):null;need(!pending||(pending.project==='P11'&&pending.orgId===b.orgId&&pending.actor===actor.userId&&/^[a-f0-9-]{36}$/.test(pending.token)),'Intento de cohorte ajeno o inválido.');
  const token=pending?.token||crypto.randomUUID(),records=Array.from({length:200},(_,i)=>({attributes:{type:'Case'},Subject:'Incidencia ficticia: volumen '+i,Description:'Ensayo ficticio de continuidad programada. Sin comunicaciones.',Priority:'High',P11_Category__c:'General',P11_CreateKey__c:'e3_'+token+'_'+i}));
  const keys=records.map(x=>actor.userId+':'+x.P11_CreateKey__c);const recovered=query(t,"SELECT Id,OwnerId,Priority,P11_Version__c,P11_ResponseDue__c FROM Case WHERE P11_CreateKey__c IN ('"+keys.join("','")+"')");need(recovered.length===0||recovered.length===200,'Cohorte parcial: conservar el intento para revisión, sin crear duplicados.');
  if(recovered.length===200){save('processor/cohort.json',{project:'P11',orgId:b.orgId,createdAt:new Date().toISOString(),caseIds:recovered.map(x=>x.Id),initial:recovered});console.log('Cohorte anterior recuperada sin nueva creación.');return;}
  save(stamp+'/request.json',{allOrNone:true,records});save('processor/cohort-pending.json',{project:'P11',orgId:b.orgId,token,actor:actor.userId});
  const r=body(sf(['api','request','rest','/services/data/v66.0/composite/sobjects','--target-org',actor.username,'--method','POST','--header','Sforce-Auto-Assign:FALSE','--body','@.local/'+stamp+'/request.json']));save(stamp+'/response.json',r);need(Array.isArray(r)&&r.length===200&&r.every(x=>x.success),'La creación de la cohorte no está confirmada; conservar el intento pendiente.');
  const caseIds=r.map(x=>x.id),initial=query(t,"SELECT Id,OwnerId,Priority,P11_Version__c,P11_ResponseDue__c FROM Case WHERE Id IN ('"+caseIds.join("','")+"')");save('processor/cohort.json',{project:'P11',orgId:b.orgId,createdAt:new Date().toISOString(),caseIds,initial});
  console.log('Cohorte ficticia creada. El objetivo real se conserva en evidencia privada; capturar tras su vencimiento y un barrido programado.');
 }else if(mode==='capture-volume'){
  const c=JSON.parse(fs.readFileSync('.local/processor/cohort.json','utf8'));need(c.orgId===b.orgId&&c.project==='P11'&&c.caseIds.every(x=>/^500[A-Za-z0-9]{15}$/.test(x)),'Cohorte de otro destino o incompleta.');
  const pages=[],read=url=>body(sf(['api','request','rest',url,'--target-org',t])),page=p=>pages.push(p),select=sql=>require('./lib/query-pages.cjs').queryPages(read,sql,page);
  try {
   const where=" IN ('"+c.caseIds.join("','")+"')";
   const cases=select('SELECT Id,OwnerId,Priority,P11_Version__c,P11_ResponseDue__c FROM Case WHERE Id'+where),facts=select("SELECT Id,Case__c,Key__c,Kind__c,Due__c,BreachEffective__c,Run__c,DetectedOriginal__c,DetectedEffective__c,EscalatedOriginal__c,EscalatedEffective__c FROM P11_Escalation__c WHERE Kind__c='Response' AND Case__c"+where);
   const latest=select("SELECT Id FROM P11_ProcessingRun__c WHERE Status__c='Succeeded' AND Origin__c='Scheduled' ORDER BY Started__c DESC LIMIT 1")[0];
   need(latest,'No existe un barrido programado correcto para confirmar la cohorte.');
   const scope={project:'P11',orgId:b.orgId,technicalUserId:b.technical.userId,verifiedAt:new Date().toISOString()};
   const provenance=require('./lib/processing-provenance.cjs').collectProvenance(read,scope,facts,latest.Id,page);
   verify();const run=provenance.runs.find(r=>r.Id===latest.Id),job=provenance.jobs.find(j=>j.Id===run?.JobId__c),cohort={...c,technicalUserId:b.technical.userId};
   save(stamp+'/volume.json',{schemaVersion:2,cohort,cases,facts,run,job,provenance});
   const result=require('./lib/processing.cjs').assertFinalVolumeEvidence(cohort,cases,facts,run,job,provenance);save(stamp+'/result.json',result);
   console.log('Procedencia programada de todos los escalados y barrido de confirmación comprobados por separado; no constituye aceptación integral.');
  } finally {save(stamp+'/provenance-pages.json',pages);}
 }

 const configs=query(t,"SELECT Id,State__c,TechnicalUser__c,Jobs__c,ActiveRun__c FROM P11_Processor__c WHERE Key__c='P11'");
 const runs=query(t,'SELECT Id,Status__c,Origin__c,TriggerId__c,Started__c,Completed__c,JobId__c,Scanned__c,Escalations__c,Failures__c,Detail__c FROM P11_ProcessingRun__c ORDER BY Started__c DESC LIMIT 20');save(stamp+'/state.json',{checkedAt:new Date().toISOString(),project:'P11',orgId:b.orgId,configs,runs});
 console.log('Estado técnico conservado en.local. Solo se gestionan programaciones registradas.');
}
try{main();}catch(e){console.error(e.message);process.exitCode=1;}
