'use strict';
require('./lib/root.cjs').assertRoot();
const fs=require('node:fs'),path=require('node:path');const {DOMParser}=require('@xmldom/xmldom');const {ApexParserFactory,ApexErrorListener}=require('@apexdevtools/apex-parser');
function files(dir){return fs.readdirSync(dir,{withFileTypes:true}).flatMap(f=>f.isDirectory()?files(path.join(dir,f.name)):[path.join(dir,f.name)])}
function parseXml(source,name){const issues=[];const document=new DOMParser({onError:(level,message)=>issues.push(level+': '+message)}).parseFromString(source,'text/xml');if(issues.length)throw new Error(name+': '+issues.join('; '));return document;}
function apexSource(source,name){if(source.startsWith('\uFEFF'))throw new Error(name+': BOM no compatible con compilación Apex. Guardar UTF-8 sin BOM.');return source;}
function validate(){
 let apex=0,xml=0;const issues=[];for(const f of [...files('force-app'),...files('manifest')]){
  const raw=fs.readFileSync(f,'utf8'),s=raw.replace(/^\uFEFF/,'');
  if(f.endsWith('.xml')){try{const d=parseXml(s,f);if(d.documentElement.namespaceURI!=='http://soap.sforce.com/2006/04/metadata')throw new Error('Namespace de metadatos incorrecto');xml++;}catch(e){issues.push(e.message)}}
  if(/\.(cls|trigger)$/.test(f)){try{apexSource(raw,f)}catch(e){issues.push(e.message)}class Listener extends ApexErrorListener{apexSyntaxError(line,col,msg){issues.push(f+':'+line+':'+col+' '+msg)}}const {parser}=ApexParserFactory.createLexerAndParser(s,new Listener());f.endsWith('.cls')?parser.compilationUnit():parser.triggerUnit();apex++;if(!fs.existsSync(f+'-meta.xml'))issues.push('Falta acompañante de '+f);}
 }
 for(const f of files('scripts').filter(f=>f.endsWith('.cjs'))){try{new (require('node:vm').Script)(fs.readFileSync(f,'utf8'),{filename:f})}catch(e){issues.push(e.message)}}
 if(issues.length)throw new Error(issues.join('\n'));return {apexSyntaxFiles:apex,metadataXmlFiles:xml,semanticCompilation:'pendiente de Salesforce P11'};
}
if(require.main===module){try{const result=validate();fs.mkdirSync('.local',{recursive:true});fs.writeFileSync('.local/local-verification.json',JSON.stringify({checkedAt:new Date().toISOString(),...result},null,2));console.log(JSON.stringify(result,null,2));}catch(e){console.error(e.message);process.exitCode=1;}}
module.exports={files,parseXml,validate,apexSource};

