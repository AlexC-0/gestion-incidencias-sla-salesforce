public without sharing class P11DeadlineBatch implements Database.Batchable<SObject> {
    private Id runId;
    @TestVisible private static Set<Id> testFilter;
    private Set<Id> testSubset;
    public P11DeadlineBatch(Id processingRun) { runId=processingRun;if(Test.isRunningTest()&&testFilter!=null)testSubset=new Set<Id>(testFilter); }
    public Database.QueryLocator start(Database.BatchableContext context) {
        P11DeadlineProcessor.verifyBatch(runId,context.getJobId());
        return candidateQuery(testSubset);
    }
    @TestVisible private static Database.QueryLocator candidates() {
        return candidateQuery(null);
    }
    private static Database.QueryLocator candidateQuery(Set<Id> subset) {
        P11DeadlineProcessor.requireTechnical();if(Test.isRunningTest()&&subset!=null)return Database.getQueryLocator([SELECT Id FROM P11_ResolutionCycle__c WHERE Id IN :subset ORDER BY Case__c,Id]);
        // SeeAllData is needed for native calendars; test jobs must not consume live operational cases.
        if(Test.isRunningTest()){Id creator=UserInfo.getUserId();return Database.getQueryLocator([SELECT Id FROM P11_ResolutionCycle__c WHERE Case__r.P11_Version__c!=null AND Case__r.CreatedById=:creator ORDER BY Case__c,Id]);}
        return Database.getQueryLocator([SELECT Id FROM P11_ResolutionCycle__c WHERE Case__r.P11_Version__c!=null ORDER BY Case__c,Id]);
    }
    public void execute(Database.BatchableContext context,List<SObject> scope) {
        List<Id> ids=new List<Id>();for(SObject row:scope)ids.add(row.Id);P11DeadlineProcessor.processScope(runId,context.getJobId(),ids);
    }
    public void finish(Database.BatchableContext context) { P11DeadlineProcessor.finish(runId,context.getJobId()); }
}
