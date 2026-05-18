@isTest class QuoteLineOverrideControllerTest {

    @testSetup static void setup() {

        Maintenance_Mode__c mm = new Maintenance_Mode__c(
            CPQ__c = false,
            Profiles__c = UserInfo.getProfileId(),
            System__c = false
        );
        insert mm;

        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
            new Trigger_Switch__c(Name='OpportunityHandlerLineItem', Trigger_Function__c=false),
            new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'Product Sales Credit', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'LeadTrigger', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'OpptyPartner ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Oppty Forecast Product ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =false)
        };
        insert triggerSwitch;
        executionflowutility.doNotFireQuoteTrigger=true;
        Pricebook2 pricebook = new Pricebook2(Name = 'Pricebook', isActive = true);
        insert pricebook;

        D40_PH_Mapping__c d = new D40_PH_Mapping__c(Solution_Name__c = 'test');
        insert d;
        
        Product_Group__c pg = new Product_Group__c(Name = 'test', name__c = 'test');
        insert pg;
        
        Product_Hierarchy__c ph = new Product_Hierarchy__c();
        ph.name = 'test';
        ph.D40_Value__c = d.Id;
        ph.Business_Unit__c = 'Information Management'; //Filters solution area
        ph.Solution_Area__c = 'Database Management';  //Filters product family
        ph.Level2__c = 'Toad Oracle';           //Product Family, filters product interest
        ph.Level3__c = 'Toad for Oracle';       //Product Interest
        ph.Product_Group__c = pg.Id;
        ph.Segment__c = 'test';
        ph.Assignment_Sales_Team__c=pg.id;
        insert ph;

        Product2 product = new Product2(name='AAA-BBB-PB',family='License', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'One-Time',
                                       blng__BillingRule__c = createBillingRule().Id,blng__RevenueRecognitionRule__c = createRevenueRecognitionRule().id,blng__TaxRule__c = createtaxRule().Id,Tenant_Group__c = 'testgroup');
        insert product;

        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = product.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = product.Id, Isactive=true, UnitPrice=100);       //USD
        insert pe1; 

        //GK Start
        
         
        Product2 productTwo = new Product2(name='AAA-BBB-PS',Include_on_Price_List__c = true,IsActive = true,family='Maintenance', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'One-Time',blng__BillingRule__c = createBillingRule().Id,blng__RevenueRecognitionRule__c = createRevenueRecognitionRule().id,blng__TaxRule__c = createtaxRule().Id,Tenant_Group__c = 'testgroup');
        insert productTwo;

        PricebookEntry spe2 = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = productTwo.Id, Isactive=true, UnitPrice=100);
        insert spe2;
        PricebookEntry pE2 = new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = productTwo.Id, Isactive=true, UnitPrice=100);       //USD
        insert pE2; 
         
        Product2 productKS = new Product2(name='AAA-BBB-KS',Include_on_Price_List__c = true,IsActive = true,family='Maintenance', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'One-Time',blng__BillingRule__c = createBillingRule().Id,blng__RevenueRecognitionRule__c = createRevenueRecognitionRule().id,blng__TaxRule__c = createtaxRule().Id,Tenant_Group__c = 'testgroup');
        insert productKS;

        PricebookEntry spe3 = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = productKS.Id, Isactive=true, UnitPrice=100);
        insert spe3;
        PricebookEntry pE3 = new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = productKS.Id, Isactive=true, UnitPrice=100);       //USD
        insert pE3;  
         
        SBQQ__ProductFeature__c pf1 = new   SBQQ__ProductFeature__c(Name='Prepaid Maintenance - AAA-BBB-PS',SBQQ__Number__c=1,SBQQ__ConfiguredSKU__c=productKS.id,SBQQ__OptionSelectionMethod__c='Click');
        insert pf1; 
        
        sbqq__ProductOption__c opKS = new sbqq__ProductOption__c(sbqq__configuredSKU__c = product.ID, sbqq__optionalSKU__c = productKS.id, sbqq__selected__c = true, sbqq__required__c = true, sbqq__quantity__c = 1, sbqq__number__c = 1,SBQQ__Type__c='Related Product');
        insert opKS;  
         
        sbqq__ProductOption__c op3 = new sbqq__ProductOption__c(sbqq__configuredSKU__c = productKS.ID, sbqq__optionalSKU__c = productTwo.id, sbqq__selected__c = true, sbqq__required__c = true, sbqq__quantity__c = 1, sbqq__number__c = 1,SBQQ__Type__c='Related Product');
        insert op3;          
        
        //GK End
       
        Country__c country = new Country__c(Name='Test' , Global_Geographic_Region__c ='APJ',Active__c=True);
        insert country;
        
        Account acc = new Account (Name = 'Test', City__c = 'Aliso Viejo',Country__c=country.id, Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
        insert acc;

        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acc.Id;
        insert con;

        
        Opportunity opp = new Opportunity(Name = 'Test', StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id, Competitor_Status__c='No Competition');
        OpportunityTriggerHandler.skipTriggerProcessing = false;

        insert opp;

        SBQQ__Quote__c q = new SBQQ__Quote__c (
            SBQQ__PricebookId__c = pricebook.id,
            Quote_Name__c = 'TestOrderQuote',
            Siebel_Row_Id__c='OrderQuote',
            Quote_Number__c = 'TestOrderQuote',
            Revision__c= 1, 
            SBQQ__Primary__c = true,
            SBQQ__Account__c = acc.Id,
            SBQQ__Opportunity2__c= opp.Id,
            Bill_To_Account__c=acc.id,
            Ship_To_Account__c=acc.id,
            Active__c=true,
            Status_Siebel__c='draft',
            ApprovalStatus__c='Approved',
            Estimated_Tax__c=null,
            Oracle_VAT_Status__c='',
            Ship_To_Tax_Area_Id__c='',
            Bill_To_Oracle_Customer__c='',
            VAT_Registration_Number__c='',
            Doc_Cloud_Upload_Status__c=false,
            SBQQ__StartDate__c=Date.today(),
            SBQQ__PrimaryContact__c = con.id,
            SBQQ__Status__c = 'Draft',
            Bill_To_Contact__c = con.id,
            Ship_To_Contact__c = con.id,
            End_User_Account__c = acc.id,
            End_User_Contact__c = con.id
        );
        insert q;

        SBQQ__QuoteLine__c newQuoteLine = new SBQQ__QuoteLine__c (
            SBQQ__Quote__c = q.Id,
            SBQQ__Product__c = product.Id,
            SBQQ__Quantity__c =  1,
            SBQQ__OriginalPrice__c = 1000 ,
            SBQQ__StartDate__c = System.today(),
            SBQQ__SubscriptionTerm__c = 12,
            SBQQ__ChargeType__c = 'Recurring',
            SBQQ__BillingType__c = 'Advance',
            SBQQ__BillingFrequency__c = 'Monthly',
            SBQQ__ListPrice__c =1000,
            SBQQ__Discount__c =10.0,
            //SBQQ__PricebookEntryId__c = pEntry.Id,
            SBQQ__EndDate__c=System.today()+30        
        );
        insert newQuoteLine;

    }

    public static blng__BillingRule__c createBillingRule(){

        blng__BillingRule__c billingRule = new blng__BillingRule__c();
        billingRule.Name = 'test blng rule';
        billingRule.blng__InitialBillingTrigger__c = 'Order Product Activation Date';
        billingRule.blng__PartialPeriodTreatment__c = 'Separate';
        billingRule.blng__GenerateInvoices__c = 'Yes';
        billingRule.blng__Active__c = true;
        insert billingRule;
        return billingRule;
    }
    public static blng__RevenueRecognitionRule__c createRevenueRecognitionRule() {
        blng__RevenueRecognitionRule__c revenueRecognitionRule = new blng__RevenueRecognitionRule__c();
        revenueRecognitionRule.Name = 'someName';
        revenueRecognitionRule.blng__CreateRevenueSchedule__c = 'No';
        insert revenueRecognitionRule;
        return revenueRecognitionRule;
    }

    public static blng__TaxRule__c createtaxRule() {
        blng__TaxRule__c taxRule = new blng__TaxRule__c();
        taxRule.Name = 'some Name';
        insert taxRule;
        return taxRule;
    }


    private static testmethod void test_getQuoteData() {

        SBQQ__Quote__c quote = [SELECT Id FROM SBQQ__Quote__c WHERE Quote_Number__c = 'TestOrderQuote' LIMIT 1];
        Id quoteId = quote.Id;

        // Check api call
        String req = '{"quoteId":"'+quoteId+'"}';
        String result = QuoteLineOverrideController.getQuoteData(req);
        System.debug('test_getQuoteData :: result = ' + result);
        System.assert(result != null);
    }

    private static testmethod void test_getQuoteLineData() {

        SBQQ__Quote__c quote = [SELECT Id FROM SBQQ__Quote__c WHERE Quote_Number__c = 'TestOrderQuote' LIMIT 1];
        Id quoteId = quote.Id;

        // Check api call
        String req = '{"quoteId":"'+quoteId+'"}';
        String result = QuoteLineOverrideController.getQuoteLineData(req);
        System.debug('test_getQuoteLineData :: result = ' + result);
        System.assert(result != null);
    }

    

    private static testmethod void test_saveOverride() {

        SBQQ__QuoteLine__c line = [SELECT Id FROM SBQQ__QuoteLine__c LIMIT 1];
        Id lineId = line.Id;

        // Check api call
        String req = '{"data":[{"recordId": "'+lineId+'", "override" : ".99"}]}';
        String result = QuoteLineOverrideController.saveOverride(req);
        System.debug('test_saveOverride :: result = ' + result);
        System.assert(result != null);
    }


}