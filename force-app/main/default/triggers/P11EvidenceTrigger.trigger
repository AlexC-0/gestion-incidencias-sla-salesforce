trigger P11EvidenceTrigger on P11_Evidence__c (before insert, before update, before delete) {
    if (Trigger.isInsert) P11CaseService.guardEvidence(Trigger.new);
    else for (P11_Evidence__c row : Trigger.isDelete ? Trigger.old : Trigger.new) row.addError('La evidencia histórica es inmutable.');
}
