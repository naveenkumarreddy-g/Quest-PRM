@istest
public class SBPriceRulesGridCtrlTest {
    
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
         
          Price_Copy_Rule__c price_copy_ruleObj = new Price_Copy_Rule__c(
            CurrencyIsoCode = 'USD',
            Discount_Operator__c = '+',
            Discount_Type__c = 'Percentage',
            Discount_Uplift__c = 25,
            Effective_End_Date__c = Date.valueof('2120-12-31'),
            Effective_Start_Date__c = Date.valueof('2020-12-05'),
            Product_Attribute__c = 'Entire Pricelist',
            Rank__c = 3,
            IsActive__c = true,
            Product_Attribute_Condition__c = 'AND');
        insert price_copy_ruleObj;
         
         Price_Copy_Entry__c price_copy_entryObj = new Price_Copy_Entry__c(
             CurrencyIsoCode = 'USD',Price_Copy_Rule__c=price_copy_ruleObj.id,
             Price_List__c = pricebook2Obj.id);
         insert price_copy_entryObj;
         
     }
    
    @istest
    public static void queryPriceCopyRulesTest()
    {
                  
            Test.startTest();
            List<Price_Copy_Rule__c> Listprice=SBPriceRulesGridCtrl.queryPriceCopyRules();
            Test.stopTest();
    }

     @istest
    public static void queryPriceCopyEntriesTest()
    {
                  Price_Copy_Rule__c Pricecopy=[Select id from Price_Copy_Rule__c LIMIT 1];
            Test.startTest();
            List<Price_Copy_Entry__c> Listprice=SBPriceRulesGridCtrl.queryPriceCopyEntries(Pricecopy.id);
            Test.stopTest();
    }
    
     @istest
    public static void updatePriceRulesTest()
    {
             List<Price_Copy_Rule__c> Pricecopy=[Select id from Price_Copy_Rule__c ];
            Test.startTest();
           SBPriceRulesGridCtrl.updatePriceRules(Pricecopy);
            Test.stopTest();
    }
    
    @istest
     public static void updatePriceCopyEntriesTest()
    {
             List<Price_Copy_Entry__c> Pricecopy=[Select id from Price_Copy_Entry__c ];
            Test.startTest();
           SBPriceRulesGridCtrl.updatePriceCopyEntries(Pricecopy);
            Test.stopTest();
    }
    
     @istest
     public static void deletePriceCopyEntryTest()
    {
             List<Price_Copy_Entry__c> Pricecopy=[Select id from Price_Copy_Entry__c ];
            Test.startTest();
           SBPriceRulesGridCtrl.deletePriceCopyEntry(Pricecopy[0].id);
            Test.stopTest();
    }
    
     @istest
    public static void deletePriceCopyRuleTest()
    {
             List<Price_Copy_Rule__c> Pricecopy=[Select id from Price_Copy_Rule__c ];
            Test.startTest();
           SBPriceRulesGridCtrl.deletePriceCopyRule(Pricecopy[0].id);
            Test.stopTest();
    }


}