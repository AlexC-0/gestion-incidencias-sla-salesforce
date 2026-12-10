@IsTest(SeeAllData=true)
private class P11DeadlineTest {
    private class FixedClock implements P11CaseService.Clock,P11DeadlineProcessor.Clock {
        private Datetime value;FixedClock(Datetime instant) { value=instant; }
        public Datetime nowValue() { return value; }
    }
    private static void at(Datetime instant) { P11CaseService.clock=new FixedClock(instant);P11DeadlineProcessor.clock=new FixedClock(instant); }
    private static Datetime monday() { return Datetime.newInstanceGmt(2026,12,7,8,0,0); }
    private static User actor(String tag,Boolean operational,Boolean processing) {
        User row=new User(Alias=('p11'+tag).left(8),LastName='Actor ficticio '+tag,Email='p11-'+tag+'@example.invalid',Username='p11-'+EncodingUtil.convertToHex(Crypto.generateAesKey(128))+'@example.invalid',EmailEncodingKey='UTF-8',LanguageLocaleKey='en_US',LocaleSidKey='en_US',TimeZoneSidKey='Europe/Madrid',ProfileId=[SELECT Id FROM Profile WHERE Name='Minimum Access - Salesforce'].Id);if(operational){row.UserRoleId=[SELECT Id FROM UserRole WHERE DeveloperName='P11_Supervisor'].Id;}insert row;
        Set<String> names=new Set<String>();if(operational)names.add('P11_Supervisor');if(processing)names.addAll(new Set<String>{'P11_Process','P11_Configure'});
        List<PermissionSetAssignment> assignments=new List<PermissionSetAssignment>();for(PermissionSet p:[SELECT Id FROM PermissionSet WHERE Name IN :names])assignments.add(new PermissionSetAssignment(AssigneeId=row.Id,PermissionSetId=p.Id));insert assignments;
        if(operational) { List<GroupMember> groups=new List<GroupMember>();for(Group queue:[SELECT Id FROM Group WHERE Type='Queue' AND DeveloperName IN ('P11_Acceso','P11_Tecnica','P11_Consulta','P11_General')])groups.add(new GroupMember(GroupId=queue.Id,UserOrGroupId=row.Id));insert groups; }return row;
    }
    private static Id bind() {
        P11_ProcessingRun__c run=new P11_ProcessingRun__c(OwnerId=UserInfo.getUserId(),Started__c=P11DeadlineProcessor.clock.nowValue(),Status__c='Running',Origin__c='Test',Scanned__c=0,Escalations__c=0,Failures__c=0);P11DeadlineProcessor.writeRecord(run);
        P11_Processor__c config=new P11_Processor__c(OwnerId=UserInfo.getUserId(),Key__c=P11DeadlineProcessor.identityKey(),TechnicalUser__c=UserInfo.getUserId(),Jobs__c='{}',State__c='Stopped',ActiveRun__c=run.Id);P11DeadlineProcessor.writeRecord(config);return run.Id;
    }
    private static P11CaseService.Command command(String op,Id caseId) {
        P11CaseService.Command c=new P11CaseService.Command();c.operation=op;c.caseId=caseId;c.requestKey='e3_'+EncodingUtil.convertToHex(Crypto.generateAesKey(128));c.content='Explicación ficticia.';c.pauseReason='PendingCustomer';if(caseId!=null)c.expectedVersion=[SELECT P11_Version__c FROM Case WHERE Id=:caseId].P11_Version__c;return c;
    }
    private static Id createCase(Boolean respond) {
        P11CaseService.Command c=command('CREATE',null);c.subject='Incidencia ficticia: vencimientos';c.description='Datos ficticios.';c.category='Acceso';c.priority='High';Id id=P11CaseService.execute(c).caseId;
        if(respond)P11CaseService.execute(command('RESPOND',id));return id;
    }
    private static P11_ResolutionCycle__c cycle(Id caseId) { Id id=[SELECT P11_ActiveCycle__c FROM Case WHERE Id=:caseId].P11_ActiveCycle__c;return [SELECT Id,Due__c,State__c,PolicySnapshot__c,CalendarSnapshot__c,Version__c,ResolvedOriginal__c,ResolvedEffective__c,OnTime__c,Breached__c FROM P11_ResolutionCycle__c WHERE Id=:id]; }
    private static P11_ResolutionCycle__c storedCycle(Id cycleId) { return (P11_ResolutionCycle__c)Database.query('SELECT '+P11CaseService.CYCLE_COLUMNS+' FROM P11_ResolutionCycle__c WHERE Id=:cycleId'); }
    @IsTest static void responseBoundaryAndRetryPreserveOperationalVersions() {
        User actor=actor('boundary',true,true);System.runAs(actor) {
            at(monday());Id run=bind(),id=createCase(false);P11_ResolutionCycle__c c=cycle(id);Case before=[SELECT OwnerId,Priority,P11_Version__c,P11_ResponseDue__c FROM Case WHERE Id=:id];
            at(before.P11_ResponseDue__c.addSeconds(59));System.assertEquals(0,P11DeadlineProcessor.detect(run,c.Id));
            at(before.P11_ResponseDue__c.addMinutes(1).addSeconds(13));System.assertEquals(1,P11DeadlineProcessor.detect(run,c.Id));System.assertEquals(0,P11DeadlineProcessor.detect(run,c.Id));
            P11_Escalation__c fact=[SELECT Key__c,Kind__c,Due__c,BreachEffective__c,DetectedOriginal__c,DetectedEffective__c,EscalatedOriginal__c,EscalatedEffective__c,Outcome__c FROM P11_Escalation__c WHERE Case__c=:id];
            System.assertEquals('Missing',fact.Outcome__c);System.assertEquals(before.P11_ResponseDue__c.addMinutes(1),fact.BreachEffective__c);System.assertEquals(before.P11_ResponseDue__c.addMinutes(1).addSeconds(13),fact.DetectedOriginal__c);System.assertEquals(fact.BreachEffective__c,fact.DetectedEffective__c);System.assertEquals(String.valueOf(id)+':Response',fact.Key__c);
            Case after=[SELECT OwnerId,Priority,P11_Version__c FROM Case WHERE Id=:id];System.assertEquals(before.OwnerId,after.OwnerId);System.assertEquals(before.Priority,after.Priority);System.assertEquals(before.P11_Version__c,after.P11_Version__c);System.assertEquals(c.Version__c,cycle(id).Version__c);
            Test.startTest();P11CaseService.execute(command('RESPOND',id));System.assertEquals(0,P11DeadlineProcessor.detect(run,c.Id));System.assertEquals(1,[SELECT COUNT() FROM P11_Escalation__c WHERE Case__c=:id]);Test.stopTest();
        }
    }
    @IsTest static void punctualResponseWithinInclusiveMinute() {
        User actor=actor('punctual',true,true);System.runAs(actor) {
            at(monday());Id run=bind(),id=createCase(false);Datetime due=[SELECT P11_ResponseDue__c FROM Case WHERE Id=:id].P11_ResponseDue__c;at(due.addSeconds(59));P11CaseService.execute(command('RESPOND',id));at(due.addMinutes(5));System.assertEquals(0,P11DeadlineProcessor.detect(run,cycle(id).Id));System.assertEquals(0,[SELECT COUNT() FROM P11_Escalation__c WHERE Case__c=:id]);
        }
    }
    @IsTest static void lateResponseAlreadyRecorded() {
        User actor=actor('late',true,true);System.runAs(actor) {
            at(monday());Id run=bind(),id=createCase(false);Datetime due=[SELECT P11_ResponseDue__c FROM Case WHERE Id=:id].P11_ResponseDue__c;at(due.addMinutes(1));P11CaseService.execute(command('RESPOND',id));at(due.addMinutes(5));System.assertEquals(1,P11DeadlineProcessor.detect(run,cycle(id).Id));System.assertEquals('LateAction',[SELECT Outcome__c FROM P11_Escalation__c WHERE Case__c=:id].Outcome__c);
        }
    }
    @IsTest static void activeResolutionDueBoundary() {
        User actor=actor('active',true,true);System.runAs(actor) {
            at(monday());Id run=bind(),id=createCase(true);P11_ResolutionCycle__c c=cycle(id);at(c.Due__c.addSeconds(59));System.assertEquals(0,P11DeadlineProcessor.detect(run,c.Id));at(c.Due__c.addMinutes(1));System.assertEquals(1,P11DeadlineProcessor.detect(run,c.Id));System.assertEquals('Resolution',[SELECT Kind__c FROM P11_Escalation__c WHERE Case__c=:id].Kind__c);
        }
    }
    @IsTest static void pausedCycleAndResumedDeadlineUseVersionedCalendar() {
        User actor=actor('paused',true,true);System.runAs(actor) {
            at(monday());Id run=bind(),id=createCase(true);String calendar=cycle(id).CalendarSnapshot__c;at(monday().addHours(2));P11CaseService.execute(command('PAUSE',id));Datetime oldDue=cycle(id).Due__c;
            at(Datetime.newInstanceGmt(2026,12,9,9,0,0));System.assertEquals(0,P11DeadlineProcessor.detect(run,cycle(id).Id));
            Test.startTest();P11CaseService.execute(command('RESUME',id));P11_ResolutionCycle__c resumed=cycle(id);System.assertEquals(calendar,resumed.CalendarSnapshot__c);System.assert(resumed.Due__c>oldDue);System.assertEquals(0,P11DeadlineProcessor.detect(run,resumed.Id));at(resumed.Due__c.addMinutes(1));System.assertEquals(1,P11DeadlineProcessor.detect(run,resumed.Id));Test.stopTest();
        }
    }
    @IsTest static void lateClosedCycleAndReopenPreserveHistoryAndOriginalResponse() {
        User actor=actor('history',true,true);System.runAs(actor) {
            at(monday());Id run=bind(),id=createCase(true);P11_ResolutionCycle__c first=cycle(id);at(first.Due__c.addMinutes(1));P11CaseService.execute(command('RESOLVE',id));P11_ResolutionCycle__c closed=storedCycle(first.Id);Datetime response=[SELECT P11_ResponseEffective__c FROM Case WHERE Id=:id].P11_ResponseEffective__c;
            Test.startTest();P11CaseService.execute(command('REOPEN',id));Id newCycle=cycle(id).Id;System.assertNotEquals(first.Id,newCycle);System.assertEquals(1,P11DeadlineProcessor.detect(run,first.Id));System.assertEquals(0,P11DeadlineProcessor.detect(run,newCycle));P11_ResolutionCycle__c retained=storedCycle(first.Id);for(String field:P11CaseService.CYCLE_COLUMNS.split(','))System.assertEquals(closed.get(field),retained.get(field),'Historia conservada: '+field);System.assertEquals(response,[SELECT P11_ResponseEffective__c FROM Case WHERE Id=:id].P11_ResponseEffective__c);System.assertEquals(0,[SELECT COUNT() FROM P11_Escalation__c WHERE Case__c=:id AND Kind__c='Response']);Test.stopTest();
        }
    }
    @IsTest static void zeroRemainingResumeAndNextMinute() {
        User actor=actor('zero',true,true);System.runAs(actor) {
            at(monday());Id run=bind(),id=createCase(true);at(cycle(id).Due__c);P11CaseService.execute(command('PAUSE',id));at(Datetime.newInstanceGmt(2026,12,9,9,0,0));P11CaseService.execute(command('RESUME',id));
            Test.startTest();P11_ResolutionCycle__c c=cycle(id);at(c.Due__c.addSeconds(59));System.assertEquals(0,P11DeadlineProcessor.detect(run,c.Id));at(c.Due__c.addMinutes(1));System.assertEquals(1,P11DeadlineProcessor.detect(run,c.Id));Test.stopTest();
        }
    }
    @IsTest static void transientFailureRollsBackAndRecoveryDoesNotDuplicate() {
        User actor=actor('retry',true,true);System.runAs(actor) {
            at(monday());Id run=bind(),id=createCase(false);Id cycleId=cycle(id).Id;at(monday().addHours(2));P11DeadlineProcessor.failOnce.add(cycleId);
            Test.startTest();P11DeadlineProcessor.processCandidates(run,new List<Id>{cycleId});System.assertEquals(0,[SELECT COUNT() FROM P11_Escalation__c WHERE Case__c=:id]);System.assertEquals('Retryable',[SELECT Outcome__c FROM P11_ProcessingAttempt__c WHERE Run__c=:run].Outcome__c);
            P11DeadlineProcessor.processCandidates(run,new List<Id>{cycleId});System.assertEquals(1,[SELECT COUNT() FROM P11_Escalation__c WHERE Case__c=:id]);System.assertEquals(1,[SELECT COUNT() FROM P11_ProcessingAttempt__c WHERE Run__c=:run AND Outcome__c='Recovered']);Test.stopTest();
        }
    }
    @IsTest static void poisonedCandidateDoesNotPreventFollowingCandidate() {
        User actor=actor('poison',true,true);System.runAs(actor) {
            at(monday());Id run=bind(),a=createCase(false);Test.startTest();Id b=createCase(false),ca=cycle(a).Id,cb=cycle(b).Id;P11DeadlineProcessor.configFailureForTest.add(ca);
            at(monday().addHours(2));P11DeadlineProcessor.processCandidates(run,new List<Id>{ca,cb});System.assertEquals(1,[SELECT COUNT() FROM P11_Escalation__c WHERE Case__c=:b]);System.assertEquals('Configuration',[SELECT Outcome__c FROM P11_ProcessingAttempt__c WHERE Cycle__c=:ca].Outcome__c);Test.stopTest();
        }
    }
    @IsTest static void technicalAndOperationalPermissionsAndImmutableFacts() {
        User ops=actor('ops',true,false),tech=actor('tech',false,true);Id id,cycleId;P11CaseService.Command read;
        System.runAs(ops) { at(monday());id=createCase(false);cycleId=cycle(id).Id;read=command('READ',id);Boolean rejected=false;try { P11DeadlineProcessor.requestSweep(); } catch(P11DeadlineProcessor.ProcessingException ex) { rejected=true; }System.assert(rejected); }
        System.runAs(tech) {
            at(monday().addHours(2));Id run=bind();Boolean rejected=false;try { P11CaseService.execute(read); } catch(P11CaseService.P11Exception ex) { rejected=true; }System.assert(rejected);
            P11DeadlineProcessor.detect(run,cycleId);
            rejected=false;try { P11DeadlineProcessor.processScope(run,null,new List<Id>{cycleId}); } catch(P11DeadlineProcessor.ProcessingException ex) { rejected=true; }System.assert(rejected,'La entrada Batch no permite llamada directa.');
        }
        System.runAs(ops) {
            P11_Escalation__c fact=[SELECT Id,Due__c FROM P11_Escalation__c WHERE Case__c=:id];fact.Due__c=System.now();System.assert(!Database.update(fact,false).isSuccess());System.assert(!Database.delete(fact,false).isSuccess());System.assert(!Database.insert(new P11_Escalation__c(Case__c=id,Key__c=id+':fake'),false).isSuccess());
        }
    }
    @IsTest static void installerIsIdempotentAndOnlyOwnsItsRegisteredJobs() {
        User tech=actor('install',false,true);System.runAs(tech) {
            List<Id> first=P11DeadlineProcessor.install(),second=P11DeadlineProcessor.install();System.assertEquals(first,second);System.assertEquals(12,first.size());System.assert(P11DeadlineProcessor.health().contains('Nunca ejecutado'));
            P11DeadlineProcessor.stop();System.assertEquals('Stopped',P11DeadlineProcessor.registry(false).State__c);
        }
    }
    @IsTest static void candidateLocatorIncludesAtLeastTwoHundredCases() {
        User actor=actor('bulk',true,true);System.runAs(actor) {
            at(System.now().addDays(-30));bind();List<Case> rows=new List<Case>();for(Integer i=0;i<200;i++)rows.add(new Case(Subject='Incidencia ficticia: lote '+i,Description='Ficticio',Origin='Web',Priority='High',P11_Category__c='General',P11_CreateKey__c='e3bulk_'+i));insert rows;
            Set<Id> ids=new Map<Id,Case>(rows).keySet(),found=new Set<Id>();for(P11_ResolutionCycle__c cycle:[SELECT Id,Case__c FROM P11_ResolutionCycle__c WHERE Case__c IN :ids])found.add(cycle.Id);
            Test.startTest();Database.QueryLocatorIterator iterator=P11DeadlineBatch.candidates().iterator();while(iterator.hasNext())found.remove(iterator.next().Id);System.assertEquals(0,found.size(),'Ningún ciclo de los 200 casos queda fuera del locator.');System.assertEquals(10,P11DeadlineProcessor.SCOPE);Test.stopTest();
        }
    }
    @IsTest static void realBatchTransactionCreatesEscalations() {
        User actor=actor('batch',true,true);System.runAs(actor) {
            at(System.now().addDays(-30));Id run=bind(),id=createCase(false);
            P11DeadlineBatch.testFilter=new Set<Id>{cycle(id).Id};at(System.now());Test.startTest();P11DeadlineProcessor.requestSweep();Test.stopTest();
            Id active=P11DeadlineProcessor.registry(false).ActiveRun__c;P11_ProcessingRun__c result=[SELECT Status__c,Origin__c,JobId__c,Scanned__c,Failures__c,Detail__c FROM P11_ProcessingRun__c WHERE Id=:active];System.assertEquals('Succeeded',result.Status__c,result.Detail__c);System.assertEquals(1,result.Scanned__c);System.assertEquals(0,result.Failures__c);System.assertEquals(2,[SELECT COUNT() FROM P11_Escalation__c WHERE Case__c=:id]);System.assertEquals('Manual',result.Origin__c);System.assertEquals(18,result.JobId__c.length());
        }
    }
    @IsTest static void supervisionReadDoesNotClaimUninstalledProcessorIsCurrent() {
        User actor=actor('read',true,false);System.runAs(actor) {
            P11Supervision.Request r=new P11Supervision.Request();r.view='PROCESSING';System.assert(P11Supervision.read(new List<P11Supervision.Request>{r})[0].content.contains('No instalado'));
        }
    }
    @IsTest static void schedulerFrameworkEntryKeepsItsOriginAndDirectCallsFail() {
        User tech=actor('scheduled',false,true);System.runAs(tech) {
            at(monday());bind();Boolean rejected=false;
            try { new P11DeadlineSchedule().execute(null); } catch(P11DeadlineProcessor.ProcessingException ex) { rejected=true; }
            System.assert(rejected,'No se acepta una llamada directa como programador.');
            P11_Processor__c config=P11DeadlineProcessor.registry(false);
            Test.startTest();String jobName=P11DeadlineProcessor.jobName(0);Id job=System.schedule(jobName,'0 0 * * * ?',new P11DeadlineSchedule());
            config.Jobs__c=JSON.serialize(new Map<String,Object>{jobName=>String.valueOf(job)});config.State__c='Installed';P11DeadlineProcessor.writeRecord(config);Test.stopTest();
            Id runId=[SELECT ActiveRun__c FROM P11_Processor__c WHERE Id=:config.Id].ActiveRun__c;
            P11_ProcessingRun__c result=[SELECT Origin__c,TriggerId__c,JobId__c FROM P11_ProcessingRun__c WHERE Id=:runId];System.assertEquals('Scheduled',result.Origin__c);System.assertEquals(18,result.JobId__c.length());System.assertEquals(String.valueOf(job),result.TriggerId__c);
            // Framework execution in a test does not demonstrate autonomous operation in a live org.
        }
    }
    @IsTest static void agentCannotReadTeamProcessingOrInvokeTechnicalMechanism() {
        User agent=actor('restricted',false,false);
        insert new PermissionSetAssignment(AssigneeId=agent.Id,PermissionSetId=[SELECT Id FROM PermissionSet WHERE Name='P11_Agent'].Id);
        System.runAs(agent) {
            Boolean rejected=false;P11Supervision.Request r=new P11Supervision.Request();r.view='PROCESSING';
            try { P11Supervision.read(new List<P11Supervision.Request>{r}); } catch(P11CaseService.P11Exception ex) { rejected=true; }System.assert(rejected);
            rejected=false;try { P11DeadlineProcessor.install(); } catch(P11DeadlineProcessor.ProcessingException ex) { rejected=true; }System.assert(rejected);
        }
    }


    private static P11Supervision.Report readView(String name,Id cursor) {
        P11Supervision.Request r=new P11Supervision.Request();r.view=name;r.cursorId=cursor;return P11Supervision.read(new List<P11Supervision.Request>{r})[0];
    }
    @IsTest static void supervisionPaginatesResponseAndActiveCyclesWithoutOmissions() {
        User manager=actor('pages',true,false);System.runAs(manager) {
            at(monday());List<Case> rows=new List<Case>();for(Integer i=0;i<26;i++)rows.add(new Case(Subject='Incidencia ficticia: página '+i,Description='Ficticio',Origin='Web',Priority='High',P11_Category__c='General',P11_CreateKey__c='e3_page_'+i));insert rows;
            Test.startTest();P11Supervision.testCases=new Map<Id,Case>(rows).keySet();P11Supervision.Report first=readView('RESPONSE',null);System.assert(first.hasMore);System.assertNotEquals(null,first.nextCursor);System.assertEquals(25,first.content.countMatches('<p>'));
            P11Supervision.Report second=readView('RESPONSE',Id.valueOf(first.nextCursor));System.assert(!second.hasMore);System.assertEquals(null,second.nextCursor);System.assertEquals(1,second.content.countMatches('<p>'));
            first=readView('ACTIVE',null);System.assert(first.hasMore);second=readView('ACTIVE',Id.valueOf(first.nextCursor));System.assert(!second.hasMore);System.assertEquals(1,second.content.countMatches('<p>'));
            System.assert(readView('PAUSED',null).content.contains('No hay registros'));System.assert(readView('ESCALATIONS',null).content.contains('No hay registros'));
            Boolean invalid=false;try{readView('INVALID',null);}catch(P11CaseService.P11Exception ex){invalid=true;}System.assert(invalid);invalid=false;try{P11Supervision.read(null);}catch(P11CaseService.P11Exception ex){invalid=true;}System.assert(invalid);Test.stopTest();
        }
    }
    @IsTest static void supervisionExplainsLateHistoryRecoveryAndPausedWork() {
        User manager=actor('views',true,true);System.runAs(manager) {
            Datetime original=System.now().addDays(-30);at(original);Id run=bind(),active=createCase(false),late=createCase(true);Datetime due=cycle(late).Due__c;
            at(due.addMinutes(1));P11CaseService.execute(command('RESOLVE',late));at(original);Id paused=createCase(true);at(original.addMinutes(1));P11CaseService.execute(command('PAUSE',paused));Id cycleId=cycle(late).Id;P11Supervision.testCases=new Set<Id>{active,late,paused};
            Test.startTest();at(due.addMinutes(2));P11DeadlineProcessor.failOnce.add(cycleId);P11DeadlineProcessor.processCandidates(run,new List<Id>{cycleId});P11DeadlineProcessor.processCandidates(run,new List<Id>{cycleId});
            System.assert(readView('RESPONSE',null).content.contains('primera respuesta pendiente'));System.assert(readView('ACTIVE',null).content.contains('Primera respuesta: objetivo superado'));
            System.assert(readView('PAUSED',null).content.contains('En pausa'));System.assert(readView('BREACHED',null).content.contains('Resuelto'));
            System.assert(readView('ESCALATIONS',null).content.contains('Escalado registrado'));System.assert(readView('RUNS',null).content.unescapeHtml4().contains('Ejecución'));
            System.assert(readView('FAILURES',null).content.unescapeHtml4().contains('Recuperación vinculada al fallo anterior.'));System.assertNotEquals(null,readView('PROCESSING',null).content);Test.stopTest();
        }
    }
    @IsTest static void supervisionAgentScopeExcludesAnotherOwnersCase() {
        User a=actor('scopea',false,false),b=actor('scopeb',false,false);Id permission=[SELECT Id FROM PermissionSet WHERE Name='P11_Agent'].Id;
        insert new List<PermissionSetAssignment>{new PermissionSetAssignment(AssigneeId=a.Id,PermissionSetId=permission),new PermissionSetAssignment(AssigneeId=b.Id,PermissionSetId=permission)};
        List<GroupMember> members=new List<GroupMember>();for(Group queue:[SELECT Id FROM Group WHERE Type='Queue' AND DeveloperName IN ('P11_Acceso','P11_Tecnica','P11_Consulta','P11_General')])for(User u:new List<User>{a,b})members.add(new GroupMember(GroupId=queue.Id,UserOrGroupId=u.Id));insert members;
        String own,other;Set<Id> fixtureIds=new Set<Id>();System.runAs(a){at(monday());Id id=createCase(false);P11CaseService.execute(command('TAKE',id));own=[SELECT CaseNumber FROM Case WHERE Id=:id].CaseNumber;fixtureIds.add(id);}
        System.runAs(b){at(monday());Id id=createCase(false);P11CaseService.execute(command('TAKE',id));other=[SELECT CaseNumber FROM Case WHERE Id=:id].CaseNumber;fixtureIds.add(id);}
        System.runAs(a){P11Supervision.testCases=fixtureIds;Test.startTest();for(String view:new List<String>{'RESPONSE','ACTIVE'}){String content=readView(view,null).content;System.assert(content.contains(own));System.assert(!content.contains(other));}for(String view:new List<String>{'RUNS','FAILURES'}){Boolean denied=false;try{readView(view,null);}catch(P11CaseService.P11Exception ex){denied=true;}System.assert(denied);}Test.stopTest();}
    }
}
