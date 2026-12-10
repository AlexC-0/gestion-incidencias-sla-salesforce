@IsTest(SeeAllData=true)
private class P11ResolutionTest {
    private class FixedClock implements P11CaseService.Clock {
        private Datetime value; FixedClock(Datetime instant) { value=instant; }
        public Datetime nowValue() { return value; }
    }
    private static void at(Integer year,Integer month,Integer day,Integer hour,Integer minute,Integer second) { P11CaseService.clock=new FixedClock(Datetime.newInstanceGmt(year,month,day,hour,minute,second)); }
    private static User actor(String tag,String permission) {
        User row=new User(Alias=('p11'+tag).left(8),LastName='Actor ficticio '+tag,Email='p11-'+tag+'@example.invalid',Username='p11-'+EncodingUtil.convertToHex(Crypto.generateAesKey(128))+'@example.invalid',EmailEncodingKey='UTF-8',LanguageLocaleKey='en_US',LocaleSidKey='en_US',TimeZoneSidKey='America/Los_Angeles',ProfileId=[SELECT Id FROM Profile WHERE Name='Minimum Access - Salesforce'].Id);row.UserRoleId=[SELECT Id FROM UserRole WHERE DeveloperName=:permission].Id;insert row;
        insert new PermissionSetAssignment(AssigneeId=row.Id,PermissionSetId=[SELECT Id FROM PermissionSet WHERE Name=:permission].Id);
        List<GroupMember> groups=new List<GroupMember>();for(Group queue:[SELECT Id FROM Group WHERE Type='Queue' AND DeveloperName IN ('P11_Acceso','P11_Tecnica','P11_Consulta','P11_General')])groups.add(new GroupMember(GroupId=queue.Id,UserOrGroupId=row.Id));insert groups;return row;
    }
    private static P11CaseService.Command command(String op,Id caseId) {
        P11CaseService.Command c=new P11CaseService.Command();c.operation=op;c.caseId=caseId;c.requestKey='e2_'+EncodingUtil.convertToHex(Crypto.generateAesKey(128));c.content='Explicación ficticia.';if(caseId!=null)c.expectedVersion=[SELECT P11_Version__c FROM Case WHERE Id=:caseId].P11_Version__c;return c;
    }
    private static Id createCase() {
        P11CaseService.Command c=command('CREATE',null);c.subject='Incidencia ficticia: resolución';c.description='Datos ficticios.';c.category='Acceso';c.priority='High';Id id=P11CaseService.execute(c).caseId;P11CaseService.execute(command('TAKE',id));return id;
    }
    private static Id ready() { Id id=createCase();P11CaseService.execute(command('RESPOND',id));return id; }
    private static P11_ResolutionCycle__c cycle(Id caseId) { Id id=[SELECT P11_ActiveCycle__c FROM Case WHERE Id=:caseId].P11_ActiveCycle__c;List<P11_ResolutionCycle__c> rows=Database.query('SELECT '+P11CaseService.CYCLE_COLUMNS+' FROM P11_ResolutionCycle__c WHERE Id=:id');return rows[0]; }
    private static void reject(P11CaseService.Command c) { Boolean rejected=false;try { P11CaseService.execute(c); } catch(P11CaseService.P11Exception ex) { rejected=true; }System.assert(rejected,'La actuación debía ser rechazada: '+c.operation); }
    @IsTest static void resolutionRequiresResponseAndContent() {
        User agent=actor('rules','P11_Agent');System.runAs(agent) {
            at(2026,12,7,8,0,0);Id id=createCase();reject(command('RESOLVE',id));P11CaseService.execute(command('RESPOND',id));P11CaseService.Command c=command('RESOLVE',id);c.content=' ';reject(c);System.assertEquals('Active',cycle(id).State__c);System.assertEquals(0,[SELECT COUNT() FROM P11_Evidence__c WHERE Case__c=:id AND Kind__c='RESOLVE']);
        }
    }
    @IsTest static void resolutionBoundaryAndLateResult() {
        User agent=actor('boundary','P11_Agent');System.runAs(agent) {
            at(2026,12,7,8,0,0);Id punctual=ready();at(2026,12,7,16,0,59);P11CaseService.Command c=command('RESOLVE',punctual);P11CaseService.execute(c);P11CaseService.execute(c);
            P11_ResolutionCycle__c first=cycle(punctual);System.assert(first.OnTime__c);System.assertEquals(Datetime.newInstanceGmt(2026,12,7,16,0,59),first.ResolvedOriginal__c);System.assertEquals(Datetime.newInstanceGmt(2026,12,7,16,0,0),first.ResolvedEffective__c);System.assertEquals(agent.Id,first.ResolvedActor__c);System.assert([SELECT IsClosed FROM Case WHERE Id=:punctual].IsClosed);System.assertEquals(1,[SELECT COUNT() FROM P11_Evidence__c WHERE Case__c=:punctual AND Kind__c='RESOLVE']);
            at(2026,12,7,8,0,0);Id late=ready();at(2026,12,7,16,1,0);P11CaseService.execute(command('RESOLVE',late));System.assert(cycle(late).Breached__c);System.assertEquals(false,cycle(late).OnTime__c);
        }
    }
    @IsTest static void pauseResumeAcrossHolidayUsesOnlyBusinessTime() {
        User agent=actor('holiday','P11_Agent');System.runAs(agent) {
            at(2026,12,7,8,0,0);Id id=ready();Datetime initial=cycle(id).Due__c;at(2026,12,7,10,0,0);P11CaseService.Command pause=command('PAUSE',id);pause.pauseReason='PendingCustomer';P11CaseService.execute(pause);P11CaseService.execute(pause);System.assertEquals(7200000,cycle(id).ConsumedMs__c);P11CaseService.Command duplicate=command('PAUSE',id);duplicate.pauseReason='PendingCustomer';reject(duplicate);
            at(2026,12,9,9,0,0);P11CaseService.execute(command('RESUME',id));P11_ResolutionCycle__c resumed=cycle(id);System.assertEquals(initial,resumed.InitialDue__c);System.assertEquals(25200000,resumed.PausedMs__c);System.assertEquals(Datetime.newInstanceGmt(2026,12,9,15,0,0),resumed.Due__c);System.assertEquals(7200000,resumed.ConsumedMs__c);
            at(2026,12,9,15,0,0);P11CaseService.execute(command('RESOLVE',id));System.assert(cycle(id).OnTime__c);
        }
    }
    @IsTest static void pauseAcrossWeekendAndOutsideWorkingHours() {
        User agent=actor('weekend','P11_Agent');System.runAs(agent) {
            at(2026,12,4,8,0,0);Id id=ready();at(2026,12,4,14,0,0);P11CaseService.Command c=command('PAUSE',id);c.pauseReason='InternalDependency';P11CaseService.execute(c);at(2026,12,7,8,0,0);P11CaseService.execute(command('RESUME',id));System.assertEquals(7200000,cycle(id).PausedMs__c);System.assertEquals(Datetime.newInstanceGmt(2026,12,7,10,0,0),cycle(id).Due__c);
            Test.startTest();at(2026,12,4,15,0,0);Id outside=ready();Datetime due=cycle(outside).Due__c;at(2026,12,4,17,0,0);c=command('PAUSE',outside);c.pauseReason='PendingCustomer';P11CaseService.execute(c);at(2026,12,6,12,0,0);P11CaseService.execute(command('RESUME',outside));System.assertEquals(0,cycle(outside).PausedMs__c);System.assertEquals(due,cycle(outside).Due__c);Test.stopTest();
        }
    }
    @IsTest static void invalidPausesAndStickyBreach() {
        User manager=actor('latepause','P11_Supervisor');System.runAs(manager) {
            at(2026,12,7,8,0,0);Id id=createCase();P11CaseService.Command p=command('PAUSE',id);p.pauseReason='PendingCustomer';reject(p);P11CaseService.execute(command('RESPOND',id));p=command('PAUSE',id);p.pauseReason='Other';reject(p);p.pauseReason='PendingCustomer';p.content='';reject(p);reject(command('RESUME',id));
            at(2026,12,7,16,1,0);p=command('PAUSE',id);p.pauseReason='PendingCustomer';reject(p);P11CaseService.Command change=command('CHANGE_PRIORITY',id);change.newPriority='Low';P11CaseService.execute(change);System.assert(cycle(id).Breached__c);System.assertEquals(28800000,cycle(id).BudgetMs__c);P11CaseService.execute(command('RESOLVE',id));System.assertEquals(false,cycle(id).OnTime__c);System.assert(cycle(id).Breached__c);
        }
    }
    @IsTest static void reopenCreatesNewCycleWithoutChangingHistoricalFacts() {
        User manager=actor('reopen','P11_Supervisor');System.runAs(manager) {
            at(2026,12,7,8,0,0);Id id=ready();Datetime response=[SELECT P11_RespondedAt__c FROM Case WHERE Id=:id].P11_RespondedAt__c;P11CaseService.Command change=command('CHANGE_PRIORITY',id);change.newPriority='Low';P11CaseService.execute(change);System.assertEquals(28800000,cycle(id).BudgetMs__c);
            P11CaseService.execute(command('RESOLVE',id));P11_ResolutionCycle__c old=cycle(id);String snapshot=JSON.serialize(old);P11CaseService.Command noReason=command('REOPEN',id);noReason.content='';reject(noReason);
            P11CaseService.Command closedChange=command('CHANGE_PRIORITY',id);closedChange.newPriority='Medium';P11CaseService.execute(closedChange);
            Test.startTest();at(2026,12,9,8,0,0);P11CaseService.Command reopen=command('REOPEN',id);P11CaseService.execute(reopen);P11CaseService.execute(reopen);P11_ResolutionCycle__c second=cycle(id);System.assertEquals(2,second.Sequence__c);System.assertEquals(57600000,second.BudgetMs__c);System.assertEquals(response,[SELECT P11_RespondedAt__c FROM Case WHERE Id=:id].P11_RespondedAt__c);Id oldCycleId=old.Id;List<P11_ResolutionCycle__c> preserved=Database.query('SELECT '+P11CaseService.CYCLE_COLUMNS+' FROM P11_ResolutionCycle__c WHERE Id=:oldCycleId');System.assertEquals(snapshot,JSON.serialize(preserved[0]));
            P11CaseService.execute(command('RESOLVE',id));P11CaseService.execute(command('REOPEN',id));System.assertEquals(3,cycle(id).Sequence__c);System.assertEquals(3,[SELECT COUNT() FROM P11_ResolutionCycle__c WHERE Case__c=:id]);Test.stopTest();
        }
    }
    @IsTest static void ownerCannotReopenOrChangePriorityAndOutsiderCannotResolve() {
        User owner=actor('own','P11_Agent'),other=actor('other','P11_Agent');Id id;
        System.runAs(owner) { at(2026,12,7,8,0,0);id=ready();P11CaseService.Command c=command('CHANGE_PRIORITY',id);c.newPriority='Low';reject(c); }
        System.runAs(other) { P11CaseService.Command c=new P11CaseService.Command();c.operation='RESOLVE';c.caseId=id;c.expectedVersion=3;c.requestKey='unauthorized_resolve';c.content='Intento ajeno ficticio.';reject(c); }
        System.runAs(owner) { P11CaseService.execute(command('RESOLVE',id));reject(command('REOPEN',id)); }
    }
    @IsTest static void staleScreensAndDirectChangesCannotReplaceFacts() {
        User agent=actor('protected','P11_Agent');System.runAs(agent) {
            at(2026,12,7,8,0,0);Id id=ready();P11CaseService.Command stale=command('RESOLVE',id),pause=command('PAUSE',id);pause.pauseReason='PendingCustomer';P11CaseService.execute(pause);reject(stale);
            P11_ResolutionCycle__c c=cycle(id);c.Due__c=System.now().addDays(100);System.assertEquals(false,Database.update(c,false).isSuccess());System.assertEquals(false,Database.delete(c,false).isSuccess());System.assertEquals(false,Database.insert(new P11_ResolutionCycle__c(Case__c=id,Key__c='forged_cycle',Sequence__c=99),false).isSuccess());Case row=new Case(Id=id,P11_ActiveCycle__c=null);System.assertEquals(false,Database.update(row,false).isSuccess());
            Integer facts=[SELECT COUNT() FROM P11_Evidence__c WHERE Case__c=:id];Decimal version=[SELECT P11_Version__c FROM Case WHERE Id=:id].P11_Version__c;P11CaseService.rejectEvidenceForTest=true;Boolean rejected=false;try { P11CaseService.execute(command('RESUME',id)); } catch(P11CaseService.P11Exception ex) { rejected=true; }finally { P11CaseService.rejectEvidenceForTest=false; }System.assert(rejected);System.assertEquals('Paused',cycle(id).State__c);System.assertEquals(version,[SELECT P11_Version__c FROM Case WHERE Id=:id].P11_Version__c);System.assertEquals(facts,[SELECT COUNT() FROM P11_Evidence__c WHERE Case__c=:id]);
        }
    }
    @IsTest static void pauseAtDeadlineAndResolutionWhilePaused() {
        User agent=actor('zerobudget','P11_Agent');System.runAs(agent) {
            at(2026,12,7,8,0,0);Id id=ready();at(2026,12,7,16,0,59);P11CaseService.Command c=command('PAUSE',id);c.pauseReason='PendingCustomer';P11CaseService.execute(c);at(2026,12,9,8,0,0);P11CaseService.execute(command('RESOLVE',id));System.assert(cycle(id).OnTime__c);System.assertEquals('Resolved',cycle(id).State__c);System.assertEquals(28800000,cycle(id).ConsumedMs__c);
        }
    }
    @IsTest static void daylightSavingPauseKeepsNativeCalendarAuthority() {
        User agent=actor('dst','P11_Agent');System.runAs(agent) {
            at(2026,3,27,8,0,0);Id id=ready();at(2026,3,27,14,0,0);P11CaseService.Command c=command('PAUSE',id);c.pauseReason='InternalDependency';P11CaseService.execute(c);at(2026,3,30,7,0,0);P11CaseService.execute(command('RESUME',id));System.assertEquals(Datetime.newInstanceGmt(2026,3,30,9,0,0),cycle(id).Due__c);
            Test.startTest();at(2026,10,23,7,0,0);Id winter=ready();at(2026,10,23,13,0,0);c=command('PAUSE',winter);c.pauseReason='InternalDependency';P11CaseService.execute(c);at(2026,10,26,8,0,0);P11CaseService.execute(command('RESUME',winter));System.assertEquals(Datetime.newInstanceGmt(2026,10,26,10,0,0),cycle(winter).Due__c);Test.stopTest();
        }
    }
    @IsTest static void reassignmentPreservesTargetsAndAppliedPolicy() {
        User manager=actor('transfer','P11_Supervisor'),agent=actor('target','P11_Agent');System.runAs(manager) {
            at(2026,12,7,8,0,0);Id id=ready();P11_ResolutionCycle__c beforeCycle=cycle(id);P11CaseService.Command c=command('REASSIGN',id);c.newOwnerId=agent.Id;try{P11CaseService.execute(c);}catch(P11CaseService.P11Exception ex){System.assert(false,P11CaseService.lastDmlDiagnostic);}P11_ResolutionCycle__c afterCycle=cycle(id);System.assertEquals(beforeCycle.Due__c,afterCycle.Due__c);System.assertEquals(beforeCycle.InitialDue__c,afterCycle.InitialDue__c);System.assertEquals(beforeCycle.BudgetMs__c,afterCycle.BudgetMs__c);System.assertEquals(beforeCycle.PolicySnapshot__c,afterCycle.PolicySnapshot__c);System.assertEquals(beforeCycle.CalendarSnapshot__c,afterCycle.CalendarSnapshot__c);
        }
    }
}
