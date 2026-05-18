global class SBCreditNoteLinesPublishScheduler implements Schedulable {
    global void execute(SchedulableContext sc) {
        SBCreditNoteLinesPublishBatch batch = new SBCreditNoteLinesPublishBatch();
        Database.executeBatch(batch, 50);
    }
}