'use strict';
const {need}=require('./guard.cjs');
const checks=['minuteStart','inclusiveBoundary','resolutionOnlyPause','reopeningHistory','versionedCalendar','atomicCompletion'];
function assertComplete(response){need(response?.status===0&&response.result?.done===true&&response.result?.success===true&&response.result?.status==='Succeeded','El despliegue no está confirmado como Succeeded. Conserve el resultado privado y consulte el job; no se publica configuración.');return response.result;}
function assertArchitecture(decision,evidence,orgId){need(decision?.project==='P11'&&decision.orgId===orgId&&decision.mode==='business-hours'&&typeof decision.reason==='string'&&decision.reason.length>40,'La decisión técnica no corresponde al destino o carece de fundamento.');need(evidence?.project==='P11'&&evidence.orgId===orgId,'Falta la evaluación nativa del mismo destino.');for(const key of checks){const c=evidence.checks?.[key];need(c&&['supported','gap'].includes(c.status)&&typeof c.detail==='string'&&c.detail.length>20,'La evaluación nativa está pendiente: '+key);}need(checks.some(k=>evidence.checks[k].status==='gap'),'La evaluación nativa cubre las reglas; adapte el candidato al motor nativo antes de desplegar.');return decision;}
function pendingDeployment(receipt,orgId,digest){
 if(!receipt)return null;
 const result=receipt.result,pending=receipt.name==='ClientTimeoutError'||result?.done===false||['Pending','InProgress','Canceling','FinalizingDeploy'].includes(result?.status);
 if(!pending)return null;
 need(receipt.project==='P11'&&receipt.orgId===orgId&&receipt.sourceDigest===digest&&receipt.sourceUnchanged===true,'Hay un despliegue pendiente de otro destino o de otras fuentes. Resolver ese job antes de crear otro.');
 const id=result?.id||receipt.data?.id;
 need(typeof id==='string'&&/^0Af[a-zA-Z0-9]{15}$/.test(id),'El despliegue pendiente no identifica su job. Recuperarlo antes de crear otro.');
 return id;
}
module.exports={assertComplete,assertArchitecture,pendingDeployment,checks};
