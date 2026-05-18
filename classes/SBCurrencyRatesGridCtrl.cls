/**
 * Created by hmudunuri on 7/26/20.
 */

public without sharing class SBCurrencyRatesGridCtrl {

    @AuraEnabled
    public static List<Currency_Rate__c> queryCurrencyRates() {

        return [
                SELECT Name,
                        Id,
                        Source_Currency_Code__c,
                        Target_Currency_Code__c,
                        Target_Price_Book__c,
                        Target_Price_Book__r.Name,
                        Effective_Start_Date__c,
                        Effective_End_Date__c,
                        IsActive__c,
                        International_Uplift__c,
                        Conversion_Rate__c
                FROM Currency_Rate__c ORDER BY Target_Currency_Code__c
        ];
    }

    @AuraEnabled
    public static List<Currency_Rate_Entry__c> queryCurrencyRateEntries(String rateId) {

        return [
                SELECT Id,
                        Name,
                        Currency_Rate__c,
                        Currency_Rate__r.Name,
                        Price_Book__c,
                        Price_Book__r.Name
                FROM Currency_Rate_Entry__c
                WHERE Currency_Rate__c =:rateId
                ORDER BY Price_Book__r.Name
        ];
    }

    @AuraEnabled
    public static void updateCurrencyRates(List<Currency_Rate__c> currencyRates){
        update currencyRates;
    }

    @AuraEnabled
    public static void updateCurrencyRateEntries(List<Currency_Rate_Entry__c> currencyRateEntries){
        update currencyRateEntries;  
    }

    @AuraEnabled
    public static void deleteCurrencyRate(String recordId){
        Currency_Rate__c currencyRate = new Currency_Rate__c();
        currencyRate.Id =recordId;
        delete currencyRate;  
    }

    @AuraEnabled
    public static void deleteCurrencyRateEntry(String recordId){
        Currency_Rate_Entry__c currencyRateEntry = new Currency_Rate_Entry__c();
        currencyRateEntry.Id =recordId;
        delete currencyRateEntry;  
    }
    
    @AuraEnabled
    public static Map<String, Object> validateCurrencyRateEntry(String requestData) {
		Map<String, Object> responseModel = new Map<String, Object>();
        Map<String, Object> requestModel = (Map<String, Object>) JSON.deserializeUntyped(requestData);
        String priceBook = (String)requestModel.get('priceBook');
        String currencyRate = (String)requestModel.get('currencyRate');
        List<Currency_Rate_Entry__c> existingEntries = [
                SELECT Id,
                        Name,
                        Currency_Rate__c,
                        Price_Book__c,
            			Price_Book__r.Name 
                FROM Currency_Rate_Entry__c
                WHERE Currency_Rate__c =:currencyRate AND Price_Book__c =: priceBook
        ];
        responseModel.put('success', true);
        if(existingEntries.size() > 0){
            responseModel.put('isValidate', false);
            String name = existingEntries.get(0).Price_Book__r.Name;
            responseModel.put('message', 'Entry with '+name+' already exists.');
        }else{
            responseModel.put('isValidate', true);
        }
        return responseModel;
    }

}