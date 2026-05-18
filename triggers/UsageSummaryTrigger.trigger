trigger UsageSummaryTrigger on blng__UsageSummary__c (before insert) {
      if (Trigger.isBefore){
        if (Trigger.isInsert){
           SBUsageSummaryTriggerHandler.setMatchingIds(Trigger.New);
        }
      }
}