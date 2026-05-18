@isTest
global class SBSSTestUtils {
    
    global static String TEST_EMAIL = 'test@gmail.com';
    global static String TEST_FIRST_NAME = 'Test';
    global static String TEST_LAST_NAME = 'LastName';
    global static String TEST_MOBILE = '+19999999999';
    
    global static String TEST_ACCOUNT_NAME = 'Trial Subscription API Placeholder Account';
    global static String TEST_PRODUCT_NAME = 'TEST PRODUCT';
    global static String TEST_SKU = 'TEST-SKU-TRIAL';
    global static String TEST_ORDER_NAME = 'TEST ORDER NAME';
        
    global static Contact createDummyContact(String email){
        Contact contact = new Contact(
                FirstName = TEST_FIRST_NAME,
                LastName = TEST_LAST_NAME,
                Local_First_Name__c = TEST_FIRST_NAME,
                Local_Last_Name__c = TEST_LAST_NAME,
                Phone = TEST_MOBILE,
                Email_Opt_in__c = true,
                Job_Title__c  = 'Test'
            );
        if(String.isNotBlank(email)){
            contact.Email = email;
        }else{
            contact.Email = TEST_EMAIL;
        }
        insert contact;
        return contact;
    } 
    
    global static Account createAccount(String accountName, String contactId){
        Account account = new Account();
        if(String.isNotBlank(accountName)){
            account.Name = accountName;
        }else{
            account.Name = TEST_ACCOUNT_NAME;
        }
        account.blng__BillToContact__c = contactId;
        insert account;
        return account;
    }
    
    
    global static Eval_Request__c createEvalRequest(SSAccountModel account, String contactId, String responseId,
                                                   String leadId){
        Eval_Request__c evalReq = new Eval_Request__c();
        evalReq.Account__c = account.accountId;
        evalReq.Eval_Term__c = '30';
        evalReq.Start_Date__c = (DateTime.now()).date();
        evalReq.Ship_To_Contact__c = contactId;
        evalReq.Ship_To_Email__c = TEST_EMAIL;
        evalReq.Ship_To_Phone__c = TEST_MOBILE;
        evalReq.Approval_Status__c = 'Approved';
        if(String.isNotBlank(leadId)){
            evalReq.Lead__c = leadId;
        }
        if(account != null && account.address != null && 
           String.isNotBlank(account.address.streetAddress)){
               evalReq.Address__c = account.address.streetAddress;
           }
        if(account != null && account.address != null && 
           String.isNotBlank(account.address.city)){
               evalReq.City__c = account.address.city;
           }
        if(account != null && account.address != null && 
           String.isNotBlank(account.address.postalCode)){
               evalReq.Zip_Code__c = account.address.postalCode;
           }
        insert evalReq;
        return evalReq;
    }
    
    global static Eval_Product__c createEvalProduct(String evalReqId, 
                                                    String productCode, 
                                                    String productId, 
                                                    String productCategory,
                                                   Double quantity){
        Product2TriggerHandler.triggerEnabled=FALSE;
        Eval_Product__c evalProduct = new Eval_Product__c();
        evalProduct.Product_Category__c = productCategory;
        evalProduct.Product__c = productId;
        evalProduct.Product_Code__c = productCode;
        evalProduct.Eval_Request__c = evalReqId;
        evalProduct.Quantity__c = quantity;
        insert evalProduct;
        return evalProduct;
    }
    
    
    global static Eval_Serial_Number__c createEvalSerialNumber(String serialNumberString, String evalReqId,
                                                              String evalProductId){
        Eval_Serial_Number__c serialNumber = new Eval_Serial_Number__c(
            Software_Serial_Number__c = serialNumberString
        );
        if(String.isNotBlank(evalReqId)){
            serialNumber.Eval_Request__c = evalReqId;            
        }
        if(String.isNotBlank(evalProductId)){
            serialNumber.Eval_Product__c = evalProductId;            
        }               
        insert serialNumber;                                                         
        return serialNumber;
    }
    
    global static Entitlement createEntitlement(String entitlementName, 
                                               String entitlementGroupId,
                                               String evalReqId,
                                               String serialNumber,
                                               String accountId,
                                               String ccSubId,
                                               String subId,
                                               String entType,
                                               String relEntId){
        Entitlement entitlement = new Entitlement();  
        entitlement.Name = entitlementName;
        entitlement.AccountId = accountId;
        entitlement.Version_Number__c = 1.0; 
        entitlement.Entitlement_Group_Id__c = entitlementGroupId;
        if(String.isNotBlank(evalReqId)){
            entitlement.Eval_Request__c = evalReqId;
        }   
        if(String.isNotBlank(ccSubId)){
            //entitlement.CC_Subscription__c = ccSubId;
        }
        if(String.isNotBlank(subId)){
            entitlement.Subscription__c = subId;
        }   
        entitlement.Serial_Number__c = serialNumber;
        if(String.isNotBlank(entType)){
            entitlement.Entitlement_Type__c = entType;
        }else{
            entitlement.Entitlement_Type__c = PRVEntitlementHelper.PRODUCT_TYPE_PRIMARY;
        }
        if(String.isNotBlank(relEntId)){
            entitlement.Related_Entitlement__c = relEntId;
        }
        entitlement.StartDate = (DateTime.now()).date();
        entitlement.EndDate = ((DateTime.now()).addDays(30)).date();      
        insert entitlement;
        return entitlement;                                           
    }
    
    global static Product2 createProduct(){
        return createProductWithSKU(TEST_SKU);
    }
    
    global static Product2 createProductWithSKU(String SKU){
        Product2TriggerHandler.triggerEnabled=FALSE;
        Product2 prod = new Product2(
            Name = TEST_PRODUCT_NAME,
            StockKeepingUnit = SKU,
            SKU_Type__c = 'Subscription',
            Eval_Product_Code__c = SKU,
            Entitlement_Product_Code__c = SKU,
            Product_Type2__c = 'LICENSE/MAINTENANCE',
            SBQQ__DefaultQuantity__c = 1,
            Is_Trial_SKU__c = true,
            Status__c = 'Active'
        );
        insert prod;
        return prod;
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

            List<SBQQ__QuoteLine__c> selectedQl = [select id from SBQQ__QuoteLine__c];

            return ql;
    }

    public static Order createOrder(Id quoteId, Id accountId){
        Order order = new Order(
            AccountId = accountId,
            Pricebook2Id = Test.getStandardPricebookId(),
            Status = 'Activated',
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = quoteId,
            ShipToLegalEntity__c = '84 - United States',
            blng__BillingDayOfMonth__c = '1'
        );

        insert order;

        List<Order> selectedOrders = [select id from Order];
        System.assert(selectedOrders.size() == 1, 'Order doesn\t create');

        return order;
    }
    
    public static Order createOrder(Id quoteId, Id accountId, Id contactId){
        Order order = new Order(
            AccountId = accountId,
            Pricebook2Id = Test.getStandardPricebookId(),
            Status = 'Activated',
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = quoteId,
            ShipToLegalEntity__c = '84 - United States',
            Bill_To_Contact__c = contactId,
            Ship_To_Contact__c = contactId,
            Renewal_Mail_Sent__c = true,
            blng__BillingDayOfMonth__c = '1'
        );

        insert order;

        List<Order> selectedOrders = [select id from Order];
        System.assert(selectedOrders.size() == 1, 'Order doesn\t create');

        return order;
    }
    
    public static OrderItem createOrderItem(Id productId, Id orderId, Id taxRuleId){
        return createOrderItem(productId, orderId, taxRuleId, null, null);
    }
    
    public static OrderItem createOrderItem(Id productId, Id orderId, Id taxRuleId, String billingRuleId, String revenueRecognitionRuleId){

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
           // SBQQ__SubscriptionType__c='Renewable',
            ServiceDate = Date.today(),
            SBQQ__Status__c = 'Activated'
        );
        if(String.isNotBlank(billingRuleId)){
            oi.blng__BillingRule__c = billingRuleId;
        }
        if(String.isNotBlank(revenueRecognitionRuleId)){
             oi.blng__RevenueRecognitionRule__c = revenueRecognitionRuleId;
        }
        insert oi;

        List<OrderItem> selectedOrderItems = [select id from OrderItem];
        System.assert(selectedOrderItems.size() == 1, 'OrderItem  doesn\t create');

        return oi;
    }

    public static blng__Invoice__c createInvoice(Id accountId, ID orderId){
        blng__Invoice__c invoice = new blng__Invoice__c(
            blng__Account__c = accountId,
            blng__Order__c = orderId,
            blng__InvoiceStatus__c = 'Posted',
            blng__InvoiceDate__c = Date.today(),
            blng__DueDate__c = date.today().addDays(30),
            blng__TaxStatus__c = 'Posted'
        );
        insert invoice;

        List<blng__Invoice__c> selectedInvoices = [select id from blng__Invoice__c];
        System.assert(selectedInvoices.size() == 1, 'Invoice doesn\t create');
        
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
        
        List<blng__InvoiceLine__c> selectedinvoiceLines = [select id from blng__InvoiceLine__c];
        System.assert(selectedinvoiceLines.size() == 1, 'InvoiceLine  doesn\t create');

        return invoiceLine;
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
            Product_Hierarchy__c = ph.id
        );

        insert product;
        
        // Create Standard pricebook entry
        PricebookEntry standardPriceBookEntry = createStandardPricebookEntry(product.Id, isoCode);
        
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
    
    global static PricebookEntry createStandardPricebookEntry(String productId, String isoCode){
        // Create Standard pricebook entry
        PricebookEntry standardPriceBookEntry = new PricebookEntry(
            Pricebook2Id = Test.getStandardPricebookId(),
            Product2Id = productId,
            UnitPrice = 100.00,
            IsActive = true,
            CurrencyIsoCode = isoCode
        );
        insert standardPriceBookEntry;
        return standardPriceBookEntry;
    }
    
    global static blng__Invoice__c createBlngInvoice(String accountId){
        blng__Invoice__c inv = new blng__Invoice__c();
        inv.blng__Account__c = accountId;
        insert inv;
        return inv;
    }
    
    global static List<blng__InvoiceLine__c> createInvoiceLines(List<String> orderProductIds, String invoiceId){
        List<blng__InvoiceLine__c> invoiceLines = new List<blng__InvoiceLine__c>();
        if(orderProductIds != null && orderProductIds.size() > 0){
            for(String orderProduct: orderProductIds){
                blng__InvoiceLine__c invLine = new blng__InvoiceLine__c(
                    blng__StartDate__c = (DateTime.now()).date(),
                    blng__EndDate__c = ((DateTime.now()).date()).addDays(30),
                    blng__Invoice__c = invoiceId,
                    blng__Subtotal__c = 0.0,
                    blng__TaxAmount__c = 0.0,
                    blng__TotalAmount__c = 0.0,
                    blng__ChargeDate__c = (DateTime.now()).date(),
                    blng__OrderProduct__c = orderProduct
                );
                insert invLine;
                invoiceLines.add(invLine);
            }
        }else{
            blng__InvoiceLine__c invLine = new blng__InvoiceLine__c(
                blng__StartDate__c = (DateTime.now()).date(),
                blng__EndDate__c = ((DateTime.now()).date()).addDays(30),
                blng__Invoice__c = invoiceId,
                blng__Subtotal__c = 0.0,
                blng__TaxAmount__c = 0.0,
                blng__TotalAmount__c = 0.0,
                blng__ChargeDate__c = (DateTime.now()).date()
            );
            insert invLine;
            invoiceLines.add(invLine);
        }
        return invoiceLines;
    }
    
    public static blng__PaymentGateway__c createPaymentGateway(){
        blng__PaymentGateway__c pg = new blng__PaymentGateway__c(
            Name = 'CyberSource Test',
            blng__GatewayType__c = 'CyberSource',
            blng__Active__c = true,
            blng__Default__c = true/*,
            csblng__MerchantId__c = 'test',
            csblng__MerchantReference__c = 'testreference',
            csblng__TransactionSecurityKey__c = 'secret',
            csblng__TestMode__c = true*/ 
        );
        insert pg;
        return pg;
    }
    
    public static blng__FinanceBook__c createFinanceBook(){
        blng__FinanceBook__c financebookObj = new blng__FinanceBook__c(
                Name = 'Accounting FB - Quest Software Inc',
                CurrencyIsoCode = 'USD',
                blng__Active__c = true,
                blng__FinancePeriodDuration__c = 'Monthly',
                blng__PeriodType__c = 'Accounting');
        insert financebookObj;
        return financebookObj;
    }
    
    public static blng__LegalEntity__c createLegalEntity(){
        blng__LegalEntity__c legalentityObj = new blng__LegalEntity__c(
            Name = 'US Entity - Quest Software Inc.',
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__Country__c = 'United States',
            ShipToLegalEntity__c = '84 - United States');
        insert legalentityObj;
        return legalentityObj;
    }
    
    public static blng__GLRule__c createGLRule(){
        blng__GLRule__c glruleObj = new blng__GLRule__c(
            Name = 'GL Rule - US Entity - Quest Software Inc',
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__Notes__c = 'Post Invoice GL Rule');
        insert glruleObj;
        return glruleObj;
    }
        
    public static blng__BillingRule__c createBillingRule(){
        blng__BillingRule__c billingruleObj = new blng__BillingRule__c(
            Name = 'Billing Rule ALL - Quest Software Inc',
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__AmendmentBillCycleDateAlignment__c = 'Do not align amended Order Product',
            blng__GenerateInvoices__c = 'Yes',
            blng__InitialBillingTrigger__c = 'Order Product Activation Date',
            blng__Notes__c = 'Sales Motion - Assisted Sales',
            blng__PartialPeriodTreatment__c = 'Combine');
        insert billingruleObj;
        return billingruleObj;
    }
        
    public static  blng__BillingTreatment__c createBillingTreatment(String billingRuleId, String financeBookId, String glRuleId, String legalEntityId){
        blng__BillingTreatment__c billingtreatmentObj = new blng__BillingTreatment__c(
            Name = 'Billing Treatment - Quest Software Inc',
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__BillingRule__c= billingRuleId,
            blng__BillingFinanceBook__c = financeBookId,
            blng__BillingGLRule__c = glRuleId,
            blng__BillingLegalEntity__c = legalEntityId,
            blng__CancellationRule__c = 'LIFO by Order Product Creation Date');
        insert billingtreatmentObj;
        return billingtreatmentObj;
    }
    
    public static SBQQ__Subscription__c createCPQSubscription(String accountId, String quoteLineId, String productId,
                                                            String contractId, String orderItemId){
		SBQQ__Subscription__c sub = new SBQQ__Subscription__c();
        sub.SBQQ__Account__c = accountId;
        sub.SBQQ__QuoteLine__c = quoteLineId;
        sub.SBQQ__Quantity__c = 10;
        sub.SBQQ__Product__c = productId;
        sub.SBQQ__Contract__c = contractId;
        sub.SBQQ__SubscriptionStartDate__c = Date.today();
        sub.SBQQ__SubscriptionEndDate__c = (Date.today()).addYears(1);
        sub.SBQQ__OrderProduct__c = orderItemId;
        insert sub;
        return sub;
    }
    
    public static Asset createAsset(String accountId, String productId, String orderItemId, String quoteLineId){
        Asset a = new Asset();
            a.AccountId = accountId;
            a.Product2Id = productId;
            a.Quantity = 2;
            a.Price = 300;
            a.PurchaseDate = Date.today();
            a.Status = 'Purchased';
            a.Description = 'Allocated Spaces';
            a.Name = 'Membership Inclusive Training';
            a.SBQQ__OrderProduct__c = orderItemId;
            a.SBQQ__QuoteLine__c = quoteLineId;
            insert a; 
        return a;
    }
    
    public static ConsumptionSchedule CreateConsumptionSchedule(string billinRule,string taxrule,string revenueRecognitionRule){
        ConsumptionSchedule consumptionscheduleObj = new ConsumptionSchedule(
            Name = 'ONE-ORB-SAAS-247',
            CurrencyIsoCode = 'USD',
            IsActive = false,
            BillingTerm = 1,
            BillingTermUnit = 'Month',
            Type = 'Range',
            UnitOfMeasure = 'Office 365 accounts',
            RatingMethod = 'Tier',
            SBQQ__Category__c = 'Rates',
            blng__BillingRule__c = billinRule,
            blng__RevenueRecognitionRule__c = revenueRecognitionRule,
            blng__TaxRule__c = taxrule);
        
        return consumptionscheduleObj;
    }
    
    public static ConsumptionRate CreateConsumptionRate(string ConsumptionSchedule){
        ConsumptionRate consumptionrateObj = new ConsumptionRate(ConsumptionScheduleId=ConsumptionSchedule,
            CurrencyIsoCode = 'USD',
            PricingMethod = 'PerUnit',
            LowerBound = 1,ProcessingOrder =1,
            UpperBound = 25,
            Price = 50);
        
        return consumptionrateObj;
    }
    
    public static SBQQ__OrderItemConsumptionSchedule__c CreateOrderItemConsumptionSchedule(string orderitem,string ConsumptionScheduleid){
        SBQQ__OrderItemConsumptionSchedule__c sbqq_orderitemconsumptionscheduleObj = new SBQQ__OrderItemConsumptionSchedule__c(
            Name = 'ONE-ORB-SAAS-247',
            CurrencyIsoCode = 'USD',
            SBQQ__BillingTermUnit__c = 'Month',
            SBQQ__BillingTerm__c = 1,
            SBQQ__Category__c = 'Rates',
            SBQQ__ConsumptionSchedule__c = ConsumptionScheduleid,
            SBQQ__OrderItem__c = orderitem,
            SBQQ__RatingMethod__c = 'Tier',
            SBQQ__Type__c = 'Range',
            SBQQ__UnitOfMeasure__c = 'Office 365 accounts/MB');
        
        return sbqq_orderitemconsumptionscheduleObj;
    }
   
    public static SBQQ__OrderItemConsumptionRate__c CreateOrderItemConsumptionRate(string OrderItemConsumptionSchedule){
        SBQQ__OrderItemConsumptionRate__c sbqq_orderitemconsumptionrateObj = new SBQQ__OrderItemConsumptionRate__c(
            Name = 'R-000092',
            CurrencyIsoCode = 'USD',
            SBQQ__LowerBound__c = 25,
            SBQQ__Price__c = 44,
            SBQQ__PricingMethod__c = 'PerUnit',
            SBQQ__ProcessingOrder__c = 1,SBQQ__OrderItemConsumptionSchedule__c=OrderItemConsumptionSchedule,
            SBQQ__UpperBound__c = 50);
        
        return sbqq_orderitemconsumptionrateObj;
    }
    
}