public with sharing class QuoteLineSettingsController {
    public QuoteLineSettingsController() {}

    public class QuoteWrp{
        @AuraEnabled public String id{get;set;}
        @AuraEnabled public String name{get;set;}
        @AuraEnabled public String quoteType{get;set;}
        @AuraEnabled public Boolean isRenewalQuote{get;set;}
    }

    @AuraEnabled
    public static string getQuoteData(String reqDataStr){

        System.debug('QuoteLineSettingsController:getQuoteData:reqDataStr: '+reqDataStr);
        Map<String,Object> reqData = (Map<String,Object>) JSON.deserializeUntyped(reqDataStr);
        
        System.debug('QuoteLineSettingsController:getQuoteData:reqData: '+reqData);
        String quoteId = String.valueOf(reqData.get('quoteId'));

        Map<String,Object> res = new Map<String,Object>();

        List<SBQQ__Quote__c> quoteObjList = [SELECT Id, is_Renewal_Quote__c, SBQQ__Type__c, Name FROM SBQQ__Quote__c WHERE id=: quoteId];
        
        QuoteWrp quoteWrpObj = new QuoteWrp();
        if(!quoteObjList.isEmpty()){
            for(SBQQ__Quote__c quoteObj : quoteObjList){
                quoteWrpObj.id = quoteObj.Id;
                quoteWrpObj.quoteType = quoteObj.SBQQ__Type__c;
                quoteWrpObj.name = quoteObj.Name;
                quoteWrpObj.isRenewalQuote = quoteWrpObj.quoteType == 'Renewal' ? true : false;
            }
        }
        res.put('quoteData',quoteWrpObj);
        res.put('status',true);
        return JSON.serializePretty(res, true);
    }
}