public without sharing class P11DeadlineSchedule implements Schedulable {
    public void execute(SchedulableContext context) { P11DeadlineProcessor.scheduled(context.getTriggerId()); }
}
