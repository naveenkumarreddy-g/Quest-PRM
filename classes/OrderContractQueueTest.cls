@isTest class OrderContractQueueTest {
    
    @testSetup static void setup() {

        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
            new Trigger_Switch__c (Name='OpportunityHandlerLineItem', Trigger_Function__c=false),
            new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Product Sales Credit', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'LeadTrigger', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'OpptyPartner ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Oppty Forecast Product ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =false),
            new Trigger_Switch__c (Name='Asset',Trigger_Function__c = true),
                 new Trigger_Switch__c (Name = 'TransferSRCResponseNamedAccountTrigger', Trigger_Function__c = false),
           new Trigger_Switch__c (Name = 'UserMappingLocationTrigger', Trigger_Function__c = false)
        };
        insert triggerSwitch;
		Product2TriggerHandler.triggerEnabled=FALSE;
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

        Product2 product = new Product2(Product_family__c = 'Desktop Authority', name='AAA-BBB-PB',family='License', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'One-Time',
                                       blng__BillingRule__c = createBillingRule().Id,blng__RevenueRecognitionRule__c = createRevenueRecognitionRule().id,blng__TaxRule__c = createtaxRule().Id,Tenant_Group__c = 'testgroup',
                                       Asset_Creation__c='One per quote line');
        insert product;

        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = product.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = product.Id, Isactive=true, UnitPrice=100);
        insert pe1;
        
        Product2 product2 = new Product2(Product_family__c = 'Desktop Authority', name='BBB-BBB-PB',family='License', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'One-Time',
                                       blng__BillingRule__c = createBillingRule().Id,blng__RevenueRecognitionRule__c = createRevenueRecognitionRule().id,blng__TaxRule__c = createtaxRule().Id,Tenant_Group__c = 'testgroup',
                                       Asset_Creation__c='One per unit');
        insert product2;

        PricebookEntry pe3 = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = product2.Id, Isactive=true, UnitPrice=100);
        insert pe3;
        PricebookEntry pE4 = new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = product2.Id, Isactive=true, UnitPrice=100);
        insert pe4;

        Country__c country = new Country__c(Name='Test' , Global_Geographic_Region__c ='APJ',Active__c=True);
        insert country;
        
        Account acc = new Account (Name = 'Test', City__c = 'Aliso Viejo',Country__c=country.id, Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
        insert acc;

        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acc.Id;
        con.Email = 'test@gmail.com';
        insert con;

        Map<String, RecordType> rt = Utils.getRecordTypes('Opportunity');
        
        Opportunity opp = new Opportunity(Name = 'Test', StageName = '07 - Won & Submitted', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id, Competitor_Status__c='No Competition');
        // set exit criteria
        opp.RecordTypeId = rt.get('New').Id;
        opp.EC_Begin_Shaping_VisionMatchd__c = true;
        opp.EC_Customer_Agrees_to_Discovery__c = true;
        opp.EC_Customer_Agrees_to_Fit_POC__c = true;
        opp.EC_Customer_Agrees_to_Meeting__c = true;
        opp.EC_Customer_Articulates_Why_Quest_WhyNow__c = true;
        opp.EC_Customer_Receives_FinalApprovedQuote__c = true;
        opp.EC_EB_Receives_Proposal__c = true;
        opp.EC_Initial_Mutual_Plan_Built__c = true;
        opp.EC_Key_Stakeholders_Identified__c = true;
        opp.EC_PO_Paperwork_Received__c = true;
        opp.EC_Power_Agrees_to_VisionMatchd__c = true;
        opp.EC_Technical_Win_Confirmed__c = true;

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
    }

    private static testmethod void test_orderContracting() {

        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'OrderQuote' LIMIT 1];
        System.assertEquals(1, quotes.size(), 'Quote could not be found for test "test_orderContracting"');

        List<Product2> products = [SELECT Id FROM Product2 WHERE Name = 'AAA-BBB-PB' LIMIT 1];
        System.assertEquals(1, products.size(), 'Product AAA-BBB-PB could not be found for test "test_orderContracting"');

        List<Product2> products2 = [SELECT Id FROM Product2 WHERE Name = 'BBB-BBB-PB' LIMIT 1];
        System.assertEquals(1, products.size(), 'Product BB-BBB-PB could not be found for test "test_orderContracting"');

        SBQQ__Quote__c q = quotes[0];
        Product2 p = products[0];
        Product2 p2 = products2[0];
        
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.SBQQ__Quote__c = q.Id;
        ql.SBQQ__Product__c = p.id;
        ql.SBQQ__Quantity__c = 1;

        SBQQ__QuoteLine__c ql2 = new SBQQ__QuoteLine__c();
        ql2.SBQQ__Quote__c = q.Id;
        ql2.SBQQ__Product__c = p2.id;
        ql2.SBQQ__Quantity__c = 1;

        insert new List<SBQQ__QuoteLine__c>{ql,ql2};

        q.ApprovalStatus__c = 'Approved';
        q.SBQQ__Status__c='5 - Pending Order Creation';
        q.BillingDayOfMonth__c = '6';
        update q;        
        System.debug('Quote - '+q);

        q.SBQQ__Ordered__c=true;
        update q;

        List<Order> orders = [SELECT Id,Status,TotalAmount,Quote_Source__c,PSOProductCount__c,PSO_Required_Count__c FROM order];
        Order order = orders != null ? orders[0] : null;

        Test.startTest();
        System.enqueueJob(new OrderContractQueue(order.Id));
        Test.stopTest();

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
}