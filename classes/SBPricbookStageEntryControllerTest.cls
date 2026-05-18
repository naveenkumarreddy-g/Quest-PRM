@isTest
public class SBPricbookStageEntryControllerTest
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
            Pricebook_Ids__c=standardPricebook.id,Product_Ids__c=product2Obj.id);
        insert price_job_batchObj;
        
        Pricebook_Entry_Stage__c pricebook_entry_stageObj = new Pricebook_Entry_Stage__c(
            CurrencyIsoCode = 'USD',
            Action__c = 'Create',
            Effective_Start_Date__c = Date.valueOf('2020-12-01'),
            Is_Uploaded__c = true,
            Price_Book__c = standardPricebook.id,
            Price_Job__c = price_jobObj.id,
           // Pricebook_Entry__c = '01u1400000gOhhuAAC',
            Product__c = product2Obj.id,
            Status__c = 'Staged',
            price__c = 7337);
        insert pricebook_entry_stageObj;  
          Pricebook_Entry_Stage__c pricebook_entry_stageObj2 = new Pricebook_Entry_Stage__c(
            CurrencyIsoCode = 'USD',
            Action__c = 'Create',
            Effective_Start_Date__c = Date.valueOf('2020-12-01'),
            Is_Uploaded__c = true,
            Price_Book__c = standardPricebook.id,
           // Price_Job__c = price_jobObj.id,
           // Pricebook_Entry__c = '01u1400000gOhhuAAC',
            Product__c = product2Obj.id,
            //Status__c = 'Staged',
            price__c = 7337);
        insert pricebook_entry_stageObj2;  
         
         PricebookEntry pricebookentryObj = new PricebookEntry(
             UnitPrice = 2995,Pricebook2Id=Test.getStandardPricebookId(),
                Product2Id=product2Obj.id,IsActive=TRUE,CurrencyIsoCode='USD');
         insert pricebookentryObj;
         
         Price_Book_Mapping__c price_book_mappingObj = new Price_Book_Mapping__c(
             CurrencyIsoCode = 'USD',
             Price_List_Type__c = 'One Identity',
             Source_Price_Book__c = standardPricebook.id
            );
         insert price_book_mappingObj;
         
         Price_Book_Mapping_Target_Entries__c price_book_mapping_target_entriesObj = new Price_Book_Mapping_Target_Entries__c(
             CurrencyIsoCode = 'USD',
             Price_Book_Mapping__c = price_book_mappingObj.id,
             Price_Book__c = standardPricebook.id);
         insert price_book_mapping_target_entriesObj;
        
    }
    @istest
    public static void createPricebookStageEntry1Test()
    {
        Map<String,Object> jsonMapinner = new Map<String,Object>();
        jsonMapinner.put('Product Code','TOD-TOD-PB');
        jsonMapinner.put('Price Book Name','testpricebook');
        jsonMapinner.put('Effective Start Date',Date.valueOf('2020-12-01'));
        jsonMapinner.put('Price','2995');
        
        List<Object> middleList = new List<Object>();
        middleList.add(jsonMapinner);
        
        Map<String,Object> jsonMapOutter=new Map<String,Object>();
        jsonMapOutter.put('pricebookStageEntries',middleList);
        
        test.startTest();
        SBPricbookStageEntryController abc = new SBPricbookStageEntryController();
        SBPricbookStageEntryController.getAllListId();
        String jsonString=SBPricbookStageEntryController.createPricebookStageEntry1(JSON.serialize(jsonMapOutter));
        String jsonString2=SBPricbookStageEntryController.checkForDuplicates(JSON.serialize(jsonMapOutter));
        //SBPricbookStageEntryController.testCoverage();
        test.stopTest();
        system.assert(jsonString.contains('status'));
    }
   
}