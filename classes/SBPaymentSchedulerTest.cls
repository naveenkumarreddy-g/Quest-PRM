@isTest
class SBPaymentSchedulerTest {

    @testSetup static void setup() {        
        insert new ServerUrl__c(Name='Order_Payment_API', 
                                              ServerUrl__c='https://test.bpht.com', 
                                              APIKey__c='testapikey');
         insert new ServerUrl__c(
	        Name='AdhocAccountSync',            
            ServerUrl__c='https://stage2-boomi.quest.com/ws/simple/getSFAccount',   
            APIKey__c='15000'
        );
        insert new ServerUrl__c(
	        Name='AdhocContactSync',            
            ServerUrl__c='https://stage2-boomi.quest.com/ws/simple/getSFContact',
            APIKey__c='15000'
        );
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

    public static blng__PaymentGateway__c createPaymentGateway(){
        blng__PaymentGateway__c pg = new blng__PaymentGateway__c(
            Name = 'CyberSource Test',
            blng__GatewayType__c = 'CyberSource',
            blng__Active__c = true,
            blng__Default__c = true,
            csblng__MerchantId__c = 'test',
            csblng__MerchantReference__c = 'testreference',
            csblng__TransactionSecurityKey__c = 'secret',
            csblng__TestMode__c = true 
        );
        insert pg;
        return pg;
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
        ph.Assignment_Sales_Team__c=pg.id;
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
            //SBQQ__ChargeType__c = 'Recurring',
            //SBQQ__BillingType__c = 'Arrears',
            //SBQQ__BillingFrequency__c = 'Monthly',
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
            Email = 'test@gmail.com'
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
            AccountId = accountId,
            Pricebook2Id = Test.getStandardPricebookId(),
            Status = 'Activated',
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = quoteId,
            blng__BillingDayOfMonth__c = '1'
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

    public static blng__Invoice__c createInvoice(Id accountId, ID orderId){
        blng__Invoice__c invoice = new blng__Invoice__c(
            blng__Account__c = accountId,
            blng__Order__c = orderId,
            blng__InvoiceStatus__c = 'Posted',
            blng__InvoiceDate__c = Date.today(),
            blng__DueDate__c = date.today(),
            blng__TaxStatus__c = 'Posted',
            No_Of_Failure__c = null
        );
        insert invoice;
        return invoice;
    }

    public static blng__InvoiceLine__c createInvoiceLine(Id invoiceId, Id orderItemId, Id billingRuleId){

        OrderItem oi = [select Quantity, blng__BillableUnitPrice__c, Product2Id, blng__TaxRule__c from OrderItem where id= :orderItemId];

        blng__InvoiceLine__c invoiceLine = new blng__InvoiceLine__c(
            blng__Invoice__c = invoiceId,
            blng__Quantity__c =oi.Quantity,
            blng__CalculatedQuantity__c = oi.Quantity,
            blng__Product__c = oi.Product2Id,
            blng__OrderProduct__c = orderItemId,
            blng__InvoiceLineStatus__c = 'Posted',
            blng__ChargeType__c = 'Recurring',
            blng__BillingFrequency__c = 'Monthly',
            blng__StartDate__c = Date.today(),
            blng__ChargeDate__c = date.today(),
            blng__EndDate__c = date.today().addDays(30),
            blng__UnitPrice__c = oi.blng__BillableUnitPrice__c,
            blng__Subtotal__c = oi.blng__BillableUnitPrice__c,
            blng__TotalAmount__c = oi.blng__BillableUnitPrice__c,
            blng__BillingRule__c =billingRuleId,
            blng__TaxRule__c = oi.blng__TaxRule__c
        );
        insert invoiceLine;
        return invoiceLine;
    }

    public static void makeFullAmountPaymentAllocation(Id invoiceId, Id invoiceLineId){
        blng__Invoice__c invoice = [select blng__Account__c, blng__Balance__c from blng__Invoice__c where id= :invoiceId];

        blng__PaymentTransaction__c paymentTransation = new blng__PaymentTransaction__c(
                blng__Account__c = invoice.blng__Account__c,
                blng__RequestInvoice__c = invoiceId,
                blng__PaymentGateway__c = createPaymentGateway().Id,
                blng__GatewayDate__c = date.today(),
                blng__Amount__c = invoice.blng__Balance__c,
                blng__Type__c = 'Charge',
                blng__Status__c = 'Processed',
                blng__Response__c = 'This transaction has been approved',
                blng__ResponseCode__c = '100',
                blng__ResponseStatus__c = 'Approved',
                blng__ResponseMessage__c = 'Successful transaction'
            );
            insert paymentTransation;

            List<blng__PaymentTransaction__c> selectedPaymentTransation = [select id from blng__PaymentTransaction__c];

            blng__Payment__c payment = new blng__Payment__c(
                blng__Account__c = invoice.blng__Account__c,
                blng__PaymentDate__c = Date.today(),
                blng__Status__c = 'Posted',
                blng__PaymentType__c = 'Credit Card',
                blng__Amount__c = invoice.blng__Balance__c,
                blng__Transaction__c = paymentTransation.Id
            );
            insert payment;

            List<blng__Payment__c> selectedPayments = [select id from blng__Payment__c];

            blng__PaymentAllocationInvoiceLine__c paymentAllocation = new blng__PaymentAllocationInvoiceLine__c(
                blng__Amount__c = invoice.blng__Balance__c,
                blng__Payment__c = payment.Id,
                blng__InvoiceLine__c = invoiceLineId,
                blng__Type__c = 'Allocation'
            );
            insert paymentAllocation;

            List<blng__PaymentAllocationInvoiceLine__c> selectedPaymentAllocations = [select id from blng__PaymentAllocationInvoiceLine__c];
    }


    @isTest
    static void testSBPaymentScheduler(){
        Test.setMock(HttpCalloutMock.class, new SBCyberSourceHttpCalloutMock());
        //User user = createSysAdminUser();

        //System.runAs(user){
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
            SBSettingsHelper.sbConstantMap = new Map<String, List<SB_Constant__mdt>>{
                'PAYMENT_PROCESSOR' => new List<SB_Constant__mdt>{
                    new SB_Constant__mdt(
                        MasterLabel = 'FAILED_PAYMENT_NOTIFICATION_CC_LIST',
                        Value__c = 'rtest@gmail.com'
                    ),
                    new SB_Constant__mdt(
                        MasterLabel = 'FAILED_PAYMENT_NOTIFICATION_PUBLIC_GROUP',
                        Value__c = 'Test'
                    ),
                    new SB_Constant__mdt(
                        MasterLabel = 'FAILED_PAYMENT_RETRY_FREQUENCY',
                        Value__c = '1'
                    ),
                    new SB_Constant__mdt(
                        MasterLabel = 'FAILED_PAYMENT_RETRY_COUNT',
                        Value__c = '3'
                    )
                },
                'INVOICE_PAYMENT' => new List<SB_Constant__mdt>{
                    new SB_Constant__mdt(
                        MasterLabel = 'PAYMENT_PORTAL_URL',
                        Value__c = 'no-reply@oneidentity.com'
                    )
                }
            };
            Account acc = createAccount();
            Contact con = createContact(acc.Id);
            Opportunity opp = createOpportunity(acc.Id);
            OpportunityContactRole oppContactRole = createOppContactRole(opp.Id, con.id);
            blng__BillingRule__c billingRule = createBillingRule();
            blng__TaxRule__c taxRule = createTaxRule();
            blng__RevenueRecognitionRule__c revRecRule = createRevenueRecognitionRule();
            Product2 product = createBaseBillingProduct('USD', billingRule.Id, taxRule.Id, revRecRule.Id);
            SBQQ__Quote__c q = createQuote(acc.Id, opp.Id, con.Id);
            //q.Auto_Payment__c = true;
            //update q;
            SBQQ__QuoteLine__c ql = createQuoteLine(q.Id, product.Id);
            Order order =createOrder(q.Id, acc.Id);
            OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
            oi.SBQQ__DefaultSubscriptionTerm__c=12;
            oi.Custom_Subscription_Term__c = 12;
        	oi.SBQQ__QuoteLine__c = ql.Id;
        	update oi;
            blng__Invoice__c invoice = createInvoice(acc.Id, order.Id);
            invoice.blng__InvoiceStatus__c = 'Posted';
            invoice.blng__BillToContact__c =con.id;
            update invoice;
            blng__InvoiceLine__c invoiceLine = createInvoiceLine(invoice.Id, oi.Id, billingRule.Id);

            Test.startTest();
            blng__PaymentGateway__c blgatway = createPaymentGateway();

            blng__PaymentMethod__c paymentmethodObj = new blng__PaymentMethod__c(
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__BillingCity__c = 'city1',
            blng__BillingCountry__c = 'United States',
            blng__BillingEmail__c = 'jd@jd.com',
            blng__BillingFirstName__c = 'John',
            blng__BillingLastName__c = 'D',
            blng__BillingStateProvince__c = 'CA',
            blng__BillingStreet__c = 'street1',
            blng__BillingZipPostal__c = '123456789',
            blng__CardExpirationMonth__c = '03',
            blng__CardExpirationYear__c = '2021',
            blng__CardNumber__c = '4111111111111111',
            blng__CardType__c = 'Visa',
            blng__GatewayResponse__c = 'Successful transaction',
            blng__Nameoncard__c = 'jd',
            blng__PaymentGatewayToken__c = '5885232288606551403011',
            blng__PaymentGateway__c = blgatway.id,
            blng__PaymentType__c = 'Credit Card',
            blng__Account__c=acc.id);
            insert paymentmethodObj;

            order.Auto_Payment__c = true;
            order.Billing_Payment_Method__c = paymentmethodObj.Id;
            update order;

            Attachment attachment = new Attachment();
            attachment.Body = Blob.valueOf('test');
            attachment.Name = String.valueOf('test.txt');
            attachment.ParentId = invoice.Id; 
            insert attachment;


           
                SchedulableContext sc;
                new SBPaymentScheduler().execute(sc);

                List<String> sendTo = new List<String>{'test@quest.com'};
                EmailTemplate tmp = [Select id,body,Subject,HtmlValue from EmailTemplate where developerName = 'SB_Payment_Failure'];

                SBPaymentSchedulerService.paymentfailure paymentfail = new SBPaymentSchedulerService.paymentfailure();
            paymentfail.tmp = tmp;
            paymentfail.businessname  = 'Tests';
            paymentfail.accountname   = 'Test';
            paymentfail.invoicename   = 'rrrrr';
            paymentfail.invoiceamount = 'tttt';
            paymentfail.AccountId = acc.id;
            paymentFail.TodayDate = '02/02/2021';
                paymentfail.FirstName   = 'rrrrr';
            paymentfail.LastName = 'tttt';
            paymentFail.CardType = 'VISA';
            paymentFail.CardExpDate = '02/29';
            paymentFail.CardNumber = '1234567890123456';
            paymentFail.DueDate = '02/20/2021';
            
               
                SBPaymentSchedulerService.emailForFailedTransaction(paymentfail, sendTo);
        SBPaymentSchedulerService objSBPSS = new SBPaymentSchedulerService();
        objSBPSS.paidTodaysPendingInvoices(new List<String>{invoice.Id});
            Test.stopTest();
            
        //}
    }
    @isTest
    static void testSBFailedPaymentScheduler(){
        Test.setMock(HttpCalloutMock.class, new SBCyberSourceHttpCalloutMock());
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
                new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =false)
            };
            
            insert triggerSwitch;
            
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
            Order order =createOrder(q.Id, acc.Id);
            OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
            oi.SBQQ__DefaultSubscriptionTerm__c=12;
            oi.Custom_Subscription_Term__c = 12;
        	oi.SBQQ__QuoteLine__c = ql.Id;
        	update oi;
            blng__Invoice__c invoice = createInvoice(acc.Id, order.Id);
            invoice.blng__InvoiceStatus__c = 'Posted';
            update invoice;
            blng__InvoiceLine__c invoiceLine = createInvoiceLine(invoice.Id, oi.Id, billingRule.Id);

            blng__PaymentGateway__c blgatway = createPaymentGateway();

            Test.startTest();
            blng__PaymentMethod__c paymentmethodObj = new blng__PaymentMethod__c(
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__BillingCity__c = 'city1',
            blng__BillingCountry__c = 'United States',
            blng__BillingEmail__c = 'jd@jd.com',
            blng__BillingFirstName__c = 'John',
            blng__BillingLastName__c = 'D',
            blng__BillingStateProvince__c = 'CA',
            blng__BillingStreet__c = 'street1',
            blng__BillingZipPostal__c = '123456789',
            blng__CardExpirationMonth__c = '03',
            blng__CardExpirationYear__c = '2021',
            blng__CardNumber__c = '4111111111111111',
            blng__CardType__c = 'Visa',
            blng__GatewayResponse__c = 'Successful transaction',
            blng__Nameoncard__c = 'jd',
            blng__PaymentGatewayToken__c = '5885232288606551403011',
            blng__PaymentGateway__c = blgatway.id,
            blng__PaymentType__c = 'Credit Card',
            blng__Account__c=acc.id);
            insert paymentmethodObj;

            order.Auto_Payment__c = true;
            order.Billing_Payment_Method__c = paymentmethodObj.Id;
            update order;
            
            Failed_Payment__c failedPayment = new Failed_Payment__c(
                Name = 'Test',
                Process_Date__c = system.today(),
                Invoice__c = invoice.Id,
                TotalAmount__c=10000
            );
            insert failedPayment;
            
            SBSettingsHelper.sbConstantMap = new Map<String, List<SB_Constant__mdt>>{
                'INVOICE_PAYMENT' => new List<SB_Constant__mdt>{
                    new SB_Constant__mdt(
                        MasterLabel = 'PAYMENT_PORTAL_URL',
                        Value__c = 'no-reply@oneidentity.com'
                    )
                }
            };

                SchedulableContext sc;
                new SBFailedPaymentNotificationScheduler().execute(sc);
            Test.stopTest();
            
        }
    }

        @isTest
        static void testSBCreditCardExpireScheduler(){
            
            Test.setMock(HttpCalloutMock.class, new SBCyberSourceHttpCalloutMock());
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
                    new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false),
                    new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =false)
                };
                
                insert triggerSwitch;
                
                 SBSettingsHelper.sbConstantMap = new Map<String, List<SB_Constant__mdt>>{
                    SBConstants.CARD_EXPIRATION_DAYS => new List<SB_Constant__mdt>{
                        new SB_Constant__mdt(
                            MasterLabel = SBConstants.CARD_EXPIRATION_DAYS,
                            Value__c = '5'
                        ),
                         new SB_Constant__mdt(
                            MasterLabel = 'PAYMENT_PORTAL_URL',
                            Value__c = 'no-reply@oneidentity.com'
                        )
                    }
                };
                
                Test.startTest();
                OrderEmailNotificationHelper.mapConstants = new Map<String, String>{
                    'AUTO_RENEWAL_NOTIFICATION_OI_LOGO' => '',
                    'AUTO_RENEWAL_NOTIFICATION_QUEST_LOGO' => ''
                };
                Account acc = createAccount();
                Contact con = createContact(acc.Id);
                Opportunity opp = createOpportunity(acc.Id);
                OpportunityContactRole oppContactRole = createOppContactRole(opp.Id, con.id);
                blng__BillingRule__c billingRule = createBillingRule();
                blng__TaxRule__c taxRule = createTaxRule();
                blng__RevenueRecognitionRule__c revRecRule = createRevenueRecognitionRule();
                Product2 product = createBaseBillingProduct('USD', billingRule.Id, taxRule.Id, revRecRule.Id);
                SBQQ__Quote__c q = createQuote(acc.Id, opp.Id, con.Id);
                q.Auto_Payment__c = true;
                update q;
                SBQQ__QuoteLine__c ql = createQuoteLine(q.Id, product.Id);
                Order order =createOrder(q.Id, acc.Id);
                order.Status = GlobalConstant.ORDER_STATUS_NO_CREDIT_CARD_ON_FILE;
                update order;
                OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
                blng__Invoice__c invoice = createInvoice(acc.Id, order.Id);
                blng__InvoiceLine__c invoiceLine = createInvoiceLine(invoice.Id, oi.Id, billingRule.Id);
                blng__PaymentGateway__c blgatway = createPaymentGateway();
    
                blng__PaymentMethod__c paymentmethodObj = new blng__PaymentMethod__c(
                CurrencyIsoCode = 'USD',
                blng__Active__c = true,
                blng__BillingCity__c = 'city1',
                blng__BillingCountry__c = 'United States',
                blng__BillingEmail__c = 'jd@jd.com',
                blng__BillingFirstName__c = 'John',
                blng__BillingLastName__c = 'D',
                blng__BillingStateProvince__c = 'CA',
                blng__BillingStreet__c = 'street1',
                blng__BillingZipPostal__c = '123456789',
                blng__CardExpirationMonth__c = '03',
                blng__CardExpirationYear__c = '2021',
                blng__CardNumber__c = '4111111111111111',
                blng__CardType__c = 'Visa',
                blng__GatewayResponse__c = 'Successful transaction',
                blng__Nameoncard__c = 'jd',
                blng__PaymentGatewayToken__c = '5885232288606551403011',
                blng__PaymentGateway__c = blgatway.id,
                blng__PaymentType__c = 'Credit Card',
                //Contact__c = con.Id,
                blng__Account__c=acc.id,
                Is_Default__c=true);
                insert paymentmethodObj;
           
           /* SBSettingsHelper.sbConstantMap = new Map<String, List<SB_Constant__mdt>>{
                'INVOICE_PAYMENT' => new List<SB_Constant__mdt>{
                    new SB_Constant__mdt(
                        MasterLabel = 'PAYMENT_PORTAL_URL',
                        Value__c = 'no-reply@oneidentity.com'
                    )
                }
            };
            */
                
                    SchedulableContext sc;
                    new SBCreditCardExpireNotificationScheduler().execute(sc);
                Test.stopTest();
                
            }
    }
    /*
    @isTest
    static void testSBFailedPaymentNotificationService(){
        Test.startTest();
        SBFailedPaymentNotificationService.PaymentFailure paymentFail = new SBFailedPaymentNotificationService.PaymentFailure();
        paymentFail.businessName = 'Test invoice name';
        paymentFail.accountName = 'Test Account';
        paymentFail.invoiceName = 'Test invoice name';
        paymentFail.invoiceAmount = '1'; 
        paymentFail.billingContactEmail = 'test@yopmail.com';
        paymentFail.FirstName = 'testFirstName';
        paymentFail.LastName = 'testLastName';
        paymentFail.DueDate = '02-18-2021';
        paymentFail.TodayDate = '02-18-2021';
        paymentFail.CardNumber = '1234567890';
        paymentFail.CardExpDate = '01/99';
        paymentFail.CardType = 'Test';
        paymentFail.AccountId = 'TestAccount';
        paymentFail.tmp = [Select id,body,Subject,HtmlValue from EmailTemplate where developerName = 'SB_Payment_Failure'];
        List<String> sendTo = new List<String>();
        sendTo.add('test@yopmail.com');
        SBFailedPaymentNotificationService.emailForFailedPayment(paymentFail, sendTo);    
        Test.stopTest();
            
    }*/


    @isTest
    static void testSBPaymentSchedulerV1(){
        Test.setMock(HttpCalloutMock.class, new SBCyberSourceHttpCalloutMock());
        //User user = createSysAdminUser();

        //System.runAs(user){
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
            SBSettingsHelper.sbConstantMap = new Map<String, List<SB_Constant__mdt>>{
                'PAYMENT_PROCESSOR' => new List<SB_Constant__mdt>{
                    new SB_Constant__mdt(
                        MasterLabel = 'FAILED_PAYMENT_NOTIFICATION_CC_LIST',
                        Value__c = 'rtest@gmail.com'
                    ),
                    new SB_Constant__mdt(
                        MasterLabel = 'FAILED_PAYMENT_NOTIFICATION_PUBLIC_GROUP',
                        Value__c = 'Test'
                    ),
                    new SB_Constant__mdt(
                        MasterLabel = 'FAILED_PAYMENT_RETRY_FREQUENCY',
                        Value__c = '1'
                    ),
                    new SB_Constant__mdt(
                        MasterLabel = 'FAILED_PAYMENT_RETRY_COUNT',
                        Value__c = '3'
                    )
                },
                'INVOICE_PAYMENT' => new List<SB_Constant__mdt>{
                    new SB_Constant__mdt(
                        MasterLabel = 'PAYMENT_PORTAL_URL',
                        Value__c = 'no-reply@oneidentity.com'
                    )
                }
            };
            Account acc = createAccount();
            Contact con = createContact(acc.Id);
            Opportunity opp = createOpportunity(acc.Id);
            OpportunityContactRole oppContactRole = createOppContactRole(opp.Id, con.id);
            blng__BillingRule__c billingRule = createBillingRule();
            blng__TaxRule__c taxRule = createTaxRule();
            blng__RevenueRecognitionRule__c revRecRule = createRevenueRecognitionRule();
            Product2 product = createBaseBillingProduct('USD', billingRule.Id, taxRule.Id, revRecRule.Id);
            SBQQ__Quote__c q = createQuote(acc.Id, opp.Id, con.Id);
            //q.Auto_Payment__c = true;
            //update q;
            SBQQ__QuoteLine__c ql = createQuoteLine(q.Id, product.Id);
            Order order =createOrder(q.Id, acc.Id);
            OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
        	oi.SBQQ__DefaultSubscriptionTerm__c=12;
            oi.Custom_Subscription_Term__c = 12;
        	oi.SBQQ__QuoteLine__c = ql.Id;
        	update oi;
            blng__Invoice__c invoice = createInvoice(acc.Id, order.Id);
            invoice.blng__InvoiceStatus__c = 'Posted';
            invoice.blng__BillToContact__c =con.id;
            update invoice;
            blng__InvoiceLine__c invoiceLine = createInvoiceLine(invoice.Id, oi.Id, billingRule.Id);

            Test.startTest();
            blng__PaymentGateway__c blgatway = createPaymentGateway();

            blng__PaymentMethod__c paymentmethodObj = new blng__PaymentMethod__c(
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__BillingCity__c = 'city1',
            blng__BillingCountry__c = 'United States',
            blng__BillingEmail__c = 'jd@jd.com',
            blng__BillingFirstName__c = 'John',
            blng__BillingLastName__c = 'D',
            blng__BillingStateProvince__c = 'CA',
            blng__BillingStreet__c = 'street1',
            blng__BillingZipPostal__c = '123456789',
            blng__CardExpirationMonth__c = '03',
            blng__CardExpirationYear__c = '2021',
            blng__CardNumber__c = '4111111111111111',
            blng__CardType__c = 'Visa',
            blng__GatewayResponse__c = 'Successful transaction',
            blng__Nameoncard__c = 'jd',
            blng__PaymentGatewayToken__c = '5885232288606551403011',
            blng__PaymentGateway__c = blgatway.id,
            blng__PaymentType__c = 'Credit Card',
            Contact__c = con.id,
            blng__Account__c=acc.id);
            insert paymentmethodObj;

            order.Auto_Payment__c = true;
            order.Billing_Payment_Method__c = paymentmethodObj.Id;
            update order;

            Attachment attachment = new Attachment();
            attachment.Body = Blob.valueOf('test');
            attachment.Name = String.valueOf('test.txt');
            attachment.ParentId = invoice.Id; 
            insert attachment;


           
                SchedulableContext sc;
                new SBPaymentScheduler().execute(sc);

                List<String> sendTo = new List<String>{'test@quest.com'};
                EmailTemplate tmp = [Select id,body,Subject,HtmlValue from EmailTemplate where developerName = 'SB_Payment_Failure'];

                SBPaymentSchedulerService.paymentfailure paymentfail = new SBPaymentSchedulerService.paymentfailure();
            paymentfail.tmp = tmp;
            paymentfail.businessname  = 'Tests';
            paymentfail.accountname   = 'Test';
            paymentfail.invoicename   = 'rrrrr';
            paymentfail.invoiceamount = 'tttt';
            paymentfail.AccountId = acc.id;
            paymentFail.TodayDate = '02/02/2021';
                paymentfail.FirstName   = 'rrrrr';
            paymentfail.LastName = 'tttt';
            paymentFail.CardType = 'VISA';
            paymentFail.CardExpDate = '02/29';
            paymentFail.CardNumber = '1234567890123456';
            paymentFail.DueDate = '02/20/2021';
            
               
                SBPaymentSchedulerService.emailForFailedTransaction(paymentfail, sendTo);
            Test.stopTest();
            
        //}
    }
}