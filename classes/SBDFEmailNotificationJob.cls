global class SBDFEmailNotificationJob implements Schedulable {
    
    global void execute(SchedulableContext ctx) {
        SBDFEmailNotificationService.sendEmail();
    }

}