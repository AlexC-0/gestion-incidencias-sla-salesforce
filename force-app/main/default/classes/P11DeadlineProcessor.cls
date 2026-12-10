public without sharing class P11DeadlineProcessor {
    public class ProcessingException extends Exception {}
    public interface Clock { Datetime nowValue(); }
    private class ServerClock implements Clock { public Datetime nowValue() { return System.now(); } }
    @TestVisible private static Clock clock=new ServerClock();
    @TestVisible private static Set<Id> failOnce=new Set<Id>();
    @TestVisible private static Set<Id> configFailureForTest=new Set<Id>();
    private static List<SObject> permitted=new List<SObject>();
    public static final Integer SCOPE=10;
    private static final String RUN_FIELDS='Id,OwnerId,Status__c,Started__c,Completed__c,JobId__c,Detail__c,Scanned__c,Escalations__c,Failures__c,Origin__c,TriggerId__c';
    private static final String REG_FIELDS='Id,OwnerId,Key__c,TechnicalUser__c,ActiveRun__c,Jobs__c,State__c';
    public static void requireTechnical() {
        check(FeatureManagement.checkPermission('P11_Process'),'Se requiere permiso técnico de procesamiento.');
    }
    private static void check(Boolean condition,String message) { if(!condition)throw new ProcessingException(message); }
    @TestVisible private static Datetime minute(Datetime value) { return Datetime.newInstance((value.getTime()/60000)*60000); }
    @TestVisible private static String identityKey() { return Test.isRunningTest()?'P11_TEST_'+UserInfo.getUserId():'P11'; }
    public static P11_Processor__c registry(Boolean locked) {
        requireTechnical();String key=identityKey();List<P11_Processor__c> rows=Database.query('SELECT '+REG_FIELDS+' FROM P11_Processor__c WHERE Key__c=:key'+(locked?' FOR UPDATE':''));
        check(rows.size()==1&&rows[0].TechnicalUser__c==UserInfo.getUserId(),'La programación no está vinculada a esta cuenta técnica.');return rows[0];
    }
    private static P11_ProcessingRun__c run(Id id) {
        List<P11_ProcessingRun__c> rows=Database.query('SELECT '+RUN_FIELDS+' FROM P11_ProcessingRun__c WHERE Id=:id FOR UPDATE');
        check(rows.size()==1,'Ejecución inexistente.');return rows[0];
    }
    @TestVisible private static void writeRecord(SObject row) {
        permitted.add(row.clone(true,true,false,false));
        try { if(row.Id==null)insert row;else update row; } finally { permitted.remove(permitted.size()-1); }
    }
    public static void guard(List<SObject> rows,Boolean deleting,Boolean mutableRecord) {
        for(SObject row:rows) {
            Boolean allowed=false;
            if(!deleting&&(mutableRecord||Trigger.isInsert))for(SObject expected:permitted) {
                if(row.getSObjectType()!=expected.getSObjectType()||row.Id!=expected.Id)continue;
                Boolean same=true;Map<String,Object> wanted=expected.getPopulatedFieldsAsMap();
                for(String name:row.getSObjectType().getDescribe().fields.getMap().keySet()) {
                    Schema.DescribeFieldResult d=row.getSObjectType().getDescribe().fields.getMap().get(name).getDescribe();
                    String fieldName=d.getName();if((d.isCustom()&&!d.isCalculated())||fieldName=='OwnerId')if(row.get(fieldName)!=wanted.get(fieldName))same=false;
                }
                if(same)allowed=true;
            }
            if(!allowed)row.addError('Registro protegido: utilice el mecanismo técnico autorizado.');
        }
    }
    // Twelve fixed hourly schedules: minutes do not support increments in the documented Apex CRON grammar.
    public static List<Id> install() {
        requireTechnical();Savepoint sp=Database.setSavepoint();
        try { return installInternal(); } catch(Exception ex) { Database.rollback(sp);throw ex; } finally { Database.releaseSavepoint(sp); }
    }
    private static List<Id> installInternal() {
        requireTechnical();check(FeatureManagement.checkPermission('P11_Configure'),'Instalar exige configuración técnica autorizada.');
        String key=identityKey();List<P11_Processor__c> found=Database.query('SELECT '+REG_FIELDS+' FROM P11_Processor__c WHERE Key__c=:key FOR UPDATE');
        P11_Processor__c config;
        if(found.isEmpty()) { config=new P11_Processor__c(OwnerId=UserInfo.getUserId(),Key__c=key,TechnicalUser__c=UserInfo.getUserId(),Jobs__c='{}',State__c='Stopped');writeRecord(config); }
        else { config=found[0];check(config.TechnicalUser__c==UserInfo.getUserId(),'Otra cuenta técnica posee la programación.'); }
        Map<String,Object> stored=(Map<String,Object>)JSON.deserializeUntyped(config.Jobs__c);
        Set<String> names=new Set<String>();for(Integer m=0;m<60;m+=5)names.add(jobName(m));
        Map<String,CronTrigger> existing=new Map<String,CronTrigger>();
        for(CronTrigger job:[SELECT Id,OwnerId,CronExpression,State,CronJobDetail.Name,CronJobDetail.JobType FROM CronTrigger WHERE CronJobDetail.Name IN :names AND State NOT IN ('DELETED','COMPLETE','ERROR')])existing.put(job.CronJobDetail.Name,job);
        for(String name:existing.keySet())verifyJob(existing.get(name),stored,name);
        Integer missing=12-existing.size();
        check([SELECT COUNT() FROM CronTrigger WHERE CronJobDetail.JobType='7' AND State NOT IN ('DELETED','COMPLETE','ERROR')]+missing<=100,'No hay cuota de programación suficiente para las doce franjas.');
        List<Id> ids=new List<Id>();Map<String,Object> registered=new Map<String,Object>();
        for(Integer m=0;m<60;m+=5) {
            String name=jobName(m);Id jobId;
            if(existing.containsKey(name)) { check(existing.get(name).State=='WAITING'||existing.get(name).State=='ACQUIRED'||existing.get(name).State=='EXECUTING','Trabajo detenido: revisar antes de instalar.');jobId=existing.get(name).Id; }
            else jobId=System.schedule(name,'0 '+m+' * * * ?',new P11DeadlineSchedule());
            registered.put(name,String.valueOf(jobId));ids.add(jobId);
        }
        config.Jobs__c=JSON.serialize(registered);config.State__c='Installed';writeRecord(config);return ids;
    }
    @TestVisible private static String jobName(Integer minuteValue) { return identityKey()+'_ESCALATION_'+(minuteValue<10?'0':'')+minuteValue; }
    private static void verifyJob(CronTrigger job,Map<String,Object> stored,String name) {
        check(stored.containsKey(name)&&String.valueOf(stored.get(name))==String.valueOf(job.Id)&&job.OwnerId==UserInfo.getUserId()&&job.CronJobDetail.JobType=='7','Colisión o procedencia de programación no verificada.');
        Integer m=Integer.valueOf(name.right(2));check(job.CronExpression=='0 '+m+' * * * ?','La expresión de la franja ha cambiado.');
    }
    public static void stop() {
        requireTechnical();check(FeatureManagement.checkPermission('P11_Configure'),'Detener exige configuración técnica autorizada.');P11_Processor__c config=registry(true);
        Map<String,Object> stored=(Map<String,Object>)JSON.deserializeUntyped(config.Jobs__c);Set<Id> ids=new Set<Id>();for(Object jobValue:stored.values())ids.add(Id.valueOf(String.valueOf(jobValue)));
        for(CronTrigger job:[SELECT Id,OwnerId,CronExpression,State,CronJobDetail.Name,CronJobDetail.JobType FROM CronTrigger WHERE Id IN :ids]) {
            verifyJob(job,stored,job.CronJobDetail.Name);if(!new Set<String>{'DELETED','COMPLETE','ERROR'}.contains(job.State))System.abortJob(job.Id);
        }
        config.Jobs__c='{}';config.State__c='Stopped';writeRecord(config);
    }
    public static void scheduled(Id triggerId) {
        requireTechnical();check(System.isScheduled(),'Entrada exclusiva del programador.');P11_Processor__c config=registry(true);
        Map<String,Object> stored=(Map<String,Object>)JSON.deserializeUntyped(config.Jobs__c);
        CronTrigger job=[SELECT Id,OwnerId,CronExpression,State,CronJobDetail.Name,CronJobDetail.JobType FROM CronTrigger WHERE Id=:triggerId];
        check(config.State__c=='Installed','Programación detenida.');verifyJob(job,stored,job.CronJobDetail.Name);launch(config,'Scheduled',triggerId);
    }
    @TestVisible private static Id launch(P11_Processor__c config,String origin,Id triggerId) {
        requireTechnical();check(config.Id==registry(false).Id,'Registro técnico no válido.');
        if(config.ActiveRun__c!=null) {
            P11_ProcessingRun__c previous=run(config.ActiveRun__c);Id previousJob=previous.JobId__c;
            List<AsyncApexJob> jobs=[SELECT Status,NumberOfErrors FROM AsyncApexJob WHERE Id=:previousJob];
            if(!jobs.isEmpty()&&new Set<String>{'Holding','Queued','Preparing','Processing'}.contains(jobs[0].Status))return previous.Id;
            if(previous.Status__c=='Queued'||previous.Status__c=='Running') { previous.Status__c='Failed';previous.Completed__c=clock.nowValue();previous.Detail__c='Terminación sin cierre confirmado; el siguiente barrido recupera candidatos.';writeRecord(previous); }
        }
        Datetime nowValue=clock.nowValue();P11_ProcessingRun__c current=new P11_ProcessingRun__c(OwnerId=UserInfo.getUserId(),Started__c=nowValue,Status__c='Queued',Origin__c=origin,TriggerId__c=triggerId==null?null:String.valueOf(triggerId),Scanned__c=0,Escalations__c=0,Failures__c=0);
        writeRecord(current);
        if([SELECT COUNT() FROM AsyncApexJob WHERE JobType='BatchApex' AND Status IN ('Queued','Preparing','Processing') ]>=5) {
            current.Status__c='Deferred';current.Completed__c=nowValue;current.Detail__c='Capacidad Batch Apex ocupada; reintento en la siguiente franja.';writeRecord(current);
        }
        else {
            try { Id nativeJob=Database.executeBatch(new P11DeadlineBatch(current.Id),SCOPE);current.JobId__c=String.valueOf(nativeJob); }
            catch(AsyncException unavailable) { current.Status__c='Deferred';current.Completed__c=clock.nowValue();current.Failures__c=1;current.Detail__c='No se pudo encolar el lote; reintento en la siguiente franja. Revisar capacidad asíncrona.'; }
            writeRecord(current);
        }
        config.ActiveRun__c=current.Id;writeRecord(config);return current.Id;
    }
    public static Id requestSweep() {
        requireTechnical();check(FeatureManagement.checkPermission('P11_Configure'),'La ejecución manual exige configuración técnica autorizada.');
        Savepoint sp=Database.setSavepoint();try { return launch(registry(true),'Manual',null); } catch(Exception ex) { Database.rollback(sp);throw ex; } finally { Database.releaseSavepoint(sp); }
    }
    public static void verifyBatch(Id runId,Id jobId) {
        requireTechnical();check(System.isBatch(),'Entrada exclusiva de Batch Apex.');P11_Processor__c config=registry(false);P11_ProcessingRun__c current=run(runId);
        check(config.ActiveRun__c==runId,'La ejecución no es la activa del registro de procesamiento.');check(String.isNotBlank(current.JobId__c)&&Id.valueOf(current.JobId__c)==jobId,'El lote no corresponde al trabajo registrado.');check(new Set<String>{'Queued','Running'}.contains(current.Status__c),'Estado de ejecución no procesable: '+current.Status__c);
        AsyncApexJob job=[SELECT CreatedById,ApexClass.Name FROM AsyncApexJob WHERE Id=:jobId];check(job.CreatedById==UserInfo.getUserId()&&job.ApexClass.Name=='P11DeadlineBatch','Procedencia del lote no verificada.');
    }
    public static void processScope(Id runId,Id jobId,List<Id> cycleIds) {
        verifyBatch(runId,jobId);processCandidates(runId,cycleIds);
    }
    @TestVisible private static void processCandidates(Id runId,List<Id> cycleIds) {
        requireTechnical();registry(false);check(cycleIds.size()<=SCOPE,'Tamaño de lote no autorizado.');
        Integer added=0,failed=0;List<String> unlogged=new List<String>();
        for(Id cycleId:cycleIds) {
            Savepoint sp=Database.setSavepoint();
            try { added+=detect(runId,cycleId); }
            catch(Exception ex) {
                Database.rollback(sp);failed++;
                String code=ex instanceof ProcessingException?'CONFIGURATION':'UNEXPECTED';Boolean retryable=false;
                if(ex instanceof DmlException) { DmlException dx=(DmlException)ex;code=String.valueOf(dx.getDmlStatusCode(0));retryable=dx.getDmlStatusCode(0)=='UNABLE_TO_LOCK_ROW'||dx.getDmlStatusCode(0)=='DUPLICATE_VALUE'; }
                else if(ex instanceof QueryException) { code='QUERY_OR_LOCK';retryable=true; }
                if(ex instanceof TransientFailureException) { code='TRANSIENT_TEST';retryable=true; }
                try { recordAttempt(runId,cycleId,retryable?'Retryable':'Configuration',code,null); } catch(Exception logFailure) { unlogged.add(String.valueOf(cycleId)); }
            } finally { Database.releaseSavepoint(sp); }
        }
        P11_ProcessingRun__c current=run(runId);current.Status__c='Running';current.Scanned__c+=cycleIds.size();current.Escalations__c+=added;current.Failures__c+=failed;if(!unlogged.isEmpty())current.Detail__c=('No se pudo registrar el detalle de candidatos: '+String.join(unlogged,',')).left(255);writeRecord(current);
    }
    private class TransientFailureException extends Exception {}
    @TestVisible private static Integer detect(Id runId,Id cycleId) {
        requireTechnical();registry(false);
        P11_ResolutionCycle__c selected=[SELECT Case__c FROM P11_ResolutionCycle__c WHERE Id=:cycleId];Id caseId=selected.Case__c;
        Case parent=[SELECT Id,OwnerId,Priority,P11_Version__c,P11_ResponseDue__c,P11_ResponseEffective__c,P11_RespondedAt__c,P11_PolicySnapshot__c,P11_CalendarSnapshot__c FROM Case WHERE Id=:caseId FOR UPDATE];
        P11_ResolutionCycle__c cycle=[SELECT Id,Case__c,Sequence__c,Version__c,State__c,Due__c,PolicySnapshot__c,CalendarSnapshot__c,ResolvedOriginal__c,ResolvedEffective__c,OnTime__c,Breached__c FROM P11_ResolutionCycle__c WHERE Id=:cycleId FOR UPDATE];
        check(parent.P11_Version__c!=null&&cycle.Case__c==parent.Id,'Agregado no válido.');
        check(cycle.Due__c!=null&&parent.P11_ResponseDue__c!=null&&new Set<String>{'Active','Paused','Resolved'}.contains(cycle.State__c),'Objetivo o estado de ciclo no válido.');
        if(Test.isRunningTest()&&configFailureForTest.contains(cycleId))throw new ProcessingException('Configuración incompleta de prueba.');
        if(Test.isRunningTest()&&failOnce.remove(cycleId))throw new TransientFailureException('Fallo transitorio de prueba.');
        Datetime original=clock.nowValue(),effective=minute(original);Integer added=0;
        if(cycle.Sequence__c==1) {
            Boolean late=parent.P11_ResponseEffective__c!=null?parent.P11_ResponseEffective__c>parent.P11_ResponseDue__c:effective>parent.P11_ResponseDue__c;
            if(late)added+=escalate(runId,parent,null,'Response',parent.P11_ResponseDue__c,parent.P11_PolicySnapshot__c,parent.P11_CalendarSnapshot__c,parent.P11_RespondedAt__c,parent.P11_ResponseEffective__c,original,effective);
        }
        Boolean resolutionLate=cycle.State__c=='Resolved'?(cycle.Breached__c||!cycle.OnTime__c||cycle.ResolvedEffective__c>cycle.Due__c):(cycle.State__c=='Active'&&(cycle.Breached__c||effective>cycle.Due__c));
        if(resolutionLate)added+=escalate(runId,parent,cycle,'Resolution',cycle.Due__c,cycle.PolicySnapshot__c,cycle.CalendarSnapshot__c,cycle.ResolvedOriginal__c,cycle.ResolvedEffective__c,original,effective);
        List<P11_ProcessingAttempt__c> previous=[SELECT Id,Outcome__c FROM P11_ProcessingAttempt__c WHERE Cycle__c=:cycleId ORDER BY CreatedDate DESC,Id DESC LIMIT 1];
        if(!previous.isEmpty()&&previous[0].Outcome__c!='Recovered')recordAttempt(runId,cycleId,'Recovered','RETRY_SUCCEEDED',previous[0].Id);
        return added;
    }
    private static Integer escalate(Id runId,Case parent,P11_ResolutionCycle__c cycle,String kind,Datetime due,String policy,String calendar,Datetime actionOriginal,Datetime actionEffective,Datetime original,Datetime effective) {
        String key=String.valueOf(parent.Id)+':'+(cycle==null?'Response':String.valueOf(cycle.Id)+':Resolution');
        if([SELECT COUNT() FROM P11_Escalation__c WHERE Key__c=:key]>0)return 0;
        check(String.isNotBlank(policy)&&String.isNotBlank(calendar),'Faltan instantáneas del compromiso.');
        Map<String,Object> p=(Map<String,Object>)JSON.deserializeUntyped(policy);
        check(p.get('Version__c')!=null&&p.get('Priority__c')!=null&&p.get('CalendarName__c')!=null,'Instantánea de política incompleta.');
        P11_Escalation__c fact=new P11_Escalation__c(Case__c=parent.Id,Cycle__c=cycle==null?null:cycle.Id,Key__c=key,Kind__c=kind,Due__c=due,BreachEffective__c=minute(due).addMinutes(1),PolicySnapshot__c=policy,CalendarSnapshot__c=calendar,PolicyVersion__c=String.valueOf(p.get('Version__c')),Outcome__c=actionEffective==null?'Missing':'LateAction',ActionOriginal__c=actionOriginal,ActionEffective__c=actionEffective,DetectedOriginal__c=original,DetectedEffective__c=effective,OwnerAtDetection__c=parent.OwnerId,PriorityAtDetection__c=parent.Priority,CaseVersion__c=parent.P11_Version__c,CycleVersion__c=cycle==null?null:cycle.Version__c,Run__c=runId);
        Datetime escalation=clock.nowValue();fact.EscalatedOriginal__c=escalation;fact.EscalatedEffective__c=minute(escalation);
        fact.Context__c=JSON.serialize(new Map<String,Object>{'caseVersion'=>parent.P11_Version__c,'cycleVersion'=>cycle==null?null:cycle.Version__c,'cycleSequence'=>cycle==null?null:cycle.Sequence__c,'cycleState'=>cycle==null?null:cycle.State__c,'observedResult'=>fact.Outcome__c,'actor'=>UserInfo.getUserId()});writeRecord(fact);return 1;
    }
    private static void recordAttempt(Id runId,Id cycleId,String outcome,String code,Id previousId) {
        String key=outcome=='Recovered'?'Recovered:'+previousId:String.valueOf(runId)+':'+cycleId;
        if([SELECT COUNT() FROM P11_ProcessingAttempt__c WHERE Key__c=:key]>0)return;
        Datetime instant=clock.nowValue();List<P11_ResolutionCycle__c> cycles=[SELECT Case__c FROM P11_ResolutionCycle__c WHERE Id=:cycleId];
        P11_ProcessingAttempt__c attempt=new P11_ProcessingAttempt__c(Key__c=key,Run__c=runId,Cycle__c=cycleId,Case__c=cycles.isEmpty()?null:cycles[0].Case__c,Previous__c=previousId,OriginalAt__c=instant,EffectiveAt__c=minute(instant),Outcome__c=outcome,Code__c=code,Detail__c=outcome=='Recovered'?'El compromiso volvió a comprobarse correctamente.':'El siguiente barrido reintentará el candidato. Revisar configuración si el error persiste.');writeRecord(attempt);
    }
    public static void finish(Id runId,Id jobId) {
        verifyBatch(runId,jobId);P11_ProcessingRun__c current=run(runId);AsyncApexJob job=[SELECT NumberOfErrors FROM AsyncApexJob WHERE Id=:jobId];
        current.Completed__c=clock.nowValue();current.Status__c=current.Failures__c>0||job.NumberOfErrors>0?'Partial':'Succeeded';current.Detail__c=String.isNotBlank(current.Detail__c)?current.Detail__c:job.NumberOfErrors>0?'Hay transacciones fallidas; consultar AsyncApexJob y repetir el barrido.':'Barrido terminado; no acredita ausencia de cambios posteriores.';writeRecord(current);
    }
    public static String health() {
        check(FeatureManagement.checkPermission('P11_Supervisor')||FeatureManagement.checkPermission('P11_Process'),'La salud del procesamiento exige supervisión o permiso técnico.');
        String key=identityKey();List<P11_Processor__c> configs=[SELECT Id,State__c,Jobs__c,ActiveRun__c,TechnicalUser__c FROM P11_Processor__c WHERE Key__c=:key];
        if(configs.isEmpty())return 'No instalado. Sin ejecución autónoma acreditada.';
        P11_Processor__c config=configs[0];Map<String,Object> stored=(Map<String,Object>)JSON.deserializeUntyped(config.Jobs__c);Set<Id> ids=new Set<Id>();for(Object jobValue:stored.values())ids.add(Id.valueOf(String.valueOf(jobValue)));
        Integer valid=0;for(CronTrigger job:[SELECT Id,OwnerId,State FROM CronTrigger WHERE Id IN :ids])if(job.OwnerId==config.TechnicalUser__c&&new Set<String>{'WAITING','ACQUIRED','EXECUTING'}.contains(job.State))valid++;
        String result='Programación: '+config.State__c+'; franjas activas '+valid+'/12. ';
        if(config.ActiveRun__c==null)return result+'Nunca ejecutado. No hay un barrido correcto acreditado.';
        P11_ProcessingRun__c current=[SELECT Status__c,Started__c,Completed__c,JobId__c,Failures__c,Scanned__c,Origin__c FROM P11_ProcessingRun__c WHERE Id=:config.ActiveRun__c];Id jobId=current.JobId__c;
        List<AsyncApexJob> jobs=[SELECT Status,NumberOfErrors FROM AsyncApexJob WHERE Id=:jobId];
        result+='Última ejecución '+current.Started__c+'; origen '+current.Origin__c+'; registro '+current.Status__c+'; trabajo '+(jobs.isEmpty()?'no disponible':jobs[0].Status)+'; revisados '+current.Scanned__c+'; fallos '+current.Failures__c+'. ';
        Boolean confirmed=current.Status__c=='Succeeded'&&!jobs.isEmpty()&&jobs[0].Status=='Completed'&&jobs[0].NumberOfErrors==0;
        if(!confirmed)return result+'Sin barrido completo correcto confirmado. Consultar ejecuciones e incidencias.';
        if(config.State__c!='Installed'||valid!=12||current.Completed__c==null||current.Completed__c.addMinutes(10)<System.now())return result+'Atención: programación incompleta, detenida o Última ejecución antigua. Revisar continuidad.';
        return result+'Barrido completado '+current.Completed__c+'. Los cambios posteriores requieren otra revisión; cadencia sujeta a disponibilidad.';
    }

}
