trigger P11EscalationTrigger on P11_Escalation__c (before insert, before update, before delete) {
    P11DeadlineProcessor.guard(Trigger.isDelete ? Trigger.old : Trigger.new, Trigger.isDelete, false);
}
