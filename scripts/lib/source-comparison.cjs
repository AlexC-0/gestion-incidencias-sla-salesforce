'use strict';
const crypto=require('node:crypto');const{canonicalSourceBytes,runtimeFingerprint}=require('./source.cjs');
const hash=b=>crypto.createHash('sha256').update(b).digest('hex'),doc='config/acceptance-plan.json';
function compareSources(published,baseline){
 const index=rows=>new Map(rows.map(f=>[f.path.replaceAll('\\','/'),{...f,path:f.path.replaceAll('\\','/')}])),p=index(published),b=index(baseline);
 const entries=rows=>rows.map(f=>({path:f.path,sha256:hash(f.content)}));
 const publishedLegacyDigest=runtimeFingerprint(entries([...p.values()])),baselineFullLegacyDigest=runtimeFingerprint(entries([...b.values()]));
 const missing=[...p.keys()].filter(k=>!b.has(k)&&k!==doc),extras=[...b.values()].filter(f=>!p.has(f.path)).map(f=>({path:f.path,sha256:hash(f.content)}));
 const differences=[...p.values()].filter(f=>b.has(f.path)&&f.path!==doc).flatMap(f=>{const current=b.get(f.path),left=Buffer.from(f.content),right=Buffer.from(current.content);return left.equals(right)?[]:[{path:f.path,publishedRawSha256:hash(left),baselineRawSha256:hash(right),normalizedEqual:canonicalSourceBytes(left).equals(canonicalSourceBytes(right)),publishedCRLF:(left.toString('utf8').match(/\r\n/g)||[]).length,baselineCRLF:(right.toString('utf8').match(/\r\n/g)||[]).length}];});
 const baselineTrackedLegacyDigest=runtimeFingerprint(entries([...b.values()].filter(f=>p.has(f.path))));
 const documentChanged=p.has(doc)!==b.has(doc)||(p.has(doc)&&b.has(doc)&&!canonicalSourceBytes(p.get(doc).content).equals(canonicalSourceBytes(b.get(doc).content)));
 return{publishedFiles:[...p.keys()].filter(k=>k!==doc).length,baselineFiles:[...b.keys()].filter(k=>k!==doc).length,publishedLegacyDigest,baselineFullLegacyDigest,baselineTrackedLegacyDigest,missing,extras,differences,documentChanged,publishedContentMatchesBaseline:missing.length===0&&differences.every(d=>d.normalizedEqual),fullFileSetsMatch:missing.length===0&&extras.length===0};
}
module.exports={compareSources};
