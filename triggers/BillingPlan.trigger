trigger BillingPlan on Billing_Plan__c (before insert, before update, after insert, after update) {
    if (MaintenanceMode.checkCPQ()) return;

    if(Trigger.isBefore && Trigger.isInsert){
       BillingPlanHandler.setBillingPlanDates(Trigger.New);
    }
    if(Trigger.isAfter && Trigger.isUpdate){
       BillingPlanHandler.sendBillPlanUpdateCal(Trigger.New, Trigger.OldMap);
    }
}