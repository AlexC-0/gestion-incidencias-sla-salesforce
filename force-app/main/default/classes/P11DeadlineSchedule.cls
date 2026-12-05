public without sharing class P11DeadlineSchedule implements Schedulable {
    public void execute(SchedulableContext context) { if(context==null)throw new P11DeadlineProcessor.ProcessingException('Entrada exclusiva del programador.');P11DeadlineProcessor.scheduled(context.getTriggerId()); }
}
