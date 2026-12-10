const {test}=require('node:test');const a=require('node:assert/strict');
let guard;try{guard=require('../scripts/lib/guard.cjs')}catch{}
test('una vinculación incompleta o de otro proyecto no autoriza mutaciones',()=>{
 a.ok(guard,'Falta la protección de entorno');
 for(const x of [null,{}, {project:'P10'}, {project:'P11',orgId:'00Dtest'}])a.throws(()=>guard.validateBinding(x));
});
test('la vinculación exige procedencia y actores de la organización exacta',()=>{
 a.ok(guard,'Falta la protección de entorno');
 const env={project:'P11',orgId:'00D000000000001AAA',technical:{username:'p11@example.invalid',userId:'005000000000001AAA'},hub:{orgId:'00D000000000002AAA',username:'hub@example.invalid',userId:'005000000000002AAA'},scratchOrgInfoId:'2SR000000000001AAA',actors:[]};
 a.doesNotThrow(()=>guard.validateBinding(env));
 a.throws(()=>guard.validateBinding({...env,actors:[{username:'a@example.invalid',userId:'005000000000003AAA',orgId:'00D000000000009AAA'}]}));
});
test('una cuota cero no permite iniciar el aprovisionamiento',()=>{
 a.ok(guard,'Falta la protección de cuota');
 for(const limits of [[],[{name:'ActiveScratchOrgs',remaining:0},{name:'DailyScratchOrgs',remaining:6}]])a.throws(()=>guard.assertQuota(limits));
 a.doesNotThrow(()=>guard.assertQuota([{name:'ActiveScratchOrgs',remaining:1},{name:'DailyScratchOrgs',remaining:1}]));
});
test('identidades, organización y procedencia se comparan en vivo',()=>{
 a.ok(guard,'Falta la protección de identidad');
 const b={project:'P11',orgId:'00D000000000001AAA',technical:{username:'p11@example.invalid',userId:'005000000000001AAA'},hub:{orgId:'00D000000000002AAA',username:'hub@example.invalid',userId:'005000000000002AAA'},scratchOrgInfoId:'2SR000000000001AAA',actors:[]};
 const live={org:{Id:b.orgId,Name:'P11 Incidencias SLA'},user:{Id:b.technical.userId,Username:b.technical.username,IsActive:true},hubOrg:{Id:b.hub.orgId},hubUser:{Id:b.hub.userId,Username:b.hub.username,IsActive:true},scratch:{Id:b.scratchOrgInfoId,ScratchOrg:b.orgId.slice(0,15),Status:'Active',CreatedById:b.hub.userId,OrgName:'P11 Incidencias SLA'}};
 a.doesNotThrow(()=>guard.assertIdentity(b,live));
 for(const delta of [{org:{...live.org,Id:b.hub.orgId}},{user:{...live.user,Username:'otro@example.invalid'}},{scratch:{...live.scratch,CreatedById:b.technical.userId}},{org:{...live.org,Name:'Otro proyecto'}}])a.throws(()=>guard.assertIdentity(b,{...live,...delta}));
});


test('la ejecución exige la raíz del repositorio y rechaza cualquier carpeta vecina',()=>{let root;try{root=require('../scripts/lib/root.cjs')}catch{}a.ok(root,'Falta la protección de raíz');a.doesNotThrow(()=>root.assertRoot(process.cwd()));a.throws(()=>root.assertRoot(require('node:path').dirname(process.cwd())));a.throws(()=>root.assertRoot(require('node:path').join(process.cwd(),'test')));});

test('la identidad de sesión se contrasta aunque otro usuario de la misma organización sea consultable',()=>{a.equal(typeof guard.assertSession,'function','Falta comprobar la sesión real');const actor={userId:'005000000000001AAA',username:'service@example.invalid'};const session={orgId:'00D000000000001AAA',userId:actor.userId,username:actor.username,active:true};a.doesNotThrow(()=>guard.assertSession(session,session.orgId,actor));for(const delta of [{userId:'005000000000002AAA'},{orgId:'00D000000000002AAA'},{username:'other@example.invalid'},{active:false}])a.throws(()=>guard.assertSession({...session,...delta},session.orgId,actor));});
test('una sesión incompleta no autoriza operaciones',()=>{a.equal(typeof guard.assertSession,'function','Falta comprobar la sesión real');a.throws(()=>guard.assertSession({},'00D000000000001AAA',{userId:'005000000000001AAA',username:'service@example.invalid'}));});

test('la cuenta permitida se limita al Dev Hub existente verificado',()=>{a.equal(typeof guard.assertExistingHub,'function');const scope={project:'P11',orgId:'00D000000000001AAA',userId:'005000000000001AAA',username:'existing@example.invalid',decision:'existing-account-only'};a.doesNotThrow(()=>guard.assertExistingHub(scope,{orgId:scope.orgId,userId:scope.userId,username:scope.username,active:true}));a.throws(()=>guard.assertExistingHub(scope,{orgId:'00D000000000002AAA',userId:scope.userId,username:scope.username,active:true}));a.throws(()=>guard.assertExistingHub(null,{}));});
