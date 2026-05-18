@isTest
public class SBPriceExclusionRulesGridCtrTest {
    
     @testSetup static void setup() 
     {
         Pricebook2 pricebook2Obj = new Pricebook2(
            Name = 'ACAD GOLD DISTR PRICING VZC',
            CurrencyIsoCode = 'USD',
            Description = 'ACAD GOLD DISTR PRICING VZC',
            Currency__c = 'USD',
            Effective_From__c = Date.valueOf('2010-09-30T00:00:00.000+0000'),
            Payment_Terms__c = 'Net 30',
            Siebel_Row_Id__c = '1-5J2BZ-5'
           );
         insert pricebook2Obj;
         
            Price_Exclusion_Rule__c price_exclusion_ruleObj = new Price_Exclusion_Rule__c(
            CurrencyIsoCode = 'USD',
            Custom_Rule_Value__c = 'Yes',
            Effective_End_Date__c = Date.valueOf('2099-12-07'),
            Effective_Start_Date__c = Date.valueOf('2020-12-07'),
            Product_Attribute__c = 'Product Family',
            Rank__c = 1,
            Value__c = '300',
            IsActive__c = true);
         insert price_exclusion_ruleObj;
         
         Price_Exclusion_Entry__c price_exclusion_entryObj = new Price_Exclusion_Entry__c(
            CurrencyIsoCode = 'USD',Price_List__c=pricebook2Obj.id,Price_Exclusion_Rule__c=price_exclusion_ruleObj.id);
         insert price_exclusion_entryObj;
     }
    @istest
    public static void queryPriceExclusionRulesTest(){
        
        List<Price_Exclusion_Rule__c> priceExclusionRule=  SBPriceExclusionRulesGridCtr.queryPriceExclusionRules();
        System.assertEquals(priceExclusionRule.size(), 1);
        
    }
     @istest
    public static void queryPriceExclusionRuleEntriesTest(){
        
        Price_Exclusion_Rule__c pER=           [SELECT Id,
                                                Name,
                                                IsActive__c,
                                                Rank__c,
                                                Effective_End_Date__c,
                                                Effective_Start_Date__c,
                                                Product_Attribute__c,
                                                Custom_Rule__c,
                                                Custom_Rule_Value__c,
                                                Value__c
                                        FROM    Price_Exclusion_Rule__c LIMIT 1];
        
      List<Price_Exclusion_Entry__c> priceExclusionEntry =  SBPriceExclusionRulesGridCtr.queryPriceExclusionRuleEntries(pER.id);
        
        System.assertEquals(priceExclusionEntry.size(), 1);
    }
    
    @isTest
     public static void updatePriceExclusionRulesTest(){
         
      List<Price_Exclusion_Rule__c> PriceExclusionRule=[Select id,Custom_Rule_Value__c FROM Price_Exclusion_Rule__c];
        
      SBPriceExclusionRulesGridCtr.updatePriceExclusionRules(PriceExclusionRule);
        
    }
    
     @isTest
     public static void updatePriceExclusionRuleEntriesTest(){
         
      List<Price_Exclusion_Entry__c> PriceExclusionEntry=[Select id,CurrencyIsoCode FROM Price_Exclusion_Entry__c];
        
      SBPriceExclusionRulesGridCtr.updatePriceExclusionRuleEntries(PriceExclusionEntry);
        
    }
     @isTest
     public static void deletePriceExclusionRuleTest(){
         
         List<Price_Exclusion_Rule__c> PriceExclusionRule=[Select id,Custom_Rule_Value__c FROM Price_Exclusion_Rule__c];
        
         SBPriceExclusionRulesGridCtr.deletePriceExclusionRule(PriceExclusionRule[0].id);
         List<Price_Exclusion_Rule__c> PriceExclusionRuleDelete=[Select id,Custom_Rule_Value__c FROM Price_Exclusion_Rule__c];
         System.assertEquals(PriceExclusionRuleDelete.size(), 0);
     }
    
     @isTest
     public static void deletePriceExclusionRuleEntryTest(){
         
         List<Price_Exclusion_Entry__c> PriceExclusionEntry=[Select id,CurrencyIsoCode FROM Price_Exclusion_Entry__c];
        
         SBPriceExclusionRulesGridCtr.deletePriceExclusionRuleEntry(PriceExclusionEntry[0].id);
         
         List<Price_Exclusion_Entry__c> PriceExclusionEntryDelete=[Select id,CurrencyIsoCode FROM Price_Exclusion_Entry__c];
         System.assertEquals(PriceExclusionEntryDelete.size(), 0);
        
    }
       

}