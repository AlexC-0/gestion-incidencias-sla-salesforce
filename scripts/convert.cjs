'use strict';
require('./lib/root.cjs').assertRoot();
const {convert}=require('./lib/conversion.cjs');
if(require.main===module){try{const receipt=convert();console.log('Paquete validado sin despliegue: '+receipt.validation.fileCount+' archivos, '+receipt.validation.memberCount+' miembros. Conservado en '+receipt.output);}catch(e){console.error(e.message);process.exitCode=1;}}

