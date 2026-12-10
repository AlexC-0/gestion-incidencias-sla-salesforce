'use strict';
const fs=require('node:fs'),path=require('node:path');
const root=fs.realpathSync(path.resolve(__dirname,'../..'));
function assertRoot(cwd=process.cwd()){const actual=fs.realpathSync(cwd);const normalize=p=>process.platform==='win32'?p.toLowerCase():p;if(normalize(actual)!==normalize(root))throw new Error('Ejecute las herramientas desde la raíz exclusiva del repositorio. No se permiten carpetas vecinas ni subcarpetas.');return root;}
module.exports={assertRoot};
