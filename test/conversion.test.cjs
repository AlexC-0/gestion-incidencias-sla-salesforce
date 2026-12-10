'use strict';
const {test,before}=require('node:test'),a=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path'),crypto=require('node:crypto');
const {convert,validatePackage}=require('../scripts/lib/conversion.cjs');
let valid,receiptBytes,evidenceDir;
before(()=>{evidenceDir='.local/conversion-tests/'+crypto.randomUUID();fs.mkdirSync(evidenceDir,{recursive:true});valid=convert({persist:(name,value)=>{fs.writeFileSync(evidenceDir+'/last-valid.json',JSON.stringify(value));}});receiptBytes=fs.readFileSync(evidenceDir+'/last-valid.json');});
test('la conversión física local contiene 89 archivos y 198 miembros completos',()=>{a.equal(valid.validation.fileCount,89);a.equal(valid.validation.memberCount,198);a.equal(validatePackage(valid.output).fileCount,89);});
test('un paquete de solo manifiesto se rechaza y conserva el último paquete y recibo válidos',()=>{const last=fs.existsSync('.local/conversion-result.json')?fs.readFileSync('.local/conversion-result.json'):null;a.throws(()=>convert({run:args=>{const output=args[args.indexOf('--output-dir')+1];fs.mkdirSync(output,{recursive:true});fs.copyFileSync('manifest/package.xml',path.join(output,'package.xml'));return {result:{}};}}),/Falta contenido/);a.deepEqual(fs.existsSync('.local/conversion-result.json')?fs.readFileSync('.local/conversion-result.json'):null,last);a.deepEqual(fs.readFileSync(evidenceDir+'/last-valid.json'),receiptBytes);a.equal(validatePackage(valid.output).memberCount,198);});

const swapAdjacent=(content,tag,first,second)=>{const pattern=new RegExp('(<'+tag+'>\\s*<name>'+first+'<\\/name>[\\s\\S]*?<\\/'+tag+'>)(\\s*)(<'+tag+'>\\s*<name>'+second+'<\\/name>[\\s\\S]*?<\\/'+tag+'>)');a.match(content,pattern);return content.replace(pattern,'$3$2$1');};
test('intercambiar Help y SubjectInput se rechaza con 89 archivos y 198 miembros y conserva la evidencia válida',()=>{
 const copy=evidenceDir+'/reordered',flow='flows/P11_CreateCase.flow';fs.cpSync(valid.output,copy,{recursive:true,errorOnExist:true,force:false});
 const authentic=validatePackage(copy),original=fs.readFileSync(path.join(copy,flow),'utf8');fs.writeFileSync(path.join(copy,flow),swapAdjacent(original,'fields','Help','SubjectInput'));
 const walk=dir=>fs.readdirSync(dir,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(path.join(dir,e.name)):[e.name]);
 a.equal(walk(copy).length,89);a.equal((fs.readFileSync(path.join(copy,'package.xml'),'utf8').match(/<members>/g)||[]).length,198);
 const last=fs.existsSync('.local/conversion-result.json')?fs.readFileSync('.local/conversion-result.json'):null;
 const previousPackage=last?JSON.parse(last).output:null;
 const hashes=dir=>fs.readdirSync(dir,{withFileTypes:true}).flatMap(e=>e.isDirectory()?hashes(path.join(dir,e.name)):[{path:path.join(dir,e.name),sha256:crypto.createHash('sha256').update(fs.readFileSync(path.join(dir,e.name))).digest('hex')}]);
 const previousHashes=previousPackage?hashes(previousPackage):null;
 const rejected=/Contenido XML distinto: flows\/P11_CreateCase.flow/;
 a.throws(()=>validatePackage(copy),rejected);
 a.throws(()=>convert({run:args=>{fs.cpSync(copy,args[args.indexOf('--output-dir')+1],{recursive:true});return {result:{}};}}),rejected);
 a.deepEqual(fs.existsSync('.local/conversion-result.json')?fs.readFileSync('.local/conversion-result.json'):null,last);
 a.deepEqual(previousPackage?hashes(previousPackage):null,previousHashes);
 a.deepEqual(fs.readFileSync(evidenceDir+'/last-valid.json'),receiptBytes);a.deepEqual(validatePackage(valid.output),valid.validation);
 const restored=evidenceDir+'/original-order';fs.cpSync(copy,restored,{recursive:true});fs.writeFileSync(path.join(restored,flow),original);a.deepEqual(validatePackage(restored),authentic);
 fs.writeFileSync(evidenceDir+'/order-result.json',JSON.stringify({authentic:{output:valid.output,fileCount:89,memberCount:198,accepted:true},reordered:{output:copy,fileCount:89,memberCount:198,accepted:false},restored:{output:restored,accepted:true},previousPackageAndReceiptUnchanged:true},null,2)+'\n');
});
test('la comparación conserva equivalencia XML entre CRLF y LF y entre concesiones independientes reordenadas',()=>{
 const copy=evidenceDir+'/equivalent';fs.cpSync(valid.output,copy,{recursive:true,errorOnExist:true,force:false});const flow=path.join(copy,'flows/P11_CreateCase.flow'),content=fs.readFileSync(flow,'utf8');fs.writeFileSync(flow,content.replace(/\r?\n/g,content.includes('\r\n')?'\n':'\r\n'));
 const file=path.join(copy,'permissionsets/P11_Agent.permissionset'),permission=fs.readFileSync(file,'utf8'),pattern=/(<fieldPermissions>[\s\S]*?<\/fieldPermissions>)(\s*)(<fieldPermissions>[\s\S]*?<\/fieldPermissions>)/;a.match(permission,pattern);fs.writeFileSync(file,permission.replace(pattern,'$3$2$1'));a.equal(validatePackage(copy).memberCount,198);
});
test('el validador rechaza Apex sin descriptor, Flow vacío, campo ausente y permisos alterados',()=>{for(const [file,change]of [['classes/P11CaseApi.cls-meta.xml',()=>null],['flows/P11_CreateCase.flow',()=>Buffer.alloc(0)],['objects/Case.object',b=>Buffer.from(b.toString().replace(/<fields>[\s\S]*?<\/fields>/,''))],['permissionsets/P11_Agent.permissionset',b=>Buffer.from(b.toString().replace('<allowEdit>true</allowEdit>','<allowEdit>false</allowEdit>'))]]){const target=path.join(valid.output,file),original=fs.readFileSync(target);try{const next=change(original);if(next===null)fs.unlinkSync(target);else fs.writeFileSync(target,next);a.throws(()=>validatePackage(valid.output));}finally{fs.writeFileSync(target,original);}}a.equal(validatePackage(valid.output).memberCount,198);});
