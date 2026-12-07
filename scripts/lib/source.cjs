'use strict';
const fs=require('node:fs'),path=require('node:path'),crypto=require('node:crypto');require('./root.cjs').assertRoot();
const {need}=require('./guard.cjs');
const DOCUMENT='config/acceptance-plan.json';
const hash=bytes=>crypto.createHash('sha256').update(bytes).digest('hex');
function sourcePath(value){need(typeof value==='string'&&value.length>0,'Ruta de fuentes ausente.');const p=value.replaceAll('\\','/');need(!/^[A-Za-z]:|^\//.test(p)&&p.split('/').every(s=>s&&s!=='.'&&s!=='..'),'Ruta de fuentes ambigua o externa.');return p;}
function orderedFiles(files){const seen=new Set();return files.map(f=>{const p=sourcePath(f.path);need(!seen.has(p),'Ruta de fuentes duplicada.');seen.add(p);return {...f,path:p};}).sort((a,b)=>a.path<b.path?-1:a.path>b.path?1:0);}
function canonicalSourceBytes(value){const bytes=Buffer.from(value);if(bytes.includes(0))return bytes;try{const text=new TextDecoder('utf-8',{fatal:true,ignoreBOM:true}).decode(bytes);return Buffer.from(text.replace(/\r\n/g,'\n'),'utf8');}catch{return bytes;}}
function runtimeFingerprint(files){return hash(JSON.stringify(orderedFiles(files).filter(f=>f.path!==DOCUMENT).map(f=>({path:f.path,sha256:f.sha256}))));}
function snapshotFromFiles(input){const all=orderedFiles(input).map(f=>({path:f.path,sha256:hash(canonicalSourceBytes(f.content)),rawSha256:hash(f.content)}));const files=all.filter(f=>f.path!==DOCUMENT),doc=all.find(f=>f.path===DOCUMENT);return {algorithm:'sha256',scopeVersion:3,normalization:'UTF-8 CRLF to LF only; binary bytes unchanged; POSIX paths sorted by code point',digest:runtimeFingerprint(files),rawDigest:runtimeFingerprint(files.map(f=>({path:f.path,sha256:f.rawSha256}))),documentationDigest:doc?.sha256||null,documentationRawDigest:doc?.rawSha256||null,files};}
function fingerprint(){const directories=['force-app','manifest','native-probe','config','scripts','test'];function walk(dir){return fs.readdirSync(dir,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(path.join(dir,e.name)):[path.join(dir,e.name)]);}return snapshotFromFiles([...directories.flatMap(walk),'package.json','package-lock.json','sfdx-project.json'].map(f=>({path:f,content:fs.readFileSync(f)})));}
module.exports={fingerprint,runtimeFingerprint,snapshotFromFiles,canonicalSourceBytes};
