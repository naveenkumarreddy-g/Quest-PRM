/**
/**
* @description Test class for GetTradeComplianceInfo apex class
* @author Gokulnath K
* @date 09-May-2019 
*/
@isTest class GetTradeComplianceInfo_Test {
        @testSetup
    static void setup(){
        Trigger_Switch__c triggerSwitch = new Trigger_Switch__c();
        triggerSwitch.Name = 'QuoteLineTrigger';
        triggerSwitch.Trigger_Function__c = true;
        insert triggerSwitch;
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
        blng__TaxRule__c taxRule = new blng__TaxRule__c	(
                Name = 'Test Tax Rule',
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
            name='Billing Base Product '+isoCode,
            ProductCode = 'Billing Base Product '+isoCode,
            family='License',
            SBQQ__SubscriptionType__c = 'Renewable',
            SBQQ__SubscriptionPricing__c = 'Fixed Price', 
            SBQQ__SubscriptionTerm__c = 12,
            CurrencyIsoCode = 'USD',//Use always usd
            IsActive = true,
            Start_Date__c = date.newInstance(1900, 1, 1),
            Start_of_Support__c	 = date.newInstance(1900, 1, 1),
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
            Name = 'Billing Account',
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
            FirstName = 'Billing',
            LastName = 'contact',
            AccountId = accountId
        );
        insert con;
        return con;
    }

    public static Opportunity createOpportunity(Id accountId){
        Opportunity opp = new Opportunity(
            Name = 'Test',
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
            ServiceDate = Date.today()
        );
        insert oi;

        //List<OrderItem> selectedOrderItems = [select id from OrderItem];
        //System.assert(selectedOrderItems.size() == 1, 'OrderItem  doesn\t create');

        return oi;
    }
    
    @isTest
    public static void testGK(){
        
        User user = createSysAdminUser();

        System.runAs(user){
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
                new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false)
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
            SBQQ__Quote__c q = createQuote(acc.Id, opp.Id, con.Id);
            SBQQ__QuoteLine__c ql = createQuoteLine(q.Id, product.Id);
            Order order =createOrder(q.Id, acc.Id);
            OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
            oi.SBQQ__QuoteLine__c = ql.Id;
            update oi;
            system.debug('gk-'+order+',oi-'+oi);
            Test.startTest();
		TradeComplianceRequest interfaceRequest = new TradeComplianceRequest();

        TradeComplianceResponse retString = GetTradeComplianceInfo.GetTradeComplianceDetails(order.Id);

        GetTradeComplianceInfo.populatePartner('100 maint st', 'NY', 'USA', 'Test account', '1-test', 'NY', 0);
        GetTradeComplianceInfo.reProcessTradeCompliance(interfaceRequest,order.Id, null);
        system.debug('GK-'+order);
        System.debug('GK-'+'\n retString==' + retString);
        System.assert(retString != null, 'Webservice call is successful');
            Test.stopTest();
           
        }
    }
    /*  
    private static id prodHierarchyId = null;
    private static id opptyId = null;
    private static id endUserId = null;
    private static id contactId = null;
    
  
    private static id partnerId = null;
    private static id distiId = null;
    */
/*    
    public static SBQQ__Quote__c createQuote(boolean primary)
    {
        id rtDefault = Schema.SObjectType.Account.RecordTypeInfosByName.get('Default Account Record Type').RecordTypeId;
        id rtPartner = Schema.SObjectType.Account.RecordTypeInfosByName.get('Partner Account Record Type').RecordTypeId;
        
        if (endUserId == null)
        {
            Account enduser = new Account(Name = 'end user account', Type = 'Commercial', RecordTypeId = rtDefault);
            insert enduser;
            endUserId = enduser.id;
        }
        
        //Platinum +, Platinum, Gold +, Gold, Silver +, Silver, Registered, Global Partner, Distributor
        /*
        if (partnerId == null)
        {
            Account partner = new Account(Name = 'reseller account', Type = 'Partner', RecordTypeId = rtPartner, Partner_Level__c = 'Platinum +');
            insert partner;
            partnerId = partner.id;
        }
        
        if (distiId == null)
        {
            Account disti = new Account(Name = 'disti account', Type = 'Distributor', RecordTypeId = rtPartner);
            insert disti;
            distiId = distiId;
        }
        */
  /*      
        TestGenerateData.createTriggerSwitch('OpportunityHandler', true);           // if true then exit
        TestGenerateData.createTriggerSwitch('Product Sales Credit', true);         // if false then exit
        TestGenerateData.createTriggerSwitch('OpportunityHandlerLineItem', false);  // if true then exit
        TestGenerateData.createTriggerSwitch('Oppty Forecast Product', true);       // if false then exist
        TestGenerateData.createTriggerSwitch('Contact_Role_Validation', false);     // Skip contact role validation
        TestGenerateData.createTriggerSwitch('QuoteLineTrigger', false); 
        
        if (contactId == null)
        {
            Contact c = TestGenerateData.createContact(enduserId);
            contactId = c.id;
        }
        
        if (opptyId == null)
        {
            Opportunity o = TestGenerateData.createopportunity(endUserId);
            o.rvpe__IsDealRegistration__c = false;    //True, False
            o.Competitor_Status__c='No Competition';
            update o;
            opptyId = o.id;
        }
        
        Pricebook2 pb = new Pricebook2(name='US PRICE LIST', CurrencyIsoCode = 'USD', isActive=True, hidden__c = true);
        insert pb;
        
        SBQQ__Quote__c q = new SBQQ__Quote__c();
        q.sbqq__opportunity2__c = opptyId;
        q.SBQQ__Account__c = endUserId;
        q.Business_Unit__c = 'Quest';
        /*
        q.sbqq__partner__c = partnerId;
        q.SBQQ__Distributor__c = distiId;
        */
    /*    q.SBQQ__PrimaryContact__c = contactId;
        q.SBQQ__Status__c = 'Draft';
        q.Bill_To_Account__c = enduserid;
        q.Bill_To_Contact__c = contactId;
        q.Ship_To_Account__c = enduserid;
        q.Ship_To_Contact__c = contactid;
        q.End_User_Account__c = enduserid;
        q.End_User_Contact__c = contactid;
        q.SBQQ__StartDate__c = Date.today();
        q.SBQQ__PricebookId__c = pb.id;
        q.SBQQ__Primary__c = primary;
        insert q;
        
        return q;
    }
    
    public static SBQQ__QuoteLine__c createQuoteLine(SBQQ__Quote__c theQuote, string prdFamily)
    {
        if (prodHierarchyId == null)
        {
            D40_PH_Mapping__c d = new D40_PH_Mapping__c();
            d.Solution_Name__c = 'test';
            insert d;
            
            Product_Group__c pg = new Product_Group__c();
            pg.name = 'test';
            pg.name__c = 'test';    // <-- in q2cdev2 this is filled in automatically but in DEVPOC it's not, and throwing a required field error
            insert pg;
            
            Product_Hierarchy__c ph = new Product_Hierarchy__c();
            ph.name = 'test';
            ph.D40_Value__c = d.Id;
            ph.Business_Unit__c = 'Information Management'; //Filters solution area
            ph.Solution_Area__c = 'Database Management';  //Filters product family
            ph.Level2__c = 'Toad Oracle';           //Product Family, filters product interest
            ph.Level3__c = 'Toad for Oracle';       //Product Interest
            ph.Product_Group__c = pg.Id;
            ph.Assignment_Sales_Team__c=pg.id;
            ph.Segment__c = 'test';
            insert ph;
            
            prodHierarchyId = ph.id;
        }
        
        //License, Maintenance, Professional Services, Subscription
        //A, B, C, D, E, F, G
        Product2 prdA = new Product2();
        prdA.Name = 'TestProduct-' + prdFamily;
        prdA.ProductCode = 'Test-' + prdFamily;
        prdA.isActive = true;
        prdA.Product_Class__c = 'A';
        prdA.Product_Hierarchy__c = prodHierarchyId;
        prdA.Family = prdFamily;
        insert prdA;
        prdA.Family = prdFamily;    // For some reason the family keeps resetting to License.
        update prdA;
        
        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = theQuote.SBQQ__PricebookId__c, Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe1;
        
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = theQuote.Id;
        ql.SBQQ__Product__c = prdA.id;
        ql.SBQQ__Quantity__c = 1;
        
        return ql;
        
    }
    private static testmethod void test_basicQuote()
    {
        //Create test records
        SBQQ__Quote__c quote = createQuote(true);
        List<SBQQ__QuoteLine__c> qlList = new List<SBQQ__QuoteLine__c>();
        qlList.add(createQuoteLine(quote, 'License'));
      //  qlList.add(createQuoteLine(quote, 'Maintenance'));
      //  qlList.add(createQuoteLine(quote, 'Professional Services'));
     //   qlList.add(createQuoteLine(quote, 'Subscription'));
        

        test.startTest();
        
        if (qlList != null && qlList.size() > 0)
            insert qlList;
        
   //     test.stopTest();
        system.debug('GK-QuoteLines'+qlList);
        
        quote.ApprovalStatus__c = 'Approved';
	    quote.SBQQ__Status__c='5 - Pending Order Creation';
        update quote;        
     	system.debug('GK-Quote-'+quote);
        
        quote.SBQQ__Ordered__c=true;
        update quote;
    //    test.startTest();
        List<Order> orders = [select Id from order];
        Order order = orders != null ? orders[0] : null;
		system.debug('GK-'+order);  
		TradeComplianceRequest interfaceRequest = new TradeComplianceRequest();

        TradeComplianceResponse retString = GetTradeComplianceInfo.GetTradeComplianceDetails(order.Id);

        GetTradeComplianceInfo.populatePartner('100 maint st', 'NY', 'USA', 'Test account', '1-test', 'NY', 0);
        GetTradeComplianceInfo.reProcessTradeCompliance(interfaceRequest,order.Id, null);
        system.debug('GK-'+order);
        System.debug('GK-'+'\n retString==' + retString);
        System.assert(retString != null, 'Webservice call is successful');
        test.stopTest();
        
    }

    /*
    private static id quoteLineId = null;
    private static id quoteId = null;


    private static void createQuote()
    {
        id rtDefault = Schema.SObjectType.Account.RecordTypeInfosByName.get('Default Account Record Type').RecordTypeId;
        id rtPartner = Schema.SObjectType.Account.RecordTypeInfosByName.get('Partner Account Record Type').RecordTypeId;

        Account enduser = new Account(Name = 'end user account', Type = 'Commercial', RecordTypeId = rtDefault);
        insert enduser;

        //Platinum +, Platinum, Gold +, Gold, Silver +, Silver, Registered, Global Partner, Distributor
        Account partner = new Account(Name = 'reseller account', Type = 'Partner', RecordTypeId = rtPartner, Partner_Level__c = 'Platinum +');
        insert partner;

        Account disti = new Account(Name = 'disti account', Type = 'Distributor', RecordTypeId = rtPartner);
        insert disti;

        Contact cont = new Contact(FirstName = 'test',LastName='test',Phone='9999999999',Account=disti);
        insert cont;

        Account billTo = new Account(Name = 'Bill To account', Type = 'Commercial', RecordTypeId = rtDefault);
        insert billTo;
       system.debug('-GK-'+billTo);
        Contact billTocont = new Contact(FirstName = 'Bill To test',LastName='Bill To test',Phone='9999998899',AccountId=billTo.Id);
        insert billTocont;
        system.debug('-GK-'+billTocont);
        
       Account endUser1 = new Account(Name = 'End User account1', Type = 'Commercial', RecordTypeId = rtDefault);
        insert endUser1;
       system.debug('-GK-'+endUser1);
        Contact endUsercont = new Contact(FirstName = 'End User test',LastName='End User test',Phone='9999997799',AccountId=endUser1.Id);
        insert endUsercont;
        system.debug('-GK-'+endUsercont);
        system.debug('-GK-End user contacts account'+ endUsercont.AccountId);
        
        Account shipTo = new Account(Name = 'Ship To account', Type = 'Commercial', RecordTypeId = rtDefault);
        insert shipTo;
       system.debug('-GK-'+shipTo);
        Contact shipTocont = new Contact(FirstName = 'Ship To test',LastName='ship To test',Phone='9999996699',AccountId=shipTo.Id);
        insert shipTocont;
        system.debug('-GK-'+shipTocont);
        
        TestGenerateData.createTriggerSwitch('OpportunityHandler', true);			// if true then exit
        TestGenerateData.createTriggerSwitch('Product Sales Credit', true);			// if false then exit
        TestGenerateData.createTriggerSwitch('OpportunityHandlerLineItem', false);	// if true then exit
        TestGenerateData.createTriggerSwitch('TaskBeforeSwitch', true);
        TestGenerateData.createTriggerSwitch('TaskAfterSwitch', true);
        TestGenerateData.createTriggerSwitch('Oppty Forecast Product', true);    // if false then exist
        TestGenerateData.createTriggerSwitch('Contact_Role_Validation', false);    // Skip contact role validation
		OpportunityTriggerHandler.skipTriggerProcessing=true;
        
        Opportunity o = TestGenerateData.createopportunity(enduser.id);
        o.rvpe__IsDealRegistration__c = false;    //True, False
        update o;

        Pricebook2 pb = new Pricebook2(name='US PRICE LIST', CurrencyIsoCode = 'USD', isActive=True, hidden__c = true);
        insert pb;

        D40_PH_Mapping__c d = new D40_PH_Mapping__c();
        d.Solution_Name__c = 'test';
        insert d;

        Product_Group__c pg = new Product_Group__c();
        pg.name = 'test';
        pg.name__c = 'test';	// <-- in q2cdev2 this is filled in automatically but in DEVPOC it's not, and throwing a required field error
        insert pg;

        Product_Hierarchy__c ph = new Product_Hierarchy__c();
        ph.name = 'test';
        ph.D40_Value__c = d.Id;
        ph.Business_Unit__c = 'Information Management';	//Filters solution area
        ph.Solution_Area__c = 'Database Management';  //Filters product family
        ph.Level2__c = 'Toad Oracle';			//Product Family, filters product interest
        ph.Level3__c = 'Toad for Oracle';		//Product Interest
        ph.Product_Group__c = pg.Id;
        ph.Segment__c = 'test';
        insert ph;

        //License, Maintenance, Professional Services, Subscription
        //A, B, C, D, E, F, G
        Product2 prdA = new Product2();
        prdA.Name = 'TestProduct';
        prdA.ProductCode = 'HOMESRCH' ;
        prdA.isActive = true;
        prdA.Product_Class__c = 'A';
        prdA.Product_Hierarchy__c = ph.id;
        prdA.Family='License';
        insert prdA;

        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pe1 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe1;
		system.debug('GK'+pb+','+pg+','+ph+','+prdA+','+pe+','+pe1);
        
        SBQQ__Quote__c q = new SBQQ__Quote__c();
        q.sbqq__opportunity2__c = o.id;
        q.SBQQ__Account__c = enduser.id;
        q.SBQQ__PrimaryContact__c=cont.Id;
        q.sbqq__partner__c = partner.id;
        q.SBQQ__Distributor__c = disti.id;
        q.SBQQ__StartDate__c = Date.today();
        q.SBQQ__PricebookId__c = pb.id;
        q.SBQQ__Primary__c=true;
          q.sbqq__status__c = 'Draft';
        q.Bill_To_Account__c =billTo.id;
        q.Bill_To_Contact__c =billTocont.id;
        q.End_User_Account__c=endUser1.id;
        q.End_User_Contact__c=endUsercont.id;
        q.Ship_To_Account__c=shipTo.id;
        q.Ship_To_Contact__c=shipTocont.id;
        insert q;
        quoteId = q.id;
        system.debug('-GK-Quotes : '+q);	//GK

        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = q.id;
        ql.SBQQ__Product__c = prdA.id;
        ql.SBQQ__Quantity__c = 1;
        ql.Maintenance_Duration__c=12;
        insert ql;
        quoteLineId = ql.id;
        system.debug('-GK-Quote Lines: '+ ql);	//GK


    }

    private static testmethod void test_orderCreation()
    {
        //Create test records
        createQuote();


        SBQQ__Quote__c qtetoupdate;
        qtetoupdate =         [SELECT SBQQ__Status__c FROM SBQQ__Quote__c WHERE Id =: quoteId LIMIT 1];
        qtetoupdate.ApprovalStatus__c = 'Approved';
	    
        update qtetoupdate;        
        system.debug('-GK-'+qtetoupdate);
       /*     
        qtetoupdate.SBQQ__Ordered__c=true;
        update qtetoupdate;
	    
        test.startTest();
        List<Order> orders = [select Id from order];
        Order order = orders != null ? orders[0] : null;
        TradeComplianceRequest interfaceRequest = new TradeComplianceRequest();

        TradeComplianceResponse retString = GetTradeComplianceInfo.GetTradeComplianceDetails(order.Id);

        GetTradeComplianceInfo.populatePartner('100 maint st', 'NY', 'USA', 'Test account', '1-test', 'NY', 0);
        GetTradeComplianceInfo.reProcessTradeCompliance(interfaceRequest,order.Id, null);
        System.debug('\n retString==' + retString);
        System.assert(retString != null, 'Webservice call is successful');
        test.stopTest();

    }
 
    @isTest static void testGetTradeComplianceInfoAPI() {



        Q2CTestDataHelper.loadData();
        SBQQ__Quote__c quote = Q2CTestDataHelper.q;

        System.assert(quote != null && quote.Id != null, 'A quote record is created');

        quote.SBQQ__Ordered__c=true;
        update quote;

        Test.startTest();
        List<Order> orders = [select Id from order];
        Order order = orders != null ? orders[0] : null;

        TradeComplianceResponse retString = GetTradeComplianceInfo.GetTradeComplianceDetails(order.Id);

        System.debug('\n retString==' + retString);
        System.assert(retString != null, 'Webservice call is successful');

        Test.stopTest();

    }*/
}