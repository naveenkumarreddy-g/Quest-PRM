@RestResource(urlMapping='/SBQuoteLineService')
global without sharing class SBQuoteLineService {
    
    @HttpPost
    global static void deleteQuoteLines(List<String> qtLnIds) {
        System.debug('SBQuoteLineService:deleteQuoteLines ' + qtLnIds);
        if(qtLnIds.size() > 0){
            List<SBQQ__QuoteLine__c> qtLineLst =[SELECT Id FROM SBQQ__QuoteLine__c WHERE Id IN:qtLnIds];
            delete qtLineLst;
        }
    }  

}