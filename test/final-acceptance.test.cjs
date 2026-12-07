'use strict';
const test=require('node:test'),a=require('node:assert/strict'),fs=require('node:fs');
test('la matriz distingue observación, limitación y corrección sin aceptar evidencia incompleta',()=>{
 const {validatePlan}=require('../scripts/lib/acceptance.cjs');const p=JSON.parse(fs.readFileSync('config/acceptance-plan.json'));
 for(const state of ['executed-verified','executed-limited','pending-observation','failed-corrected']){const next=structuredClone(p);delete next.readiness;next.criteria[0].acceptance=state;next.criteria[0].verification={state,evidence:[{category:'api',reference:'.local/demo-result.json',context:'P11 / referencia publicada 128efb0'}],remaining:['executed-limited','pending-observation'].includes(state)?['Ensayo pendiente']:[]};a.doesNotThrow(()=>validatePlan(next,fs.existsSync));}
 const next=structuredClone(p);next.criteria[0].acceptance='executed-verified';delete next.criteria[0].verification;a.throws(()=>validatePlan(next,fs.existsSync));
});
test('cambiar solo la matriz documental no altera la huella desplegable ni excluye configuración operativa',()=>{
 const {runtimeFingerprint}=require('../scripts/lib/source.cjs');const files=[{path:'force-app/main/default/classes/P11CaseService.cls',sha256:'code-a'},{path:'config/project-scratch-def.json',sha256:'org-a'},{path:'config/acceptance-plan.json',sha256:'plan-a'}];
 const first=runtimeFingerprint(files);a.equal(runtimeFingerprint(files.map(x=>({...x,sha256:x.path==='config/acceptance-plan.json'?'plan-b':x.sha256}))),first);a.notEqual(runtimeFingerprint(files.map(x=>({...x,sha256:x.path.startsWith('force-app')?'code-b':x.sha256}))),first);a.notEqual(runtimeFingerprint(files.map(x=>({...x,sha256:x.path==='config/project-scratch-def.json'?'org-b':x.sha256}))),first);
 a.notEqual(runtimeFingerprint([...files,{path:'other/config/acceptance-plan.json',sha256:'another'}]),first);
});
test('el ensayo horario usa un tipo y selección de política explícitos sin cambiar Active v2',()=>{
 const base='force-app/main/default/';a.ok(fs.existsSync(base+'objects/Case/recordTypes/P11_Validation.recordType-meta.xml'));a.ok(fs.existsSync(base+'customMetadata/P11_Settings.P11_Validation.md-meta.xml'));a.match(fs.readFileSync(base+'customMetadata/P11_Settings.Active.md-meta.xml','utf8'),/>v2</);a.match(fs.readFileSync(base+'classes/P11CaseService.cls','utf8'),/policyVersionFor/);
});
