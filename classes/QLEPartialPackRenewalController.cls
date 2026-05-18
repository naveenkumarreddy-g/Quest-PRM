public class QLEPartialPackRenewalController {
    /**
     * Get Current quote line data
     */
    @AuraEnabled
    public static SBQQ__QuoteLine__c getData(String quoteLineId){
        System.debug('Id = ' + quoteLineId);

        return [SELECT Id, Name, SBQQ__ProductCode__c, SBQQ__Description__c, Quote_Line_Type__c, Product_Type2__c, Renewed_Asset__c
                FROM SBQQ__QuoteLine__c
                WHERE Id=:quoteLineId LIMIT 1];
    }


    /**
     * Get line children
     */
    @AuraEnabled
    public static List<SBQQ__QuoteLine__c> getLines(String quoteLineId) {
        try {
            List<SBQQ__QuoteLine__c> lines = [
                SELECT Id, Name, SBQQ__ProductCode__c, SBQQ__Description__c, Renewed_Asset__c, Quote_Line_Type__c, SBQQ__StartDate__c, SBQQ__EndDate__c, SBQQ__Quantity__c, SBQQ__NetPrice__c
                FROM SBQQ__QuoteLine__c
                WHERE SBQQ__RequiredBy__c = :quoteLineId
            ];

            return lines;

        }   catch (Exception e) {
            System.debug('Error: '+e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }

    /**
     * Partial Renew
     */
    @AuraEnabled
    public static boolean partialRenew(List<Id> deletes, List<Id> keeps, Id quoteId){
        try {
            
            System.debug('QLEPartialPackRenewalController.partialRenew :: delete = ' + deletes);            
            System.debug('QLEPartialPackRenewalController.partialRenew :: keeps = ' + keeps);

            List<SBQQ__QuoteLine__c> keeping  = new List<SBQQ__QuoteLine__c>();
            List<SBQQ__QuoteLine__c> removing = new List<SBQQ__QuoteLine__c>();

            //Remove the keep lines from the pack structure
            for(Id qId: keeps) {
                keeping.add(new SBQQ__QuoteLine__c(
                    Id=qId,
                    PartialPackRenewal__c=true,
                    SBQQ__RequiredBy__c = null,
                    SBQQ__OptionLevel__c = null,
                    SBQQ__OptionType__c = null,
                    SBQQ__ProductOption__c = null));
            }
            System.debug('QLEPartialPackRenewalController.partialRenew :: keeping = ' + keeping);
            
            // update the keeps
            update keeping;

            // delete lines
            for (Id dId: deletes) {
                removing.add(new SBQQ__QuoteLine__c(Id=dId));
            }
            System.debug('QLEPartialPackRenewalController.partialRenew :: removing = ' + removing);
            if (removing.size() > 0)
                delete removing;

            // update quote
            SBQQ__Quote__c quote = new SBQQ__Quote__c(Id=quoteId, PartialPackRenewal__c=true);
            update quote;
            
            return true;
        } catch (Exception e) {
            System.debug('Error: '+e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }
}