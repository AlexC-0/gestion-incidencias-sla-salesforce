public with sharing class P11CaseService {
    public class P11Exception extends Exception {}
    public interface Clock { Datetime nowValue(); }
    private class ServerClock implements Clock { public Datetime nowValue() { return System.now(); } }
    @TestVisible private static Clock clock = new ServerClock();
    // These maps authorize exact rows only within the current transaction.
    private static Map<Id,Case> proposed = new Map<Id,Case>();
    private static Map<String,P11_Evidence__c> evidence = new Map<String,P11_Evidence__c>();
    private static final Set<String> QUEUES = new Set<String>{'P11_Acceso','P11_Tecnica','P11_Consulta','P11_General'};
    private static final List<String> GUARDED = new List<String>{'OwnerId','Status','Priority','Subject','Description','AccountId','ContactId','EntitlementId','BusinessHoursId','SlaStartDate','SlaExitDate','IsStopped','StopStartDate','P11_Category__c','P11_Version__c','P11_CreateKey__c','P11_IntakeHash__c','P11_PolicySnapshot__c','P11_CalendarSnapshot__c','P11_StartOriginal__c','P11_StartEffective__c','P11_ResponseDue__c','P11_ResolutionDue__c','P11_RespondedAt__c','P11_ResponseEffective__c','P11_ResponseActor__c','P11_ResponseOnTime__c'};
    @TestVisible private static final String CASE_COLUMNS='Id,OwnerId,Status,IsClosed,Priority,Subject,Description,AccountId,ContactId,EntitlementId,BusinessHoursId,SlaStartDate,SlaExitDate,IsStopped,StopStartDate,P11_Category__c,P11_Version__c,P11_CreateKey__c,P11_IntakeHash__c,P11_PolicySnapshot__c,P11_CalendarSnapshot__c,P11_StartOriginal__c,P11_StartEffective__c,P11_ResponseDue__c,P11_ResolutionDue__c,P11_RespondedAt__c,P11_ResponseEffective__c,P11_ResponseActor__c,P11_ResponseOnTime__c';
    public class Command {
        @InvocableVariable(required=true) public String operation;
        @InvocableVariable public Id caseId;
        @InvocableVariable public Decimal expectedVersion;
        @InvocableVariable public String requestKey;
        @InvocableVariable public String subject;
        @InvocableVariable public String description;
        @InvocableVariable public String category;
        @InvocableVariable public String priority;
        @InvocableVariable public Id accountId;
        @InvocableVariable public Id contactId;
        @InvocableVariable public String content;
        @InvocableVariable public Id newOwnerId;
    }
    public class Result {
        @InvocableVariable public Id caseId;
        @InvocableVariable public Decimal version;
        @InvocableVariable public Datetime responseDue;
        @InvocableVariable public Datetime resolutionDue;
        @InvocableVariable public String policy;
        @InvocableVariable public String calendar;
        @InvocableVariable public String message;
        @InvocableVariable public String history;
    }
    @InvocableMethod(label='P11: gestionar caso' description='Operaciones autorizadas; primera respuesta simulada sin envío.')
    public static List<Result> invoke(List<Command> commands) {
        require(commands != null && commands.size()==1,'Use una operación interactiva por transacción. Para lotes de creación use la API Case.');
        return new List<Result>{execute(commands[0])};
    }
    public static Result execute(Command cmd) {
        require(cmd!=null && String.isNotBlank(cmd.operation),'Operación obligatoria.'); operational();
        Savepoint sp=Database.setSavepoint();
        try {
            Case row;
            if(cmd.operation=='CREATE') {
                require(String.isNotBlank(cmd.subject) && String.isNotBlank(cmd.description) && String.isNotBlank(cmd.category) && String.isNotBlank(cmd.priority),'Asunto, descripción, categoría y prioridad son obligatorios.');
                checkKey(cmd.requestKey); String key=UserInfo.getUserId()+':'+cmd.requestKey;
                List<Case> existing=[SELECT Id,P11_IntakeHash__c FROM Case WHERE P11_CreateKey__c=:key LIMIT 1];
                String hash=intakeHash(cmd.subject,cmd.description,cmd.category,cmd.priority,cmd.accountId,cmd.contactId);
                if(!existing.isEmpty()) { require(existing[0].P11_IntakeHash__c==hash,'La clave ya corresponde a otra creación.'); row=load(existing[0].Id,false); authorizeRead(row); }
                else { row=new Case(Subject=cmd.subject,Description=cmd.description,P11_Category__c=cmd.category,Priority=cmd.priority,AccountId=cmd.accountId,ContactId=cmd.contactId,P11_CreateKey__c=cmd.requestKey,Origin='Web',Status='New'); insert row; row=load(row.Id,false); }
            } else {
                require(cmd.caseId!=null,'Indique un caso.'); row=load(cmd.caseId,cmd.operation!='READ'); authorizeRead(row);
                if(cmd.operation!='READ') {
                    checkKey(cmd.requestKey); String key=UserInfo.getUserId()+':'+cmd.requestKey; String hash=commandHash(cmd);
                    List<P11_Evidence__c> receipts=[SELECT Id,Case__c,PayloadHash__c FROM P11_Evidence__c WHERE OperationKey__c=:key LIMIT 1];
                    if(!receipts.isEmpty()) { require(receipts[0].Case__c==row.Id && receipts[0].PayloadHash__c==hash,'La clave ya corresponde a otra operación.'); return resultFor(row,'Operación ya registrada; no se ha repetido.'); }
                    require(cmd.expectedVersion!=null && cmd.expectedVersion==row.P11_Version__c,'Conflicto: el caso ha cambiado. Actualice la pantalla y vuelva a intentarlo.');
                    require(!row.IsClosed,'El caso está cerrado.'); require(Schema.sObjectType.Case.isUpdateable(),'Falta permiso de modificación sobre Case.');
                    Case next=row.clone(true,true,false,false); Id previousOwner=row.OwnerId; Datetime original=clock.nowValue(); Datetime effective=minute(original);
                    if(cmd.operation=='TAKE') { require(row.OwnerId.getSObjectType()==Group.SObjectType && member(row.OwnerId,UserInfo.getUserId()),'Solo un miembro directo autorizado de la cola puede tomar el caso.'); next.OwnerId=UserInfo.getUserId(); }
                    else if(cmd.operation=='RESPOND') {
                        require(row.OwnerId==UserInfo.getUserId() || supervisor(),'Solo puede atender casos propios o supervisados.'); require(row.P11_RespondedAt__c==null,'La primera respuesta ya está registrada.');
                        require(String.isNotBlank(cmd.content) && cmd.content.length()<=32768,'Escriba una respuesta simulada de hasta 32768 caracteres.');
                        next.P11_RespondedAt__c=original; next.P11_ResponseEffective__c=effective; next.P11_ResponseActor__c=UserInfo.getUserId(); next.P11_ResponseOnTime__c=effective<=row.P11_ResponseDue__c;
                    } else if(cmd.operation=='REASSIGN') { require(supervisor(),'La reasignación exige permiso de responsable.'); require(String.isNotBlank(cmd.content) && cmd.content.length()<=32768,'Indique el motivo de reasignación.'); require(cmd.newOwnerId!=null && cmd.newOwnerId!=row.OwnerId,'Seleccione otro destinatario autorizado.'); authorizeOwner(cmd.newOwnerId); next.OwnerId=cmd.newOwnerId; }
                    else throw new P11Exception('Operación no admitida.');
                    next.P11_Version__c=row.P11_Version__c+1; proposed.put(row.Id,next.clone(true,true,false,false)); try { update next; } finally { proposed.remove(row.Id); }
                    append(next.Id,cmd.operation,key,hash,cmd.content,original,effective,next.P11_Version__c,previousOwner,next.OwnerId); row=next;
                }
            }
            return resultFor(row,cmd.operation=='RESPOND'?'Primera respuesta simulada registrada. No se envían mensajes.':'Operación completada.');
        } catch(Exception ex) {
            Database.rollback(sp); proposed.clear(); evidence.clear();
            if(ex instanceof QueryException) throw new P11Exception('Caso no disponible o bloqueado. Actualice y compruebe su acceso.');
            if(ex instanceof DmlException) throw new P11Exception('No se pudo completar la operación. Compruebe los datos y actualice; si otra operación está en curso, reintente con la misma clave.');
            throw ex;
        }
    }
    private static Case load(Id caseId,Boolean locked) {
        require(Schema.sObjectType.Case.isAccessible() && Schema.sObjectType.P11_Evidence__c.isAccessible(),'Falta acceso de lectura.');
        String columns=CASE_COLUMNS;
        Map<String,Schema.SObjectField> fields=Schema.sObjectType.Case.fields.getMap(); for(String name:columns.split(',')) require(fields.get(name).getDescribe().isAccessible(),'Falta lectura del campo Case.'+name);
        List<Case> rows=Database.query('SELECT '+columns+' FROM Case WHERE Id = :caseId'+(locked?' FOR UPDATE':'')); require(rows.size()==1 && rows[0].P11_Version__c!=null,'Caso P11 no disponible.'); return rows[0];
    }
    public static void initialize(List<Case> rows) {
        operational(); require(Schema.sObjectType.Case.isCreateable(),'Falta permiso de creación sobre Case.');
        for(String name:new List<String>{'Subject','Description','Priority','AccountId','ContactId','P11_Category__c','P11_CreateKey__c'}) require(Schema.sObjectType.Case.fields.getMap().get(name).getDescribe().isCreateable(),'Falta permiso de creación de un campo requerido.');
        Map<String,Group> queues=new Map<String,Group>(); for(Group g:[SELECT Id,DeveloperName FROM Group WHERE Type='Queue' AND DeveloperName IN :QUEUES]) queues.put(g.DeveloperName,g); require(queues.size()==4,'Faltan colas P11.');
        String policyVersion=P11_Settings__mdt.getInstance('Active').PolicyVersion__c;
        Map<String,P11_Policy__mdt> policies=new Map<String,P11_Policy__mdt>(); for(P11_Policy__mdt p:[SELECT DeveloperName,Priority__c,Version__c,ResponseMinutes__c,ResolutionMinutes__c,CalendarName__c,CalendarSnapshot__c FROM P11_Policy__mdt WHERE Version__c=:policyVersion]) policies.put(p.Priority__c,p); require(policies.size()==3,'Falta una política publicada completa.');
        Set<String> calendarNames=new Set<String>(); String publishedCalendar;
        for(P11_Policy__mdt policy:policies.values()) { calendarNames.add(policy.CalendarName__c); if(publishedCalendar==null) publishedCalendar=policy.CalendarSnapshot__c; require(publishedCalendar==policy.CalendarSnapshot__c,'Las prioridades deben usar el mismo calendario publicado.'); }
        require(calendarNames.size()==1,'El calendario publicado no es único.');
        List<BusinessHours> hours=[SELECT Id,Name,TimeZoneSidKey,MondayStartTime,MondayEndTime,TuesdayStartTime,TuesdayEndTime,WednesdayStartTime,WednesdayEndTime,ThursdayStartTime,ThursdayEndTime,FridayStartTime,FridayEndTime,SaturdayStartTime,SaturdayEndTime,SundayStartTime,SundayEndTime FROM BusinessHours WHERE Name IN :calendarNames AND IsActive=true]; require(hours.size()==1,'Falta el calendario publicado P11.'); BusinessHours bh=hours[0];
        Map<String,Object> calendarData=validateHours(bh,publishedCalendar);
        List<Holiday> holidays=[SELECT Name,ActivityDate,IsAllDay,StartTimeInMinutes,EndTimeInMinutes,IsRecurrence FROM Holiday]; Set<Date> dates=new Set<Date>(); for(Holiday h:holidays) if(h.IsAllDay && !h.IsRecurrence) dates.add(h.ActivityDate);
        List<Date> publishedDates=new List<Date>(); for(Object h:(List<Object>)calendarData.get('holidays')) publishedDates.add(Date.valueOf((String)((Map<String,Object>)h).get('date')));
        for(Date d:publishedDates) require(dates.contains(d) && !BusinessHours.isWithin(bh.Id,holidayProbe(d,bh.TimeZoneSidKey,(String)calendarData.get('start'),(String)calendarData.get('end'))),'Festivo de demostración no asociado al calendario.');
        String liveCalendar=JSON.serialize(new Map<String,Object>{'businessHours'=>bh,'demonstrationHolidays'=>holidays});
        Set<Id> contactIds=new Set<Id>(),accountIds=new Set<Id>(); for(Case c:rows) { if(c.ContactId!=null) contactIds.add(c.ContactId); if(c.AccountId!=null) accountIds.add(c.AccountId); }
        Map<Id,Contact> contacts=new Map<Id,Contact>([SELECT Id,AccountId FROM Contact WHERE Id IN :contactIds WITH USER_MODE]); Map<Id,Account> accounts=new Map<Id,Account>([SELECT Id FROM Account WHERE Id IN :accountIds WITH USER_MODE]);
        Datetime nowValue=clock.nowValue(),start=minute(nowValue); Map<String,Datetime> responseDates=new Map<String,Datetime>(),resolutionDates=new Map<String,Datetime>();
        for(String priority:policies.keySet()) { P11_Policy__mdt p=policies.get(priority); require(p.CalendarName__c==bh.Name && p.ResponseMinutes__c>0 && p.ResolutionMinutes__c>=p.ResponseMinutes__c,'Política incompatible.'); responseDates.put(priority,BusinessHours.addGmt(bh.Id,start,Long.valueOf(String.valueOf(p.ResponseMinutes__c.setScale(0)))*60000L)); resolutionDates.put(priority,BusinessHours.addGmt(bh.Id,start,Long.valueOf(String.valueOf(p.ResolutionMinutes__c.setScale(0)))*60000L)); }
        for(Case c:rows) {
            if(String.isBlank(c.Subject) || String.isBlank(c.Description) || String.isBlank(c.P11_Category__c) || !policies.containsKey(c.Priority)) { c.addError('Asunto, descripción, categoría y prioridad High/Medium/Low son obligatorios.'); continue; }
            Boolean invalid=false; for(String name:GUARDED) if(name.startsWith('P11_') && name!='P11_Category__c' && name!='P11_CreateKey__c' && c.get(name)!=null && name!='P11_ResponseOnTime__c') invalid=true;
            if(invalid || c.P11_ResponseOnTime__c==true || c.EntitlementId!=null || c.SlaStartDate!=null || c.SlaExitDate!=null || c.IsStopped==true || c.StopStartDate!=null || (c.Status!=null && c.Status!='New')) { c.addError('No se pueden proporcionar objetivos, estados o hechos calculados.'); continue; }
            if(c.ContactId!=null && (!contacts.containsKey(c.ContactId) || contacts.get(c.ContactId).AccountId!=c.AccountId)) { c.addError('El contacto debe pertenecer a la cuenta indicada y ser accesible.'); continue; }
            if(c.AccountId!=null && !accounts.containsKey(c.AccountId)) { c.addError('Cuenta no accesible.'); continue; }
            if(String.isBlank(c.P11_CreateKey__c) || !Pattern.matches('[A-Za-z0-9_-]{8,80}',c.P11_CreateKey__c)) { c.addError('Clave de creación requerida: 8–80 caracteres alfanuméricos, guion o guion bajo.'); continue; }
            c.P11_CreateKey__c=UserInfo.getUserId()+':'+c.P11_CreateKey__c; c.P11_IntakeHash__c=intakeHash(c.Subject,c.Description,c.P11_Category__c,c.Priority,c.AccountId,c.ContactId);
            String queueName=new Map<String,String>{'Acceso'=>'P11_Acceso','Tecnica'=>'P11_Tecnica','Consulta'=>'P11_Consulta'}.get(c.P11_Category__c); c.OwnerId=queues.get(queueName==null?'P11_General':queueName).Id;
            c.Status='New'; c.P11_Version__c=1; c.BusinessHoursId=bh.Id; c.P11_StartOriginal__c=nowValue; c.P11_StartEffective__c=start; c.P11_ResponseDue__c=responseDates.get(c.Priority); c.P11_ResolutionDue__c=resolutionDates.get(c.Priority); c.P11_PolicySnapshot__c=JSON.serialize(policies.get(c.Priority)); c.P11_CalendarSnapshot__c=JSON.serialize(new Map<String,Object>{'published'=>policies.get(c.Priority).CalendarSnapshot__c,'observed'=>liveCalendar});
        }
    }
    @TestVisible private static Map<String,Object> validateHours(BusinessHours bh,String published) {
        require(String.isNotBlank(published),'Falta la instantánea del calendario.');
        Map<String,Object> data=(Map<String,Object>)JSON.deserializeUntyped(published);
        require((String)data.get('version')==bh.Name && (String)data.get('timeZone')==bh.TimeZoneSidKey,'La instantánea de calendario no corresponde al recurso nativo.');
        require((String)data.get('precision')=='minute-floor' && (String)data.get('boundary')=='effective <= due','La precisión y frontera publicadas no son compatibles.');
        Time begin=parseMinuteTime((String)data.get('start')),finish=parseMinuteTime((String)data.get('end'));
        require(begin<finish,'Jornada publicada no válida.');
        require(data.get('weekdays')!=null && data.get('holidays')!=null,'Faltan días o festivos publicados.');
        Set<Integer> days=new Set<Integer>(); for(Object value:(List<Object>)data.get('weekdays')) { Decimal numericDay=Decimal.valueOf(String.valueOf(value));Integer day=numericDay.intValue();require(numericDay==day&&day>=0&&day<=6&&!days.contains(day),'Días publicados no válidos.');days.add(day); }
        require(!days.isEmpty(),'La jornada no contiene días abiertos.');
        List<String> names=new List<String>{'Sunday','Monday','Tuesday','Wednesday','Thursday','Friday','Saturday'};
        for(Integer i=0;i<names.size();i++) { Time actualBegin=(Time)bh.get(names[i]+'StartTime'),actualFinish=(Time)bh.get(names[i]+'EndTime');if(days.contains(i)) require(actualBegin==begin&&actualFinish==finish,'Jornada distinta del calendario publicado: '+names[i]);else require(actualBegin==null&&actualFinish==null,'Día cerrado con jornada: '+names[i]); }
        return data;
    }
    private static Time parseMinuteTime(String text) {
        require(text!=null && Pattern.matches('(?:[01][0-9]|2[0-3]):[0-5][0-9]',text),'Hora publicada no válida.');
        List<String> parts=text.split(':');return Time.newInstance(Integer.valueOf(parts[0]),Integer.valueOf(parts[1]),0,0);
    }
    @TestVisible private static Datetime holidayProbe(Date day,String zone,String start,String finish) {
        Time begin=parseMinuteTime(start),endValue=parseMinuteTime(finish);
        Integer midpoint=(begin.hour()*60+begin.minute()+endValue.hour()*60+endValue.minute())/2;
        Datetime localValue=Datetime.newInstanceGmt(day,Time.newInstance(midpoint/60,Math.mod(midpoint,60),0,0));
        TimeZone tz=TimeZone.getTimeZone(zone);Datetime result=localValue.addSeconds(-tz.getOffset(localValue)/1000);
        return localValue.addSeconds(-tz.getOffset(result)/1000);
    }
    public static void created() {
        require(Trigger.isExecuting && Trigger.isAfter && Trigger.isInsert && Trigger.new[0].getSObjectType()==Case.SObjectType,'La evidencia de creación exige el contexto de inserción Case.');
        List<Case> rows=(List<Case>)Trigger.new;
        List<P11_Evidence__c> facts=new List<P11_Evidence__c>(); for(Case c:rows) { P11_Evidence__c f=makeFact(c.Id,'CREATE',c.P11_CreateKey__c,c.P11_IntakeHash__c,null,c.P11_StartOriginal__c,c.P11_StartEffective__c,1,null,c.OwnerId); evidence.put(f.OperationKey__c,f.clone(false,true,false,false)); facts.add(f); }
        try { insert facts; } finally { for(P11_Evidence__c f:facts) evidence.remove(f.OperationKey__c); }
    }
    public static void guardChanges(List<Case> rows,Map<Id,Case> oldRows) {
        for(Case c:rows) { Case expected=proposed.get(c.Id); if(expected==null) { c.addError('Utilice las acciones P11 con versión observada. No se admite modificación directa.'); continue; } for(String name:GUARDED) if(c.get(name)!=expected.get(name)) { c.addError('Modificación ajena a la operación autorizada: '+name); break; } }
    }
    public static void guardEvidence(List<P11_Evidence__c> rows) {
        for(P11_Evidence__c f:rows) { P11_Evidence__c expected=evidence.get(f.OperationKey__c); if(expected==null) { f.addError('La evidencia solo se crea mediante una operación autorizada.'); continue; } for(String name:new List<String>{'Case__c','OperationKey__c','PayloadHash__c','Kind__c','Content__c','Actor__c','OriginalAt__c','EffectiveAt__c','VersionAfter__c','PreviousOwner__c','NewOwner__c'}) if(f.get(name)!=expected.get(name)) { f.addError('Contenido de evidencia no autorizado.'); break; } }
    }
    private static void append(Id caseId,String kind,String key,String hash,String content,Datetime original,Datetime effective,Decimal version,Id previousOwner,Id newOwner) { P11_Evidence__c f=makeFact(caseId,kind,key,hash,content,original,effective,version,previousOwner,newOwner); evidence.put(key,f.clone(false,true,false,false)); try { insert f; } finally { evidence.remove(key); } }
    private static P11_Evidence__c makeFact(Id caseId,String kind,String key,String hash,String content,Datetime original,Datetime effective,Decimal version,Id previousOwner,Id newOwner) { return new P11_Evidence__c(Case__c=caseId,Kind__c=kind,OperationKey__c=key,PayloadHash__c=hash,Content__c=content,Actor__c=UserInfo.getUserId(),OriginalAt__c=original,EffectiveAt__c=effective,VersionAfter__c=version,PreviousOwner__c=previousOwner,NewOwner__c=newOwner); }
    private static void authorizeRead(Case row) { require(supervisor() || row.OwnerId==UserInfo.getUserId() || (row.OwnerId.getSObjectType()==Group.SObjectType && member(row.OwnerId,UserInfo.getUserId())),'Caso fuera del ámbito operativo autorizado.'); }
    private static Boolean member(Id groupId,Id userId) { return [SELECT COUNT() FROM Group WHERE Id=:groupId AND Type='Queue' AND DeveloperName IN :QUEUES]==1 && [SELECT COUNT() FROM GroupMember WHERE GroupId=:groupId AND UserOrGroupId=:userId]==1; }
    private static void authorizeOwner(Id ownerId) {
        if(ownerId.getSObjectType()==Group.SObjectType) require([SELECT COUNT() FROM Group WHERE Id=:ownerId AND Type='Queue' AND DeveloperName IN :QUEUES]==1,'Cola no autorizada.');
        else { require(ownerId.getSObjectType()==User.SObjectType && [SELECT COUNT() FROM User WHERE Id=:ownerId AND IsActive=true]==1,'Agente no disponible.'); require([SELECT COUNT() FROM PermissionSetAssignment WHERE AssigneeId=:ownerId AND PermissionSet.Name IN ('P11_Agent','P11_Supervisor')]>0,'Destinatario sin permiso operativo P11.'); Set<Id> ids=new Set<Id>(); for(Group g:[SELECT Id FROM Group WHERE Type='Queue' AND DeveloperName IN :QUEUES]) ids.add(g.Id); require([SELECT COUNT() FROM GroupMember WHERE GroupId IN :ids AND UserOrGroupId=:ownerId]>0,'Destinatario sin cola P11 autorizada.'); }
    }
    private static void operational() { require(FeatureManagement.checkPermission('P11_Agent') || supervisor(),'Se requiere permiso operativo P11.'); }
    private static Boolean supervisor() { return FeatureManagement.checkPermission('P11_Supervisor'); }
    private static void checkKey(String key) { require(key!=null && Pattern.matches('[A-Za-z0-9_-]{8,80}',key),'Clave de operación requerida: 8–80 caracteres alfanuméricos, guion o guion bajo.'); }
    @TestVisible private static Datetime minute(Datetime instant) { return Datetime.newInstance((instant.getTime()/60000L)*60000L); }
    private static String digest(Object value) { return EncodingUtil.convertToHex(Crypto.generateDigest('SHA-256',Blob.valueOf(JSON.serialize(value)))); }
    private static String intakeHash(String subject,String description,String category,String priority,Id accountId,Id contactId) { return digest(new List<Object>{subject,description,category,priority,accountId,contactId}); }
    private static String commandHash(Command cmd) { return digest(new List<Object>{cmd.operation,cmd.caseId,cmd.expectedVersion,cmd.content,cmd.newOwnerId}); }
    private static Result resultFor(Case c,String message) { Result r=new Result(); r.caseId=c.Id; r.version=c.P11_Version__c; r.responseDue=c.P11_ResponseDue__c; r.resolutionDue=c.P11_ResolutionDue__c; r.policy=c.P11_PolicySnapshot__c; r.calendar=c.P11_CalendarSnapshot__c; r.message=message;
        List<String> lines=new List<String>();
        for(String name:new List<String>{'Kind__c','OriginalAt__c','Actor__c','Content__c','VersionAfter__c'}) require(Schema.sObjectType.P11_Evidence__c.fields.getMap().get(name).getDescribe().isAccessible(),'Falta acceso a campos de evidencia.');
        for(P11_Evidence__c f:[SELECT Kind__c,OriginalAt__c,Actor__c,Content__c,VersionAfter__c FROM P11_Evidence__c WHERE Case__c=:c.Id ORDER BY CreatedDate,Id]) lines.add((f.Kind__c+' | '+f.OriginalAt__c+' | actor '+f.Actor__c+' | v'+f.VersionAfter__c+' | '+(f.Content__c==null?'':f.Content__c)).escapeHtml4());
        r.history=String.join(lines,'; '); return r; }
    private static void require(Boolean condition,String message) { if(!condition) throw new P11Exception(message); }
}
