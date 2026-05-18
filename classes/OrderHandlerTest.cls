@isTest
public class OrderHandlerTest {

    static String TEST_ORDER_NAME = 'TEST_ORDER_1234';
    static String TEST_ACCOUNT_NAME = 'TEST_ACCOUNT';
    static String TEST_CONTACT_NAME = 'TEST_CONTACT';
    static String TEST_OPP_NAME = 'TEST_OPP_NAME';
    static String TEST_TAX_RULE = 'TEST_TAX_RULE';
    static String TEST_PROD_NAME = 'TEST_PROD_NAME';

    @testSetup 
    static void setup() {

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
            new Trigger_Switch__c (Name = 'QuoteLineTrigger ', Trigger_Function__c = false)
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
          //  SBQQ__ChargeType__c = 'Recurring',
          //  SBQQ__BillingType__c = 'Arrears',
          //  SBQQ__BillingFrequency__c = 'Monthly',
            SBQQ__SubscriptionPricing__c ='Fixed Price',
            SBQQ__SubscriptionType__c = 'Renewable', 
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
            Product_Hierarchy__c = ph.id,
            Tenant_Group__c = 'testgroup'
        );

        insert product;
        product.SBQQ__ChargeType__c = 'Recurring';
            product.SBQQ__BillingType__c = 'Arrears';
            product.SBQQ__BillingFrequency__c = 'Monthly';
        update product;
        Product2 product3 = new Product2(
            name=TEST_PROD_NAME+'1',
            ProductCode = 'Billing Base Product2 '+isoCode,
            family='License',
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
            SBQQ__ChargeType__c = 'One-Time',
            Product_Hierarchy__c = ph.id,
            Tenant_Group__c = 'testgroup'
        );

        insert product3;
        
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
        insert customPBEntries;

        return product;
    }

    public static Account createAccount(){
        Account acc = new Account(
            Name = TEST_ACCOUNT_NAME,
            City__c = 'Aliso Viejo',
            Phone = '235-345-4564',
            Zip_Postal_Code__c = '75043',
            Status__c ='Approved',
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
            Bill_To_Account__c=accountId,
            Ship_To_Account__c=accountId,
            End_User_Account__c=accountId,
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
            Quest_Product_Family__c = 'License'
        );
        insert oi;

        return oi;
    }
        private static testmethod void test_GKorderComplianceCheck_items() {
Test.startTest();
       Account acc = [SELECT Id,Status__c FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
              Contact con = [SELECT Id FROM Contact WHERE FirstName =: TEST_CONTACT_NAME LIMIT 1];
              Opportunity opp = [SELECT Id FROM Opportunity WHERE Name =: TEST_OPP_NAME LIMIT 1];
              blng__TaxRule__c taxRule = [SELECT Id FROM blng__TaxRule__c WHERE Name =: TEST_TAX_RULE LIMIT 1];
              Product2 product = [SELECT Id FROM Product2 WHERE Name =: TEST_PROD_NAME LIMIT 1];
                SBQQ__Quote__c q = createQuote(acc.Id, opp.Id, con.Id);
                SBQQ__QuoteLine__c ql = createQuoteLine(q.Id, product.Id);
                Order order =createOrder(q.Id, acc.Id);
                OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
                oi.SBQQ__QuoteLine__c = ql.Id;
            oi.SBQQ__DefaultSubscriptionTerm__c = 12;
                update oi;
		List<Order> orders = [SELECT Id,OrderNumber,End_User_Region__c,TotalAmount,OpportunityId,SBQQ__Quote__c,Status,Type__c,Quote_Source__c,PSOProductCount__c,PSO_Required_Count__c FROM order];
      
        OrderTriggerHandler.isPaymentMethodBillMe(q);
        OrderTriggerHandler.isPaymentMethodCC(q);
        OrderTriggerHandler.isPaymentLt10000(q,order);
        OrderTriggerHandler.webOrderEligigbleForBackOffice(acc, null,null,order, q);

        OrderTriggerHandler.sendForComplianceCheck(new Set<Id>{order.Id});
		OrderTriggerHandler.createOEOrderCase(orders,new Map<Id,order>{order.Id=>order});
        OrderTriggerHandler.runAfterUpdateOnce = true;
     
        order.status ='Compliance Hold';
        update order;
         List<orderitem> orderitems = [SELECT Id,Line_number__C, quote_line_type__c, product_code__C, sbqq__requiredby__c ,related_license_item_id__C FROM orderitem where orderid=:order.Id ];
         List<orderitem> orderitemsupd= new List<orderitem>();
     
         for(orderitem o : orderitems){
             if(o.product_code__C == 'AAA-BBB-PB')	o.Quote_Line_Type__c = 'Perpetual License/Maint.';
             if(o.product_code__C == 'AAA-BBB-KS')  o.Quote_Line_Type__c = 'Forward Maintenance';
             orderitemsupd.add(o);
         }
         if(orderitemsupd.size() > 0) update orderitemsupd;
     
		system.debug('orderitems: '+ orderitemsupd);

 		OrderTriggerHandler.runAfterUpdateOnce = true;
        order.status ='4-Submit to Oracle';
        update order;

        order.Quote_Source__c ='Web';
        order.status ='10-Completed';
        update order;

        Map<Id,Order> oldOrder = new Map<Id,Order>();
        oldOrder.put(order.Id,order);
        OrderTriggerHandler.setOpportunityToBooked(new List<Order>{order},oldOrder);
        order.Status = '11-Cancelled';

        update order;

        List<order> ordlist = new list<order>();
            ordlist.add(order);

        OrderTriggerHandler.cancellation(ordlist, new Map<Id,order>{order.Id=>orders[0]});

        Test.stopTest();
    }

    private static testmethod void test_orderactivation() {
        Test.startTest();
        Account acc = [SELECT Id,Status__c FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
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
		List<Order> orders = [SELECT Id,SBQQ__Quote__c,Status,Is_Rebill_Opportunity__c ,PaymentTerms__c,BillToLegalEntity__c,Previous_OP_Owner__c,Auto_Book__c,Auto_Book_Exception__c,Auto_Book_Exception_Message__c,OPOwner__c,Type__c,TotalAmount,Quote_Source__c,PSOProductCount__c,PSO_Required_Count__c FROM order];
      
        OrderTriggerHandler.runAfterUpdateOnce = true;
     
         List<orderitem> orderitems = [SELECT Id, Line_number__C, quote_line_type__c, product_code__C, sbqq__requiredby__c ,related_license_item_id__C FROM orderitem where orderid=:order.Id ];
         List<orderitem> orderitemsupd= new List<orderitem>();
     
        for(orderitem o : orderitems){
            if(o.product_code__C == 'AAA-BBB-PB')	o.Quote_Line_Type__c = 'Perpetual License/Maint.';
            if(o.product_code__C == 'AAA-BBB-KS')  o.Quote_Line_Type__c = 'Forward Maintenance';
            orderitemsupd.add(o);
        }

        if(orderitemsupd.size() > 0) update orderitemsupd;
     
		System.debug('orderitems: '+ orderitemsupd);
		List<order> ordlist = new list<order>();
 		OrderTriggerHandler.runAfterUpdateOnce = true;
        order.status ='4-Submit to Oracle';
        order.Auto_Book__c=true;
        order.PaymentTerms__c='Credit Card';
        update order;

        ordlist.add(order);
        OrderTriggerHandler.handleAutoBook(ordlist);
        OrderTriggerHandler.autoBookOnChange(ordlist,new Map<Id,order>{order.Id=>orders[0]});
   
        order.BillToLegalEntity__c='462 - Brazil';
        update order;
        ordlist.clear();
        ordlist.add(order);
        OrderTriggerHandler.handleAutoBook(ordlist);
        order.Quote_Source__c = 'Web';
        order.PaymentTerms__c='Net 30';
        update order;

        ordlist.clear();
        ordlist.add(order);
        OrderTriggerHandler.setOrderStatus(ordlist, new Map<Id,order>{order.Id=>orders[0]}, false); 
        OrderTriggerHandler.handleAutoBook(ordlist);
        order.Auto_Book__c=false;
        update order;

        ordlist.clear();
        ordlist.add(order);
        OrderTriggerHandler.handleAutoBook(ordlist);

        Test.stopTest();
    }
    
    @isTest
    public static void testOrderTrigger(){
        
        Test.startTest();
        User user = createSysAdminUser();

        System.runAs(user){
            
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

            Test.stopTest();
        }
    }

    @isTest
    public static void testOrderTriggerActivation(){
        
        Test.startTest();
        User user = createSysAdminUser();

        System.runAs(user){
            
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
            oi.SBQQ__DefaultSubscriptionTerm__c = 12;
            q.Quote_Source__c='Web';
            q.SBQQ__Status__c = '3 - Sent to Customer';
            update q;

            List<order> neworderlist = new List<order>();
            neworderlist.add(order);
            OrderTriggerHandler.updateWebQuoteStatus(neworderlist);
            update oi;

            Map<Id,order> oldordlist = new Map<Id,order>{order.Id=>order};
            OrderTriggerHandler.runAfterUpdateOnce = true;
            order.Auto_Book__c=true;
            order.Status = '10-Completed';
            update order;
            neworderlist.clear();
            neworderlist.add(order);
            OrderTriggerHandler.autoBookOnChange(neworderlist, oldordlist); 
            order.OPOwner__c=Credentials__c.getOrgDefaults().Renewal_1K_User_Id__c;
            update order;
            system.debug('testclass1: '+oldordlist);
            Test.stopTest();

        }
    }
}