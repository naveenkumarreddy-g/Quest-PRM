/**
 * Created by hmudunuri on 7/26/20.
 */

public without sharing class SBPriceExclusionRulesGridCtr {

    @AuraEnabled
    public static List<Price_Exclusion_Rule__c> queryPriceExclusionRules() {

        return [
                SELECT Id,
                        Name,
                        IsActive__c,
                        Rank__c,
            			Exclusion_Rule_Name__c,
                        Effective_End_Date__c,
                        Effective_Start_Date__c,
                        Product_Attribute__c,
            			Custom_Rule__c,
                        Custom_Rule_Value__c,
                        Value__c
                FROM    Price_Exclusion_Rule__c
        ];
    }

    @AuraEnabled
    public static List<Price_Exclusion_Entry__c> queryPriceExclusionRuleEntries(String priceRuleId) {

        return [
                SELECT Id, 
                    Name,
                    CreatedDate, 
                    Price_List__c, 
                    Price_Exclusion_Rule__c,
                    Price_List__r.Name
                FROM Price_Exclusion_Entry__c
                WHERE Price_Exclusion_Rule__c =:priceRuleId 
                ORDER BY Price_List__r.Name
        ];
    }

    @AuraEnabled
    public static void updatePriceExclusionRules(List<Price_Exclusion_Rule__c> priceCopyRules){
        update priceCopyRules;
    }

    @AuraEnabled
    public static void updatePriceExclusionRuleEntries(List<Price_Exclusion_Entry__c> priceCopyEntries){
        update priceCopyEntries;  
    }

    @AuraEnabled
    public static void deletePriceExclusionRule(String recordId){
        Price_Exclusion_Rule__c priceCopyRule = new Price_Exclusion_Rule__c();
        priceCopyRule.Id =recordId;
        delete priceCopyRule;  
    }

    @AuraEnabled
    public static void deletePriceExclusionRuleEntry(String recordId){
        Price_Exclusion_Entry__c priceCopyEntry = new Price_Exclusion_Entry__c();
        priceCopyEntry.Id =recordId;
        delete priceCopyEntry;  
    }
}