'use strict';
function need(ok,message){if(!ok)throw new Error(message)}
function validId(id,prefix){return typeof id==='string'&&new RegExp('^'+prefix+'[a-zA-Z0-9]{15}$').test(id)}
function validateBinding(b){
 need(b&&b.project==='P11','Se requiere una vinculación exclusiva.');
 need(validId(b.orgId,'00D')&&validId(b.scratchOrgInfoId,'2SR'),'Falta organización o procedencia de scratch org.');
 for(const actor of [b.technical,b.hub])need(actor&&typeof actor.username==='string'&&/^[^\s]+@[^\s]+$/.test(actor.username)&&validId(actor.userId,'005'),'Identidad técnica incompleta.');
 need(validId(b.hub.orgId,'00D')&&b.orgId!==b.hub.orgId,'El destino debe estar separado del Dev Hub.');
 need(Array.isArray(b.actors),'Falta la lista de actores vinculados.');
 for(const actor of b.actors)need(actor&&actor.orgId===b.orgId&&validId(actor.userId,'005')&&typeof actor.username==='string'&&actor.username.includes('@'),'Actor ajeno o incompleto.');
 return b;
}
function assertQuota(limits){for(const name of ['ActiveScratchOrgs','DailyScratchOrgs']){const l=limits.find(x=>x.name===name);need(l&&Number.isInteger(l.remaining)&&l.remaining>0,'Sin cuota disponible: '+name+'. No se elimina ni reutiliza ningún entorno.')}}
function assertIdentity(b,l){validateBinding(b);need(l.org?.Id===b.orgId&&l.org.Name==='P11 Incidencias SLA','La organización en vivo no corresponde al entorno vinculado.');need(l.user?.Id===b.technical.userId&&l.user.Username===b.technical.username&&l.user.IsActive===true,'Cuenta técnica distinta o inactiva.');need(l.hubOrg?.Id===b.hub.orgId&&l.hubUser?.Id===b.hub.userId&&l.hubUser.Username===b.hub.username&&l.hubUser.IsActive===true,'Dev Hub o actor de aprovisionamiento distinto.');need(l.scratch?.Id===b.scratchOrgInfoId&&l.scratch.ScratchOrg?.slice(0,15)===b.orgId.slice(0,15)&&l.scratch.Status==='Active'&&l.scratch.CreatedById===b.hub.userId&&l.scratch.OrgName==='P11 Incidencias SLA','Procedencia de scratch org no acreditada.');return b;}
function assertSession(session,orgId,actor){need(session&&validId(session.orgId,'00D')&&validId(session.userId,'005')&&session.orgId===orgId&&session.userId===actor.userId&&typeof session.username==='string'&&session.username.toLowerCase()===actor.username.toLowerCase()&&session.active===true,'La sesión autenticada no corresponde al actor y organización vinculados.');return session;}
function assertExistingHub(scope,identity){need(scope?.project==='P11'&&scope.decision==='existing-account-only','Falta el ámbito privado de la cuenta existente.');return assertSession(identity,scope.orgId,{userId:scope.userId,username:scope.username});}
module.exports={validateBinding,assertQuota,assertIdentity,assertSession,assertExistingHub,need};
