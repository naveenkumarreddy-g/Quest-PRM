global class SBEntitlementScheduleJob implements Schedulable {
    
    global void execute(SchedulableContext ctx) {
        SBEntitlementBatch entBatch = new SBEntitlementBatch();
        Database.executebatch(entBatch, 1);
    }

}