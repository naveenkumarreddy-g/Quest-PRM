@isTest
public class SBPAExclusionConfigDomainTest
{
    @testSetup static void setup() 
     {
          Pricebook2 standardPricebook = new Pricebook2(
            //Id = Test.getStandardPricebookId(),
            IsActive = true,
            name='testpricebook'
        );
          insert standardPricebook;
         
         Product2 product2Obj = new Product2(
             Name = 'TOD-TOD-PB',
             ProductCode = 'TOD-TOD-PB',
             Description = 'TOAD FOR ORACLE BASE EDITION PER SEAT LICENSE/MAINT',
             IsActive = true,
             Family = 'License',
             CurrencyIsoCode = 'USD',
             ExternalId = 'TOD-TOD-PB',
             End_Date__c = Date.valueOf('2199-12-31'),
             Siebel_Row_Id__c = '1+1TG5+1',
             Start_Date__c = Date.valueOf('1900-01-01'),
             Track_as_Asset__c = true,
             SBQQ__AssetConversion__c = 'One per quote line',
             SBQQ__ConfigurationEvent__c = 'Always',
             SBQQ__ConfigurationType__c = 'Allowed',
             SBQQ__DefaultQuantity__c = 1,
             SBQQ__DescriptionLocked__c = true,
             SBQQ__OptionSelectionMethod__c = 'Click',
             SBQQ__QuantityEditable__c = true,
             Default_Delivery_Method__c = 'Electronic',
             Delivery_Method__c = 'Electronic and Physical',
             Maintenance_Duration__c = 12,
             Product_Division__c = 'IM',
             Product_Group__c = 'TOAD FOR ORACLE',
             Product_Type__c = 'LICENSE/MAINTENANCE',
             Special_Terms__c = 'SEAT',
             Support_Level__c = 'Standard',
             Vertex_Product_Category__c = 'PERPETUAL SOFTWARE',
             SBQQ__AssetAmendmentBehavior__c = 'Allow Refund',
             SBQQ__ChargeType__c = 'One-Time',
             CPQ_Enabled_Product__c = true,
             Product_Business_Unit__c = 'Information Management',
             Product_Family__c = 'Toad Oracle',
             Product_Interest__c = 'Toad for Oracle',
             Product_Solution_Area__c = 'Database Management',
             Type__c = 'LICENSE/MAINTENANCE',
             Accreditation__c = 'DM',
             Deal_Reg_Eligible__c = true,
             Default_Delivery_Method2__c = 'Electronic',
             Delivery_Method2__c = 'Electronic and Physical',
             End_of_Support__c = Date.valueOf('2099-07-17'),
             GSA_Price_List__c = true,
             Include_on_Price_Book__c = true,
             Include_on_Price_List__c = true,
             Notes_Conditions_and_Exceptions__c = 'Toad for Oracle Fundamentals(WBT-TOD-PP) is available for this product. This course uses product simulation to walk the learner through the fundamentals of Toad for Oracle. Discounting for this training is strongly discouraged.',
             Product_Class__c = 'B',
             Quoteable__c = true,
             SLSA_Price_List__c = true,
             Special_Discount_Exception__c = 'LICENSE',
             Start_of_Support__c = Date.valueOf('2019-07-17'),
             Renewal_Percentage__c = 25,
             Support_SKU__c = 'TOD-TOD-PS',
             Support_Percentage__c = 25,
             Status__c = 'Active',
             Siebel_Asset_Product__c = 'TOAD FOR ORACLE',
             External_Id__c = '15302',
             SKU_Type__c = 'License',
             Product_Type2__c = 'LICENSE/MAINTENANCE',
             Oracle_Inventory_Number__c = 15302,
             Tenant_Group__c = 'ONPREM',
             Eval_Product_Duration__c = 30,
             Max_Eval_Extension_Count__c = 2,
             Entitlement_Product_Code__c = 'TOD-TOD-PB',
             Entitlement_Type__c = 'Primary',
             Eval_Product_Code__c = 'TOD-TOD-PB',
             Exclude_From__c = 'Tenant Id;Provisioning');
         insert product2Obj;
       
        Price_Job__c price_jobObj = new Price_Job__c(
            CurrencyIsoCode = 'USD',Effective_Start_Date__c=system.today() ,
            Effective_End_Date__c=Date.valueOf('2099-12-12'),
            Source_Price_Book__c=standardPricebook.id,Status__c ='IN PROGRESS');
        insert price_jobObj;
        
        Price_Job_Batch__c price_job_batchObj = new Price_Job_Batch__c(
            CurrencyIsoCode = 'USD',Job_Id__c=price_jobObj.id,
            Pricebook_Ids__c=Test.getStandardPricebookId(),Product_Ids__c=product2Obj.id);
        insert price_job_batchObj;
        
       
         
         PricebookEntry pricebookentryObj = new PricebookEntry(
             UnitPrice = 2995,Pricebook2Id=Test.getStandardPricebookId(),
                Product2Id=product2Obj.id,IsActive=TRUE,CurrencyIsoCode='USD',
                Effective_From__c=system.today(),Effective_To__c=system.today().addmonths(1));
         insert pricebookentryObj;
         
         Price_Exclusion_Rule__c obPER = new Price_Exclusion_Rule__c();
        obPER.IsActive__c = true;
        obPER.Custom_Rule__c = 'ALL INTL UPLIFT';
        obPER.Product_Attribute__c = 'Product Family';
        obPER.Value__c = 'Test';
        obPER.custom_rule_value__c = 'Yes';
        insert obPER;
        
        Price_Exclusion_Entry__c obPEE = new Price_Exclusion_Entry__c();
        obPEE.Price_List__c = standardPricebook.id;
        obPEE.Price_Exclusion_Rule__c = obPER.Id;
        insert obPEE;
        
     }
    public static testMethod void test1()
    {
        Price_Exclusion_Entry__c obPEE = [Select id,Price_Exclusion_Rule__r.custom_rule_value__c,Price_Exclusion_Rule__r.product_attribute__c,Price_Exclusion_Rule__r.value__c,Price_Exclusion_Rule__r.rank__c,Price_List__r.Name,Price_Exclusion_Rule__r.Id,Price_Exclusion_Rule__r.custom_rule__c,Price_List__c,Price_List__r.Id,Price_Exclusion_Rule__c from Price_Exclusion_Entry__c];
        List<Price_Exclusion_Entry__c> lstPEE = new List<Price_Exclusion_Entry__c>();
        lstPEE.add(obPEE);
        
        Pricebook2 price = [SELECT id FROM Pricebook2 LIMIT 1];
        Product2 pro  = [SELECT id,Product_Group__c,ProductCode,Product_Interest__c,Description,Product_Family__c FROM Product2 LIMIT 1];
        
        List<Map<String, object>> jsonString = SBPAExclusionConfigDomain.getExclusionRule(lstPEE,String.valueOf(price.Id));
        List<Map<String, object>> jsonString2s = SBPAExclusionConfigDomain.getProductExclusionRules(lstPEE,String.valueOf(price.Id),pro);
        //SBPAExclusionConfigDomain.checkIfExclusionRuleApplicable('Product Family','Product Family','test1','test2',pro);
    }
    
    public static testMethod void test2()
    {
         Pricebook2 price                 = [SELECT id FROM Pricebook2 LIMIT 1];
        Product2    pro                  = [SELECT id,Product_Group__c,ProductCode,Product_Interest__c,Description,Product_Family__c FROM Product2 LIMIT 1];
        pro.Product_Group__c			 = 'PRODUCT GROUP';
        update pro;
        
          Price_Exclusion_Rule__c obPER = new Price_Exclusion_Rule__c();
        obPER.IsActive__c = true;
        obPER.Custom_Rule__c = 'ALL INTL UPLIFT';
        obPER.Product_Attribute__c = 'PRODUCT GROUP';
        obPER.Value__c = 'PRODUCT GROUP';
        obPER.custom_rule_value__c = 'Yes';
        insert obPER;
        
        Price_Exclusion_Entry__c obPEE = new Price_Exclusion_Entry__c();
        obPEE.Price_List__c = price.id;
        obPEE.Price_Exclusion_Rule__c = obPER.Id;
        insert obPEE;
        
        List<Price_Exclusion_Entry__c> ListobPEE = [Select id,Price_Exclusion_Rule__r.custom_rule_value__c,Price_Exclusion_Rule__r.product_attribute__c,Price_Exclusion_Rule__r.value__c,Price_Exclusion_Rule__r.rank__c,Price_List__r.Name,Price_Exclusion_Rule__r.Id,Price_Exclusion_Rule__r.custom_rule__c,Price_List__c,Price_List__r.Id,Price_Exclusion_Rule__c from Price_Exclusion_Entry__c];
        
       
        
        
        test.startTest();
        List<Map<String, object>> jsonString2s = SBPAExclusionConfigDomain.getProductExclusionRules(ListobPEE,String.valueOf(price.Id),pro);
       test.stopTest();
    }
    public static testMethod void test3()
    {
         Pricebook2 price                 = [SELECT id FROM Pricebook2 LIMIT 1];
        Product2    pro                  = [SELECT id,Product_Family__c,Product_Group__c,ProductCode,Product_Interest__c,Description, Solution_Area__c, Product_Solution_Area__c FROM Product2 LIMIT 1];
        pro.ProductCode			 = 'PRODUCT SKU';
        update pro;
        
          Price_Exclusion_Rule__c obPER = new Price_Exclusion_Rule__c();
        obPER.IsActive__c = true;
        obPER.Custom_Rule__c = 'ALL INTL UPLIFT';
        obPER.Product_Attribute__c = 'PRODUCT SKU';
        obPER.Value__c = 'PRODUCT SKU';
        obPER.custom_rule_value__c = 'Yes';
        insert obPER;
        
        
          Price_Exclusion_Rule__c obPER2 = new Price_Exclusion_Rule__c();
        obPER2.IsActive__c = true;
        obPER2.Custom_Rule__c = 'ALL INTL UPLIFT';
        obPER2.Product_Attribute__c = 'PRODUCT INTEREST';
        obPER2.Value__c = 'Toad Oracle';
        obPER2.custom_rule_value__c = 'Yes';
        insert obPER2;
        
        
          Price_Exclusion_Rule__c obPER3 = new Price_Exclusion_Rule__c();
        obPER3.IsActive__c = true;
        obPER3.Custom_Rule__c = 'ALL INTL UPLIFT';
        obPER3.Product_Attribute__c = 'PRODUCT DESCRIPTION';
        obPER3.Value__c = 'Toad Oracle';
        obPER3.custom_rule_value__c = 'Yes';
        insert obPER3;
        
        
          Price_Exclusion_Rule__c obPER4 = new Price_Exclusion_Rule__c();
        obPER4.IsActive__c = true;
        obPER4.Custom_Rule__c = 'ALL INTL UPLIFT';
        obPER4.Product_Attribute__c = 'SOLUTION AREA';
        obPER4.Value__c = 'Toad Oracle';
        obPER4.custom_rule_value__c = 'Yes';
        insert obPER4;
        
        
        Price_Exclusion_Entry__c obPEE = new Price_Exclusion_Entry__c();
        obPEE.Price_List__c = price.id; 
        obPEE.Price_Exclusion_Rule__c = obPER.Id;
        insert obPEE;
        
        
        Price_Exclusion_Entry__c obPEE2 = new Price_Exclusion_Entry__c();
        obPEE2.Price_List__c = price.id; 
        obPEE2.Price_Exclusion_Rule__c = obPER2.Id;
        insert obPEE2;
        
        
        Price_Exclusion_Entry__c obPEE3 = new Price_Exclusion_Entry__c();
        obPEE3.Price_List__c = price.id; 
        obPEE3.Price_Exclusion_Rule__c = obPER3.Id;
        insert obPEE3;
        
        
        Price_Exclusion_Entry__c obPEE4 = new Price_Exclusion_Entry__c();
        obPEE4.Price_List__c = price.id; 
        obPEE4.Price_Exclusion_Rule__c = obPER4.Id;
        insert obPEE4;
        
        List<Price_Exclusion_Entry__c> ListobPEE = [Select id,Price_Exclusion_Rule__r.custom_rule_value__c,Price_Exclusion_Rule__r.product_attribute__c,Price_Exclusion_Rule__r.value__c,Price_Exclusion_Rule__r.rank__c,Price_List__r.Name,Price_Exclusion_Rule__r.Id,Price_Exclusion_Rule__r.custom_rule__c,Price_List__c,Price_List__r.Id,Price_Exclusion_Rule__c from Price_Exclusion_Entry__c];
        
       
        
        
        test.startTest();
        List<Map<String, object>> jsonString2s = SBPAExclusionConfigDomain.getProductExclusionRules(ListobPEE,String.valueOf(price.Id),pro);
       test.stopTest();
    }
}