public with sharing class P11CaseService {
    public class P11Exception extends Exception {}
    public interface Clock { Datetime nowValue(); }
    private class ServerClock implements Clock { public Datetime nowValue() { return System.now(); } }
    @TestVisible private static Clock clock = new ServerClock();
    @TestVisible private static Boolean rejectEvidenceForTest=false;
    @TestVisible private static String lastDmlDiagnostic;
    // These maps authorize exact rows only within the current transaction.
    private static Map<Id,Case> proposed = new Map<Id,Case>();
    private static Map<String,P11_Evidence__c> evidence = new Map<String,P11_Evidence__c>();
    private static final Set<String> P11_QUEUE_NAMES = new Set<String>{'P11_Acceso','P11_Tecnica','P11_Consulta','P11_General'};
    private static final List<String> GUARDED = new List<String>{'RecordTypeId','OwnerId','Status','Priority','Subject','Description','AccountId','ContactId','EntitlementId','BusinessHoursId','SlaStartDate','SlaExitDate','IsStopped','StopStartDate','P11_Category__c','P11_Version__c','P11_CreateKey__c','P11_IntakeHash__c','P11_PolicySnapshot__c','P11_CalendarSnapshot__c','P11_StartOriginal__c','P11_StartEffective__c','P11_ResponseDue__c','P11_ResolutionDue__c','P11_RespondedAt__c','P11_ResponseEffective__c','P11_ResponseActor__c','P11_ResponseOnTime__c','P11_ActiveCycle__c'};
    @TestVisible private static final String CASE_COLUMNS='Id,RecordTypeId,OwnerId,Status,IsClosed,Priority,Subject,Description,AccountId,ContactId,EntitlementId,BusinessHoursId,SlaStartDate,SlaExitDate,IsStopped,StopStartDate,P11_Category__c,P11_Version__c,P11_CreateKey__c,P11_IntakeHash__c,P11_PolicySnapshot__c,P11_CalendarSnapshot__c,P11_StartOriginal__c,P11_StartEffective__c,P11_ResponseDue__c,P11_ResolutionDue__c,P11_RespondedAt__c,P11_ResponseEffective__c,P11_ResponseActor__c,P11_ResponseOnTime__c,P11_ActiveCycle__c';
    private static Map<String,P11_ResolutionCycle__c> stagedCycles=new Map<String,P11_ResolutionCycle__c>();
    @TestVisible private static final String CYCLE_COLUMNS='Id,Case__c,Key__c,Sequence__c,State__c,Version__c,PolicySnapshot__c,CalendarSnapshot__c,BusinessHoursId__c,BudgetMs__c,ConsumedMs__c,PausedMs__c,StartedOriginal__c,StartedEffective__c,ActiveFrom__c,InitialDue__c,Due__c,PauseOriginal__c,PauseEffective__c,PauseReason__c,PauseExplanation__c,ResolvedOriginal__c,ResolvedEffective__c,ResolvedActor__c,Resolution__c,OnTime__c,Breached__c';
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
        @InvocableVariable public String pauseReason;
        @InvocableVariable public String newPriority;
    }
    public class FlowCommand {
        @InvocableVariable(required=true) public String operation;
        @InvocableVariable public String caseId;
        @InvocableVariable public Decimal expectedVersion;
        @InvocableVariable public String requestKey;
        @InvocableVariable public String subject;
        @InvocableVariable public String description;
        @InvocableVariable public String category;
        @InvocableVariable public String priority;
        @InvocableVariable public String accountId;
        @InvocableVariable public String contactId;
        @InvocableVariable public String content;
        @InvocableVariable public String newOwnerId;
        @InvocableVariable public String pauseReason;
        @InvocableVariable public String newPriority;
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
        @InvocableVariable public String cycleSummary;
        @InvocableVariable public String cycleHistory;
        @InvocableVariable public String currentPriority;
        @InvocableVariable public Datetime currentResolutionDue;
    }
    @InvocableMethod(label='Gestionar caso' description='Operaciones autorizadas; primera respuesta simulada sin envío.')
    public static List<Result> invoke(List<FlowCommand> commands) {
        require(commands != null && commands.size()==1,'Use una operación interactiva por transacción. Para lotes de creación use la API Case.');
        // Flow screen text boxes emit empty strings for optional references; the API keeps its typed contract.
        require(commands[0]!=null,'Operación obligatoria.');
        Map<String,Object> input=(Map<String,Object>)JSON.deserializeUntyped(JSON.serialize(commands[0]));
        for(String name:new List<String>{'caseId','accountId','contactId','newOwnerId'})if(String.isBlank((String)input.get(name)))input.put(name,null);
        Command normalized;
        try { normalized=(Command)JSON.deserializeStrict(JSON.serialize(input),Command.class); }
        catch(Exception ex) { throw new P11Exception('Referencia de registro no válida.'); }
        Result result=execute(normalized);
        Map<String,Object> policy=(Map<String,Object>)JSON.deserializeUntyped(result.policy);
        Map<String,Object> storedCalendar=(Map<String,Object>)JSON.deserializeUntyped(result.calendar);
        Map<String,Object> calendar=(Map<String,Object>)JSON.deserializeUntyped((String)storedCalendar.get('published'));
        result.policy=('Versión '+policy.get('Version__c')+' / '+policy.get('Priority__c')+' · Primera respuesta '+policy.get('ResponseMinutes__c')+' min laborables · Resolución '+policy.get('ResolutionMinutes__c')+' min laborables').escapeHtml4();
        List<String> holidays=new List<String>();for(Object item:(List<Object>)calendar.get('holidays'))holidays.add((String)((Map<String,Object>)item).get('date'));
        result.calendar=(calendar.get('version')+' · '+calendar.get('timeZone')+' · Jornada '+calendar.get('start')+'–'+calendar.get('end')+' · Festivos '+String.join(holidays,', ')+' · Precisión de minuto y frontera inclusiva').escapeHtml4();
        List<String> events=new List<String>();Id caseId=result.caseId;
        for(P11_Evidence__c fact:[SELECT Kind__c,OriginalAt__c,EffectiveAt__c,Actor__c,Content__c,VersionAfter__c FROM P11_Evidence__c WHERE Case__c=:caseId ORDER BY CreatedDate,Id])events.add((fact.Kind__c+' · '+fact.OriginalAt__c+' UTC · actor '+fact.Actor__c+' · fecha efectiva '+fact.EffectiveAt__c+' UTC · versión '+fact.VersionAfter__c+' · '+(fact.Content__c==null?'':fact.Content__c)).escapeHtml4());
        result.history=String.join(events,'<br/>');
        return new List<Result>{result};
    }
    public static Result execute(Command cmd) {
        lastDmlDiagnostic=null;
        require(cmd!=null && String.isNotBlank(cmd.operation),'Operación obligatoria.');if(String.isEmpty(cmd.content))cmd.content=null;require(cmd.content==null||cmd.content.length()<=32768,'Contenido demasiado extenso.');operational();
        Savepoint sp=Database.setSavepoint();
        try {
            Case row;
            if(cmd.operation=='CREATE') {
                require(String.isNotBlank(cmd.subject)&&String.isNotBlank(cmd.description)&&String.isNotBlank(cmd.category)&&String.isNotBlank(cmd.priority),'Asunto, descripción, categoría y prioridad son obligatorios.');
                checkKey(cmd.requestKey);String key=UserInfo.getUserId()+':'+cmd.requestKey;
                List<Case> existing=[SELECT Id,P11_IntakeHash__c FROM Case WHERE P11_CreateKey__c=:key LIMIT 1];
                String hash=intakeHash(cmd.subject,cmd.description,cmd.category,cmd.priority,cmd.accountId,cmd.contactId);
                if(!existing.isEmpty()) { require(existing[0].P11_IntakeHash__c==hash,'La clave ya corresponde a otra creación.');row=load(existing[0].Id,false);authorizeRead(row); }
                else { Schema.RecordTypeInfo operationalType=Schema.sObjectType.Case.getRecordTypeInfosByDeveloperName().get('P11_Operational');require(operationalType!=null&&operationalType.isAvailable(),'Tipo operativo no disponible.');Id standardType=operationalType.getRecordTypeId();row=new Case(RecordTypeId=standardType,Subject=cmd.subject,Description=cmd.description,P11_Category__c=cmd.category,Priority=cmd.priority,AccountId=cmd.accountId,ContactId=cmd.contactId,P11_CreateKey__c=cmd.requestKey,Origin='Web',Status='New');insert row;row=load(row.Id,false); }
            } else {
                require(cmd.caseId!=null,'Indique un caso.');row=load(cmd.caseId,cmd.operation!='READ');authorizeRead(row);
                if(cmd.operation!='READ') {
                    checkKey(cmd.requestKey);String key=UserInfo.getUserId()+':'+cmd.requestKey,hash=commandHash(cmd);
                    P11_ResolutionCycle__c cycle=loadCycle(row.P11_ActiveCycle__c,true);
                    require(cycle.Case__c==row.Id,'El ciclo no pertenece al caso.');
                    List<P11_Evidence__c> receipts=[SELECT Id,Case__c,PayloadHash__c FROM P11_Evidence__c WHERE OperationKey__c=:key LIMIT 1];
                    if(!receipts.isEmpty()) { require(receipts[0].Case__c==row.Id&&receipts[0].PayloadHash__c==hash,'La clave ya corresponde a otra operación.');return resultFor(row,'Operación ya registrada; no se ha repetido.'); }
                    require(cmd.expectedVersion!=null&&cmd.expectedVersion==row.P11_Version__c,'Conflicto: el caso ha cambiado. Actualice la pantalla y vuelva a intentarlo.');
                    require(Schema.sObjectType.Case.isUpdateable(),'Falta permiso de modificación sobre Case.');
                    require((cycle.State__c=='Resolved')==row.IsClosed,'El estado del caso y del ciclo no es coherente.');
                    require(!row.IsClosed||new Set<String>{'REOPEN','CHANGE_PRIORITY','REASSIGN'}.contains(cmd.operation),'El caso está cerrado.');
                    Case next=row.clone(true,true,false,false);P11_ResolutionCycle__c beforeCycle=cycle.clone(true,true,false,false);
                    Id previousOwner=row.OwnerId;Datetime original=clock.nowValue(),effective=minute(original);
                    if(cycle.State__c=='Active'&&effective>cycle.Due__c)cycle.Breached__c=true;
                    if(cmd.operation=='TAKE') { require(row.OwnerId.getSObjectType()==Group.SObjectType&&member(row.OwnerId,UserInfo.getUserId()),'Solo un miembro directo autorizado de la cola puede tomar el caso.');next.OwnerId=UserInfo.getUserId(); }
                    else if(cmd.operation=='RESPOND') {
                        mayAttend(row);require(row.P11_RespondedAt__c==null,'La primera respuesta ya está registrada.');contentRequired(cmd.content);
                        next.P11_RespondedAt__c=original;next.P11_ResponseEffective__c=effective;next.P11_ResponseActor__c=UserInfo.getUserId();next.P11_ResponseOnTime__c=effective<=row.P11_ResponseDue__c;
                    } else if(cmd.operation=='REASSIGN') { require(supervisor(),'La reasignación exige permiso de responsable.');contentRequired(cmd.content);require(cmd.newOwnerId!=null&&cmd.newOwnerId!=row.OwnerId,'Seleccione otro destinatario autorizado.');authorizeOwner(cmd.newOwnerId);next.OwnerId=cmd.newOwnerId; }
                    else if(cmd.operation=='CHANGE_PRIORITY') { require(supervisor(),'Cambiar prioridad exige permiso de responsable.');contentRequired(cmd.content);require(new Set<String>{'High','Medium','Low'}.contains(cmd.newPriority)&&cmd.newPriority!=row.Priority,'Seleccione otra prioridad válida.');require(Schema.sObjectType.Case.fields.Priority.isUpdateable(),'Falta permiso sobre la prioridad.');next.Priority=cmd.newPriority; }
                    else if(cmd.operation=='REOPEN') {
                        require(supervisor(),'Reabrir exige permiso de responsable.');contentRequired(cmd.content);require(row.IsClosed&&cycle.State__c=='Resolved','Solo se puede reabrir un caso resuelto.');
                        cycle=newCycle(row,cycle.Sequence__c+1,original,effective);cycle.Version__c=row.P11_Version__c+1;saveCycle(cycle);next.P11_ActiveCycle__c=cycle.Id;next.Status=statusValue(false);
                    } else if(new Set<String>{'PAUSE','RESUME','RESOLVE'}.contains(cmd.operation)) {
                        mayAttend(row);require(row.P11_RespondedAt__c!=null,'Se requiere primera respuesta previa.');
                        if(cmd.operation=='PAUSE') {
                            contentRequired(cmd.content);require(new Set<String>{'PendingCustomer','InternalDependency'}.contains(cmd.pauseReason),'Seleccione información pendiente del cliente o dependencia interna.');
                            require(cycle.State__c=='Active','Ya existe una pausa o el ciclo no está activo.');require(!cycle.Breached__c&&effective<=cycle.Due__c,'No se puede pausar un compromiso incumplido.');
                            cycle.ConsumedMs__c=consumed(cycle,effective);require(cycle.ConsumedMs__c<=cycle.BudgetMs__c,'No se puede pausar un compromiso incumplido.');
                            cycle.State__c='Paused';cycle.PauseOriginal__c=original;cycle.PauseEffective__c=effective;cycle.PauseReason__c=cmd.pauseReason;cycle.PauseExplanation__c=cmd.content;cycle.ActiveFrom__c=null;
                        } else if(cmd.operation=='RESUME') { require(cycle.State__c=='Paused','No existe una pausa activa.');resume(cycle,effective); }
                        else {
                            contentRequired(cmd.content);require(cycle.State__c=='Active'||cycle.State__c=='Paused','El ciclo ya está resuelto.');
                            if(cycle.State__c=='Paused')resume(cycle,effective);
                            cycle.ConsumedMs__c=consumed(cycle,effective);cycle.Breached__c=cycle.Breached__c||effective>cycle.Due__c||cycle.ConsumedMs__c>cycle.BudgetMs__c;
                            cycle.OnTime__c=!cycle.Breached__c&&effective<=cycle.Due__c;cycle.State__c='Resolved';cycle.ResolvedOriginal__c=original;cycle.ResolvedEffective__c=effective;cycle.ResolvedActor__c=UserInfo.getUserId();cycle.Resolution__c=cmd.content;cycle.ActiveFrom__c=null;next.Status=statusValue(true);
                        }
                    } else throw new P11Exception('Operación no admitida.');
                    next.P11_Version__c=row.P11_Version__c+1;
                    if(cmd.operation!='REOPEN'&&beforeCycle.State__c!='Resolved') { cycle.Version__c=next.P11_Version__c;saveCycle(cycle); }
                    proposed.put(row.Id,next.clone(true,true,false,false));try { update next; } finally { proposed.remove(row.Id); }
                    append(next.Id,cmd.operation,key,hash,cmd.content,original,effective,next.P11_Version__c,previousOwner,next.OwnerId,cycle.Id,transition(beforeCycle,cycle,row.Priority,next.Priority));
                    row=load(next.Id,false);
                }
            }
            return resultFor(row,cmd.operation=='RESPOND'?'Primera respuesta simulada registrada. No se envían mensajes.':'Operación completada.');
        } catch(Exception ex) {
            Database.rollback(sp);proposed.clear();evidence.clear();stagedCycles.clear();
            if(ex instanceof QueryException)throw new P11Exception('Caso o ciclo no disponible o bloqueado. Actualice y compruebe su acceso.');
            if(ex instanceof DmlException){DmlException d=(DmlException)ex;lastDmlDiagnostic=d.getDmlStatusCode(0)+': '+d.getDmlMessage(0);throw new P11Exception('No se pudo completar la operación. Compruebe los datos y actualice; si otra operación está en curso, reintente con la misma clave.');}
            throw ex;
        }
    }
    private static Case load(Id caseId,Boolean locked) {
        require(Schema.sObjectType.Case.isAccessible() && Schema.sObjectType.P11_Evidence__c.isAccessible(),'Falta acceso de lectura.');
        String columns=CASE_COLUMNS;
        Map<String,Schema.SObjectField> fields=Schema.sObjectType.Case.fields.getMap(); for(String name:columns.split(',')) require(fields.get(name).getDescribe().isAccessible(),'Falta lectura del campo Case.'+name);
        List<Case> rows=Database.query('SELECT '+columns+' FROM Case WHERE Id = :caseId'+(locked?' FOR UPDATE':'')); require(rows.size()==1 && rows[0].P11_Version__c!=null,'Caso no disponible.'); return rows[0];
    }
    private static String policyVersionFor(Id recordTypeId) {
        P11_Settings__mdt selected=P11_Settings__mdt.getInstance('Active');
        if(recordTypeId!=null){Schema.RecordTypeInfo info=Schema.sObjectType.Case.getRecordTypeInfosById().get(recordTypeId);require(info!=null,'Tipo de caso no disponible.');if(!info.isMaster()){P11_Settings__mdt scoped=P11_Settings__mdt.getInstance(info.getDeveloperName());if(scoped!=null)selected=scoped;}}
        require(selected!=null&&String.isNotBlank(selected.PolicyVersion__c),'Falta selección de política publicada.');return selected.PolicyVersion__c;
    }
    public static void initialize(List<Case> rows) {
        operational();Map<String,List<Case>> groups=new Map<String,List<Case>>();
        for(Case row:rows){if(row.RecordTypeId!=null){Schema.RecordTypeInfo info=Schema.sObjectType.Case.getRecordTypeInfosById().get(row.RecordTypeId);require(info!=null&&(info.isMaster()||info.isAvailable()),'Tipo de caso no autorizado para crear.');}String version=policyVersionFor(row.RecordTypeId);if(!groups.containsKey(version))groups.put(version,new List<Case>());groups.get(version).add(row);}
        for(String version:groups.keySet())initializeVersion(groups.get(version),version);
    }
    private static void initializeVersion(List<Case> rows,String policyVersion) {
        operational(); require(Schema.sObjectType.Case.isCreateable(),'Falta permiso de creación sobre Case.');
        for(String name:new List<String>{'Subject','Description','Priority','AccountId','ContactId','P11_Category__c','P11_CreateKey__c'}) require(Schema.sObjectType.Case.fields.getMap().get(name).getDescribe().isCreateable(),'Falta permiso de creación de un campo requerido.');
        Map<String,Group> queues=new Map<String,Group>(); for(Group g:[SELECT Id,DeveloperName FROM Group WHERE Type='Queue' AND DeveloperName IN :P11_QUEUE_NAMES]) queues.put(g.DeveloperName,g); require(queues.size()==4,'Faltan las cuatro colas de atención.');
        Map<String,P11_Policy__mdt> policies=new Map<String,P11_Policy__mdt>(); for(P11_Policy__mdt p:[SELECT DeveloperName,Priority__c,Version__c,ResponseMinutes__c,ResolutionMinutes__c,CalendarName__c,CalendarSnapshot__c FROM P11_Policy__mdt WHERE Version__c=:policyVersion]) policies.put(p.Priority__c,p); require(policies.size()==3,'Falta una política publicada completa.');
        Set<String> calendarNames=new Set<String>(); String publishedCalendar;
        for(P11_Policy__mdt policy:policies.values()) { calendarNames.add(policy.CalendarName__c); if(publishedCalendar==null) publishedCalendar=policy.CalendarSnapshot__c; require(publishedCalendar==policy.CalendarSnapshot__c,'Las prioridades deben usar el mismo calendario publicado.'); }
        require(calendarNames.size()==1,'El calendario publicado no es único.');
        List<BusinessHours> hours=[SELECT Id,Name,TimeZoneSidKey,MondayStartTime,MondayEndTime,TuesdayStartTime,TuesdayEndTime,WednesdayStartTime,WednesdayEndTime,ThursdayStartTime,ThursdayEndTime,FridayStartTime,FridayEndTime,SaturdayStartTime,SaturdayEndTime,SundayStartTime,SundayEndTime FROM BusinessHours WHERE Name IN :calendarNames AND IsActive=true]; require(hours.size()==1,'No hay un único calendario publicado activo.'); BusinessHours bh=hours[0];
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
            c.P11_CreateKey__c=UserInfo.getUserId()+':'+c.P11_CreateKey__c; c.P11_IntakeHash__c=intakeHash(c.Subject,c.Description,c.P11_Category__c,c.Priority,c.AccountId,c.ContactId,c.RecordTypeId);
            String queueName=new Map<String,String>{'Acceso'=>'P11_Acceso','Tecnica'=>'P11_Tecnica','Consulta'=>'P11_Consulta'}.get(c.P11_Category__c); c.OwnerId=queues.get(queueName==null?'P11_General':queueName).Id;
            c.Status='New'; c.P11_Version__c=1; c.BusinessHoursId=bh.Id; c.P11_StartOriginal__c=nowValue; c.P11_StartEffective__c=start; c.P11_ResponseDue__c=responseDates.get(c.Priority); c.P11_ResolutionDue__c=resolutionDates.get(c.Priority); c.P11_PolicySnapshot__c=JSON.serialize(policies.get(c.Priority)); c.P11_CalendarSnapshot__c=JSON.serialize(new Map<String,Object>{'published'=>policies.get(c.Priority).CalendarSnapshot__c,'observed'=>liveCalendar});
        }
    }
    @TestVisible private static Map<String,Object> validateHours(BusinessHours bh,String published) {
        require(String.isNotBlank(published),'Falta la instantánea del calendario.');
        Map<String,Object> data=(Map<String,Object>)JSON.deserializeUntyped(published);
        require((String)data.get('version')==bh.Name && (String)data.get('timeZone')==bh.TimeZoneSidKey,'La instantánea de calendario no corresponde al recurso nativo.');
        require((String)data.get('precision')=='minute-floor' && (String)data.get('boundary')=='effective <= due','La precisión y frontera publicadas no son compatibles.');
        Time startTimeValue=parseMinuteTime((String)data.get('start')),finish=parseMinuteTime((String)data.get('end'));
        require(startTimeValue<finish,'Jornada publicada no válida.');
        require(data.get('weekdays')!=null && data.get('holidays')!=null,'Faltan días o festivos publicados.');
        Set<Integer> days=new Set<Integer>(); for(Object value:(List<Object>)data.get('weekdays')) { Decimal numericDay=Decimal.valueOf(String.valueOf(value));Integer day=numericDay.intValue();require(numericDay==day&&day>=0&&day<=6&&!days.contains(day),'Días publicados no válidos.');days.add(day); }
        require(!days.isEmpty(),'La jornada no contiene días abiertos.');
        List<String> names=new List<String>{'Sunday','Monday','Tuesday','Wednesday','Thursday','Friday','Saturday'};
        for(Integer i=0;i<names.size();i++) { Time actualBegin=(Time)bh.get(names[i]+'StartTime'),actualFinish=(Time)bh.get(names[i]+'EndTime');if(days.contains(i)) require(actualBegin==startTimeValue&&actualFinish==finish,'Jornada distinta del calendario publicado: '+names[i]);else require(actualBegin==null&&actualFinish==null,'Día cerrado con jornada: '+names[i]); }
        return data;
    }
    private static Time parseMinuteTime(String text) {
        require(text!=null && Pattern.matches('(?:[01][0-9]|2[0-3]):[0-5][0-9]',text),'Hora publicada no válida.');
        List<String> parts=text.split(':');return Time.newInstance(Integer.valueOf(parts[0]),Integer.valueOf(parts[1]),0,0);
    }
    @TestVisible private static Datetime holidayProbe(Date day,String zone,String start,String finish) {
        Time startTimeValue=parseMinuteTime(start),endValue=parseMinuteTime(finish);
        Integer midpoint=(startTimeValue.hour()*60+startTimeValue.minute()+endValue.hour()*60+endValue.minute())/2;
        Datetime localValue=Datetime.newInstanceGmt(day,Time.newInstance(midpoint/60,Math.mod(midpoint,60),0,0));
        TimeZone tz=TimeZone.getTimeZone(zone);Datetime result=localValue.addSeconds(-tz.getOffset(localValue)/1000);
        return localValue.addSeconds(-tz.getOffset(result)/1000);
    }
    public static void created() {
        require(Trigger.isExecuting&&Trigger.isAfter&&Trigger.isInsert&&Trigger.new[0].getSObjectType()==Case.SObjectType,'La evidencia de creación exige el contexto de inserción Case.');
        List<Case> rows=(List<Case>)Trigger.new;List<P11_ResolutionCycle__c> cycles=new List<P11_ResolutionCycle__c>();
        for(Case row:rows) { P11_ResolutionCycle__c cycle=initialCycle(row);cycles.add(cycle);stagedCycles.put(cycle.Key__c,cycle.clone(false,true,false,false)); }
        try { insert cycles; } finally { stagedCycles.clear(); }
        List<Case> links=new List<Case>();List<P11_Evidence__c> facts=new List<P11_Evidence__c>();
        for(Integer i=0;i<rows.size();i++) {
            Case row=rows[i];Case expected=row.clone(true,true,false,false);expected.P11_ActiveCycle__c=cycles[i].Id;proposed.put(row.Id,expected);links.add(new Case(Id=row.Id,P11_ActiveCycle__c=cycles[i].Id));
            P11_Evidence__c fact=makeFact(row.Id,'CREATE',row.P11_CreateKey__c,row.P11_IntakeHash__c,null,row.P11_StartOriginal__c,row.P11_StartEffective__c,1,null,row.OwnerId,cycles[i].Id,null);evidence.put(fact.OperationKey__c,fact.clone(false,true,false,false));facts.add(fact);
        }
        try { update links;insert facts; } finally { for(Case row:rows)proposed.remove(row.Id);for(P11_Evidence__c fact:facts)evidence.remove(fact.OperationKey__c); }
    }
    public static void guardChanges(List<Case> rows,Map<Id,Case> oldRows) {
        for(Case c:rows) { Case expected=proposed.get(c.Id); if(expected==null) { c.addError('Utilice las acciones con versión observada. No se admite modificación directa.'); continue; } for(String name:GUARDED) if(c.get(name)!=expected.get(name)) { c.addError('Modificación ajena a la operación autorizada: '+name); break; } }
    }
    public static void guardEvidence(List<P11_Evidence__c> rows) {
        for(P11_Evidence__c f:rows) { P11_Evidence__c expected=evidence.get(f.OperationKey__c); if(expected==null) { f.addError('La evidencia solo se crea mediante una operación autorizada.'); continue; } for(String name:new List<String>{'Case__c','OperationKey__c','PayloadHash__c','Kind__c','Content__c','Actor__c','OriginalAt__c','EffectiveAt__c','VersionAfter__c','PreviousOwner__c','NewOwner__c','Cycle__c','Data__c'}) if(f.get(name)!=expected.get(name)) { f.addError('Contenido de evidencia no autorizado.'); break; } }
    }
    private static void append(Id caseId,String kind,String key,String hash,String content,Datetime original,Datetime effective,Decimal version,Id previousOwner,Id newOwner,Id cycleId,String data) { if(Test.isRunningTest()&&rejectEvidenceForTest)throw new P11Exception('Fallo de evidencia simulado en prueba.');P11_Evidence__c f=makeFact(caseId,kind,key,hash,content,original,effective,version,previousOwner,newOwner,cycleId,data); evidence.put(key,f.clone(false,true,false,false)); try { insert f; } finally { evidence.remove(key); } }
    private static P11_Evidence__c makeFact(Id caseId,String kind,String key,String hash,String content,Datetime original,Datetime effective,Decimal version,Id previousOwner,Id newOwner,Id cycleId,String data) { return new P11_Evidence__c(Case__c=caseId,Kind__c=kind,OperationKey__c=key,PayloadHash__c=hash,Content__c=content,Actor__c=UserInfo.getUserId(),OriginalAt__c=original,EffectiveAt__c=effective,VersionAfter__c=version,PreviousOwner__c=previousOwner,NewOwner__c=newOwner,Cycle__c=cycleId,Data__c=data); }
    private static void authorizeRead(Case row) { require(supervisor() || row.OwnerId==UserInfo.getUserId() || (row.OwnerId.getSObjectType()==Group.SObjectType && member(row.OwnerId,UserInfo.getUserId())),'Caso fuera del ámbito operativo autorizado.'); }
    private static Boolean member(Id groupId,Id userId) { return [SELECT COUNT() FROM Group WHERE Id=:groupId AND Type='Queue' AND DeveloperName IN :P11_QUEUE_NAMES]==1 && [SELECT COUNT() FROM GroupMember WHERE GroupId=:groupId AND UserOrGroupId=:userId]==1; }
    private static void authorizeOwner(Id ownerId) {
        if(ownerId.getSObjectType()==Group.SObjectType) require([SELECT COUNT() FROM Group WHERE Id=:ownerId AND Type='Queue' AND DeveloperName IN :P11_QUEUE_NAMES]==1,'Cola no autorizada.');
        else { require(ownerId.getSObjectType()==User.SObjectType && [SELECT COUNT() FROM User WHERE Id=:ownerId AND IsActive=true]==1,'Agente no disponible.'); require([SELECT COUNT() FROM PermissionSetAssignment WHERE AssigneeId=:ownerId AND PermissionSet.Name IN ('P11_Agent','P11_Supervisor')]>0,'Destinatario sin permiso operativo de atención.'); Set<Id> ids=new Set<Id>(); for(Group g:[SELECT Id FROM Group WHERE Type='Queue' AND DeveloperName IN :P11_QUEUE_NAMES]) ids.add(g.Id); require([SELECT COUNT() FROM GroupMember WHERE GroupId IN :ids AND UserOrGroupId=:ownerId]>0,'Destinatario sin cola autorizada.'); }
    }
    private static void operational() { require(FeatureManagement.checkPermission('P11_Agent') || supervisor(),'Se requiere permiso operativo de atención.'); }
    private static Boolean supervisor() { return FeatureManagement.checkPermission('P11_Supervisor'); }
    private static void checkKey(String key) { require(key!=null && Pattern.matches('[A-Za-z0-9_-]{8,80}',key),'Clave de operación requerida: 8–80 caracteres alfanuméricos, guion o guion bajo.'); }
    @TestVisible private static Datetime minute(Datetime instant) { return Datetime.newInstance((instant.getTime()/60000L)*60000L); }
    private static String digest(Object value) { return EncodingUtil.convertToHex(Crypto.generateDigest('SHA-256',Blob.valueOf(JSON.serialize(value)))); }
    private static String intakeHash(String subject,String description,String category,String priority,Id accountId,Id contactId) { return intakeHash(subject,description,category,priority,accountId,contactId,null); }
    private static String intakeHash(String subject,String description,String category,String priority,Id accountId,Id contactId,Id recordTypeId) { List<Object> values=new List<Object>{subject,description,category,priority,accountId,contactId};if(recordTypeId!=null){Schema.RecordTypeInfo info=Schema.sObjectType.Case.getRecordTypeInfosById().get(recordTypeId);if(!info.isMaster()&&P11_Settings__mdt.getInstance(info.getDeveloperName())!=null)values.add(recordTypeId);}return digest(values); }
    private static String commandHash(Command cmd) { return digest(new List<Object>{cmd.operation,cmd.caseId,cmd.expectedVersion,cmd.content,cmd.newOwnerId,cmd.pauseReason,cmd.newPriority}); }
    private static Result resultFor(Case c,String message) { Result r=new Result(); r.caseId=c.Id; r.version=c.P11_Version__c; r.responseDue=c.P11_ResponseDue__c; r.resolutionDue=c.P11_ResolutionDue__c; r.policy=c.P11_PolicySnapshot__c; r.calendar=c.P11_CalendarSnapshot__c; r.message=message;r.currentPriority=c.Priority;
        List<String> lines=new List<String>();
        for(String name:new List<String>{'Kind__c','OriginalAt__c','Actor__c','Content__c','VersionAfter__c','EffectiveAt__c','Cycle__c','Data__c'}) require(Schema.sObjectType.P11_Evidence__c.fields.getMap().get(name).getDescribe().isAccessible(),'Falta acceso a campos de evidencia.');
        for(P11_Evidence__c f:[SELECT Kind__c,OriginalAt__c,EffectiveAt__c,Actor__c,Content__c,VersionAfter__c,Cycle__c,Data__c FROM P11_Evidence__c WHERE Case__c=:c.Id ORDER BY CreatedDate,Id]) lines.add((f.Kind__c+' | '+f.OriginalAt__c+' | actor '+f.Actor__c+' | efectivo '+f.EffectiveAt__c+' | ciclo '+f.Cycle__c+' | v'+f.VersionAfter__c+' | '+(f.Content__c==null?'':f.Content__c)+' | '+(f.Data__c==null?'':f.Data__c)).escapeHtml4());
        r.history=String.join(lines,'; ');fillCycles(c,r);return r; }
    private static void mayAttend(Case row) { require(row.OwnerId==UserInfo.getUserId()||supervisor(),'Solo puede atender casos propios o supervisados.'); }
    private static void contentRequired(String text) { require(String.isNotBlank(text)&&text.length()<=32768,'Escriba una explicación de hasta 32768 caracteres.'); }
    private static String statusValue(Boolean closed) {
        List<CaseStatus> statuses=[SELECT ApiName FROM CaseStatus WHERE IsClosed=:closed ORDER BY SortOrder LIMIT 1];require(!statuses.isEmpty(),'Falta un estado nativo de caso compatible.');return statuses[0].ApiName;
    }
    private static void cycleReadAccess() {
        require(Schema.sObjectType.P11_ResolutionCycle__c.isAccessible(),'Falta lectura de ciclos.');
        Map<String,Schema.SObjectField> fields=Schema.sObjectType.P11_ResolutionCycle__c.fields.getMap();for(String name:CYCLE_COLUMNS.split(','))require(fields.get(name).getDescribe().isAccessible(),'Falta lectura del campo de ciclo '+name);
    }
    private static P11_ResolutionCycle__c loadCycle(Id cycleId,Boolean locked) {
        cycleReadAccess();require(cycleId!=null,'El caso no tiene ciclo vigente.');List<P11_ResolutionCycle__c> rows=Database.query('SELECT '+CYCLE_COLUMNS+' FROM P11_ResolutionCycle__c WHERE Id=:cycleId'+(locked?' FOR UPDATE':''));require(rows.size()==1,'Ciclo no disponible.');return rows[0];
    }
    private static P11_ResolutionCycle__c initialCycle(Case row) {
        Map<String,Object> policy=(Map<String,Object>)JSON.deserializeUntyped(row.P11_PolicySnapshot__c);
        return new P11_ResolutionCycle__c(Case__c=row.Id,Key__c=row.Id+':1',Sequence__c=1,State__c='Active',Version__c=1,
            PolicySnapshot__c=row.P11_PolicySnapshot__c,CalendarSnapshot__c=row.P11_CalendarSnapshot__c,BusinessHoursId__c=row.BusinessHoursId,
            BudgetMs__c=Decimal.valueOf(String.valueOf(policy.get('ResolutionMinutes__c')))*60000,ConsumedMs__c=0,PausedMs__c=0,
            StartedOriginal__c=row.P11_StartOriginal__c,StartedEffective__c=row.P11_StartEffective__c,ActiveFrom__c=row.P11_StartEffective__c,
            InitialDue__c=row.P11_ResolutionDue__c,Due__c=row.P11_ResolutionDue__c,OnTime__c=false,Breached__c=false);
    }
    private static P11_ResolutionCycle__c newCycle(Case row,Decimal sequence,Datetime original,Datetime effective) {
        String version=policyVersionFor(row.RecordTypeId);
        List<P11_Policy__mdt> policies=[SELECT DeveloperName,Priority__c,Version__c,ResponseMinutes__c,ResolutionMinutes__c,CalendarName__c,CalendarSnapshot__c FROM P11_Policy__mdt WHERE Version__c=:version AND Priority__c=:row.Priority];require(policies.size()==1,'Falta la política vigente de la prioridad.');P11_Policy__mdt policy=policies[0];
        require(policy.ResolutionMinutes__c>0&&policy.ResolutionMinutes__c==policy.ResolutionMinutes__c.setScale(0),'Duración de resolución no válida.');
        BusinessHours bh=readHours(policy.CalendarName__c,null);validateHours(bh,policy.CalendarSnapshot__c);String snapshot=calendarSnapshot(bh,policy.CalendarSnapshot__c);
        Long budget=Long.valueOf(String.valueOf(policy.ResolutionMinutes__c.setScale(0)))*60000L;
        Datetime due=BusinessHours.addGmt(bh.Id,effective,budget);
        return new P11_ResolutionCycle__c(Case__c=row.Id,Key__c=row.Id+':'+String.valueOf(sequence.setScale(0)),Sequence__c=sequence,State__c='Active',Version__c=row.P11_Version__c+1,
            PolicySnapshot__c=JSON.serialize(policy),CalendarSnapshot__c=snapshot,BusinessHoursId__c=bh.Id,BudgetMs__c=budget,ConsumedMs__c=0,PausedMs__c=0,
            StartedOriginal__c=original,StartedEffective__c=effective,ActiveFrom__c=effective,InitialDue__c=due,Due__c=due,OnTime__c=false,Breached__c=false);
    }
    private static BusinessHours readHours(String name,Id hoursId) {
        List<BusinessHours> hours=[SELECT Id,Name,TimeZoneSidKey,MondayStartTime,MondayEndTime,TuesdayStartTime,TuesdayEndTime,WednesdayStartTime,WednesdayEndTime,ThursdayStartTime,ThursdayEndTime,FridayStartTime,FridayEndTime,SaturdayStartTime,SaturdayEndTime,SundayStartTime,SundayEndTime FROM BusinessHours WHERE IsActive=true AND (Id=:hoursId OR Name=:name)];require(hours.size()==1,'Calendario publicado no disponible.');return hours[0];
    }
    private static String calendarSnapshot(BusinessHours bh,String published) {
        Map<String,Object> data=validateHours(bh,published);List<Holiday> holidays=[SELECT Id,Name,ActivityDate,IsAllDay,IsRecurrence,StartTimeInMinutes,EndTimeInMinutes FROM Holiday];
        for(Object value:(List<Object>)data.get('holidays')) { Map<String,Object> expected=(Map<String,Object>)value;Date day=Date.valueOf((String)expected.get('date'));Boolean found=false;
            for(Holiday h:holidays)if(h.Name==(String)expected.get('name')&&h.ActivityDate==day&&h.IsAllDay&&!h.IsRecurrence)found=true;
            require(found&&!BusinessHours.isWithin(bh.Id,holidayProbe(day,bh.TimeZoneSidKey,(String)data.get('start'),(String)data.get('end'))),'Festivo publicado no disponible.');
        }
        return JSON.serialize(new Map<String,Object>{'published'=>published,'observed'=>JSON.serialize(new Map<String,Object>{'businessHours'=>bh,'demonstrationHolidays'=>holidays})});
    }
    private static Id calendarFor(P11_ResolutionCycle__c cycle) {
        Map<String,Object> snapshot=(Map<String,Object>)JSON.deserializeUntyped(cycle.CalendarSnapshot__c);String published=(String)snapshot.get('published');
        BusinessHours bh=readHours(null,(Id)cycle.BusinessHoursId__c);calendarSnapshot(bh,published);return bh.Id;
    }
    private static Decimal consumed(P11_ResolutionCycle__c cycle,Datetime effective) {
        require(cycle.State__c=='Active'&&cycle.ActiveFrom__c!=null&&effective>=cycle.ActiveFrom__c,'Tramo activo no válido.');Long elapsed=BusinessHours.diff(calendarFor(cycle),cycle.ActiveFrom__c,effective);require(elapsed>=0,'Tiempo laborable no válido.');return cycle.ConsumedMs__c+elapsed;
    }
    private static void resume(P11_ResolutionCycle__c cycle,Datetime effective) {
        require(cycle.State__c=='Paused'&&cycle.PauseEffective__c!=null&&effective>=cycle.PauseEffective__c,'Pausa no válida.');Id hoursId=calendarFor(cycle);Long excluded=BusinessHours.diff(hoursId,cycle.PauseEffective__c,effective);require(excluded>=0,'Duración de pausa no válida.');
        cycle.PausedMs__c+=excluded;Decimal remaining=cycle.BudgetMs__c-cycle.ConsumedMs__c;require(remaining>=0&&!cycle.Breached__c,'No se puede reanudar una pausa incompatible con el objetivo.');
        Long milliseconds=Long.valueOf(String.valueOf(remaining.setScale(0)));cycle.Due__c=milliseconds==0?BusinessHours.nextStartDate(hoursId,effective):BusinessHours.addGmt(hoursId,effective,milliseconds);
        cycle.State__c='Active';cycle.ActiveFrom__c=effective;cycle.PauseOriginal__c=null;cycle.PauseEffective__c=null;cycle.PauseReason__c=null;cycle.PauseExplanation__c=null;
    }
    private static void saveCycle(P11_ResolutionCycle__c cycle) {
        stagedCycles.put(cycle.Key__c,cycle.clone(true,true,false,false));try { if(cycle.Id==null)insert cycle;else update cycle; } finally { stagedCycles.remove(cycle.Key__c); }
    }
    public static void guardCycles(List<P11_ResolutionCycle__c> rows,Boolean inserting) {
        for(P11_ResolutionCycle__c row:rows) { P11_ResolutionCycle__c expected=stagedCycles.get(row.Key__c);if(expected==null||(!inserting&&expected.Id!=row.Id)) { row.addError('Utilice las actuaciones autorizadas; el ciclo y su historial están protegidos.');continue; }
            for(String field:CYCLE_COLUMNS.split(','))if(field!='Id'&&row.get(field)!=expected.get(field)) { row.addError('Modificación de ciclo ajena a la actuación autorizada.');break; }
        }
    }
    private static String transition(P11_ResolutionCycle__c beforeCycle,P11_ResolutionCycle__c afterCycle,String previousPriority,String priority) {
        return JSON.serialize(new Map<String,Object>{'cycleBefore'=>beforeCycle.Id,'cycleAfter'=>afterCycle.Id,'sequence'=>afterCycle.Sequence__c,'stateBefore'=>beforeCycle.State__c,'stateAfter'=>afterCycle.State__c,
            'dueBefore'=>beforeCycle.Due__c,'dueAfter'=>afterCycle.Due__c,'pauseOriginal'=>beforeCycle.PauseOriginal__c,'pauseEffective'=>beforeCycle.PauseEffective__c,
            'pauseReason'=>afterCycle.PauseReason__c==null?beforeCycle.PauseReason__c:afterCycle.PauseReason__c,'consumedMs'=>afterCycle.ConsumedMs__c,'pausedMs'=>afterCycle.PausedMs__c,'breached'=>afterCycle.Breached__c,'previousPriority'=>previousPriority,'priority'=>priority});
    }
    private static void fillCycles(Case row,Result result) {
        cycleReadAccess();Id caseId=row.Id;List<P11_ResolutionCycle__c> cycles=Database.query('SELECT '+CYCLE_COLUMNS+' FROM P11_ResolutionCycle__c WHERE Case__c=:caseId ORDER BY Sequence__c');List<String> summaries=new List<String>();
        for(P11_ResolutionCycle__c cycle:cycles) { Map<String,Object> applied=(Map<String,Object>)JSON.deserializeUntyped(cycle.PolicySnapshot__c);String state=cycle.State__c=='Paused'?'En pausa':cycle.State__c=='Resolved'?'Resuelto':'Activo';
            String summary=('Ciclo '+cycle.Sequence__c+' · '+state+' · Política '+applied.get('Version__c')+' / '+applied.get('Priority__c')+' · Calendario '+applied.get('CalendarName__c')+' · Inicio '+cycle.StartedOriginal__c+' · Objetivo inicial '+cycle.InitialDue__c+' · Objetivo vigente '+cycle.Due__c+' · Consumo consolidado '+(cycle.ConsumedMs__c/60000)+' min · Pausa laborable acumulada '+(cycle.PausedMs__c/60000)+' min'+(cycle.State__c=='Paused'?' · Pausa '+(cycle.PauseReason__c=='PendingCustomer'?'Información pendiente del cliente':'Dependencia interna')+' desde '+cycle.PauseOriginal__c+' · '+cycle.PauseExplanation__c:'')+(cycle.State__c=='Resolved'?' · Resolución '+cycle.ResolvedOriginal__c+' · Actor '+cycle.ResolvedActor__c+' · Resultado '+(cycle.OnTime__c?'puntual':'tardío')+' · '+cycle.Resolution__c:'')+(cycle.Breached__c?' · Incumplimiento conservado':cycle.State__c=='Active'&&minute(clock.nowValue())>cycle.Due__c?' · Objetivo superado':'')).escapeHtml4();summaries.add(summary);if(cycle.Id==row.P11_ActiveCycle__c) { result.cycleSummary=summary;result.currentResolutionDue=cycle.Due__c; } }
        result.cycleHistory=String.join(summaries,'; ');
    }
    private static void require(Boolean condition,String message) { if(!condition) throw new P11Exception(message); }
}
