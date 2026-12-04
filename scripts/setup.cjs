'use strict';
const fs=require('node:fs');const {sf,query,one,save,verify}=require('./lib/sf.cjs');const {need}=require('./lib/guard.cjs');
let lock;
try{
 fs.mkdirSync('.local',{recursive:true});lock=fs.openSync('.local/setup.lock','wx');const b=verify(),t=b.technical.username;
 const roles=[['agent-a','P11_Agent'],['agent-b','P11_Agent'],['supervisor','P11_Supervisor']];
 const plan=roles.map(([role,permission])=>({role,permission,username:'p11-'+role+'-'+b.orgId.toLowerCase()+'@example.invalid'}));
 const license=one(t,"SELECT TotalLicenses,UsedLicenses FROM UserLicense WHERE Name='Salesforce'");
 const profile=one(t,"SELECT Id FROM Profile WHERE Name='Minimum Access - Salesforce' AND UserLicense.Name='Salesforce'");
 const pending=fs.existsSync('.local/actors-pending.json')?JSON.parse(fs.readFileSync('.local/actors-pending.json')):{project:'P11',orgId:b.orgId,actors:[]};need(pending.project==='P11'&&pending.orgId===b.orgId,'Registro pendiente de otro destino.');
 let missing=0;for(const p of plan){p.existing=query(t,"SELECT Id,Username,IsActive,ProfileId,CreatedById FROM User WHERE Username='"+p.username+"'");need(p.existing.length<=1,'Identidad duplicada.');if(!p.existing.length)missing++;else{const linked=b.actors.find(x=>x.username===p.username)||pending.actors.find(x=>x.username===p.username);need(linked&&p.existing[0].IsActive&&p.existing[0].ProfileId===profile.Id&&p.existing[0].CreatedById===b.technical.userId,'Identidad existente sin procedencia P11 acreditada.');}}
 need(license.TotalLicenses-license.UsedLicenses>=missing,'No hay suficientes licencias Salesforce para dos agentes y un responsable. No se crean actores parciales.');
 for(const p of plan){verify();if(!p.existing.length){pending.actors.push({username:p.username,role:p.role});save('actors-pending.json',pending);const definition={username:p.username,email:'p11-'+p.role+'@example.invalid',lastName:'P11 DEMO '+p.role,alias:('p11'+p.role.replaceAll('-','')).slice(0,8),profileName:'Minimum Access - Salesforce',permsets:[p.permission],generatePassword:false,timeZoneSidKey:p.role==='agent-b'?'America/Los_Angeles':'Europe/Madrid',localeSidKey:'en_US',languageLocaleKey:'en_US',emailEncodingKey:'UTF-8'};save('actors/'+p.role+'.json',definition);sf(['org','create','user','--target-org',t,'--definition-file','.local/actors/'+p.role+'.json']);}
 const u=one(t,"SELECT Id,Username,IsActive,ProfileId FROM User WHERE Username='"+p.username+"'");need(u.IsActive&&u.ProfileId===profile.Id,'Actor recién consultado incompatible.');const actor={role:p.role,username:u.Username,userId:u.Id,orgId:b.orgId};b.actors=b.actors.filter(x=>x.role!==p.role);b.actors.push(actor);save('environment.json',b);
 // No global identity or default target is changed.
 const org=one(u.Username,'SELECT Id FROM Organization'),self=one(u.Username,"SELECT Id,Username FROM User WHERE Id='"+u.Id+"'");need(org.Id===b.orgId&&self.Username===u.Username,'La sesión del actor no corresponde a P11.');
 const code=`Id actorId='${u.Id}';Id permissionId=[SELECT Id FROM PermissionSet WHERE Name='${p.permission}'].Id;if([SELECT COUNT() FROM PermissionSetAssignment WHERE AssigneeId=:actorId AND PermissionSetId=:permissionId]==0)insert new PermissionSetAssignment(AssigneeId=actorId,PermissionSetId=permissionId);List<GroupMember> members=new List<GroupMember>();for(Group q:[SELECT Id FROM Group WHERE Type='Queue' AND DeveloperName IN ('P11_Acceso','P11_Tecnica','P11_Consulta','P11_General')])if([SELECT COUNT() FROM GroupMember WHERE GroupId=:q.Id AND UserOrGroupId=:actorId]==0)members.add(new GroupMember(GroupId=q.Id,UserOrGroupId=actorId));insert members;`;
 fs.writeFileSync('.local/actors/'+p.role+'.apex',code,'utf8');verify();sf(['apex','run','--target-org',t,'--file','.local/actors/'+p.role+'.apex']);
 }
 console.log('Actores propios y miembros directos preparados de forma idempotente. Sin contraseñas ni mensajes.');
}catch(e){console.error(e.message);process.exitCode=1;}finally{if(lock!==undefined){fs.closeSync(lock);fs.unlinkSync('.local/setup.lock')}}

