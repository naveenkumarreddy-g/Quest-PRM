/**
 * Created by Rajesh Mudunuri on 7/1/20.
 */

public without sharing class SBOpportunityCurrencySelector {

    public static List<CurrencyType> queryCurrencyTypes(){

        return [SELECT Id,
                IsoCode,
                IsActive
        FROM CurrencyType ORDER BY IsoCode];
    }

    public static List<SBQQ__Quote__c> queryPrimaryQuote(String opportunityId) {

        return [
                SELECT Id,
                        SBQQ__Primary__c,SBQQ__Status__c,Quote_Source__c
                FROM SBQQ__Quote__c
                WHERE SBQQ__Opportunity2__c = :opportunityId
        ];
    }

    public static List<SBQQ__Quote__c> queryOpportunityQuotes(String opportunityId) {

        return [
                SELECT Id,
                        Name,
                        SBQQ__Primary__c,
                        SBQQ__Type__c
                FROM SBQQ__Quote__c
                WHERE
                        SBQQ__Opportunity2__c = :opportunityId
                ORDER BY SBQQ__Primary__c DESC,Name
        ];
    }

    public static List<SBQQ__QuoteLine__c> queryQuoteLines(String quoteId) {

        return [
                SELECT Id,
                        Name,
                        SBQQ__Product__c,
                        SBQQ__ProductCode__c,
                        SBQQ__Quantity__c,
                        SBQQ__PricebookEntryId__c
                FROM SBQQ__QuoteLine__c
                WHERE SBQQ__Quote__c = :quoteId
        ];
    }

    public static List<PricebookEntry> queryPricebookEntries(Set<Id> productIds, String priceBookId){

        return[SELECT Id,
                Pricebook2Id,
                Product2Id,
                UnitPrice
        FROM PricebookEntry
        WHERE Pricebook2Id =:priceBookId AND Product2Id =:productIds and IsActive =TRUE];
    }

    public static DatedConversionRate[] queryDatedExchangeEntry(String currencyCode) {

        return [
                SELECT Id,
                        IsoCode,
                        StartDate,
                        NextStartDate,
                        ConversionRate
                FROM DatedConversionRate
                WHERE IsoCode =: currencyCode AND
                StartDate <= TODAY
                ORDER BY StartDate DESC
                LIMIT 1
        ];
    }
}