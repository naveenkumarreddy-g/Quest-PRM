@isTest
class SBOpportunityCurrencyActionCtrlTest {
    static String TEST_ORDER_NAME = 'TEST_ORDER_1234';
    static String TEST_ACCOUNT_NAME = 'TEST_ACCOUNT';
    static String TEST_CONTACT_NAME = 'TEST_CONTACT';
    static String TEST_OPP_NAME = 'TEST_OPP_NAME';
    static String TEST_TAX_RULE = 'TEST_TAX_RULE';
    static String TEST_PROD_NAME = 'TEST_PROD_NAME';
    
    @testSetup
    static void setup(){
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
                new Trigger_Switch__c (Name = 'QuoteLineTrigger ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Account_Territory_Assignment', Trigger_Function__c = false)
                };
                    insert triggerSwitch;
       
        Account acc = createAccount();
        Contact con = createContact(acc.Id);
        Opportunity opp = createOpportunity(acc.Id);
        OpportunityContactRole oppContactRole = createOppContactRole(opp.Id, con.id);
        Pricebook2 pbMaster = new Pricebook2(name = 'Master', CurrencyIsoCode = 'USD', isActive = True, hidden__c = true);
        insert pbMaster;
        blng__BillingRule__c billingRule = createBillingRule();
        blng__TaxRule__c taxRule = createTaxRule();
        blng__RevenueRecognitionRule__c revRecRule = createRevenueRecognitionRule();
        Product2 product = createBaseBillingProduct('USD', billingRule.Id, taxRule.Id, revRecRule.Id,acc);
       
    }
    
    
    public static User createSysAdminUser(){
        Profile prof = [select id from profile where name = 'System Administrator'];
        User user = new User(
            Alias = 'billing',
            EmailEncodingKey='UTF-8',
            LanguageLocaleKey='en_US',
            LocaleSidKey='en_US',
            TimeZoneSidKey='America/Los_Angeles',
            firstName = 'Billing',
            lastName = 'TstUser',
            profileId = prof.id,
            username = 'billingTestUser@test.com',
            email = 'billingTestUser@test.com',
            CompanyName = 'Quest'
        );
        insert user;
        return user;
    }
    
    public static blng__BillingRule__c createBillingRule(){
        blng__BillingRule__c billingRule = new blng__BillingRule__c(
            Name = 'Test Billing Rule',
            blng__InitialBillingTrigger__c = 'Order Product Activation Date',
            blng__PartialPeriodTreatment__c = 'Separate',
            blng__GenerateInvoices__c = 'Yes',
            blng__Active__c = True
        );
        insert billingRule;
        return billingRule;
    }
    
    public static blng__TaxRule__c createTaxRule(){
        blng__TaxRule__c taxRule = new blng__TaxRule__c  (
            Name = TEST_TAX_RULE,
            blng__Active__c = True,
            blng__TaxableYesNo__c = 'No'
        );
        insert taxRule;
        return taxRule;
    }
    
    public static blng__RevenueRecognitionRule__c createRevenueRecognitionRule(){
        blng__RevenueRecognitionRule__c revRecRule = new blng__RevenueRecognitionRule__c(
            Name = 'Test RevRec Rule',
            blng__Active__c = True,
            blng__CreateRevenueSchedule__c = 'No'
        );
        insert revRecRule;
        return revRecRule;
    }
    
    // Return product, and create pricebookentry for all active pricebook and selected currency isoCode
    public static Product2 createBaseBillingProduct(String isoCode, Id billingRuleId, Id taxRuleId, Id revRecRuleId,Account acc){
        
        List<PricebookEntry> customPBEntries = new list<PricebookEntry>();
        
        List<Pricebook2> pricebookList =  [SELECT Id, Name FROM Pricebook2 where currencyIsoCode = :isoCode and isActive = true];
        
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
        ph.Assignment_Sales_Team__c = pg.Id;
        insert ph;
        
        Product2 product = new Product2(
            name=TEST_PROD_NAME,
            ProductCode = 'Billing Base Product '+isoCode,
            family='License',
            SBQQ__SubscriptionType__c = 'Renewable',
            SBQQ__SubscriptionPricing__c = 'Fixed Price', 
            SBQQ__SubscriptionTerm__c = 12,
            CurrencyIsoCode = 'USD',//Use always usd
            IsActive = true,
            Start_Date__c = date.newInstance(1900, 1, 1),
            Start_of_Support__c   = date.newInstance(1900, 1, 1),
            End_Date__c = date.newInstance(2199, 1, 1),
            End_of_Support__c = date.newInstance(2199, 1, 1),
            Product_Business_Unit__c = 'Data Protection and Unified Endpoint Management',
            Product_Solution_Area__c = 'Data Protection',
            Product_Family__c = 'Rapid Recovery',
            Product_Interest__c = 'AppAssure',
            blng__TaxRule__c = taxRuleId,
            blng__RevenueRecognitionRule__c = revRecRuleId,
            blng__BillingRule__c = billingRuleId,
            SBQQ__ChargeType__c = 'Usage',
          //  SBQQ__BillingType__c = 'Arrears',
          //  SBQQ__BillingFrequency__c = 'Monthly',
            Product_Hierarchy__c = ph.id,
            Tenant_Group__c = 'testgroup'
        );
        Product2TriggerHandler.triggerEnabled=False;
        insert product;
        
        // Create Standard pricebook entry
        PricebookEntry standardPriceBookEntry = new PricebookEntry(
            Pricebook2Id = Test.getStandardPricebookId(),
            Product2Id = product.Id,
            UnitPrice = 100.00,
            IsActive = true,
            CurrencyIsoCode = isoCode
        );
        insert standardPriceBookEntry;
        PriceBook2 pb = [Select Id, name From PriceBook2 where Name = 'Master' and CurrencyIsoCode = 'USD' Limit 1];
        
        for(Pricebook2 customPricebook:pricebookList){
            PricebookEntry customPriceBookEntry = new PricebookEntry(
                Pricebook2Id = customPricebook.Id,
                Product2Id = product.Id,
                UnitPrice = 100.00,
                UseStandardPrice = false,
                CurrencyIsoCode = isoCode,
                IsActive = true
            );
            customPBEntries.add(customPriceBookEntry);
            /*PricebookEntry customPriceBookEntry1 = new PricebookEntry(
                Pricebook2Id = pb.Id,
                Product2Id = product.Id,
                UnitPrice = 100.00,
                UseStandardPrice = false,
                CurrencyIsoCode = isoCode,
                IsActive = true
            );
            customPBEntries.add(customPriceBookEntry1);*/
        }
        
        // insert standardPBEntry;
        insert customPBEntries;
        
        return product;
    }
    
    public static Account createAccount(){
        country__c usa = new country__c(name = 'United States', active__c = true);
        insert usa;
        state__c oklahoma = new state__c(name = 'Oklahoma', val__c = 'OK', country__c = usa.id);
        insert oklahoma;
        
        Account acc = new Account(
            Name = TEST_ACCOUNT_NAME,
            City__c = 'Aliso Viejo',
            Phone = '235-345-4564',
            Zip_Postal_Code__c = '75043',
            Siebel_Row_Id__c = '1-AX4BC4',
            State__c = oklahoma.Id,
            Country__c = usa.Id,
            billingcountry = usa.name,
            billingstate = oklahoma.name
        );
        insert acc;
        return acc;
    }
    
    public static Contact createContact(Id accountId){
        Contact con = new Contact(
            FirstName = TEST_CONTACT_NAME,
            LastName = 'contact',
            AccountId = accountId
        );
        insert con;
        return con;
    }
    
    public static Opportunity createOpportunity(Id accountId){
        Opportunity opp = new Opportunity(
            Name = TEST_OPP_NAME,
            StageName = '01 - Prospecting',
            CloseDate = date.today(),
            ForecastCategoryName = 'Pipeline',
            AccountId = accountId,
            Competitor_Status__c='No Competition'
        );
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        insert opp;
        TEST_OPP_NAME= opp.Name;
        return opp;
    }
    
    public static OpportunityContactRole createOppContactRole(Id opportunityId, Id contactId){
        OpportunityContactRole oppContactRole = new OpportunityContactRole(
            ContactId=contactId,
            OpportunityId=opportunityId,
            Role='Business User',
            IsPrimary=true
        );
        insert oppContactRole;
        return oppContactRole;
    }
    
    public static SBQQ__Quote__c createQuote(Id accountId, Id opportunityId, Id contactId){
        SBQQ__Quote__c q = new SBQQ__Quote__c (
            SBQQ__PricebookId__c =  Test.getStandardPricebookId(),
            SBQQ__Primary__c = true,
            SBQQ__Type__c = 'Quote',
            SBQQ__Account__c = accountId,
            SBQQ__Opportunity2__c= opportunityId,
            Bill_To_Account__c=accountId,
            Ship_To_Account__c=accountId,
            Business_Unit__c = 'Quest',
            Active__c=true,
            SBQQ__PaymentTerms__c = 'Net 30',
            Payment_Terms__c = 'Net 30',
            CurrencyIsoCode = 'USD',
            Effective_Through_End_Date__c = System.today().addDays(60),
            Q2C_Created__c = true,
            Quote_Source__c = 'Direct',
            Document_Type__c='Standard',
            Status_Siebel__c='draft',
            SBQQ__StartDate__c = Date.today(),
            SBQQ__EndDate__c = date.today().addDays(180),
            SBQQ__PrimaryContact__c = contactId,
            SBQQ__Status__c = 'Draft',
            Bill_To_Contact__c = contactId,
            Ship_To_Contact__c = contactId,
            End_User_Account__c = accountId,
            End_User_Contact__c = contactId,
            SBQQ__SubscriptionTerm__c = 12
        );
        insert q;
        return q;
    }
    
    public static SBQQ__QuoteLine__c createQuoteLine(Id quoteId, Id productId){
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c(
            sbqq__quote__c = quoteId,
            SBQQ__Product__c = productId,
            SBQQ__Quantity__c = 1,
            Delivery_Method2__c='Electronic',
            SBQQ__StartDate__c = Date.today(),
            SBQQ__EndDate__c = date.today().addDays(180)
        );
        insert ql;
        return ql;
    }
    
    public static Order createOrder(Id quoteId, Id accountId){
        Order order = new Order(
            Name = TEST_ORDER_NAME,
            AccountId = accountId,
            Pricebook2Id = Test.getStandardPricebookId(),
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = quoteId,
            blng__BillingDayOfMonth__c = '10'
        );
        
        insert order;
        return order;
    }
    
    public static OrderItem createOrderItem(Id productId, Id orderId, Id taxRuleId){
        
        PricebookEntry pbe = [SELECT Id, UnitPrice  FROM PricebookEntry WHERE Product2id = :productId AND Pricebook2Id = :Test.getStandardPricebookId() Limit 1];
        OrderItem oi = new OrderItem(
            OrderId           = orderId,
            Quantity          = 1,
            Product2Id        = productId,
            PricebookEntryId = pbe.Id,
            SBQQ__ChargeType__c = 'Recurring',
            SBQQ__BillingType__c = 'Arrears',
            SBQQ__BillingFrequency__c = 'Monthly',
            SBQQ__Activated__c = true,
            blng__InvoiceRunProcessingStatus__c = 'Pending Billing',
            blng__NextBillingDate__c = date.today().addDays(30),
            blng__TaxRule__c = taxRuleId,
            UnitPrice = pbe.UnitPrice,
            blng__BillableUnitPrice__c = pbe.UnitPrice,
            ServiceDate = Date.today(),
            SBQQ__Status__c = 'Activated'
        );
        insert oi;
        return oi;
    }
    
    
    @isTest
    public static void testSBOpportunityCurrencyActionCtrl(){
        
        
        Test.startTest();
        SBHttpRequestMock fakeResponse = new SBHttpRequestMock(201,
                                                               'Complete',
                                                               '{}',
                                                               null);
        Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
        Contact con = [SELECT Id FROM Contact WHERE FirstName =: TEST_CONTACT_NAME LIMIT 1];
       // Opportunity opp = [SELECT Id FROM Opportunity WHERE Name =: TEST_OPP_NAME LIMIT 1];
       	Opportunity opp = [SELECT Id FROM Opportunity WHERE Account.Name =:TEST_ACCOUNT_NAME LIMIT 1];
        blng__TaxRule__c taxRule = [SELECT Id FROM blng__TaxRule__c WHERE Name =: TEST_TAX_RULE LIMIT 1];
        Product2 product = [SELECT Id FROM Product2 WHERE Name =: TEST_PROD_NAME LIMIT 1];
        
        SBOpportunityCurrencyActionCtrl.updateOpportunityCurrencyCode('USD', opp.Id);
        
        SBQQ__Quote__c q = createQuote(acc.Id, opp.Id, con.Id);
        q.SBPrimary__c = true;
        SBQQ__QuoteLine__c ql = createQuoteLine(q.Id, product.Id);
        
        
        SBOpportunityCurrencyActionCtrl.updateOpportunityCurrencyCode('USD', opp.Id);
        
        SBQQ__Quote__c clonedQuote  = q.clone(true);
        clonedQuote.SBQQ__Distributor__c = acc.Id;
        clonedQuote.SBQQ__Partner__c = acc.Id;
        
        
        CPQQuoteTriggerHandler.markOtherQuotesAsNonPrimary(new List<SBQQ__Quote__c>{q}, new Map<Id, SBQQ__Quote__c>{clonedQuote.Id=>clonedQuote});
        
        CPQQuoteTriggerHandler.getPrimaryQuoteOpptyChanges(new List<SBQQ__Quote__c>{q}, new List<Opportunity>{opp}, new Set<Id>(), new List<Opportunity_Partners__c>());
        
        CPQQuoteTriggerHandler.getPrimaryQuoteOpptyChanges(new List<SBQQ__Quote__c>{new SBQQ__Quote__c()}, new List<Opportunity>{opp}, new Set<Id>(), new List<Opportunity_Partners__c>());
        
        CPQQuoteTriggerHandler.getPrimaryQuoteOpptyChanges(new List<SBQQ__Quote__c>{clonedQuote}, new List<Opportunity>{opp}, new Set<Id>(), new List<Opportunity_Partners__c>());
        
        CPQQuoteTriggerHandler.getPrimaryChanges(new List<SBQQ__Quote__c>{q}, new Map<Id, SBQQ__Quote__c> {clonedQuote.Id => clonedQuote},new Set<Id>(), new Set<Id>());
        
        clonedQuote.SBPrimary__c = true;
        q.SBPrimary__c = false;
        CPQQuoteTriggerHandler.getPrimaryChanges(new List<SBQQ__Quote__c>{q}, new Map<Id, SBQQ__Quote__c> {clonedQuote.Id => clonedQuote},new Set<Id>(), new Set<Id>());
        
        CPQQuoteTriggerHandler.updateQuotesAsPrimary(new Set<Id>{q.Id});
        
        SBQuoteTriggerSelector.queryOpportunityWithLineItems(new Set<Id>{opp.Id});
        
        CreateQuote.newQuote(opp.Id);
        
        SBOpportunityCurrencyActionCtrl.getOpportunityWrapper(opp.Id);
        SBOpportunityCurrencyActionCtrl.getQuoteLinePriceBookWrapper(q.Id,opp.Id,'USD');
        PriceBook2 pb = [Select Id, name From PriceBook2 where Name = 'Master' and CurrencyIsoCode = 'USD' Limit 1];
        try{
            SBQuoteCloneService.querySalesCredits(q.Id);
            SBQuoteCloneService.queryPricebookEntries(new Set<Id>(),pb.id);
            //SBOpportunityCurrencyActionCtrl.cloneQuoteWithLines(q.Id,pb.Id,'USD',new List<SBQQ__QuoteLine__c>());
        }catch(Exception e){
            system.debug('SBOpportunityCurrencyActionCtrlTest:Exception'+e.getMessage());
        }
        Test.stopTest();
        
    }
    
    @isTest
    public static void testSBOpportunityCurrencyActionCtrlV1(){
        
        

        SBHttpRequestMock fakeResponse = new SBHttpRequestMock(201,
                                                               'Complete',
                                                               '{}',
                                                               null);
        Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
        Contact con = [SELECT Id FROM Contact WHERE FirstName =: TEST_CONTACT_NAME LIMIT 1];
        //Opportunity opp = [SELECT Id FROM Opportunity WHERE Name =: TEST_OPP_NAME LIMIT 1];
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Account.Name =:TEST_ACCOUNT_NAME LIMIT 1];
        blng__TaxRule__c taxRule = [SELECT Id FROM blng__TaxRule__c WHERE Name =: TEST_TAX_RULE LIMIT 1];
        Product2 product = [SELECT Id FROM Product2 WHERE Name =: TEST_PROD_NAME LIMIT 1];
        
        SBOpportunityCurrencyActionCtrl.updateOpportunityCurrencyCode('USD', opp.Id);
        
        SBQQ__Quote__c q = createQuote(acc.Id, opp.Id, con.Id);
        q.SBPrimary__c = true;
        SBQQ__QuoteLine__c ql = createQuoteLine(q.Id, product.Id);
        
        
        SBOpportunityCurrencyActionCtrl.updateOpportunityCurrencyCode('USD', opp.Id);
        
        SBQQ__Quote__c clonedQuote  = q.clone(true);
        clonedQuote.SBQQ__Distributor__c = acc.Id;
        clonedQuote.SBQQ__Partner__c = acc.Id;
        
        
        CPQQuoteTriggerHandler.markOtherQuotesAsNonPrimary(new List<SBQQ__Quote__c>{q}, new Map<Id, SBQQ__Quote__c>{clonedQuote.Id=>clonedQuote});
        
        CPQQuoteTriggerHandler.getPrimaryQuoteOpptyChanges(new List<SBQQ__Quote__c>{q}, new List<Opportunity>{opp}, new Set<Id>(), new List<Opportunity_Partners__c>());
        
        CPQQuoteTriggerHandler.getPrimaryQuoteOpptyChanges(new List<SBQQ__Quote__c>{new SBQQ__Quote__c()}, new List<Opportunity>{opp}, new Set<Id>(), new List<Opportunity_Partners__c>());
        
        CPQQuoteTriggerHandler.getPrimaryQuoteOpptyChanges(new List<SBQQ__Quote__c>{clonedQuote}, new List<Opportunity>{opp}, new Set<Id>(), new List<Opportunity_Partners__c>());
        
        CPQQuoteTriggerHandler.getPrimaryChanges(new List<SBQQ__Quote__c>{q}, new Map<Id, SBQQ__Quote__c> {clonedQuote.Id => clonedQuote},new Set<Id>(), new Set<Id>());
        
        clonedQuote.SBPrimary__c = true;
        q.SBPrimary__c = false;
        CPQQuoteTriggerHandler.getPrimaryChanges(new List<SBQQ__Quote__c>{q}, new Map<Id, SBQQ__Quote__c> {clonedQuote.Id => clonedQuote},new Set<Id>(), new Set<Id>());
        
        CPQQuoteTriggerHandler.updateQuotesAsPrimary(new Set<Id>{q.Id});
        
        SBQuoteTriggerSelector.queryOpportunityWithLineItems(new Set<Id>{opp.Id});
        Test.startTest();
        CreateQuote.newQuote(opp.Id);
        
        PriceBook2 pb = [Select Id, name From PriceBook2 where Name = 'Master' and CurrencyIsoCode = 'USD' Limit 1];
        try{
            SBOpportunityCurrencyActionCtrl.cloneQuoteWithLines(q.Id,pb.Id,'USD',new List<SBQQ__QuoteLine__c>(),false);
        }catch(Exception e){
            system.debug('SBOpportunityCurrencyActionCtrlTest:Exception'+e.getMessage());
        }
        Test.stopTest();
        
    }

    @isTest
    public static void testSBOpportunityCurrencyActionCtrlV2(){



        SBHttpRequestMock fakeResponse = new SBHttpRequestMock(201,
                'Complete',
                '{}',
                null);
        Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
        Contact con = [SELECT Id FROM Contact WHERE FirstName =: TEST_CONTACT_NAME LIMIT 1];
       // Opportunity opp = [SELECT Id FROM Opportunity WHERE Name =: TEST_OPP_NAME LIMIT 1];
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Account.Name =:TEST_ACCOUNT_NAME LIMIT 1];
        blng__TaxRule__c taxRule = [SELECT Id FROM blng__TaxRule__c WHERE Name =: TEST_TAX_RULE LIMIT 1];
        Product2 product = [SELECT Id FROM Product2 WHERE Name =: TEST_PROD_NAME LIMIT 1];

        SBOpportunityCurrencyActionCtrl.updateOpportunityCurrencyCode('USD', opp.Id);

        SBQQ__Quote__c q = createQuote(acc.Id, opp.Id, con.Id);
        q.SBPrimary__c = true;
        SBQQ__QuoteLine__c ql = createQuoteLine(q.Id, product.Id);


        SBOpportunityCurrencyActionCtrl.updateOpportunityCurrencyCode('USD', opp.Id);

        SBQQ__Quote__c clonedQuote  = q.clone(true);
        clonedQuote.SBQQ__Distributor__c = acc.Id;
        clonedQuote.SBQQ__Partner__c = acc.Id;


        CPQQuoteTriggerHandler.markOtherQuotesAsNonPrimary(new List<SBQQ__Quote__c>{q}, new Map<Id, SBQQ__Quote__c>{clonedQuote.Id=>clonedQuote});

        CPQQuoteTriggerHandler.getPrimaryQuoteOpptyChanges(new List<SBQQ__Quote__c>{q}, new List<Opportunity>{opp}, new Set<Id>(), new List<Opportunity_Partners__c>());

        CPQQuoteTriggerHandler.getPrimaryQuoteOpptyChanges(new List<SBQQ__Quote__c>{new SBQQ__Quote__c()}, new List<Opportunity>{opp}, new Set<Id>(), new List<Opportunity_Partners__c>());

        CPQQuoteTriggerHandler.getPrimaryQuoteOpptyChanges(new List<SBQQ__Quote__c>{clonedQuote}, new List<Opportunity>{opp}, new Set<Id>(), new List<Opportunity_Partners__c>());

        CPQQuoteTriggerHandler.getPrimaryChanges(new List<SBQQ__Quote__c>{q}, new Map<Id, SBQQ__Quote__c> {clonedQuote.Id => clonedQuote},new Set<Id>(), new Set<Id>());

        clonedQuote.SBPrimary__c = true;
        q.SBPrimary__c = false;
        CPQQuoteTriggerHandler.getPrimaryChanges(new List<SBQQ__Quote__c>{q}, new Map<Id, SBQQ__Quote__c> {clonedQuote.Id => clonedQuote},new Set<Id>(), new Set<Id>());

        CPQQuoteTriggerHandler.updateQuotesAsPrimary(new Set<Id>{q.Id});

        SBQuoteTriggerSelector.queryOpportunityWithLineItems(new Set<Id>{opp.Id});
        Test.startTest();
        CreateQuote.newQuote(opp.Id);

        PriceBook2 pb = [Select Id, name From PriceBook2 where Name = 'Master' and CurrencyIsoCode = 'USD' Limit 1];
        try{
            SBOpportunityCurrencyActionCtrl.cloneQuoteWithLines(q.Id,pb.Id,'USD',new List<SBQQ__QuoteLine__c>(),true);
            SBQuoteCloneService.getQuotePartnerFromOpptyPartner(new Opportunity_Partners__c(),'','USD');
        }catch(Exception e){
            system.debug('SBOpportunityCurrencyActionCtrlTest:Exception'+e.getMessage());
        }
        Test.stopTest();

    }

@isTest
    public static void testSBOpportunityCurrencyActionCtrlV3(){



        SBHttpRequestMock fakeResponse = new SBHttpRequestMock(201,
                'Complete',
                '{}',
                null);
        Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
        Contact con = [SELECT Id FROM Contact WHERE FirstName =: TEST_CONTACT_NAME LIMIT 1];
        //Opportunity opp = [SELECT Id FROM Opportunity WHERE Name =: TEST_OPP_NAME LIMIT 1];
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Account.Name =:TEST_ACCOUNT_NAME LIMIT 1];
        blng__TaxRule__c taxRule = [SELECT Id FROM blng__TaxRule__c WHERE Name =: TEST_TAX_RULE LIMIT 1];
        Product2 product = [SELECT Id FROM Product2 WHERE Name =: TEST_PROD_NAME LIMIT 1];

        SBOpportunityCurrencyActionCtrl.updateOpportunityCurrencyCode('USD', opp.Id);

        SBQQ__Quote__c q = createQuote(acc.Id, opp.Id, con.Id);
        q.SBPrimary__c = true;
        q.sbqq__type__c = 'Renewal';
        update q;
        SBQQ__QuoteLine__c ql = createQuoteLine(q.Id, product.Id);


        SBOpportunityCurrencyActionCtrl.updateOpportunityCurrencyCode('USD', opp.Id);

        SBQQ__Quote__c clonedQuote  = q.clone(true);
        clonedQuote.SBQQ__Distributor__c = acc.Id;
        clonedQuote.SBQQ__Partner__c = acc.Id;


        CPQQuoteTriggerHandler.markOtherQuotesAsNonPrimary(new List<SBQQ__Quote__c>{q}, new Map<Id, SBQQ__Quote__c>{clonedQuote.Id=>clonedQuote});

        CPQQuoteTriggerHandler.getPrimaryQuoteOpptyChanges(new List<SBQQ__Quote__c>{q}, new List<Opportunity>{opp}, new Set<Id>(), new List<Opportunity_Partners__c>());

        CPQQuoteTriggerHandler.getPrimaryQuoteOpptyChanges(new List<SBQQ__Quote__c>{new SBQQ__Quote__c()}, new List<Opportunity>{opp}, new Set<Id>(), new List<Opportunity_Partners__c>());

        CPQQuoteTriggerHandler.getPrimaryQuoteOpptyChanges(new List<SBQQ__Quote__c>{clonedQuote}, new List<Opportunity>{opp}, new Set<Id>(), new List<Opportunity_Partners__c>());

        CPQQuoteTriggerHandler.getPrimaryChanges(new List<SBQQ__Quote__c>{q}, new Map<Id, SBQQ__Quote__c> {clonedQuote.Id => clonedQuote},new Set<Id>(), new Set<Id>());

        clonedQuote.SBPrimary__c = true;
        q.SBPrimary__c = false;
        CPQQuoteTriggerHandler.getPrimaryChanges(new List<SBQQ__Quote__c>{q}, new Map<Id, SBQQ__Quote__c> {clonedQuote.Id => clonedQuote},new Set<Id>(), new Set<Id>());

        CPQQuoteTriggerHandler.updateQuotesAsPrimary(new Set<Id>{q.Id});

        SBQuoteTriggerSelector.queryOpportunityWithLineItems(new Set<Id>{opp.Id});
        Test.startTest();
        CreateQuote.newQuote(opp.Id);

        PriceBook2 pb = [Select Id, name From PriceBook2 where Name = 'Master' and CurrencyIsoCode = 'USD' Limit 1];
        try{
            SBOpportunityCurrencyActionCtrl.cloneQuoteWithLines(q.Id,pb.Id,'USD',new List<SBQQ__QuoteLine__c>(),true);
            SBQuoteCloneService.getQuotePartnerFromOpptyPartner(new Opportunity_Partners__c(),'','USD');
        }catch(Exception e){
            system.debug('SBOpportunityCurrencyActionCtrlTest:Exception'+e.getMessage());
        }
        Test.stopTest();

    }


    @isTest
    public static void testupdateQuoteAsPrimary() {

        Test.startTest();
        SBHttpRequestMock fakeResponse = new SBHttpRequestMock(201,
                'Complete',
                '{}',
                null);
        Account acc = [SELECT Id FROM Account WHERE Name = :TEST_ACCOUNT_NAME LIMIT 1];
        Contact con = [SELECT Id FROM Contact WHERE FirstName = :TEST_CONTACT_NAME LIMIT 1];
       // Opportunity opp = [SELECT Id FROM Opportunity WHERE Name = :TEST_OPP_NAME LIMIT 1];
       Opportunity opp = [SELECT Id FROM Opportunity WHERE Account.Name =:TEST_ACCOUNT_NAME LIMIT 1];
        SBQQ__Quote__c qt = createQuote(acc.Id, opp.Id, con.Id);
        SBOpportunityCurrencyActionCtrl.deleteOLI(opp.Id);
        SBOpportunityCurrencyActionCtrl.updateQuoteAsPrimary(qt.Id);
        SBOpportunityCurrencyActionCtrl.markQuoteAsPrimary(qt.Id);
        SBOpportunityCurrencyActionCtrl.unCheckExistingPrimaryQuotes(qt.Id);
        SBOpportunityCurrencyActionCtrl.updateOpportunityFromQuote(qt.Id);
		SBOpportunityCurrencyActionCtrl.getOpportunityPartnersFromQuotePartner(new Quote_Partner__c(),opp.Id);
        SBOpportunityCurrencyActionCtrl.getOpportunityPartners(qt,'Reseller',new List<Opportunity_Partners__c>(),null);
        Test.stopTest();
    }
    
    
}