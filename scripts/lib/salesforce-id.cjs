'use strict';
const {need}=require('./guard.cjs');
function canonicalId(value){
 need(typeof value==='string'&&/^(?:[A-Za-z0-9]{15}|[A-Za-z0-9]{18})$/.test(value),'Referencia Salesforce inválida.');
 if(value.length===18)return value;
 const alphabet='ABCDEFGHIJKLMNOPQRSTUVWXYZ012345';let suffix='';
 for(let group=0;group<3;group++){let bits=0;for(let index=0;index<5;index++)if(/[A-Z]/.test(value[group*5+index]))bits|=1<<index;suffix+=alphabet[bits];}
 return value+suffix;
}
module.exports={canonicalId};
