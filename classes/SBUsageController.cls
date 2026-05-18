public class SBUsageController {
    
    
   /**
    * @description : Returns Usage info for a given Id.
    * @param: Usage  Id
    * @return: Usage  Object
    */
    @AuraEnabled
    public static blng__Usage__c getUsageInfo(String usageSummaryId) {
        blng__Usage__c usage;
        try {
            if (String.isNotBlank(usageSummaryId)) {
                List<blng__UsageSummary__c> usageSummaries = [SELECT Id, blng__Account__c, blng__Order__c, blng__OrderProduct__c, blng__SummaryStartDate__c, blng__SummaryEndDate__c, blng__UnitOfMeasure__c, blng__MatchingId__c FROM blng__UsageSummary__c WHERE Id = :usageSummaryId];
                for (blng__UsageSummary__c usageSummary : usageSummaries) {
                    usage = new blng__Usage__c();
                    usage.blng__UsageSummary__c = usageSummary.Id;
                    usage.blng__Account__c = usageSummary.blng__Account__c;
                    usage.blng__Order__c = usageSummary.blng__Order__c;
                    usage.blng__OrderProduct__c = usageSummary.blng__OrderProduct__c;
                    usage.blng__UnitOfMeasure__c = usageSummary.blng__UnitOfMeasure__c;
                    usage.blng__MatchingId__c = usageSummary.blng__MatchingId__c;
                    usage.blng__StartDateTime__c = usageSummary.blng__SummaryStartDate__c;
                    usage.blng__EndDateTime__c = usageSummary.blng__SummaryEndDate__c;
                }
            }
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
        return usage;
    }

}