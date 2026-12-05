trigger P11ProcessorTrigger on P11_Processor__c (before insert, before update, before delete) {
    P11DeadlineProcessor.guard(Trigger.isDelete ? Trigger.old : Trigger.new, Trigger.isDelete, true);
}
