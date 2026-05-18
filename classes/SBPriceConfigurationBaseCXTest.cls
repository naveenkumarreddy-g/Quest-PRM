@isTest
public class SBPriceConfigurationBaseCXTest {
    
    @testSetup static void setup() 
    {
            Product_Group__c product_groupObj = new Product_Group__c(
            Name = 'Safeguard',
            CurrencyIsoCode = 'USD',
            Name__c = 'Safeguard',
            Organization__c = 'OI',
            isActive__c = true);
        
           insert product_groupObj;
        
            Product_Hierarchy__c product_hierarchyObj = new Product_Hierarchy__c(
            Name = 'SAFEGUARD APPLIANCE',
            CurrencyIsoCode = 'USD',
            Segment__c = 'OI',
            GL_CODE__c = '1014',
            Product_Group__c = 'SAFEGUARD APPLIANCE',
            Business_Unit__c = 'Identity and Security Management',
            Solution_Area__c = 'One Identity',
            Level2__c = 'Privileged Management',
            Level3__c = 'SafeGuard',
            Assignment_Sales_Team__c = product_groupObj.id);
        
            insert product_hierarchyObj;
        
                Product2 product2Obj = new Product2(
            Name = 'AAA-SFG-CB-247',
            ProductCode = 'AAA-SFG-CB-247',
            Description = 'ONE IDENTITY SAFEGUARD PASSWORDS APPLIANCE 3000 BUNDLE W/PK HARDWARE/24X7 MAINT',
            IsActive = true,
            Family = 'License',
            CurrencyIsoCode = 'USD',
            ExternalId = 'AAA-SFG-CB-247',
            End_Date__c = Date.valueOf('2199-12-31'),
            PSO_Required__c = true,
            Siebel_Row_Id__c = '1-FEPXN-6',
            Track_as_Asset__c = true,
            Vendor_Part_Number__c = 'AAA-SFG-CB-247',
            SBQQ__AssetConversion__c = 'One per unit',
            SBQQ__BlockPricingField__c = 'Quantity',
            SBQQ__ConfigurationEvent__c = 'Always',
            SBQQ__ConfigurationType__c = 'Allowed',
            SBQQ__DefaultQuantity__c = 1,
            SBQQ__DescriptionLocked__c = true,
            SBQQ__OptionSelectionMethod__c = 'Click',
            SBQQ__PricingMethod__c = 'List',
            SBQQ__QuantityEditable__c = true,
            SBQQ__SubscriptionBase__c = 'List',
            Add_Warranty__c = 'Yes',
            EU_Reg_Not_Reqd__c = true,
            Maintenance_Duration__c = 12,
            Product_Division__c = 'OI',
            Product_Type__c = 'HARDWARE',
            Standard_Warranty_Options__c = 'Parts Only',
            Support_Level__c = 'Business Critical',
            SBQQ__AssetAmendmentBehavior__c = 'Allow Refund',
            SBQQ__ChargeType__c = 'One-Time',
            Product_Business_Unit__c = 'Identity and Security Management',
            Product_Family__c = 'Privileged Management',
            Product_Interest__c = 'SafeGuard',
            Product_Solution_Area__c = 'One Identity',
            Accreditation__c = 'OI',
            Default_Delivery_Method2__c = 'Physical',
            Delivery_Method2__c = 'Physical',
            End_of_Support__c = Date.valueOf('2099-01-28'),
            Include_on_Price_Book__c = true,
            Include_on_Price_List__c = true,
            Product_Class__c = 'A',
            Quoteable__c = true,
            Special_Discount_Exception__c = 'LICENSE',
            Start_of_Support__c =Date.valueOf( '2020-01-28'),
            Renewal_Percentage__c = 25,
            Support_SKU__c = 'AAA-SFG-CS-247',
            Support_Percentage__c = 25,
            Status__c = 'Active',
            Siebel_Asset_Product__c = 'ONE IDENTITY SAFEGUARD FOR PRIVILEGED PASSWORDS',
            External_Id__c = '3114496',
            Product_Type2__c = 'HARDWARE',
            Oracle_Inventory_Number__c = 3114496,
            Tenant_Group__c = 'ONPREM',
            Eval_Product_Duration__c = 30,
            Max_Eval_Extension_Count__c = 2,
            Entitlement_Product_Code__c = 'AAA-SFG-CB-247',
            Entitlement_Type__c = 'Primary',
            Eval_Product_Code__c = 'AAA-SFG-CB-247',
            Exclude_From__c = 'Tenant Id;Provisioning',
            Trial_Duration__c = '30',
            Product_Hierarchy__c=product_hierarchyObj.id,
            Product_Group__c=product_hierarchyObj.name);
         insert product2Obj;
                
       
    }
    @istest
    public static void validatePriceRuleTest(){
        Product2 product2Obj =[Select Product_Group__c from Product2 Limit 1];
         string JSONStringExa='{' +
        '  "productAttribute" : "Product Group",' +
        '  "value" : "'+product2Obj.Product_Group__c+ 
        '"}';
        test.startTest();
        SBPriceConfigurationBaseCX.validatePriceRule(JSONStringExa);
        test.stopTest();
    }
    @istest
     public static void validatePriceRuleSKUTest(){
        Product2 product2Obj =[Select ProductCode from Product2 Limit 1];
         string JSONStringExa='{' +
        '  "productAttribute" : "Product Sku",' +
        '  "value" : "'+product2Obj.ProductCode+ 
        '"}';
        test.startTest();
        SBPriceConfigurationBaseCX.validatePriceRule(JSONStringExa);
        test.stopTest();
    }
     @istest
     public static void ProductInterestTest(){
        Product2 product2Obj =[Select ProductCode from Product2 Limit 1];
         string JSONStringExa='{' +
        '  "productAttribute" : "Product Interest",' +
        '  "value" : "'+product2Obj.ProductCode+ 
        '"}';
        test.startTest();
        SBPriceConfigurationBaseCX.validatePriceRule(JSONStringExa);
        test.stopTest();
    }
     @istest
     public static void ProductFamilyTest(){
        Product2 product2Obj =[Select ProductCode from Product2 Limit 1];
         string JSONStringExa='{' +
        '  "productAttribute" : "Product Family",' +
        '  "value" : "'+product2Obj.ProductCode+ 
        '"}';
        test.startTest();
        SBPriceConfigurationBaseCX.validatePriceRule(JSONStringExa);
        test.stopTest();
    }
    @istest
     public static void ProductDescriptionTest(){
        Product2 product2Obj =[Select ProductCode from Product2 Limit 1];
         string JSONStringExa='{' +
        '  "productAttribute" : "Product Description",' +
        '  "value" : "'+product2Obj.ProductCode+ 
        '"}';
        test.startTest();
        SBPriceConfigurationBaseCX.validatePriceRule(JSONStringExa);
        test.stopTest();
    }
     @istest
     public static void EntirePricelistTest(){
        Product2 product2Obj =[Select ProductCode from Product2 Limit 1];
         string JSONStringExa='{' +
        '  "productAttribute" : "Entire Pricelist",' +
        '  "value" : "'+product2Obj.ProductCode+ 
        '"}';
        test.startTest();
        SBPriceConfigurationBaseCX.validatePriceRule(JSONStringExa);
        test.stopTest();
    }
      @istest
     public static void AllIntlUpliftTest(){
        Product2 product2Obj =[Select ProductCode from Product2 Limit 1];
         string JSONStringExa='{' +
        '  "productAttribute" : "All Intl Uplift",' +
        '  "value" : "'+product2Obj.ProductCode+ 
        '"}';
        test.startTest();
        SBPriceConfigurationBaseCX.validatePriceRule(JSONStringExa);
        test.stopTest();
    }
    @istest
    public static void getPriceBooksTest()
    {
        Pricebook2 standardPricebook = new Pricebook2(
            //Id = Test.getStandardPricebookId(),
            IsActive = true,
            name='testpricebook'
        );
        insert standardPricebook;
         
        Boolean priceBookCheck=SBPriceConfigurationBaseCX.getPriceBooks('testpricebook');
        System.assertEquals(true, priceBookCheck);
    }

}