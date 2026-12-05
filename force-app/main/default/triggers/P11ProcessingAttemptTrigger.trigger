trigger P11ProcessingAttemptTrigger on P11_ProcessingAttempt__c (before insert, before update, before delete) {
    P11DeadlineProcessor.guard(Trigger.isDelete ? Trigger.old : Trigger.new, Trigger.isDelete, false);
}
