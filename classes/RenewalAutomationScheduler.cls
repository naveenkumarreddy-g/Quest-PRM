/**
 * Batch process scheduler to process auto renew reminders
 */
global class RenewalAutomationScheduler implements Schedulable {
    global void execute(SchedulableContext SC){
        RenewalAutomation.createBatch();
    }
}