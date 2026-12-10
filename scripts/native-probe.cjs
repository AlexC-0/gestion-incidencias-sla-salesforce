'use strict';
const fs=require('node:fs'),path=require('node:path');const {sf,query,one,save,verify}=require('./lib/sf.cjs');const {need}=require('./lib/guard.cjs');
try{
 const b=verify(),t=b.technical.username;
 const existing=sf(['data','query','--target-org',t,'--use-tooling-api','--query',"SELECT Id FROM ApexClass WHERE Name='P11CaseService'"]).result.records;need(existing.length===0,'La prueba nativa debe preceder a la instalación operativa; no se deshabilitan controles.');
 const dest=path.resolve('.local/native-probe');fs.mkdirSync(dest,{recursive:true});fs.cpSync('native-probe',dest,{recursive:true});fs.copyFileSync('sfdx-project.json',path.join(dest,'sfdx-project.json'));fs.copyFileSync('force-app/main/default/settings/BusinessHours.settings-meta.xml',path.join(dest,'force-app/main/default/settings/BusinessHours.settings-meta.xml'));
 const prior=query(t,"SELECT Id FROM SlaProcess WHERE Name='P11_Probe' AND VersionNumber=1");need(prior.length<=1,'Proceso de prueba ambiguo.');
 if(prior.length===1){const f=path.join(dest,'force-app/main/default/entitlementProcesses/p11_probe_v1.entitlementProcess-meta.xml');fs.writeFileSync(f,fs.readFileSync(f,'utf8').replace('<versionNumber>','<versionMaster>'+prior[0].Id.slice(0,15)+'</versionMaster>\n    <versionNumber>'),'utf8');}
 const manifestFile=path.join(dest,'manifest/package.xml'),fullManifest=fs.readFileSync(manifestFile,'utf8');
 const bootstrap=fullManifest.replace(/<types>\s*<members>p11_probe_v1<\/members>\s*<name>EntitlementProcess<\/name>\s*<\/types>/,'');
 fs.writeFileSync(manifestFile,bootstrap,'utf8');
 try { const initial=sf(['project','deploy','start','--manifest','manifest/package.xml','--target-org',t,'--wait','10'],{cwd:dest,timeout:720000,allowFailure:true});save('native-probe/bootstrap.json',{project:'P11',orgId:b.orgId,status:initial.status,result:initial.result,name:initial.name,message:initial.message,data:initial.data});require('./lib/deployment.cjs').assertComplete(initial); }
 finally { fs.writeFileSync(manifestFile,fullManifest,'utf8'); }
 const deploy=sf(['project','deploy','start','--manifest','manifest/package.xml','--target-org',t,'--wait','10'],{cwd:dest,timeout:720000,allowFailure:true});save('native-probe/deployment.json',{status:deploy.status,result:deploy.result,name:deploy.name,message:deploy.message,data:deploy.data});require('./lib/deployment.cjs').assertComplete(deploy);
 const processRow=one(t,"SELECT Id,Name FROM SlaProcess WHERE Name='P11_Probe' AND IsActive=true");
 const code=require('./lib/fixtures.cjs').nativeProbeCode(processRow.Id);
 fs.writeFileSync(path.join(dest,'create.apex'),code,'utf8');sf(['apex','run','--target-org',t,'--file',path.join(dest,'create.apex')]);
 const c=one(t,"SELECT Id,SlaStartDate,CreatedDate,EntitlementId,BusinessHoursId FROM Case WHERE Subject IN ('Ensayo ficticio de hitos nativos','P11 DEMO Native Probe') AND Entitlement.SlaProcessId='"+processRow.Id+"'");const milestones=query(t,"SELECT Id,MilestoneType.Name,StartDate,TargetDate,CompletionDate,IsCompleted,IsViolated FROM CaseMilestone WHERE CaseId='"+c.Id+"'");need(milestones.length===2,'El proceso no produjo dos hitos; conservar evidencia y revisar.');
 save('native-probe-result.json',{checkedAt:new Date().toISOString(),project:'P11',orgId:b.orgId,case:c,milestones,associationVerified:true,minuteStartMatch:milestones.every(m=>m.StartDate===c.SlaStartDate),pending:['frontera exacta','pausa exclusiva de resolución','reapertura y versionado','comparación de cumplimiento efectivo con estado nativo']});
 console.log('Proceso asociado y dos hitos observados. La compatibilidad completa requiere las comprobaciones pendientes registradas.');
}catch(e){console.error(e.message);process.exitCode=1;}

