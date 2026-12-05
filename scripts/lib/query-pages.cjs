'use strict';
const {need}=require('./guard.cjs');
function queryPages(read,sql,onPage=()=>{}){
 let url='/services/data/v66.0/query?q='+encodeURIComponent(sql),total=null;const records=[],seen=new Set();
 while(url){
  need(!seen.has(url),'La paginación repite una página.');seen.add(url);const page=read(url);
  need(page&&typeof page.done==='boolean'&&Number.isInteger(page.totalSize)&&Array.isArray(page.records),'Página de consulta incompleta.');
  if(total===null)total=page.totalSize;need(total===page.totalSize,'El total cambió durante la consulta.');onPage({url,page});records.push(...page.records);
  if(page.done){need(!page.nextRecordsUrl,'La página final conserva un cursor inesperado.');url=null;}
  else {need(typeof page.nextRecordsUrl==='string'&&/^\/services\/data\/v66\.0\/query\/[A-Za-z0-9_-]+$/.test(page.nextRecordsUrl),'Falta un cursor Salesforce de continuación válido.');url=page.nextRecordsUrl;}
 }
 need(records.length===total,'La consulta no recuperó todas las filas declaradas.');return records;
}
module.exports={queryPages};
