'use strict';
const {need}=require('./guard.cjs');
const {queryPages}=require('./query-pages.cjs');
const {canonicalId}=require('./salesforce-id.cjs');
const RUN_FIELDS='Id,OwnerId,CreatedById,Status__c,Origin__c,TriggerId__c,Started__c,Completed__c,JobId__c,Scanned__c,Escalations__c,Failures__c';
const JOB_FIELDS='Id,JobType,ApexClassId,CreatedById,CreatedDate,CompletedDate,Status,NumberOfErrors,TotalJobItems,JobItemsProcessed,ParentJobId,CronTriggerId';
function clauses(ids){const unique=[...new Set(ids.map(canonicalId))];need(unique.every(id=>/^[A-Za-z0-9]{18}$/.test(id)),'Referencia Salesforce inválida.');return Array.from({length:Math.ceil(unique.length/100)},(_,i)=>"('"+unique.slice(i*100,i*100+100).join("','")+"')");}
function collectProvenance(read,scope,facts,confirmationId,onPage=()=>{}){
 const select=sql=>queryPages(read,sql,onPage),byIds=(object,fields,ids,key='Id')=>clauses(ids).flatMap(values=>select('SELECT '+fields+' FROM '+object+' WHERE '+key+' IN '+values));
 const runs=byIds('P11_ProcessingRun__c',RUN_FIELDS,[confirmationId,...facts.map(f=>f.Run__c)]);
 const jobs=byIds('AsyncApexJob',JOB_FIELDS,runs.map(r=>r.JobId__c).filter(Boolean));
 const triggerIds=runs.map(r=>r.TriggerId__c).filter(Boolean),triggers=byIds('CronTrigger','Id,OwnerId,CronExpression,TimeZoneSidKey,State,StartTime,EndTime,PreviousFireTime,NextFireTime,TimesTriggered,CronJobDetail.Id,CronJobDetail.Name,CronJobDetail.JobType',triggerIds);
 const scheduled=byIds('AsyncApexJob',JOB_FIELDS,triggerIds,'CronTriggerId').filter(j=>j.JobType==='ScheduledApex');
 const classes=select("SELECT Id,Name,NamespacePrefix FROM ApexClass WHERE Name IN ('P11DeadlineBatch','P11DeadlineSchedule')");
 return {schemaVersion:2,scope,runs,jobs:[...new Map([...jobs,...scheduled].map(j=>[j.Id,j])).values()],triggers,classes};
}
module.exports={collectProvenance,RUN_FIELDS,JOB_FIELDS};
