@isTest
global class AutoOrderTaxSchedule_Test {
            global static String TEST_EMAIL = 'test@gmail.com';
            global static String TEST_FIRST_NAME = 'Test';
            global static String TEST_LAST_NAME = 'LastName';
            global static String TEST_MOBILE = '+19999999999';
            
            global static String TEST_ACCOUNT_NAME = 'Trial Subscription API Placeholder Account';
            global static String TEST_PRODUCT_NAME = 'TEST PRODUCT';
            global static String TEST_SKU = 'TEST-SKU-TRIAL';
            global static String TEST_ORDER_NAME = 'TEST ORDER NAME';
            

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
                 new Trigger_Switch__c (Name = 'QuoteLineTrigger ', Trigger_Function__c = false)
                
            };
            insert triggerSwitch;
		insert new Credentials__c(
	        VAT_API_TOKEN__c='1F9D977C-A976-4423-A570-F107F327013D',
	        VAT_API_URL__c='https://stage-api.quest.com/api/sfdc/getVATs',
	        TAX_API_Key__c='96389B62-0723-491B-8F25-8FDCAF965745',
            Tax_Password__c='TAX_WEB_SERVICE',
            TAX_URL__c='https://stage-api.quest.com/tax/R12UAT?api_key=',
            Tax_UserName__c='DSG$569a'
        );
            Account acc = createAccount();
            Contact con = createContact(acc.Id);
            Opportunity opp = createOpportunity(acc.Id);
            OpportunityContactRole oppContactRole = createOppContactRole(opp.Id, con.id);

            blng__BillingRule__c billingRule = createBillingRule();
            blng__TaxRule__c taxRule = createTaxRule();
            blng__RevenueRecognitionRule__c revRecRule = createRevenueRecognitionRule();
            Product2 product = createBaseBillingProduct('USD', billingRule.Id, taxRule.Id, revRecRule.Id);
            SBQQ__Quote__c q = createQuote(acc.Id, opp.Id, con.Id);
            SBQQ__QuoteLine__c ql = createQuoteLine(q.Id, product.Id);
        	SBQQ__QuoteLine__c ql2 = createQuoteLine(q.Id, ql, product.Id);
        
        	//SBQQ__QuoteLine__c ql3 = createQuoteLine(q.Id, product.Id);
            //ql3.SBQQ__RequiredBy__c=ql2.Id;
            opp.SBQQ__Contracted__c = true;
            update opp;
            Order order = createOrder(q.Id, acc.Id);
            OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
            oi.SBQQ__QuoteLine__c = ql.Id;
            update oi;
            OrderItem oi2 = createOrderItem(product.Id, order.Id, taxRule.Id);
            oi2.SBQQ__QuoteLine__c = ql2.Id;
            update oi2;
            //OrderItem oi3 = createOrderItem(product.Id, order.Id, taxRule.Id);
            //oi3.SBQQ__QuoteLine__c = ql3.Id;
            //update oi3;        
            order.SBQQ__Contracted__c = true;
            update order;
    }
    @isTest
    static void mainTestMethod(){
        Test.startTest();
        TaxApi.TEST_ENABLED = true;
        TaxApi.TEST_SUCCESS = false;
        
    	VatApi.TEST_ENABLED = true;
    	VatApi.TEST_SUCCESS = true;

        List<Contract> contracts = [SELECT Id,Renewal_Exclusions_Rules_Enabled__c,ContractTerm,SBQQ__RenewalQuoted__c, EndDate FROM Contract];
        for(Contract contract: contracts){
            contract.ContractTerm = 1;
            contract.Non_Automatic_Renewal__c=true;
            contract.endDate  = Date.today();
           	contract.SBQQ__RenewalQuoted__c=true;
            contract.Renewal_Exclusions_Rules_Enabled__c=true;          
        }
        update contracts;
        system.debug('gk:C '+contracts);
      /*  List<SBQQ__Subscription__c> subs = [select id,name from  SBQQ__Subscription__c];
        Product2 prod = [select id,Status__c from Product2 limit 1];
        prod.Status__c = 'Inactive';
        update prod;
        system.debug('gk: P '+prod);
       // system.debug('gk: S '+subs);
       */
        List<SBQQ__Quote__c> quotes = [SELECT Id,name,TaxCalculated__c,SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.Renewal_Exclusions_Rules_Enabled__c FROM SBQQ__Quote__c];
        system.debug('gk: Q: '+quotes + ',rc: '+quotes[1].SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.Renewal_Exclusions_Rules_Enabled__c);
        SBQQ__Quote__c qte = quotes[1];
        Id renQtId = qte.Id;
        
 		if(renQtId != null)
        {
			AutoRenewOrderTaxSchedule arordertax = new AutoRenewOrderTaxSchedule();
        String sch = '0 30 * * * ?'; 
        System.schedule('AutoRenewOrderTaxSchedule_30', sch, arordertax);
        }
        Test.stopTest();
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
            AccountId = accountId,
            Email = 'testEmail@questinvalid.com'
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
            
            List<SBQQ__Quote__c> selectedQuotes = [select id from SBQQ__Quote__c];
       //     System.assert(selectedQuotes.size() == 1, 'Quote doesn\t create');

            return q;
    }
    public static SBQQ__QuoteLine__c createQuoteLine(Id quoteId,SBQQ__QuoteLine__c ql1, Id productId){
        
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c(
                sbqq__quote__c = quoteId,
                SBQQ__Product__c = productId,
                SBQQ__Quantity__c = 1,
                SBQQ__OptionLevel__c=1,
               SBQQ__OptionType__c='Component',
            SBQQ__RequiredBy__c=ql1.id,
                Delivery_Method2__c='Electronic',
                SBQQ__StartDate__c = Date.today(),
                SBQQ__EndDate__c = date.today().addDays(180)
            );
            insert ql;

            List<SBQQ__QuoteLine__c> selectedQl = [select id from SBQQ__QuoteLine__c];
     //       System.assert(selectedQl.size() == 1, 'QuoteLine doesn\t create');

            return ql;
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

            List<SBQQ__QuoteLine__c> selectedQl = [select id from SBQQ__QuoteLine__c];
     //       System.assert(selectedQl.size() == 1, 'QuoteLine doesn\t create');

            return ql;
    }
    public static Order createOrder(Id quoteId, Id accountId){
        Order order = new Order(
            AccountId = accountId,
            Pricebook2Id = Test.getStandardPricebookId(),
            Status = 'Activated',
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = quoteId,
            blng__BillingDayOfMonth__c = '10'
        );

        insert order;

        List<Order> selectedOrders = [select id from Order];
        System.assert(selectedOrders.size() == 1, 'Order doesn\t create');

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

        List<OrderItem> selectedOrderItems = [select id from OrderItem];
    //    System.assert(selectedOrderItems.size() == 1, 'OrderItem  doesn\t create');

        return oi;
    }
    public static Product2 createBaseBillingProduct(String isoCode, Id billingRuleId, Id taxRuleId, Id revRecRuleId){
        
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
            Product_Hierarchy__c = ph.id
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
        blng__TaxRule__c taxRule = new blng__TaxRule__c (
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
    
}