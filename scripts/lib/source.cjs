'use strict';
const fs=require('node:fs'),path=require('node:path'),crypto=require('node:crypto');require('./root.cjs').assertRoot();
function fingerprint(){const directories=['force-app','manifest','native-probe','config','scripts','test'];function walk(dir){return fs.readdirSync(dir,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(path.join(dir,e.name)):[path.join(dir,e.name)]);}const files=[...directories.flatMap(walk),'package.json','package-lock.json','sfdx-project.json'].sort().map(f=>({path:f.replaceAll(path.sep,'/'),sha256:crypto.createHash('sha256').update(fs.readFileSync(f)).digest('hex')}));return {algorithm:'sha256',digest:crypto.createHash('sha256').update(JSON.stringify(files)).digest('hex'),files};}
module.exports={fingerprint};
