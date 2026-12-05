'use strict';
require('./lib/root.cjs').assertRoot();
const path=require('node:path'),{spawnSync}=require('node:child_process');
const modes={'trial-prepare':['trial','prepare'],'trial-pause':['trial','pause'],'trial-resume':['trial','resume'],'trial-restore-permission':['trial','restore-permission'],'recovery-partial':['recovery','partial'],'recovery-recovered':['recovery','recovered'],'recovery-finish':['recovery','finish'],'traces-on':['traces','on'],'traces-off':['traces','off'],'traces-capture':['traces','capture'],'races':['races'],'analyze-traces':['analyze-traces']};
const selected=modes[process.argv[2]];if(!selected){console.error('Seleccione un modo explícito de ensayo y consulte docs/FINAL_ACCEPTANCE.md.');process.exitCode=1;}else{const r=spawnSync(process.execPath,[path.join(__dirname,'acceptance-runtime',selected[0]+'.cjs'),...selected.slice(1)],{stdio:'inherit',windowsHide:true});process.exitCode=r.status??1;}
