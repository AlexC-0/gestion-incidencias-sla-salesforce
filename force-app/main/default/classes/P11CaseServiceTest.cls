@IsTest(SeeAllData=true)
private class P11CaseServiceTest {
    private class FixedClock implements P11CaseService.Clock {
        private Datetime instant;
        FixedClock(Datetime value) { instant=value; }
        public Datetime nowValue() { return instant; }
    }
    private static User actor(String tag,String permissionSetName,Boolean inQueues) {
        Profile profile=[SELECT Id FROM Profile WHERE Name='Minimum Access - Salesforce' LIMIT 1];
        User u=new User(Alias=('p11'+tag).left(8),Email='p11-'+tag+'@example.invalid',EmailEncodingKey='UTF-8',LastName='Actor ficticio '+tag,
            LanguageLocaleKey='en_US',LocaleSidKey='en_US',TimeZoneSidKey='America/Los_Angeles',ProfileId=profile.Id,
            Username='p11-'+tag+'-'+EncodingUtil.convertToHex(Crypto.generateAesKey(128))+'@example.invalid');
        if(permissionSetName=='P11_Agent'||permissionSetName=='P11_Supervisor')u.UserRoleId=[SELECT Id FROM UserRole WHERE DeveloperName=:permissionSetName].Id;
        insert u;
        if(permissionSetName!=null) insert new PermissionSetAssignment(AssigneeId=u.Id,PermissionSetId=[SELECT Id FROM PermissionSet WHERE Name=:permissionSetName LIMIT 1].Id);
        if(inQueues) { List<GroupMember> members=new List<GroupMember>(); for(Group g:[SELECT Id FROM Group WHERE Type='Queue' AND DeveloperName IN ('P11_Acceso','P11_Tecnica','P11_Consulta','P11_General')]) members.add(new GroupMember(GroupId=g.Id,UserOrGroupId=u.Id)); insert members; }
        return u;
    }
    private static P11CaseService.Command createCommand(String key) {
        P11CaseService.Command c=new P11CaseService.Command(); c.operation='CREATE'; c.requestKey=key; c.subject='Incidencia ficticia: acceso'; c.description='Datos ficticios para pruebas.'; c.category='Acceso'; c.priority='High'; return c;
    }
    private static P11CaseService.Command action(String op,Id caseId,Decimal version,String key) {
        P11CaseService.Command c=new P11CaseService.Command(); c.operation=op; c.caseId=caseId; c.expectedVersion=version; c.requestKey=key; return c;
    }
    private static void at(Datetime instant) { P11CaseService.clock=new FixedClock(instant); }
    @IsTest static void createRouteRetryAndSnapshot() {
        User a=actor('create','P11_Agent',true);
        System.runAs(a) {
            at(Datetime.newInstanceGmt(2026,12,7,8,0,59));
            P11CaseService.Command c=createCommand('create_0001'); P11CaseService.Result r=P11CaseService.execute(c);
            Case stored=[SELECT OwnerId,P11_StartOriginal__c,P11_StartEffective__c,P11_ResponseDue__c,P11_PolicySnapshot__c,P11_CalendarSnapshot__c FROM Case WHERE Id=:r.caseId];
            System.assertEquals([SELECT Id FROM Group WHERE DeveloperName='P11_Acceso'].Id,stored.OwnerId);
            System.assertEquals(Datetime.newInstanceGmt(2026,12,7,8,0,0),stored.P11_StartEffective__c);
            System.assertEquals(Datetime.newInstanceGmt(2026,12,7,8,0,59),stored.P11_StartOriginal__c);
            System.assertEquals(Datetime.newInstanceGmt(2026,12,7,9,0,0),stored.P11_ResponseDue__c);
            System.assert(stored.P11_PolicySnapshot__c.contains('ResponseMinutes__c'));
            System.assert(stored.P11_CalendarSnapshot__c.contains('Europe/Madrid'));
            System.assertEquals(r.caseId,P11CaseService.execute(c).caseId);
            System.assertEquals(1,[SELECT COUNT() FROM P11_Evidence__c WHERE Case__c=:r.caseId]);
            c.subject='Otra solicitud'; Boolean rejected=false; try{P11CaseService.execute(c);}catch(P11CaseService.P11Exception ex){rejected=true;} System.assert(rejected);
        }
    }
    @IsTest static void rawApiAndFallback200() {
        User a=actor('bulk','P11_Agent',true);
        System.runAs(a) {
            at(Datetime.newInstanceGmt(2026,12,4,17,0,0)); List<Case> rows=new List<Case>();
            for(Integer i=0;i<200;i++) rows.add(new Case(Subject='Incidencia ficticia: '+i,Description='Ficticio',P11_Category__c=(Math.mod(i,4)==0?'General':Math.mod(i,4)==1?'Tecnica':Math.mod(i,4)==2?'Consulta':'Acceso'),Priority='High',P11_CreateKey__c='bulk_0000_'+i));
            Test.startTest(); insert rows; Test.stopTest();
            Set<Id> ids=new Map<Id,Case>(rows).keySet(); System.assertEquals(200,[SELECT COUNT() FROM P11_Evidence__c WHERE Case__c IN :ids]);
            Map<String,Id> queues=new Map<String,Id>();for(Group g:[SELECT Id,DeveloperName FROM Group WHERE Type='Queue' AND DeveloperName LIKE 'P11_%']) queues.put(g.DeveloperName,g.Id);
            for(Case c:[SELECT OwnerId,P11_Category__c,P11_ResponseDue__c,P11_Version__c FROM Case WHERE Id IN :ids]) { System.assertEquals(queues.get('P11_'+c.P11_Category__c),c.OwnerId); System.assertEquals(1,c.P11_Version__c); System.assertEquals(Datetime.newInstanceGmt(2026,12,7,9,0,0),c.P11_ResponseDue__c); }
        }
    }
    @IsTest static void invalidCasesHaveNoPartialHistory() {
        User a=actor('invalid','P11_Agent',true);
        System.runAs(a) {
            List<Case> rows=new List<Case>{new Case(Subject='Incidencia ficticia:',P11_Category__c='Acceso',Priority='High',P11_CreateKey__c='invalid_01'),new Case(Subject='Incidencia ficticia:',Description='Ficticio',P11_Category__c='Acceso',Priority='High',P11_CreateKey__c='invalid_02',P11_ResponseDue__c=System.now())};
            Integer beforeCount=[SELECT COUNT() FROM P11_Evidence__c]; Database.SaveResult[] results=Database.insert(rows,false); for(Database.SaveResult r:results)System.assertEquals(false,r.isSuccess()); System.assertEquals(beforeCount,[SELECT COUNT() FROM P11_Evidence__c]);
            List<Case> duplicate=new List<Case>();for(Integer i=0;i<2;i++)duplicate.add(new Case(Subject='Incidencia ficticia:',Description='Ficticio',P11_Category__c='Acceso',Priority='High',P11_CreateKey__c='same_key_01'));
            Boolean rejected=false;try{insert duplicate;}catch(DmlException ex){rejected=true;}System.assert(rejected);System.assertEquals(beforeCount,[SELECT COUNT() FROM P11_Evidence__c]);
        }
    }
    @IsTest static void takeRespondReplayAndStaleVersion() {
        User a=actor('reply','P11_Agent',true);
        System.runAs(a) {
            at(Datetime.newInstanceGmt(2026,12,7,8,0,1));P11CaseService.Result r=P11CaseService.execute(createCommand('response_create'));
            P11CaseService.Command take=action('TAKE',r.caseId,1,'take_reply_01');System.assertEquals(2,P11CaseService.execute(take).version);System.assertEquals(2,P11CaseService.execute(take).version);
            P11CaseService.Command reply=action('RESPOND',r.caseId,1,'reply_stale_01');reply.content='Respuesta ficticia.';
            Boolean stale=false;try{P11CaseService.execute(reply);}catch(P11CaseService.P11Exception ex){stale=ex.getMessage().startsWith('Conflicto:');}System.assert(stale);
            at(Datetime.newInstanceGmt(2026,12,7,9,0,59));reply.expectedVersion=2;reply.requestKey='reply_success_01';System.assertEquals(3,P11CaseService.execute(reply).version);P11CaseService.execute(reply);
            Case c=[SELECT P11_RespondedAt__c,P11_ResponseEffective__c,P11_ResponseOnTime__c,P11_ResponseActor__c FROM Case WHERE Id=:r.caseId];System.assert(c.P11_ResponseOnTime__c);System.assertEquals(a.Id,c.P11_ResponseActor__c);System.assertEquals(Datetime.newInstanceGmt(2026,12,7,9,0,0),c.P11_ResponseEffective__c);System.assertEquals(Datetime.newInstanceGmt(2026,12,7,9,0,59),c.P11_RespondedAt__c);
            System.assertEquals(3,[SELECT COUNT() FROM P11_Evidence__c WHERE Case__c=:r.caseId]);reply.requestKey='reply_second_01';reply.expectedVersion=3;Boolean duplicate=false;try{P11CaseService.execute(reply);}catch(P11CaseService.P11Exception ex){duplicate=true;}System.assert(duplicate);System.assertEquals(3,[SELECT COUNT() FROM P11_Evidence__c WHERE Case__c=:r.caseId]);
        }
    }
    @IsTest static void lateResponseRemainsLate() {
        User a=actor('late','P11_Agent',true);
        System.runAs(a) {
            at(Datetime.newInstanceGmt(2026,12,7,8,0,0));P11CaseService.Result r=P11CaseService.execute(createCommand('late_create_01'));P11CaseService.execute(action('TAKE',r.caseId,1,'late_take_01'));
            at(Datetime.newInstanceGmt(2026,12,7,9,1,0));P11CaseService.Command c=action('RESPOND',r.caseId,2,'late_response_01');c.content='Respuesta ficticia tardía.';P11CaseService.execute(c);System.assertEquals(false,[SELECT P11_ResponseOnTime__c FROM Case WHERE Id=:r.caseId].P11_ResponseOnTime__c);
        }
    }
    @IsTest static void missingContentAndDirectWritesRejected() {
        User a=actor('guard','P11_Agent',true);
        System.runAs(a) {
            P11CaseService.Result r=P11CaseService.execute(createCommand('guard_create_01'));P11CaseService.execute(action('TAKE',r.caseId,1,'guard_take_01'));
            Boolean rejected=false;try{P11CaseService.execute(action('RESPOND',r.caseId,2,'empty_response_01'));}catch(P11CaseService.P11Exception ex){rejected=true;}System.assert(rejected);
            Case c=[SELECT Id,P11_ResponseDue__c,P11_Version__c FROM Case WHERE Id=:r.caseId];c.P11_ResponseDue__c=System.now();System.assertEquals(false,Database.update(c,false).isSuccess());
            P11_Evidence__c f=[SELECT Id,Content__c FROM P11_Evidence__c WHERE Case__c=:r.caseId LIMIT 1];f.Content__c='Sustitución';System.assertEquals(false,Database.update(f,false).isSuccess());System.assertEquals(false,Database.delete(f,false).isSuccess());System.assertEquals(false,Database.delete(c,false).isSuccess());
            System.assertEquals(false,Database.insert(new P11_Evidence__c(Case__c=r.caseId,OperationKey__c='forged_fact_01',Kind__c='RESPOND'),false).isSuccess());System.assertEquals(2,[SELECT COUNT() FROM P11_Evidence__c WHERE Case__c=:r.caseId]);
            rejected=false;try{P11CaseService.created();}catch(P11CaseService.P11Exception ex){rejected=true;}System.assert(rejected);
        }
    }
    @IsTest static void nonMemberAndConfigurationAreNotOperators() {
        User a=actor('owner','P11_Agent',true),b=actor('outside','P11_Agent',false),config=actor('config','P11_Configure',false);Id caseId;
        System.runAs(a){caseId=P11CaseService.execute(createCommand('auth_create_01')).caseId;}
        System.runAs(b){Boolean rejected=false;try{P11CaseService.execute(action('TAKE',caseId,1,'outside_take_01'));}catch(P11CaseService.P11Exception ex){rejected=true;}System.assert(rejected);}
        System.runAs(config){Boolean rejected=false;try{P11CaseService.execute(createCommand('config_create_01'));}catch(P11CaseService.P11Exception ex){rejected=true;}System.assert(rejected);}
    }
    @IsTest static void reassignmentPreservesTargetsAndOriginalResponse() {
        User a=actor('agent','P11_Agent',true),s=actor('super','P11_Supervisor',true);Id caseId;String snapshot;Datetime target;
        System.runAs(a){P11CaseService.Result r=P11CaseService.execute(createCommand('move_create_01'));caseId=r.caseId;snapshot=r.policy;target=r.responseDue;P11CaseService.execute(action('TAKE',caseId,1,'move_take_01'));P11CaseService.Command c=action('RESPOND',caseId,2,'move_reply_01');c.content='Respuesta ficticia.';P11CaseService.execute(c);}
        System.runAs(s){P11CaseService.Command c=action('REASSIGN',caseId,3,'move_owner_01');c.newOwnerId=s.Id;c.content='Distribución ficticia.';P11CaseService.Result r;try{r=P11CaseService.execute(c);}catch(P11CaseService.P11Exception ex){System.assert(false,P11CaseService.lastDmlDiagnostic);}System.assertEquals(snapshot,r.policy);System.assertEquals(target,r.responseDue);Case stored=[SELECT OwnerId,P11_ResponseActor__c,P11_Version__c FROM Case WHERE Id=:caseId];System.assertEquals(s.Id,stored.OwnerId);System.assertEquals(a.Id,stored.P11_ResponseActor__c);System.assertEquals(4,stored.P11_Version__c);}
    }
    @IsTest static void apiRejectsClientClockAndFlowSharesTheService() {
        User a=actor('api','P11_Agent',true);
        System.runAs(a){
            RestRequest req=new RestRequest();req.requestURI='/services/apexrest/p11/v1/cases/';req.httpMethod='POST';req.requestBody=Blob.valueOf('{"operation":"CREATE","now":"2026-12-07T08:00:00Z"}');RestContext.request=req;RestContext.response=new RestResponse();P11CaseApi.post();System.assertEquals(400,RestContext.response.statusCode);
            req.requestBody=Blob.valueOf(JSON.serialize(createCommand('rest_create_01')));RestContext.response=new RestResponse();P11CaseApi.post();System.assertEquals(200,RestContext.response.statusCode);
            Map<String,Object> output=(Map<String,Object>)JSON.deserializeUntyped(RestContext.response.responseBody.toString());System.assertNotEquals(null,output.get('caseId'));
            List<P11CaseService.Result> r=P11CaseService.invoke(new List<P11CaseService.FlowCommand>{(P11CaseService.FlowCommand)JSON.deserialize(JSON.serialize(createCommand('flow_create_01')),P11CaseService.FlowCommand.class)});System.assertEquals(1,r.size());System.assertNotEquals(null,r[0].caseId);
        }
    }
    @IsTest static void accountContactMustBeConsistent() {
        User a=actor('contact','P11_Supervisor',true);
        System.runAs(a){Account x=new Account(Name='Entidad ficticia A'),y=new Account(Name='Entidad ficticia B');insert new List<Account>{x,y};Contact p=new Contact(LastName='Contacto ficticio',AccountId=x.Id);insert p;P11CaseService.Command c=createCommand('contact_bad_01');c.accountId=y.Id;c.contactId=p.Id;Boolean rejected=false;try{P11CaseService.execute(c);}catch(P11CaseService.P11Exception ex){rejected=true;}System.assert(rejected);c.requestKey='contact_good_01';c.accountId=x.Id;System.assertNotEquals(null,P11CaseService.execute(c).caseId);}
    }
    @IsTest static void anotherAgentCannotRespondToOwnedCase() {
        User a=actor('owner2','P11_Agent',true),b=actor('other2','P11_Agent',true);Id caseId;
        System.runAs(a){caseId=P11CaseService.execute(createCommand('private_create_01')).caseId;P11CaseService.execute(action('TAKE',caseId,1,'private_take_01'));}
        System.runAs(b){P11CaseService.Command c=action('RESPOND',caseId,2,'private_reply_01');c.content='Respuesta ajena ficticia.';Boolean rejected=false;try{P11CaseService.execute(c);}catch(P11CaseService.P11Exception ex){rejected=true;}System.assert(rejected);}
        System.runAs(a){System.assertEquals(null,[SELECT P11_RespondedAt__c FROM Case WHERE Id=:caseId].P11_RespondedAt__c);System.assertEquals(0,[SELECT COUNT() FROM P11_Evidence__c WHERE Case__c=:caseId AND Kind__c='RESPOND']);}
    }
    @IsTest static void minimumProfilesCanReadEverySelectedCaseField() {
        User agent=actor('fields','P11_Agent',true),manager=actor('fieldsup','P11_Supervisor',true);
        for(User identity:new List<User>{agent,manager}) { System.runAs(identity) {
            for(String name:P11CaseService.CASE_COLUMNS.split(',')) System.assert(Schema.sObjectType.Case.fields.getMap().get(name).getDescribe().isAccessible(),'Falta lectura de Case.'+name);
            P11CaseService.Result created=P11CaseService.execute(createCommand('fields_create_01'));System.assertNotEquals(null,created.caseId);
        } }
    }

    @IsTest static void apiReturnsConflictAndDomainRejectionWithoutPartialFacts() {
        User a=actor('apierrors','P11_Agent',true);
        System.runAs(a) {
            P11CaseService.Result created=P11CaseService.execute(createCommand('api_errors_create'));
            RestRequest req=new RestRequest();req.requestURI='/services/apexrest/p11/v1/cases/';req.httpMethod='POST';RestContext.request=req;
            P11CaseService.Command c=action('RESPOND',created.caseId,99,'api_stale_reply');c.content='Respuesta ficticia.';
            req.requestBody=Blob.valueOf(JSON.serialize(c));RestContext.response=new RestResponse();P11CaseApi.post();System.assertEquals(409,RestContext.response.statusCode);
            c=action('RESOLVE',created.caseId,1,'api_no_response');c.content='Resolución ficticia.';
            req.requestBody=Blob.valueOf(JSON.serialize(c));RestContext.response=new RestResponse();P11CaseApi.post();System.assertEquals(422,RestContext.response.statusCode);
            System.assertEquals(1,[SELECT P11_Version__c FROM Case WHERE Id=:created.caseId].P11_Version__c);
            System.assertEquals(1,[SELECT COUNT() FROM P11_Evidence__c WHERE Case__c=:created.caseId]);
        }
    }
    @IsTest static void flowNormalizesEmptyReferencesWithoutRelaxingIdentifierValidation() {
        User a=actor('flowblank','P11_Agent',true);System.runAs(a){
            P11CaseService.FlowCommand flow=(P11CaseService.FlowCommand)JSON.deserialize(JSON.serialize(createCommand('flow_blank_create')),P11CaseService.FlowCommand.class);
            flow.accountId='';flow.contactId=' ';flow.caseId='';flow.newOwnerId='';
            P11CaseService.Result result=P11CaseService.invoke(new List<P11CaseService.FlowCommand>{flow})[0];System.assertNotEquals(null,result.caseId);System.assert(result.policy.contains('min laborables'));System.assert(result.calendar.contains('Europe/Madrid'));System.assert(!result.policy.contains('attributes'));System.assert(!result.history.contains('PayloadHash'));
            Case stored=[SELECT AccountId,ContactId,P11_Version__c FROM Case WHERE Id=:result.caseId];System.assertEquals(null,stored.AccountId);System.assertEquals(null,stored.ContactId);System.assertEquals(1,stored.P11_Version__c);
            P11CaseService.FlowCommand take=new P11CaseService.FlowCommand();take.operation='TAKE';take.caseId=String.valueOf(result.caseId);take.expectedVersion=1;take.requestKey='flow_empty_take';take.content='';
            P11CaseService.Result taken=P11CaseService.invoke(new List<P11CaseService.FlowCommand>{take})[0];System.assertEquals(2,taken.version);System.assertEquals(null,[SELECT Content__c FROM P11_Evidence__c WHERE Case__c=:result.caseId AND Kind__c='TAKE'].Content__c);
            flow.requestKey='flow_invalid_reference';flow.accountId='invalid';Boolean rejected=false;try{P11CaseService.invoke(new List<P11CaseService.FlowCommand>{flow});}catch(P11CaseService.P11Exception ex){rejected=true;}System.assert(rejected);System.assertEquals(2,[SELECT COUNT() FROM P11_Evidence__c WHERE Case__c=:result.caseId]);
        }
    }
    @IsTest static void recordTypePolicyIsIsolatedAndKeepsExistingRetryKeys() {
        User a=actor('scope','P11_Agent',true);
        insert new PermissionSetAssignment(AssigneeId=a.Id,PermissionSetId=[SELECT Id FROM PermissionSet WHERE Name='P11_TrialCreate'].Id);
        Id typeId=[SELECT Id FROM RecordType WHERE SobjectType='Case' AND DeveloperName='P11_Validation'].Id;
        System.runAs(a){
            at(Datetime.newInstanceGmt(2026,12,5,20,30,0));P11CaseService.Command original=createCommand('scope_normal_01');P11CaseService.Result normal=P11CaseService.execute(original);
            Id master=[SELECT Id FROM RecordType WHERE SobjectType='Case' AND DeveloperName='P11_Operational'].Id;
            System.assertEquals('v2',((Map<String,Object>)JSON.deserializeUntyped(normal.policy)).get('Version__c'));
            List<Case> rows=new List<Case>{new Case(RecordTypeId=master,Subject='Incidencia ficticia: normal bulk',Description='Ficticio',Priority='High',P11_Category__c='General',P11_CreateKey__c='scope_bulk_normal'),new Case(RecordTypeId=typeId,Subject='Incidencia ficticia: horario bulk',Description='Ficticio',Priority='High',P11_Category__c='General',P11_CreateKey__c='scope_bulk_trial')};insert rows;
            Map<Id,Case> saved=new Map<Id,Case>([SELECT RecordTypeId,P11_PolicySnapshot__c,P11_ResponseDue__c FROM Case WHERE Id IN :rows]);
            System.assertEquals('v2',((Map<String,Object>)JSON.deserializeUntyped(saved.get(rows[0].Id).P11_PolicySnapshot__c)).get('Version__c'));
            System.assertEquals('validation_v3',((Map<String,Object>)JSON.deserializeUntyped(saved.get(rows[1].Id).P11_PolicySnapshot__c)).get('Version__c'));
            System.assertEquals(Datetime.newInstanceGmt(2026,12,5,20,32,0),saved.get(rows[1].Id).P11_ResponseDue__c);
            System.assertEquals(normal.caseId,P11CaseService.execute(original).caseId);
            Boolean denied=false;try{update new Case(Id=normal.caseId,RecordTypeId=typeId);}catch(DmlException ex){denied=true;}System.assert(denied);System.assertEquals(1,[SELECT COUNT() FROM P11_Evidence__c WHERE Case__c=:normal.caseId]);
        }
    }
    @IsTest static void reopenedTypedCaseUsesItsPublishedScopeWithoutRewritingHistory() {
        User supervisor=actor('scopereopen','P11_Supervisor',true);insert new PermissionSetAssignment(AssigneeId=supervisor.Id,PermissionSetId=[SELECT Id FROM PermissionSet WHERE Name='P11_TrialCreate'].Id);
        System.runAs(supervisor){
            at(Datetime.newInstanceGmt(2026,12,5,20,30,0));Case row=new Case(RecordTypeId=[SELECT Id FROM RecordType WHERE SobjectType='Case' AND DeveloperName='P11_Validation'].Id,Subject='Incidencia ficticia: reapertura de ámbito',Description='Ficticio',Priority='High',P11_Category__c='General',P11_CreateKey__c='scope_reopen_case');insert row;
            P11CaseService.Command reply=action('RESPOND',row.Id,1,'scope_reopen_reply');reply.content='Respuesta ficticia.';P11CaseService.execute(reply);P11CaseService.Command resolve=action('RESOLVE',row.Id,2,'scope_reopen_resolve');resolve.content='Resolución ficticia.';P11CaseService.execute(resolve);
            P11_ResolutionCycle__c closed=[SELECT Id,PolicySnapshot__c,CalendarSnapshot__c,Due__c,ResolvedOriginal__c FROM P11_ResolutionCycle__c WHERE Case__c=:row.Id];
            P11CaseService.Command reopen=action('REOPEN',row.Id,3,'scope_reopen_action');reopen.content='Nuevo ciclo del mismo ámbito publicado.';P11CaseService.execute(reopen);
            P11_ResolutionCycle__c current=[SELECT PolicySnapshot__c FROM P11_ResolutionCycle__c WHERE Case__c=:row.Id AND Sequence__c=2];System.assertEquals('validation_v3',((Map<String,Object>)JSON.deserializeUntyped(current.PolicySnapshot__c)).get('Version__c'));
            System.assertEquals(closed,[SELECT Id,PolicySnapshot__c,CalendarSnapshot__c,Due__c,ResolvedOriginal__c FROM P11_ResolutionCycle__c WHERE Id=:closed.Id]);System.assertEquals('v2',P11_Settings__mdt.getInstance('Active').PolicyVersion__c);
        }
    }
}
