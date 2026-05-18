/**
 * Created by hmudunuri on 8/4/20.
 */

public without sharing class SBSubmitForApprovalCtrl {

    @AuraEnabled
    public static SBQQ__Quote__c getLostRevenueDetails(String quoteId){
        
       return SBQuoteRenewalRevenueService.calculateLostRevenue(quoteId);
    }
    
    @AuraEnabled
    public static Object validateQuoteLines(String quoteId) {
        Object obj =  SBQuoteValidator.validateQuoteLines(quoteId);
        System.debug(LoggingLevel.DEBUG,'SBSubmitForApprovalCtrl errors  ' + obj);
        return obj;
    }
}