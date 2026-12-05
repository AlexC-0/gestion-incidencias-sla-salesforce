'use strict';
require('./root.cjs').assertRoot();
const fs=require('node:fs'),path=require('node:path'),{spawnSync}=require('node:child_process');
function sf(args,{cwd=path.resolve(__dirname,'../..'),timeout=180000,allowFailure=false}={}){
 const cli=process.env.P11_SF_CLI_JS||path.join(process.env.APPDATA||'', 'npm/node_modules/@salesforce/cli/bin/run.js');
 if(!fs.existsSync(cli))throw new Error('Defina P11_SF_CLI_JS con la ruta a bin/run.js de Salesforce CLI.');
 const r=spawnSync(process.execPath,[cli,...args,'--json'],{cwd,encoding:'utf8',timeout,env:{...process.env,SF_AUTOUPDATE_DISABLE:'true',SF_DISABLE_TELEMETRY:'true'},windowsHide:true,maxBuffer:20*1024*1024});
 let j;try{j=JSON.parse(r.stdout)}catch{throw new Error('Salesforce CLI no devolvió JSON. No se conserva salida de autenticación.');}
 if((r.status!==0||j.status!==0)&&!allowFailure)throw new Error('Falló Salesforce CLI: '+(j.name||'comando')+'. Consulte únicamente evidencias privadas.');
 return j;
}
function query(target,sql){return sf(['data','query','--target-org',target,'--query',sql]).result.records}
function one(target,sql){const rows=query(target,sql);if(rows.length!==1)throw new Error('Se esperaba una única identidad en vivo.');return rows[0]}
function save(name,value){const f=path.resolve('.local',name);if(!f.startsWith(path.resolve('.local')+path.sep))throw new Error('Destino privado no válido.');fs.mkdirSync(path.dirname(f),{recursive:true});if(fs.existsSync(f)){const history=path.resolve('.local/history');fs.mkdirSync(history,{recursive:true});fs.copyFileSync(f,path.join(history,Date.now()+'-'+require('node:crypto').randomUUID()+'-'+path.basename(f)));}fs.writeFileSync(f,JSON.stringify(value,null,2)+'\n',{encoding:'utf8',mode:0o600});}
function readBinding(){const {validateBinding}=require('./guard.cjs');const f=path.resolve('.local/environment.json');if(!fs.existsSync(f))throw new Error('No existe una organización P11 vinculada. Ejecute provision con cuota libre.');return validateBinding(JSON.parse(fs.readFileSync(f,'utf8').replace(/^\uFEFF/,'')))}
function session(target){const response=sf(['api','request','rest','/services/oauth2/userinfo','--target-org',target]);const raw=response.result?.body||response.result;const value=typeof raw==='string'?JSON.parse(raw):raw;if(!value)throw new Error('No se pudo identificar la sesión autenticada.');return {orgId:value.organization_id,userId:value.user_id,username:value.preferred_username,active:value.active};}
function verify(){const {assertIdentity,assertSession}=require('./guard.cjs');const b=readBinding();assertSession(session(b.technical.username),b.orgId,b.technical);assertSession(session(b.hub.username),b.hub.orgId,b.hub);const org=one(b.technical.username,'SELECT Id,Name FROM Organization'),user=one(b.technical.username,'SELECT Id,Username,IsActive FROM User WHERE Id=\''+b.technical.userId+'\'');const hubOrg=one(b.hub.username,'SELECT Id FROM Organization'),hubUser=one(b.hub.username,'SELECT Id,Username,IsActive FROM User WHERE Id=\''+b.hub.userId+'\'');const scratch=one(b.hub.username,'SELECT Id,ScratchOrg,Status,CreatedById,OrgName FROM ScratchOrgInfo WHERE Id=\''+b.scratchOrgInfoId+'\'');assertIdentity(b,{org,user,hubOrg,hubUser,scratch});for(const actor of b.actors){assertSession(session(actor.username),b.orgId,actor);const live=one(b.technical.username,'SELECT Id,Username,IsActive FROM User WHERE Id=\''+actor.userId+'\'');if(live.Username!==actor.username||!live.IsActive)throw new Error('Un actor vinculado cambió o está inactivo.');}return b;}
module.exports={sf,query,one,save,readBinding,verify,session};

