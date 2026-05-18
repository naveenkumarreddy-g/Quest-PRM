/**
 * Created by hmudunuri on 7/26/20.
 */

public without sharing class SBPriceRulesGridCtrl {

    @AuraEnabled
    public static List<Price_Copy_Rule__c> queryPriceCopyRules() {

        return [
                SELECT Id,
                        Name,
                        CurrencyIsoCode,
                        Discount_Operator__c,
                        Discount_Uplift__c,
                        Discount_Type__c,
                        Rank__c,
            			Rule_Name__c,
                        Effective_End_Date__c,
                        Effective_Start_Date__c,
                        Product_Attribute__c,
                        Custom_Rule__c,
                        Custom_Rule_Value__c,
                        Value__c,
            			IsActive__c 
                FROM Price_Copy_Rule__c ORDER BY Rank__c
        ];
    }

    @AuraEnabled
    public static List<Price_Copy_Entry__c> queryPriceCopyEntries(String priceRuleId) {

        return [
                SELECT Id, 
                    Name,
                    CreatedDate, 
                    Price_List__c, 
                    Price_Copy_Rule__c,
                    Price_List__r.Name
                FROM Price_Copy_Entry__c
                WHERE Price_Copy_Rule__c =:priceRuleId 
                ORDER BY Price_List__r.Name
        ];
    }

    @AuraEnabled
    public static void updatePriceRules(List<Price_Copy_Rule__c> priceCopyRules){
        update priceCopyRules;
    }

    @AuraEnabled
    public static void updatePriceCopyEntries(List<Price_Copy_Entry__c> priceCopyEntries){
        update priceCopyEntries;  
    }

    @AuraEnabled
    public static void deletePriceCopyRule(String recordId){
        Price_Copy_Rule__c priceCopyRule = new Price_Copy_Rule__c();
        priceCopyRule.Id =recordId;
        delete priceCopyRule;  
    }

    @AuraEnabled
    public static void deletePriceCopyEntry(String recordId){
        Price_Copy_Entry__c priceCopyEntry = new Price_Copy_Entry__c();
        priceCopyEntry.Id =recordId;
        delete priceCopyEntry;  
    }
}