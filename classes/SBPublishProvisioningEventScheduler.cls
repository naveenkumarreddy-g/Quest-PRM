global class SBPublishProvisioningEventScheduler implements Schedulable {

    global void execute(SchedulableContext ctx) {
        SBPublishProvisioningEventBatchJob entBatch = new SBPublishProvisioningEventBatchJob();
        Database.executebatch(entBatch, 1);
    }
    
}