global class GlobalQ2CJSButtonUtility {
    webService static boolean isIAMOrgOnQuoteWithSIMOrSTSProduct(String quoteId,String quoteBillToLegalEntity){
        boolean quoteMeetsCriteria = false;
        if(isOneIdentityOrgOnQuote(quoteBillToLegalEntity) && isQuoteWithSIMOrSTSProducts(quoteId)){
            quoteMeetsCriteria = true;
        }
        return quoteMeetsCriteria;
    }
    webService static boolean isOneIdentityOrgOnQuote(String quoteBillToLegalEntity){
        boolean matchingQuote = false;
        if(quoteBillToLegalEntity.containsIgnoreCase('1425 - United States') ||
                quoteBillToLegalEntity.containsIgnoreCase('1466 - Public Sector') ||
                quoteBillToLegalEntity.containsIgnoreCase('1444 - Canada') ||
                quoteBillToLegalEntity.containsIgnoreCase('1467 - Ireland') ||
                quoteBillToLegalEntity.containsIgnoreCase('1764 - Brazil')
                ){
            matchingQuote = true;
        }
        return matchingQuote;

    }
    webService static boolean isQuoteWithSIMOrSTSProducts(Id quoteId){
        boolean quoteMeetsCriteria = false;
        for(SBQQ__QuoteLine__c quoteLine: [select Id,SBQQ__Product__c,SBQQ__Product__r.Product_Division__c from SBQQ__QuoteLine__c where SBQQ__Quote__c=:quoteId AND (SBQQ__Product__r.Product_Division__c ='SIM' OR SBQQ__Product__r.Product_Division__c ='STS') limit 1 ]){
            quoteMeetsCriteria = true;
        }

        return quoteMeetsCriteria;

    }
}