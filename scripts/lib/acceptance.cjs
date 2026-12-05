'use strict';
const {need}=require('./guard.cjs');
function deploymentEvidence(receipt,orgId,digest){
 if(!receipt)return {status:'pending',reason:'No hay resultado de despliegue.'};
 try{need(receipt.project==='P11'&&receipt.orgId===orgId&&receipt.sourceDigest===digest&&receipt.sourceUnchanged===true,'Destino o fuentes sin vinculación exacta.');const result=require('./deployment.cjs').assertComplete(receipt);const tests=result.details?.runTestResult,names=new Set((tests?.successes||[]).map(t=>t.name));return {status:'recorded-success',jobId:result.id,liveRechecked:false,apex:tests&&tests.numFailures===0&&tests.numTestsRun>0&&['P11CaseServiceTest','P11CalendarTest','P11ResolutionTest','P11DeadlineTest'].every(n=>names.has(n))?'recorded-success':'pending',acceptance:'pending-review'};}catch(e){return {status:'pending',reason:e.message};}
}
function validatePlan(plan,exists){need(plan?.schemaVersion===1&&plan.project==='P11'&&plan.v1==='open'&&Array.isArray(plan.criteria),'Plan P11 inválido.');const ids=new Set();for(const row of plan.criteria){need(row.id&&!ids.has(row.id)&&row.acceptance==='pending-platform','Criterio duplicado o aceptación indebidamente cerrada.');ids.add(row.id);for(const file of [...row.implementation,...row.preparedEvidence])need(!file.includes('..')&&!/^[A-Za-z]:|^[/\\]/.test(file)&&exists(file),'Referencia de implementación o prueba ausente.');}return plan;}
module.exports={deploymentEvidence,validatePlan};
