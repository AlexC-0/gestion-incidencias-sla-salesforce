'use strict';
const fs=require('node:fs'),path=require('node:path'),os=require('node:os'),crypto=require('node:crypto');
const {DOMParser}=require('@xmldom/xmldom');
const {need}=require('./guard.cjs');
const {fingerprint}=require('./source.cjs');
const {sf}=require('./sf.cjs');
const children=node=>Array.from(node.childNodes).filter(n=>n.nodeType===1);
const text=(node,name)=>children(node).find(n=>n.localName===name)?.textContent;
function xml(file){const issues=[];const doc=new DOMParser({onError:(level,message)=>issues.push(level+': '+message)}).parseFromString(fs.readFileSync(file,'utf8'),'text/xml');need(!issues.length&&doc.documentElement.namespaceURI==='http://soap.sforce.com/2006/04/metadata','XML de paquete inválido: '+file);return doc.documentElement;}
function files(dir){return fs.readdirSync(dir,{withFileTypes:true}).flatMap(e=>e.isDirectory()?files(path.join(dir,e.name)):[path.join(dir,e.name)]);}
function members(root){return children(root).filter(n=>n.localName==='types').flatMap(n=>children(n).filter(c=>c.localName==='members').map(c=>text(n,'name')+':'+c.textContent)).sort();}
const locations={ApexClass:['classes','.cls'],ApexTrigger:['triggers','.trigger'],CustomObject:['objects','.object'],CustomMetadata:['customMetadata','.md'],CustomPermission:['customPermissions','.customPermission'],PermissionSet:['permissionsets','.permissionset'],Queue:['queues','.queue'],Settings:['settings','.settings'],Flow:['flows','.flow'],FlexiPage:['flexipages','.flexipage'],CustomTab:['tabs','.tab'],CustomApplication:['applications','.app'],Layout:['layouts','.layout'],Role:['roles','.role']};
const nested={BusinessProcess:'businessProcesses',RecordType:'recordTypes',ValidationRule:'validationRules'};
const componentTypes={fields:'CustomField',listViews:'ListView',businessProcesses:'BusinessProcess',recordTypes:'RecordType',validationRules:'ValidationRule'};
// Estas colecciones representan concesiones o definiciones identificadas, sin orden de presentación.
// Las demás repeticiones mantienen su secuencia: campos de pantalla, opciones, secciones y columnas.
const unordered={
 PermissionSet:new Set(['applicationVisibilities','classAccesses','customMetadataTypeAccesses','customPermissions','customSettingAccesses','externalDataSourceAccesses','fieldPermissions','flowAccesses','objectPermissions','pageAccesses','recordTypeVisibilities','tabSettings','userPermissions']),
 CustomMetadata:new Set(['values']),
 BusinessHoursSettings:new Set(['businessHours','holidays']),
 Flow:new Set(['actionCalls','assignments','choices','constants','decisions','formulas','recordCreates','recordDeletes','recordLookups','recordUpdates','screens','subflows','textTemplates','variables'])
};
function shape(node,name=node.localName){
 const content=children(node),groups=new Map();
 for(const child of content){const tag=child.localName;if(!groups.has(tag))groups.set(tag,[]);groups.get(tag).push(shape(child));}
 // Metadata API puede reordenar propiedades distintas; solo se ordenan repeticiones autorizadas.
 const normalized=[...groups].sort(([a],[b])=>a<b?-1:a>b?1:0).map(([tag,values])=>[tag,unordered[name]?.has(tag)?values.sort():values]);
 return JSON.stringify([name,Array.from(node.attributes||[]).filter(a=>!a.name.startsWith('xmlns')).map(a=>[a.localName,a.value]).sort(),content.length?normalized:node.textContent.replaceAll('\r\n','\n').trim()]);
}
function validatePackage(output,{manifest='manifest/package.xml',source='force-app/main/default'}={}){
 const expected=members(xml(manifest)),actual=members(xml(path.join(output,'package.xml')));
 const expanded=new Set(expected),required=new Set(['package.xml']);
 need(text(xml(manifest),'version')===text(xml(path.join(output,'package.xml')),'version'),'Versión de manifiesto distinta.');
 for(const entry of expected){const at=entry.indexOf(':'),type=entry.slice(0,at),name=entry.slice(at+1);
  if(type==='LightningComponentBundle'){
   for(const f of files(path.join(source,'lwc',name))){const rel=path.relative(path.join(source,'lwc'),f).replaceAll('\\','/');required.add('lwc/'+rel);need(fs.readFileSync(f).equals(fs.readFileSync(path.join(output,'lwc',rel))),'Contenido LWC distinto: '+rel);}continue;
  }
  if(nested[type]){const [object,member]=name.split('.'),root=xml(path.join(output,'objects',object+'.object'));need(children(root).some(n=>n.localName===nested[type]&&text(n,'fullName')===member),'Miembro anidado ausente: '+entry);continue;}
  need(locations[type],'Tipo de manifiesto sin validador: '+type);const [dir,extension]=locations[type],rel=dir+'/'+name+extension,file=path.join(output,rel);required.add(rel);need(fs.existsSync(file)&&fs.statSync(file).size>0,'Falta contenido convertido: '+rel);
  if(type==='ApexClass'||type==='ApexTrigger'){
   required.add(rel+'-meta.xml');need(fs.readFileSync(path.join(source,rel)).equals(fs.readFileSync(file)),'Fuente Apex distinta: '+rel);need(shape(xml(file+'-meta.xml'))===shape(xml(path.join(source,rel+'-meta.xml'))),'Descriptor Apex distinto: '+rel);
  }else if(type!=='CustomObject')need(shape(xml(file))===shape(xml(path.join(source,rel+'-meta.xml'))),'Contenido XML distinto: '+rel);
  if(type==='CustomObject'){
   const root=xml(file),sourceDir=path.join(source,'objects',name),base=xml(path.join(sourceDir,name+'.object-meta.xml')),expectedChildren=children(base).map(n=>shape(n));
   for(const folder of fs.readdirSync(sourceDir,{withFileTypes:true}).filter(e=>e.isDirectory())){
    const tag=folder.name,expectedNames=files(path.join(sourceDir,tag)).map(f=>text(xml(f),'fullName')).sort(),actualNames=children(root).filter(n=>n.localName===tag).map(n=>text(n,'fullName')).sort();
    need(JSON.stringify(expectedNames)===JSON.stringify(actualNames),'Componentes de objeto incompletos: '+name+'.'+tag);
    need(componentTypes[tag],'Componente de objeto sin validador: '+tag);
    for(const f of files(path.join(sourceDir,tag))){const component=xml(f),fullName=text(component,'fullName'),converted=children(root).find(n=>n.localName===tag&&text(n,'fullName')===fullName);need(shape(component,tag)===shape(converted),'Contenido de objeto distinto: '+name+'.'+fullName);expectedChildren.push(shape(component,tag));expanded.add(componentTypes[tag]+':'+name+'.'+fullName);}
   }
   need(JSON.stringify(children(root).map(n=>shape(n)).sort())===JSON.stringify(expectedChildren.sort()),'Propiedades de objeto distintas: '+name);
  }
 }
 const inventory=files(output).map(f=>{const bytes=fs.readFileSync(f);need(bytes.length>0,'Archivo convertido vacío.');return {path:path.relative(output,f).replaceAll('\\','/'),bytes:bytes.length,sha256:crypto.createHash('sha256').update(bytes).digest('hex')};}).sort((a,b)=>a.path<b.path?-1:a.path>b.path?1:0);
 need(JSON.stringify(inventory.map(f=>f.path).sort())===JSON.stringify([...required].sort()),'Inventario físico inesperado o incompleto.');
 need(JSON.stringify(actual)===JSON.stringify([...expanded].sort()),'El manifiesto convertido no coincide con los miembros y objetos solicitados.');
 const memberCount=expanded.size;
 need(inventory.length===89&&memberCount===198,'El paquete difiere del control de esta base: 89 archivos y 198 miembros. Revisar explícitamente si cambia el manifiesto.');
 return {fileCount:inventory.length,memberCount,manifestMembers:expected.length,inventory};
}
function saveReceipt(name,value){
 need(name==='conversion-result.json','Destino de recibo no válido.');const target=path.resolve('.local',name),pending=target+'.'+crypto.randomUUID()+'.tmp';fs.mkdirSync(path.dirname(target),{recursive:true});
 try{fs.writeFileSync(pending,JSON.stringify(value,null,2)+'\n',{encoding:'utf8',mode:0o600});if(fs.existsSync(target)){const history=path.resolve('.local/history');fs.mkdirSync(history,{recursive:true});fs.copyFileSync(target,path.join(history,Date.now()+'-'+crypto.randomUUID()+'-'+name));}fs.renameSync(pending,target);}finally{if(fs.existsSync(pending))fs.unlinkSync(pending);}
}
function removeWithin(parent,target){need(path.resolve(target).startsWith(path.resolve(parent)+path.sep),'Destino de limpieza externo al ámbito.');fs.rmSync(target,{recursive:true,force:true});}
function convert({run=sf,persist=saveReceipt}={}){
 const source=fingerprint(),temporary=fs.mkdtempSync(path.join(os.tmpdir(),'service-conversion-')),stage=path.join(temporary,'package');let published;
 try{
  const result=run(['project','convert','source','--root-dir',path.resolve('force-app'),'--manifest',path.resolve('manifest/package.xml'),'--output-dir',stage],{env:{SF_DISABLE_LOG_FILE:'true'}});
  const validation=validatePackage(stage),current=fingerprint();need(source.digest===current.digest&&source.rawDigest===current.rawDigest,'Las fuentes cambiaron durante la conversión.');
  const output='.local/conversions/'+new Date().toISOString().replaceAll(':','-')+'-'+crypto.randomUUID();fs.mkdirSync(path.dirname(output),{recursive:true});fs.cpSync(stage,output,{recursive:true,errorOnExist:true,force:false});published=output;
  validatePackage(output);const final=fingerprint();need(source.digest===final.digest&&source.rawDigest===final.rawDigest,'Las fuentes cambiaron al conservar el paquete.');const receipt={checkedAt:new Date().toISOString(),manifest:'manifest/package.xml',output,validated:true,sourceDigest:source.digest,sourceSnapshot:source,sourceUnchanged:true,validation,result:result.result};
  persist('conversion-result.json',receipt);return receipt;
 }catch(e){if(published)removeWithin('.local/conversions',published);throw e;}
 finally{removeWithin(os.tmpdir(),temporary);}
}
module.exports={convert,validatePackage};
