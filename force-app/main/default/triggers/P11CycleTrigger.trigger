trigger P11CycleTrigger on P11_ResolutionCycle__c (before insert, before update, before delete) {
    if (Trigger.isDelete) for (P11_ResolutionCycle__c row : Trigger.old) row.addError('Los ciclos y sus resultados históricos se conservan.');
    else P11CaseService.guardCycles(Trigger.new,Trigger.isInsert);
}
