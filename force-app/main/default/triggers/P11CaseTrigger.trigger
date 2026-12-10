trigger P11CaseTrigger on Case (before insert, after insert, before update, before delete) {
    if (Trigger.isDelete) {
        for (Case row : Trigger.old) row.addError('Los casos y sus evidencias deben conservarse.');
    } else if (Trigger.isBefore && Trigger.isInsert) {
        P11CaseService.initialize(Trigger.new);
    } else if (Trigger.isBefore) {
        P11CaseService.guardChanges(Trigger.new,Trigger.oldMap);
    } else {
        P11CaseService.created();
    }
}

