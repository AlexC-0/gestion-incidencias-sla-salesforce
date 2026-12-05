trigger P11ProcessingRunTrigger on P11_ProcessingRun__c (before insert, before update, before delete) {
    P11DeadlineProcessor.guard(Trigger.isDelete ? Trigger.old : Trigger.new, Trigger.isDelete, true);
}
