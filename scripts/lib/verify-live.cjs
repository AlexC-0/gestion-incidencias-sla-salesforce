
'use strict';
require('./root.cjs').assertRoot();
const fs=require('node:fs'),path=require('node:path');
const {validateBinding,assertSession,assertExistingHub,assertIdentity,need}=require('./guard.cjs');
async function verifyLive(){
 const b=validateBinding(JSON.parse(fs.readFileSync('.local/environment.json','utf8').replace(/^\uFEFF/,'')));
 const scope=JSON.parse(fs.readFileSync('.local/resource-scope.json','utf8'));
 const cli=process.env.P11_SF_CLI_JS||path.join(process.env.APPDATA||'','npm/node_modules/@salesforce/cli/bin/run.js');
 const {Org}=require(require.resolve('@salesforce/core',{paths:[path.dirname(cli)]}));
 const connect=async actor=>(await Org.create({aliasOrUsername:actor.username})).getConnection('66.0');
 const one=async(c,sql)=>{const r=await c.query(sql);need(r.totalSize===1&&r.records.length===1,'La consulta de identidad no devuelve una única fila.');return r.records[0];};
 const identify=async(c,orgId,actor)=>{const r=await c.request('/services/oauth2/userinfo');return assertSession({orgId:r.organization_id,userId:r.user_id,username:r.preferred_username,active:r.active},orgId,actor);};
 const [target,hub]=await Promise.all([connect(b.technical),connect(b.hub)]);
 const sessions=await Promise.allSettled([identify(target,b.orgId,b.technical),identify(hub,b.hub.orgId,b.hub),...b.actors.map(async a=>identify(await connect(a),b.orgId,a))]);
 for(const r of sessions)if(r.status==='rejected')throw r.reason;
 assertExistingHub(scope,sessions[1].value);
 const results=await Promise.allSettled([
 one(target,'SELECT Id,Name FROM Organization'),one(target,"SELECT Id,Username,IsActive FROM User WHERE Id='"+b.technical.userId+"'"),
 one(hub,'SELECT Id FROM Organization'),one(hub,"SELECT Id,Username,IsActive FROM User WHERE Id='"+b.hub.userId+"'"),
 one(hub,"SELECT Id,ScratchOrg,Status,CreatedById,OrgName FROM ScratchOrgInfo WHERE Id='"+b.scratchOrgInfoId+"'"),
 ...b.actors.map(a=>one(target,"SELECT Id,Username,IsActive,UserRoleId,UserRole.DeveloperName,UserRole.ParentRoleId FROM User WHERE Id='"+a.userId+"'"))]);
 for(const r of results)if(r.status==='rejected')throw r.reason;
 const [org,user,hubOrg,hubUser,scratch,...actors]=results.map(r=>r.value);
 assertIdentity(b,{org,user,hubOrg,hubUser,scratch});
 for(let k=0;k<actors.length;k++)need(actors[k].Id===b.actors[k].userId&&actors[k].Username===b.actors[k].username&&actors[k].IsActive===true,'Actor vinculado diferente o inactivo.');
 for(let k=0;k<actors.length;k++)if(b.actors[k].userRoleId)need(actors[k].UserRoleId===b.actors[k].userRoleId&&actors[k].UserRole?.DeveloperName===b.actors[k].roleName&&actors[k].UserRole?.ParentRoleId===b.actors[k].parentRoleId,'La jerarquía del actor P11 cambió.');
 return b;
}
verifyLive().then(b=>process.stdout.write(JSON.stringify({status:0,result:b}))).catch(()=>{process.stdout.write(JSON.stringify({status:1,message:'No se pudo contrastar la identidad, sesión o procedencia P11 en vivo.'}));process.exitCode=1;});
