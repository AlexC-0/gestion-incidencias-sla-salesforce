'use strict';
const crypto=require('node:crypto');const {sf,save}=require('./lib/sf.cjs');
try{const output='.local/conversions/'+new Date().toISOString().replaceAll(':','-')+'-'+crypto.randomUUID();const r=sf(['project','convert','source','--manifest','manifest/package.xml','--output-dir',output]);save('conversion-result.json',{checkedAt:new Date().toISOString(),manifest:'manifest/package.xml',output,result:r.result});console.log('Manifiesto convertido sin despliegue. Resultado conservado en '+output);}catch(e){console.error(e.message);process.exitCode=1;}

