const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
test('la creación inicia objetivos en servidor y enruta también DML/API',()=>{
 const p='force-app/main/default/classes/P11CaseService.cls';
 assert.ok(fs.existsSync(p),'Falta el servicio transaccional P11');
 const s=fs.readFileSync(p,'utf8');
 assert.match(s,/BusinessHours\.addGmt/);
 assert.match(s,/FOR UPDATE/);
 assert.match(s,/FeatureManagement\.checkPermission/);
});
test('la evidencia permanece protegida en servidor',()=>{
 const p='force-app/main/default/triggers/P11EvidenceTrigger.trigger';
 assert.ok(fs.existsSync(p),'Falta la protección de evidencia');
 const s=fs.readFileSync(p,'utf8');
 assert.match(s,/before update, before delete/);
 assert.match(s,/addError/);
});

