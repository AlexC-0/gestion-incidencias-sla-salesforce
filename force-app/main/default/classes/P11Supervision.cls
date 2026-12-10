public with sharing class P11Supervision {
    // Restrict only test fixtures while retaining real sharing, USER_MODE and all scope predicates.
    @TestVisible private static Set<Id> testCases;
    public class Request {
        @InvocableVariable(required=true) public String view;
        @InvocableVariable public Id cursorId;
    }
    public class Report {
        @InvocableVariable public String content;
        @InvocableVariable public String nextCursor;
        @InvocableVariable public Boolean hasMore;
    }
    @InvocableMethod(label='Consultar supervisión de compromisos' description='Lectura paginada del ámbito autorizado y estado real del procesamiento.')
    public static List<Report> read(List<Request> requests) {
        if(requests==null||requests.size()!=1)throw new P11CaseService.P11Exception('Seleccione una consulta.');
        Boolean supervisor=FeatureManagement.checkPermission('P11_Supervisor');
        if(!supervisor&&!FeatureManagement.checkPermission('P11_Agent'))throw new P11CaseService.P11Exception('Falta permiso operativo de consulta.');
        Request request=requests[0];Report report=new Report();report.hasMore=false;
        if(request.view=='PROCESSING') { if(!supervisor)throw new P11CaseService.P11Exception('Consulta reservada al responsable.');report.content=P11DeadlineProcessor.health().escapeHtml4();return new List<Report>{report}; }
        Set<Id> owners=new Set<Id>{UserInfo.getUserId()};Set<String> queueNames=new Set<String>{'P11_Acceso','P11_Tecnica','P11_Consulta','P11_General'};
        for(GroupMember member:[SELECT GroupId FROM GroupMember WHERE UserOrGroupId=:UserInfo.getUserId() AND Group.Type='Queue' AND Group.DeveloperName IN :queueNames])owners.add(member.GroupId);
        Id cursor=request.cursorId;String whereCursor=cursor==null?'':' AND Id > :cursor';
        String scope=supervisor?'':' AND Case__r.OwnerId IN :owners';String sql;
        if(request.view=='RESPONSE')sql='SELECT Id,CaseNumber,Owner.Name,Priority,P11_ResponseDue__c,P11_PolicySnapshot__c,P11_ResponseExceeded__c FROM Case WHERE P11_Version__c!=null AND P11_ResponseEffective__c=null'+(supervisor?'':' AND OwnerId IN :owners')+whereCursor;
        else if(new Set<String>{'ACTIVE','PAUSED','BREACHED'}.contains(request.view)) {
            String filter=request.view=='ACTIVE'?'State__c=\'Active\'':request.view=='PAUSED'?'State__c=\'Paused\'':'(Exceeded__c=true OR (Sequence__c=1 AND Case__r.P11_ResponseExceeded__c=true))';
            sql='SELECT Id,Case__c,Case__r.CaseNumber,Case__r.Owner.Name,Case__r.Priority,Case__r.P11_ResponseExceeded__c,Case__r.P11_ResponseDue__c,Sequence__c,State__c,Due__c,PolicySnapshot__c,Exceeded__c FROM P11_ResolutionCycle__c WHERE '+filter+scope+whereCursor;
        } else if(request.view=='ESCALATIONS')sql='SELECT Id,Case__c,Case__r.CaseNumber,Case__r.Owner.Name,Case__r.Priority,Cycle__r.Sequence__c,Kind__c,PolicyVersion__c,Due__c,BreachEffective__c,DetectedOriginal__c,DetectedEffective__c,EscalatedOriginal__c,EscalatedEffective__c,Outcome__c FROM P11_Escalation__c WHERE Id!=null'+scope+whereCursor;
        else if(request.view=='RUNS') { if(!supervisor)throw new P11CaseService.P11Exception('Consulta reservada al responsable.');sql='SELECT Id,Status__c,Origin__c,Started__c,Completed__c,Scanned__c,Escalations__c,Failures__c,Detail__c FROM P11_ProcessingRun__c WHERE Id!=null'+whereCursor; }
        else if(request.view=='FAILURES') { if(!supervisor)throw new P11CaseService.P11Exception('Consulta reservada al responsable.');sql='SELECT Id,Case__c,Case__r.CaseNumber,Cycle__c,Outcome__c,Code__c,OriginalAt__c,Detail__c,Previous__c FROM P11_ProcessingAttempt__c WHERE Id!=null'+whereCursor; }
        else throw new P11CaseService.P11Exception('Vista no válida.');
        Set<Id> fixtureCases=testCases;
        if(Test.isRunningTest()&&fixtureCases!=null&&request.view!='RUNS')sql+=(request.view=='RESPONSE'?' AND Id IN :fixtureCases':' AND Case__c IN :fixtureCases');
        List<SObject> rows=Database.query(sql+' WITH USER_MODE ORDER BY Id LIMIT 26');List<String> lines=new List<String>();
        for(Integer index=0;index<rows.size()&&index<25;index++) {
            SObject row=rows[index];String line;
            if(request.view=='RESPONSE') {
                Map<String,Object> applied=(Map<String,Object>)JSON.deserializeUntyped((String)row.get('P11_PolicySnapshot__c'));
                line='Caso '+row.get('CaseNumber')+' | '+row.getSObject('Owner').get('Name')+' | prioridad actual '+row.get('Priority')+' | política '+applied.get('Version__c')+'/'+applied.get('Priority__c')+' | primera respuesta pendiente | objetivo '+stamp(row.get('P11_ResponseDue__c'))+' | '+((Boolean)row.get('P11_ResponseExceeded__c')?'Objetivo superado':'Dentro de objetivo');
            } else if(new Set<String>{'ACTIVE','PAUSED','BREACHED'}.contains(request.view)) {
                Map<String,Object> applied=(Map<String,Object>)JSON.deserializeUntyped((String)row.get('PolicySnapshot__c'));SObject parent=row.getSObject('Case__r');
                line='Caso '+parent.get('CaseNumber')+' | '+parent.getSObject('Owner').get('Name')+' | prioridad actual '+parent.get('Priority')+' | política '+applied.get('Version__c')+'/'+applied.get('Priority__c')+' | ciclo '+row.get('Sequence__c')+' | '+label((String)row.get('State__c'))+' | objetivo resolución '+stamp(row.get('Due__c'))+' | '+((Boolean)row.get('Exceeded__c')?'Objetivo de resolución superado':'Sin incumplimiento de resolución observado');
                if((Decimal)row.get('Sequence__c')==1&&(Boolean)parent.get('P11_ResponseExceeded__c'))line+=' | Primera respuesta: objetivo superado '+stamp(parent.get('P11_ResponseDue__c'));
                line+=' | Consultar Escalados para confirmar registro.';
            } else if(request.view=='ESCALATIONS') {
                SObject parent=row.getSObject('Case__r'),cycle=row.getSObject('Cycle__r');
                line='Escalado registrado | Caso '+parent.get('CaseNumber')+' | '+parent.getSObject('Owner').get('Name')+' | prioridad actual '+parent.get('Priority')+' | política '+row.get('PolicyVersion__c')+' | '+label((String)row.get('Kind__c'))+' | ciclo '+(cycle==null?'original':String.valueOf(cycle.get('Sequence__c')))+' | objetivo '+stamp(row.get('Due__c'))+' | incumplimiento '+stamp(row.get('BreachEffective__c'))+' | detección original '+stamp(row.get('DetectedOriginal__c'))+' / efectiva '+stamp(row.get('DetectedEffective__c'))+' | escalado original '+stamp(row.get('EscalatedOriginal__c'))+' / efectivo '+stamp(row.get('EscalatedEffective__c'))+' | resultado observado '+label((String)row.get('Outcome__c'));
            } else if(request.view=='RUNS') {
                line='Ejecución '+label((String)row.get('Status__c'))+' | origen '+label((String)row.get('Origin__c'))+' | inicio '+stamp(row.get('Started__c'))+' | fin '+stamp(row.get('Completed__c'))+' | revisados '+row.get('Scanned__c')+' | escalados '+row.get('Escalations__c')+' | fallos '+row.get('Failures__c')+' | '+row.get('Detail__c');
            } else {
                SObject parent=row.getSObject('Case__r');line='Caso '+(parent==null?'No disponible':String.valueOf(parent.get('CaseNumber')))+' | ciclo '+row.get('Cycle__c')+' | '+label((String)row.get('Outcome__c'))+' | código '+row.get('Code__c')+' | fecha '+stamp(row.get('OriginalAt__c'))+' | '+row.get('Detail__c')+(row.get('Previous__c')==null?'':' | Recuperación vinculada al fallo anterior.');
            }
            lines.add('<p>'+line.escapeHtml4()+'</p>');report.nextCursor=String.valueOf(row.Id);
        }
        report.hasMore=rows.size()>25;if(!report.hasMore)report.nextCursor=null;report.content=lines.isEmpty()?'No hay registros en esta vista y ámbito.':String.join(lines,'');
        return new List<Report>{report};
    }
    private static String stamp(Object value) { return value==null?'Sin fecha':((Datetime)value).formatGmt('yyyy-MM-dd HH:mm:ss.SSS')+' UTC'; }
    private static String label(String value) {
        Map<String,String> labels=new Map<String,String>{'Active'=>'Activo','Paused'=>'En pausa','Resolved'=>'Resuelto','Response'=>'Primera respuesta','Resolution'=>'Resolución','Missing'=>'Pendiente al detectar','LateAction'=>'Actuación tardía registrada','Queued'=>'En cola','Running'=>'En ejecución','Succeeded'=>'Finalizada correctamente','Partial'=>'Con fallos','Deferred'=>'Pospuesta','Failed'=>'Fallida','Manual'=>'Manual','Scheduled'=>'Programada','Configuration'=>'Revisar configuración','Retryable'=>'Reintentable','Recovered'=>'Recuperado'};
        return labels.containsKey(value)?labels.get(value):value;
    }

}
