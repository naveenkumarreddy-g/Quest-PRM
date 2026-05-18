@isTest
class SBLicenceTransferControllerTest {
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
                new Trigger_Switch__c (Name = 'Asset', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = false)
                    
            };
            insert triggerSwitch;
            Account acc = createAccount();
            Contact con = createContact(acc.Id);
            Opportunity opp = createOpportunity(acc.Id);
            OpportunityContactRole oppContactRole = createOppContactRole(opp.Id, con.id);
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
            SBQQ__ChargeType__c = 'Recurring',
            SBQQ__BillingType__c = 'Arrears',
            SBQQ__BillingFrequency__c = 'Monthly',
            Product_Hierarchy__c = ph.id,
            Tenant_Group__c = 'testgroup'
        );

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
        }

        // insert standardPBEntry;
        insert customPBEntries;

        return product;
    }

    public static Account createAccount(){
        Account acc = new Account(
            Name = TEST_ACCOUNT_NAME,
            City__c = 'Aliso Viejo',
            Phone = '235-345-4564',
            Zip_Postal_Code__c = '75043',
            Siebel_Row_Id__c = '1-AX4BC4'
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
            
            //List<SBQQ__Quote__c> selectedQuotes = [select id from SBQQ__Quote__c];
            //System.assert(selectedQuotes.size() == 1, 'Quote doesn\t create');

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

            //List<SBQQ__QuoteLine__c> selectedQl = [select id from SBQQ__QuoteLine__c];
            //System.assert(selectedQl.size() == 1, 'QuoteLine doesn\t create');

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

        //List<Order> selectedOrders = [select id from Order];
       //System.assert(selectedOrders.size() == 1, 'Order doesn\t create');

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

        //List<OrderItem> selectedOrderItems = [select id from OrderItem];
        //System.assert(selectedOrderItems.size() == 1, 'OrderItem  doesn\t create');

        return oi;
    }






    @isTest
    static void testSBLicenceTransferController() {
        Test.startTest();
        User user = createSysAdminUser();

        System.runAs(user){
            
            SBHttpRequestMock fakeResponse = new SBHttpRequestMock(201,
                                                 'Complete',
                                                 '{}',
                                                 null);
              Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
              Contact con = [SELECT Id FROM Contact WHERE FirstName =: TEST_CONTACT_NAME LIMIT 1];
              Opportunity opp = [SELECT Id FROM Opportunity WHERE Name =: TEST_OPP_NAME LIMIT 1];
              blng__TaxRule__c taxRule = [SELECT Id FROM blng__TaxRule__c WHERE Name =: TEST_TAX_RULE LIMIT 1];
              Product2 product = [SELECT Id FROM Product2 WHERE Name =: TEST_PROD_NAME LIMIT 1];
                SBQQ__Quote__c q = createQuote(acc.Id, opp.Id, con.Id);
                SBQQ__QuoteLine__c ql = createQuoteLine(q.Id, product.Id);
                Order order =createOrder(q.Id, acc.Id);
                OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
                oi.SBQQ__QuoteLine__c = ql.Id;
                update oi;
                order.Status = 'Activated';
                update order;

                //order.SBQQ__Contracted__c = true;
                //update order;
            Test.stopTest();

            Asset a = new Asset();
            a.AccountId = acc.Id;
            a.Product2Id = product.Id;
            a.Quantity = 2;
            a.Price = 300;
            a.PurchaseDate = Date.today();
            a.Status = 'Purchased';
            a.Description = 'Allocated Spaces';
            a.Name = 'Membership Inclusive Training';
            a.SBQQ__OrderProduct__c = oi.Id;
            a.SBQQ__QuoteLine__c = ql.id;
            insert a; 
            
            Entitlement e = new Entitlement();        
            e.Quote_Line__c = ql.id;
            e.Quote__c = q.id;
            e.Contract_Action__c = 'Upgrade';
            e.name = 'my test entitlement';
            e.AccountId = acc.id;
            insert e;

            //Create Contract
            Contract contract = SBTestDataFactory.createContract(null,acc.Id,null,'Draft',12,System.today(),
                    System.today().addMonths(12),null,Test.getStandardPricebookId());
            insert contract;
    
            //Create subscriptions
            List<SBQQ__Subscription__c> subscriptions = new List<SBQQ__Subscription__c>();
            SBQQ__Subscription__c primarySubscription1 = SBTestDataFactory.createSubscription(acc.Id,null,100,product.Id,
                    contract.Id,System.today(),System.today().addMonths(12),null);
            subscriptions.add(primarySubscription1);
            insert subscriptions;

            String assetReq = '{"startDate":"2010-08-02","endDate":"","isIncludeAccHierarchy":true,"accountId":"'+ acc.id+'","selectedTab":"Asset"}';
            SBLicenceTransferController.getAssetList(assetReq);
            assetReq = '{"startDate":"2010-08-02","endDate":"","isIncludeAccHierarchy":true,"accountId":"'+ acc.id+'","selectedTab":"Subscription"}';
            SBLicenceTransferController.getAssetList(assetReq);
            assetReq = '{"startDate":"2010-08-02","endDate":"","isIncludeAccHierarchy":true,"accountId":"'+ acc.id+'","selectedTab":"Contract"}';
            SBLicenceTransferController.getAssetList(assetReq);
            assetReq = '{"startDate":"2010-08-02","endDate":"","isIncludeAccHierarchy":true,"accountId":"'+ acc.id+'","selectedTab":"Entitlement"}';
            SBLicenceTransferController.getAssetList(assetReq);

            assetReq = '{"startDate":"2010-08-02","endDate":"","isIncludeAccHierarchy":true,"accountId":"'+ acc.id+'","selectedTab":"Asset", "searchText" : "sku"}';
            SBLicenceTransferController.getAssetList(assetReq);

            assetReq = '{"startDate":"","endDate":"","isIncludeAccHierarchy":false,"accountId":"","selectedTab":"Asset","searchAssetNameText":"GFG","searchSubscriptionNoText":"WFWF","searchProductCodeText":"WFWF","searchProductGroupText":"WFFW","productFamily":"License"}';
            SBLicenceTransferController.getAssetList(assetReq);
        }
    }
    
     @isTest
    static void testSBLicenceTransferControllerV5() {
        Test.startTest();
        User user = createSysAdminUser();

        System.runAs(user){
            
            SBHttpRequestMock fakeResponse = new SBHttpRequestMock(201,
                                                 'Complete',
                                                 '{}',
                                                 null);
              Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
              Contact con = [SELECT Id FROM Contact WHERE FirstName =: TEST_CONTACT_NAME LIMIT 1];
              Opportunity opp = [SELECT Id FROM Opportunity WHERE Name =: TEST_OPP_NAME LIMIT 1];
              blng__TaxRule__c taxRule = [SELECT Id FROM blng__TaxRule__c WHERE Name =: TEST_TAX_RULE LIMIT 1];
              Product2 product = [SELECT Id FROM Product2 WHERE Name =: TEST_PROD_NAME LIMIT 1];
                SBQQ__Quote__c q = createQuote(acc.Id, opp.Id, con.Id);
                SBQQ__QuoteLine__c ql = createQuoteLine(q.Id, product.Id);
                Order order =createOrder(q.Id, acc.Id);
                OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
                oi.SBQQ__QuoteLine__c = ql.Id;
                update oi;
                order.Status = 'Activated';
                update order;

                order.SBQQ__Contracted__c = true;
                update order;
            Test.stopTest();

            Asset a = new Asset();
            a.AccountId = acc.Id;
            a.Product2Id = product.Id;
            a.Quantity = 2;
            a.Price = 300;
            a.PurchaseDate = Date.today();
            a.Status = 'Purchased';
            a.Description = 'Allocated Spaces';
            a.Name = 'Membership Inclusive Training';
            a.SBQQ__OrderProduct__c = oi.Id;
            a.SBQQ__QuoteLine__c = ql.id;
            insert a; 

            Entitlement e = new Entitlement();        
            e.Quote_Line__c = ql.id;
            e.Quote__c = q.id;
            e.Contract_Action__c = 'Upgrade';
            e.name = 'my test entitlement';
            e.AccountId = acc.id;
            insert e;

            String assetReq = '{"startDate":"2010-08-02","endDate":"","isIncludeAccHierarchy":true,"accountId":"'+ acc.id+'","selectedTab":"Asset"}';
            SBLicenceTransferController.getAssetList(assetReq);
            assetReq = '{"startDate":"2010-08-02","endDate":"","isIncludeAccHierarchy":true,"accountId":"'+ acc.id+'","selectedTab":"Subscription"}';
            SBLicenceTransferController.getAssetList(assetReq);
            assetReq = '{"startDate":"2010-08-02","endDate":"","isIncludeAccHierarchy":true,"accountId":"'+ acc.id+'","selectedTab":"Contract"}';
            SBLicenceTransferController.getAssetList(assetReq);
            assetReq = '{"startDate":"2010-08-02","endDate":"","isIncludeAccHierarchy":true,"accountId":"'+ acc.id+'","selectedTab":"Entitlement"}';
            SBLicenceTransferController.getAssetList(assetReq);

            assetReq = '{"startDate":"2010-08-02","endDate":"","isIncludeAccHierarchy":true,"accountId":"'+ acc.id+'","selectedTab":"Asset", "searchText" : "sku"}';
            SBLicenceTransferController.getAssetList(assetReq);

            assetReq = '{"startDate":"","endDate":"","isIncludeAccHierarchy":false,"accountId":"","selectedTab":"Asset","searchAssetNameText":"GFG","searchSubscriptionNoText":"WFWF","searchProductCodeText":"WFWF","searchProductGroupText":"WFFW","productFamily":"License"}';
            SBLicenceTransferController.getAssetList(assetReq);
        }
    }

    @isTest
    static void testSBLicenceTransferControllerV1() {
        Test.startTest();
        User user = createSysAdminUser();

        System.runAs(user){
            
            SBHttpRequestMock fakeResponse = new SBHttpRequestMock(201,
                                                 'Complete',
                                                 '{}',
                                                 null);
              Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
              Contact con = [SELECT Id FROM Contact WHERE FirstName =: TEST_CONTACT_NAME LIMIT 1];
              Opportunity opp = [SELECT Id FROM Opportunity WHERE Name =: TEST_OPP_NAME LIMIT 1];
              blng__TaxRule__c taxRule = [SELECT Id FROM blng__TaxRule__c WHERE Name =: TEST_TAX_RULE LIMIT 1];
              Product2 product = [SELECT Id FROM Product2 WHERE Name =: TEST_PROD_NAME LIMIT 1];
                SBQQ__Quote__c q = createQuote(acc.Id, opp.Id, con.Id);
                SBQQ__QuoteLine__c ql = createQuoteLine(q.Id, product.Id);
                Order order =createOrder(q.Id, acc.Id);
                OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
                oi.SBQQ__QuoteLine__c = ql.Id;
                update oi;
                order.Status = 'Activated';
                update order;

                //order.SBQQ__Contracted__c = true;
                //update order;
            Test.stopTest();

            //Create Contract
            Contract contract = SBTestDataFactory.createContract(null,acc.Id,null,'Draft',12,System.today(),
                    System.today().addMonths(12),null,Test.getStandardPricebookId());
            insert contract;
    
            //Create subscriptions
            List<SBQQ__Subscription__c> subscriptions = new List<SBQQ__Subscription__c>();
            SBQQ__Subscription__c primarySubscription1 = SBTestDataFactory.createSubscription(acc.Id,null,100,product.Id,
                    contract.Id,System.today(),System.today().addMonths(12),null);
            subscriptions.add(primarySubscription1);
            insert subscriptions;
            
            SBLicenceTransferController sbLicence = new SBLicenceTransferController();
            

            SBLicenceTransferController.AssetWrp assetWrp = new SBLicenceTransferController.AssetWrp();
            String contractNumber = assetWrp.contractNumber;
            String Account = assetWrp.Account;

            Asset a = new Asset();
            a.AccountId = acc.Id;
            a.Product2Id = product.Id;
            a.Quantity = 2;
            a.Price = 300;
            a.PurchaseDate = Date.today();
            a.Status = 'Purchased';
            a.Description = 'Allocated Spaces';
            a.Name = 'Membership Inclusive Training';
            a.SBQQ__OrderProduct__c = oi.Id;
            a.SBQQ__QuoteLine__c = ql.id;
            insert a;       

            String assetReq = '{"sourceAccId":"'+ acc.Id +'","destinationAccId":"'+ acc.Id +'","assestIdsStr":"'+ a.Id +'","selectedTab":"Asset"}';
            SBLicenceTransferController.tranferAssetList(assetReq);

            List<Contract> contracts = [Select Id From Contract order By Createddate desc];
            assetReq = '{"sourceAccId":"'+ acc.Id +'","destinationAccId":"'+ acc.Id +'","assestIdsStr":"'+ contracts[0].Id +'","selectedTab":"Contract"}';
            SBLicenceTransferController.tranferAssetList(assetReq);

            List<SBQQ__Subscription__c> subList = [SELECT ID, PPM_ID__c,SBQQ__QuoteLine__c FROM SBQQ__Subscription__c];
            assetReq = '{"sourceAccId":"'+ acc.Id +'","destinationAccId":"'+ acc.Id +'","assestIdsStr":"'+ subList[0].Id +'","selectedTab":"Subscription"}';
            SBLicenceTransferController.tranferAssetList(assetReq);

            Entitlement e = new Entitlement();        
            e.Quote_Line__c = ql.id;
            e.Quote__c = q.id;
            e.Contract_Action__c = 'Upgrade';
            e.name = 'my test entitlement';
            e.AccountId = acc.id;
            insert e;

            List<Entitlement> assetEntitlements =  [SELECT Id FROM Entitlement];
            
            assetReq = '{"sourceAccId":"'+ acc.Id +'","destinationAccId":"'+ acc.Id +'","assestIdsStr":"'+ assetEntitlements[0].Id +'","selectedTab":"Entitlement"}';
            SBLicenceTransferController.tranferAssetList(assetReq);
            //SBLicenceTransferController.tranferAssetsAsc(assetReq);
        }
    }
    @isTest
    static void testSBLicenceTransferControllerV3() {
        Test.startTest();
        User user = createSysAdminUser();

        System.runAs(user){
            
            SBHttpRequestMock fakeResponse = new SBHttpRequestMock(201,
                                                 'Complete',
                                                 '{}',
                                                 null);
              Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
              Contact con = [SELECT Id FROM Contact WHERE FirstName =: TEST_CONTACT_NAME LIMIT 1];
              Opportunity opp = [SELECT Id FROM Opportunity WHERE Name =: TEST_OPP_NAME LIMIT 1];
              blng__TaxRule__c taxRule = [SELECT Id FROM blng__TaxRule__c WHERE Name =: TEST_TAX_RULE LIMIT 1];
              Product2 product = [SELECT Id FROM Product2 WHERE Name =: TEST_PROD_NAME LIMIT 1];
                SBQQ__Quote__c q = createQuote(acc.Id, opp.Id, con.Id);
                SBQQ__QuoteLine__c ql = createQuoteLine(q.Id, product.Id);
                Order order =createOrder(q.Id, acc.Id);
                OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
                oi.SBQQ__QuoteLine__c = ql.Id;
                update oi;
                order.Status = 'Activated';
                update order;

               // order.SBQQ__Contracted__c = true;
               // update order;
            Test.stopTest();

            //Create Contract
            Contract contract = SBTestDataFactory.createContract(null,acc.Id,null,'Draft',12,System.today(),
                    System.today().addMonths(12),null,Test.getStandardPricebookId());
            insert contract;
    
            //Create subscriptions
            List<SBQQ__Subscription__c> subscriptions = new List<SBQQ__Subscription__c>();
            SBQQ__Subscription__c primarySubscription1 = SBTestDataFactory.createSubscription(acc.Id,null,100,product.Id,
                    contract.Id,System.today(),System.today().addMonths(12),null);
            subscriptions.add(primarySubscription1);
            insert subscriptions;
            Asset a = new Asset();
            a.AccountId = acc.Id;
            a.Product2Id = product.Id;
            a.Quantity = 2;
            a.Price = 300;
            a.PurchaseDate = Date.today();
            a.Status = 'Purchased';
            a.Description = 'Allocated Spaces';
            a.Name = 'Membership Inclusive Training';
            a.SBQQ__OrderProduct__c = oi.Id;
            a.SBQQ__QuoteLine__c = ql.id;
            insert a;       

            String assetReq = '{"startDate":"2010-08-02","endDate":"2010-08-02","isIncludeAccHierarchy":true,"accountId":"'+ acc.id+'","selectedTab":"Asset"}';
            SBLicenceTransferController.getAssetList(assetReq);

            Entitlement e = new Entitlement();        
            e.Quote_Line__c = ql.id;
            e.Quote__c = q.id;
            e.Contract_Action__c = 'Upgrade';
            e.name = 'my test entitlement';
            e.AccountId = acc.id;
            insert e;

            List<Entitlement> assetEntitlements =  [SELECT Id FROM Entitlement];

            Map<String,Object> assetReqMap = new Map<String,Object>{
                'sourceAccId' => acc.id,
                'entitlementRecordsStr' => JSON.serializePretty(new List<Object>{ new Map<String,Object>{
                    'timsLicenceNo' => '111',
                    'siebelOrderNumber' => '111',
                    'siebelRowId' => '111',
                    'startDateObj' => '2018-05-02',
                    'id' => assetEntitlements[0].Id,
                    'accountName' => acc.Id
                }})

            };
            
            SBLicenceTransferController.updateLicence(JSON.serializePretty(assetReqMap));
            assetReqMap = new Map<String,Object>{
                'componentName' => 'ASSET_UPDATE'
            };
            SBLicenceTransferController.hasComponentAccess(JSON.serializePretty(assetReqMap));

            List<Contract> assetContractList  = [
                SELECT Id,Name,ContractNumber, AccountId, SBQQ__RenewalOpportunity__c, SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__c, 
                SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Contact__c,SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Account__c, SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.SBQQ__Partner__c,SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Name,SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Account__r.Name,
                SBQQ__Quote__c,SBQQ__Quote__r.Bill_To_Contact__c,SBQQ__Quote__r.Bill_To_Account__c, SBQQ__Quote__r.SBQQ__Partner__c,SBQQ__Quote__r.Name,SBQQ__Quote__r.Bill_To_Account__r.Name
                FROM Contract];

            SBLicenceTransferController.sendRenewalQuoteNotification(assetContractList[0]);
            
        }
    }
    
    @isTest
    static void testSBLicenceTransferControllerV4() {
        Test.startTest();
        User user = createSysAdminUser();

        System.runAs(user){
            
            SBHttpRequestMock fakeResponse = new SBHttpRequestMock(201,
                                                 'Complete',
                                                 '{}',
                                                 null);
              Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
              Contact con = [SELECT Id FROM Contact WHERE FirstName =: TEST_CONTACT_NAME LIMIT 1];
              Opportunity opp = [SELECT Id FROM Opportunity WHERE Name =: TEST_OPP_NAME LIMIT 1];
              blng__TaxRule__c taxRule = [SELECT Id FROM blng__TaxRule__c WHERE Name =: TEST_TAX_RULE LIMIT 1];
              Product2 product = [SELECT Id FROM Product2 WHERE Name =: TEST_PROD_NAME LIMIT 1];
                SBQQ__Quote__c q = createQuote(acc.Id, opp.Id, con.Id);
                SBQQ__QuoteLine__c ql = createQuoteLine(q.Id, product.Id);
                Order order =createOrder(q.Id, acc.Id);
                OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
                oi.SBQQ__QuoteLine__c = ql.Id;
                update oi;
                order.Status = 'Activated';
                update order;

               // order.SBQQ__Contracted__c = true;
               // update order;
            Test.stopTest();

            //Create Contract
            Contract contract = SBTestDataFactory.createContract(null,acc.Id,null,'Draft',12,System.today(),
                    System.today().addMonths(12),null,Test.getStandardPricebookId());
            insert contract;
    
            //Create subscriptions
            List<SBQQ__Subscription__c> subscriptions = new List<SBQQ__Subscription__c>();
            SBQQ__Subscription__c primarySubscription1 = SBTestDataFactory.createSubscription(acc.Id,null,100,product.Id,
                    contract.Id,System.today(),System.today().addMonths(12),null);
            subscriptions.add(primarySubscription1);
            insert subscriptions;
            Asset a = new Asset();
            a.AccountId = acc.Id;
            a.Product2Id = product.Id;
            a.Quantity = 2;
            a.Price = 300;
            a.PurchaseDate = Date.today();
            a.Status = 'Purchased';
            a.Description = 'Allocated Spaces';
            a.Name = 'Membership Inclusive Training';
            a.SBQQ__OrderProduct__c = oi.Id;
            a.SBQQ__QuoteLine__c = ql.id;
            insert a;       

            String assetReq = '{"startDate":"2010-08-02","endDate":"2010-08-02","isIncludeAccHierarchy":true,"accountId":"'+ acc.id+'","selectedTab":"Asset"}';
            SBLicenceTransferController.getAssetList(assetReq);

            Entitlement e = new Entitlement();        
            e.Quote_Line__c = ql.id;
            e.Quote__c = q.id;
            e.Contract_Action__c = 'Upgrade';
            e.name = 'my test entitlement';
            e.AccountId = acc.id;
            insert e;

            List<Entitlement> assetEntitlements =  [SELECT Id FROM Entitlement];

            Map<String,Object> assetReqMap = new Map<String,Object>{
                'sourceAccId' => acc.id,
                'entitlementRecordsStr' => JSON.serializePretty(new List<Object>{ new Map<String,Object>{
                    'timsLicenceNo' => '111',
                    'siebelOrderNumber' => '111',
                    'siebelRowId' => '111',
                    'startDateObj' => '2018-05-02',
                    'id' => a.Id,
                    'accountName' => acc.Id
                }})
            };
            
            SBLicenceTransferController.updateLicence(JSON.serializePretty(assetReqMap));
            
            assetReqMap = new Map<String,Object>{
                'sourceAccId' => acc.id,
                'entitlementRecordsStr' => JSON.serializePretty(new List<Object>{ new Map<String,Object>{
                    'timsLicenceNo' => '111',
                    'siebelOrderNumber' => '111',
                    'siebelRowId' => '111',
                    'startDateObj' => '2018-05-02',
                    'id' => subscriptions[0].Id,
                    'accountName' => acc.Id
                }})
            };
            
            SBLicenceTransferController.updateLicence(JSON.serializePretty(assetReqMap));
            
            assetReqMap = new Map<String,Object>{
                'componentName' => 'ASSET_UPDATE'
            };
            SBLicenceTransferController.hasComponentAccess(JSON.serializePretty(assetReqMap));

            List<Contract> assetContractList  = [
                SELECT Id,Name,ContractNumber, AccountId, SBQQ__RenewalOpportunity__c, SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__c, 
                SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Contact__c,SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Account__c, SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.SBQQ__Partner__c,SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Name,SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Account__r.Name,
                SBQQ__Quote__c,SBQQ__Quote__r.Bill_To_Contact__c,SBQQ__Quote__r.Bill_To_Account__c, SBQQ__Quote__r.SBQQ__Partner__c,SBQQ__Quote__r.Name,SBQQ__Quote__r.Bill_To_Account__r.Name
                FROM Contract];

            SBLicenceTransferController.sendRenewalQuoteNotification(assetContractList[0]);
            
        }
    }
}