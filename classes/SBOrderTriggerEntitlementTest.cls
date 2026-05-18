@isTest
class SBOrderTriggerEntitlementTest {
    
    static String TEST_ORDER_NAME = 'TEST_ORDER_1234';
    static String TEST_ACCOUNT_NAME = 'TEST_ACCOUNT';
    static String TEST_CONTACT_NAME = 'TEST_CONTACT';
    static String TEST_OPP_NAME = 'TEST_OPP_NAME';
    static String TEST_TAX_RULE = 'TEST_TAX_RULE';
    static String TEST_PROD_NAME = 'TEST_PROD_NAME';
    
    private class WebServiceMockImpl implements WebServiceMock
    {        
        public final String[] CUSTOM_FIELD_FULL_NAMES = new String[] {'AccountTeamMember.Product_Group__c'};
            
    public void doInvoke(
                Object stub,
                Object request,
                Map<String, Object> response,
                String endpoint,
                String soapAction,
                String requestName,
                String responseNS,
                String responseName,
                String responseType
            ) {
                
                if (request instanceof MetadataService.readMetadata_element) {
                    response.put('response_x', readResponse(request));
                } else if (request instanceof MetadataService.updateMetadata_element) {
                    response.put('response_x', updateResponse(request));
                } else if (request instanceof MetadataService.upsertMetadata_element) {
                    response.put('response_x', upsertResponse(request));
                } else {
                    System.assert(false, 'Unexpected request ' + request);
                }
            }
        
        // Implements couple of requests
        private  MetadataService.IReadResponseElement readResponse(Object request) {
            
            MetadataService.readMetadata_element r = (MetadataService.readMetadata_element) request;
            
            if (r.type_x == 'CustomField') {
                
                MetadataService.ReadCustomFieldResult result = new MetadataService.ReadCustomFieldResult();
                result.records = new MetadataService.CustomField[] {
                    createProducGroupField()};
                            
                            MetadataService.readCustomFieldResponse_element responseElement = new MetadataService.readCustomFieldResponse_element();
                responseElement.result = result;
                
                return responseElement;
                
            } else {
                
                System.assert(false, 'Unexpected read type ' + r.type_x);
                return null;
            }
        }
        
        public  MetadataService.CustomField createProducGroupField() {
            
            MetadataService.CustomField f = new MetadataService.CustomField();
            f.type_x = String.valueOf(DisplayType.string);
            f.fullName = CUSTOM_FIELD_FULL_NAMES[0];
            f.label = 'Product Group';
            f.length = 80;
            f.encrypted = false;
            
            f.valueSet = new MetadataService.ValueSet();
        MetadataService.ValueSet vs = f.valueSet;
            
            vs.valueSetDefinition = new MetadataService.ValueSetValuesDefinition();
        MetadataService.ValueSetValuesDefinition vsd = vs.valueSetDefinition;
            
            vsd.value = new List<MetadataService.CustomValue>();
        List<MetadataService.CustomValue> picklistValues = vsd.value;
            
            return f;
        }
        
        // Does nothing except return success
        private MetadataService.updateMetadataResponse_element updateResponse(Object request) {
            
            MetadataService.SaveResult result = new MetadataService.SaveResult();
            result.success = true;
            
            MetadataService.updateMetadataResponse_element responseElement = new MetadataService.updateMetadataResponse_element();
            responseElement.result = new MetadataService.SaveResult[] {result};
                
                return responseElement;
        }
        
        // Does nothing except return success
        private MetadataService.upsertMetadataResponse_element upsertResponse(Object request) {
            
            MetadataService.UpsertResult result = new MetadataService.UpsertResult();
            result.success = true;
            
            MetadataService.upsertMetadataResponse_element responseElement = new MetadataService.upsertMetadataResponse_element();
            responseElement.result = new MetadataService.UpsertResult[] {result};
                
                return responseElement;
        }
    }
    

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
                new Trigger_Switch__c (Name = 'Asset ', Trigger_Function__c = false),
                new Trigger_Switch__c(Name='Contract', Trigger_Function__c=false),
                new Trigger_Switch__c(Name='Subscription', Trigger_Function__c=false)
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
        Product2TriggerHandler.triggerEnabled=FALSE;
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
          //  SBQQ__ChargeType__c = 'Recurring',
         //   SBQQ__BillingType__c = 'Arrears',
         //   SBQQ__BillingFrequency__c = 'Monthly',
            Product_Hierarchy__c = ph.id,
            Tenant_Group__c = 'testgroup'
        );

        insert product;
        product.SBQQ__ChargeType__c = 'Recurring';
            product.SBQQ__BillingType__c = 'Arrears';
            product.SBQQ__BillingFrequency__c = 'Monthly';
        update product;
        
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
    
    public static Contract createContract(Id opportunityId,
                                          Id accountId,
                                          Id quoteId,
                                          String status,
                                          Integer contractTerm,
                                          Date startDate,
                                          Date endDate,
                                          Id orderId,
                                          Id priceBookId) {
                                              Contract contract = new Contract();
                                              contract.SBQQ__Opportunity__c = opportunityId;
                                              contract.AccountId = accountId;
                                              contract.SBQQ__Quote__c = quoteId;
                                              contract.Status = status;
                                              contract.ContractTerm = contractTerm;
                                              contract.StartDate = startDate;
                                              //contract.EndDate = endDate;
                                              contract.SBQQ__Order__c = orderId;
                                              contract.Pricebook2Id = priceBookId;
                                              contract.SBQQ__AmendmentPricebookId__c = priceBookId;
                                              contract.SBQQ__RenewalPricebookId__c = priceBookId;
                                              insert contract;
                                              return contract;
                                          }
    
    public static SBQQ__Subscription__c createSubscriptionFromOrderProduct(Id accountId,Id contractId,OrderItem orderproduct){
        
        return createSubscription(accountId,
                                  orderproduct.SBQQ__QuoteLine__c,
                                  orderproduct.Quantity,
                                  orderproduct.Product2Id,
                                  contractId,
                                  orderproduct.ServiceDate,
                                  orderproduct.EndDate,
                                  orderproduct.Id);
    }
    
    public static SBQQ__Subscription__c createSubscription(Id accountId,
                                                           Id quoteLineId,
                                                           Decimal quantity,
                                                           Id productId,
                                                           Id contractId,
                                                           Date startDate,
                                                           Date endDate,
                                                           Id orderItemId) {
                                                               List<SBQQ__Subscription__c> subList = new List<SBQQ__Subscription__c>();
                                                               SBQQ__Subscription__c sub = new SBQQ__Subscription__c();
                                                               sub.SBQQ__Account__c = accountId;
                                                               sub.SBQQ__QuoteLine__c = quoteLineId;
                                                               sub.SBQQ__Quantity__c = quantity;
                                                               sub.SBQQ__Product__c = productId;
                                                               sub.SBQQ__Contract__c = contractId;
                                                               sub.SBQQ__SubscriptionStartDate__c = startDate;
                                                               sub.SBQQ__SubscriptionEndDate__c = endDate;
                                                               sub.SBQQ__OrderProduct__c = orderItemId;
                                                               insert sub;
                                                               return sub;
                                                           }
    

    public static Pricebook2 createPricebook(String name,String currencyCode){
        Pricebook2 pb = new Pricebook2();
        pb.Name = name;
        pb.Description = name;
        pb.IsActive = true;
        pb.CurrencyIsoCode = currencyCode;
        insert pb;
        return pb;
    }
    
    @isTest
    public static void testSBOrderTriggerEntitilement(){
        
        Test.startTest();
        
         System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl());
        
        // Only required to workaround a current code coverage bug in the platform
        MetadataService metaDataService = new MetadataService();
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

                //product.Entitlement_Service__c = 'ISBEntitlementService';
                //product.Provisioning_Service__c = 'ISBEntitlementService';
                //product.Entitlement_Product_Code__c = 'ISBEntitlementService';
                //update product;
                //update order;
                //SBQQ__Account__c = acc
                //SBEntitlementService.createEntitlements(order.Id, 'CPQ');

                SBContractSelector.getSubscriptions('');
                SBException.Log(new SBException('Entitlement creation exception '), 'Entitlement', 'Create Entitlement', 
                           order.id, 'Order Creation',
                          'Order Id ' + order.id);
                SBOrderSelector.getOrderDetails(order.Id);
                //SBQuoteLineService.deleteQuoteLines(new List<String>());
            Test.stopTest();
            SBEntitlementService.createEntitlements(order.Id, 'CPQ');
        }
    }
    
    
    @isTest
    public static void testSBOrderTriggerEntitilementV1(){
        
        Test.startTest();
         System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl());
        
        // Only required to workaround a current code coverage bug in the platform
        MetadataService metaDataService = new MetadataService();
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
    
            //SBQQ__Type__c = SBConstants.QUOTE_TYPE_RENEWAL
            Test.stopTest();
            SBEntitlementService.createEntitlements(order.Id, 'CPQ');
            String sentQuery= 'SELECT Id, Name, Entitlement_Id__c, Entitlement_Group_Id__c,Quote_Line__c, '
                               + 'Related_Entitlement__c, Sales_Order__c, Sales_Order_Item__c, Opportunity__c, '
                               + 'Subscription__c, Eval_Request__c, Business_Unit__c, '
                               + 'Product__r.ProductCode, Product__r.Name, Product__r.Entitlement_Type__c, '
                               + 'Product__r.Entitlement_Product_Code__c, Product__r.Entitlement_Service__c, '
                               + 'Product__r.Tenant_Group__c, Product__r.Provisioning_Service__c, '
                               + 'Product__r.Business_Unit__c, Product__c,  Product_Type__c, '
                               + 'AccountId,  Is_Trial__c,  '
                               + 'Serial_Number__c, Tenant_Id__c,  Instance_Url__c, Product_Config__c, TIMS_License_Number__c, '
                               + ' Quantity__c,  Passthru_Config__c, License_Config__c,'
                               + 'StartDate, EndDate, Status, Version_Number__c, '
                       + 'Unit_of_Measure__c, Type, Transaction_Source__c, Contract_Action__c  '
                               + 'FROM Entitlement ';
            List<Entitlement> entitlemets = Database.query(sentQuery);
            
            List<SBQQ__QuoteLine__c> qlist =  SBQuoteSelector.getQuoteLines(q.Id);
            
            
            
            SBEntitlementService.createAdjustedEntitlements( entitlemets , qlist );
            SBEntitlementService.getUpgradeAssetId(ql.Id,  qlist );
            
        }
    }
    
    @isTest
    public static void testSBOrderTriggerEntitilementv2(){
        
        Test.startTest();
        
         System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl());
        
        // Only required to workaround a current code coverage bug in the platform
        MetadataService metaDataService = new MetadataService();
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

               q.SBQQ__Type__c  = SBConstants.QUOTE_TYPE_AMENDMENT;
               update q;
            Test.stopTest();
            SBEntitlementService.createEntitlements(order.Id, 'CPQ');
        }
    }
    
    @isTest
    public static void testSBOrderTriggerEntitilementV3(){
        
        Test.startTest();
         System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl());
        
        // Only required to workaround a current code coverage bug in the platform
        MetadataService metaDataService = new MetadataService();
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
    
            //SBQQ__Type__c = SBConstants.QUOTE_TYPE_RENEWAL
            Test.stopTest();
            SBEntitlementService.createEntitlements(order.Id, 'CPQ');
            String sentQuery= 'SELECT Id, Name, Entitlement_Id__c, Entitlement_Group_Id__c,Quote_Line__c, '
                               + 'Related_Entitlement__c, Sales_Order__c, Sales_Order_Item__c, Opportunity__c, '
                               + 'Subscription__c, Eval_Request__c, Business_Unit__c, '
                               + 'Product__r.ProductCode, Product__r.Name, Product__r.Entitlement_Type__c, '
                               + 'Product__r.Entitlement_Product_Code__c, Product__r.Entitlement_Service__c, '
                               + 'Product__r.Tenant_Group__c, Product__r.Provisioning_Service__c, '
                               + 'Product__r.Business_Unit__c, Product__c,  Product_Type__c, '
                               + 'AccountId,  Is_Trial__c,  '
                               + 'Serial_Number__c, Tenant_Id__c,  Instance_Url__c, Product_Config__c, TIMS_License_Number__c, '
                               + ' Quantity__c,  Passthru_Config__c, License_Config__c,'
                               + 'StartDate, EndDate, Status, Version_Number__c, '
                       + 'Unit_of_Measure__c, Type, Transaction_Source__c, Contract_Action__c  '
                               + 'FROM Entitlement ';
            List<Entitlement> entitlemets = Database.query(sentQuery);
            
            List<SBQQ__QuoteLine__c> qlist =  SBQuoteSelector.getQuoteLines(q.Id);
            q.SBQQ__Type__c  = SBConstants.QUOTE_TYPE_AMENDMENT;
           update q;
            SBEntitlementService.createEntitlements(order.Id, 'CPQ');
            SBEntitlementService.createAdjustedEntitlements( entitlemets , qlist );
            SBEntitlementService.getUpgradeAssetId(ql.Id,  qlist );
            //SBEntitlementSelector.getEntitlementList(String.valueOf(entitlemets[0].id));
             String entIds = '';
            for (Entitlement ent : entitlemets ) {
                entIds += '\'' + ent.Id + '\',';
            }  
            if (entIds.length() > 0)
                entIds = entIds.substring(0, entIds.length() - 1);
                
                    SBEntitlementSelector.getEntitlementList(entIds);
                
            
        }
    }
    
     @isTest
    public static void testSBOrderTriggerEntitilementv4(){
        
        Test.startTest();
        
         System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl());
        
        // Only required to workaround a current code coverage bug in the platform
        MetadataService metaDataService = new MetadataService();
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

               q.SBQQ__Type__c  = SBConstants.QUOTE_TYPE_RENEWAL;
               update q;
            
            Contract contract = SBTestDataFactory.createContract(null,acc.Id,null,'Draft',12,System.today(),
                    System.today().addMonths(12),null,Test.getStandardPricebookId());
         contract.SBQQ__Opportunity__c =opp.id;
         contract.SBQQ__Quote__c =q.id;
         contract.SBQQ__Order__c =order.id;
         
            insert contract;
         
           SBQQ__Subscription__c sbqq_subscriptionObj = new SBQQ__Subscription__c(
             CurrencyIsoCode = 'USD',
             SBQQ__Account__c = acc.id,
             SBQQ__Product__c = product.id,
             SBQQ__ProrateMultiplier__c = 1,
             SBQQ__Quantity__c = 2,
             SBQQ__QuoteLine__c = ql.id,
             SBQQ__RenewalQuantity__c = 2, SBQQ__Bundle__c = true,
             SBQQ__Number__c = 1,
             SBQQ__Contract__c = contract.id,
             SBQQ__SubscriptionStartDate__c = system.today(),
             SBQQ__SubscriptionEndDate__c = system.today().addyears(1),
             SBQQ__OrderProduct__c = oi.id,
             SBQQ__PricingMethod__c = 'List',
             SBQQ__ChargeType__c = 'One-Time',
             SBQQ__ProductSubscriptionType__c = 'Renewable',
             SBQQ__SubscriptionType__c = 'Renewable');
         insert sbqq_subscriptionObj;
            
            opp.SBQQ__RenewedContract__c = contract.id;
            update opp;
            Test.stopTest();
            SBEntitlementService.createEntitlements(order.Id, 'CPQ');
        }
    }
    
     @isTest
    public static void testSBOrderTriggerEntitilementV5(){
        
        Test.startTest();
         System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl());
        
        // Only required to workaround a current code coverage bug in the platform
        MetadataService metaDataService = new MetadataService();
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
    
            //SBQQ__Type__c = SBConstants.QUOTE_TYPE_RENEWAL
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
            SBEntitlementService.createEntitlements(order.Id, 'CPQ');
            String sentQuery= 'SELECT Id, Name, Entitlement_Id__c, Entitlement_Group_Id__c,Quote_Line__c, '
                               + 'Related_Entitlement__c, Sales_Order__c, Sales_Order_Item__c, Opportunity__c, '
                               + 'Subscription__c, Eval_Request__c, Business_Unit__c, '
                               + 'Product__r.ProductCode, Product__r.Name, Product__r.Entitlement_Type__c, '
                               + 'Product__r.Entitlement_Product_Code__c, Product__r.Entitlement_Service__c, '
                               + 'Product__r.Tenant_Group__c, Product__r.Provisioning_Service__c, '
                               + 'Product__r.Business_Unit__c, Product__c,  Product_Type__c, '
                               + 'AccountId,  Is_Trial__c,  '
                               + 'Serial_Number__c, Tenant_Id__c,  Instance_Url__c, Product_Config__c, TIMS_License_Number__c, '
                               + ' Quantity__c,  Passthru_Config__c, License_Config__c,'
                               + 'StartDate, EndDate, Status, Version_Number__c, '
                       + 'Unit_of_Measure__c, Type, Transaction_Source__c, Contract_Action__c  '
                               + 'FROM Entitlement ';
            List<Entitlement> entitlemets = Database.query(sentQuery);
            
            List<SBQQ__QuoteLine__c> qlist =  SBQuoteSelector.getQuoteLines(q.Id);
            q.SBQQ__Type__c  = SBConstants.QUOTE_TYPE_RENEWAL;
           update q;
            
            SBEntitlementService.createAdjustedEntitlements( entitlemets , qlist );
            SBEntitlementService.getUpgradeAssetId(ql.Id,  qlist );
            //SBEntitlementSelector.getEntitlementList(String.valueOf(entitlemets[0].id));
             String entIds = '';
            for (Entitlement ent : entitlemets ) {
                entIds += '\'' + ent.Id + '\',';
            }  
            if (entIds.length() > 0)
                entIds = entIds.substring(0, entIds.length() - 1);
               
                    SBEntitlementSelector.getEntitlementList(entIds);
                
            
        }
    }
    
    @isTest
    public static void testSBOrderTriggerEntitilementV6(){
        
        Test.startTest();
         System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl());
        
        // Only required to workaround a current code coverage bug in the platform
        MetadataService metaDataService = new MetadataService();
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
                SBQQ__QuoteLine__c ql1 = createQuoteLine(q.Id, product.Id);
                Order order =createOrder(q.Id, acc.Id);
                OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
                oi.SBQQ__QuoteLine__c = ql.Id;
                update oi;
                order.Status = 'Activated';
                update order;

                order.SBQQ__Contracted__c = true;
                update order;
    
            //SBQQ__Type__c = SBConstants.QUOTE_TYPE_RENEWAL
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
            SBEntitlementService.createEntitlements(order.Id, 'CPQ');
            String sentQuery= 'SELECT Id, Name, Entitlement_Id__c, Entitlement_Group_Id__c,Quote_Line__c, '
                               + 'Related_Entitlement__c, Sales_Order__c, Sales_Order_Item__c, Opportunity__c, '
                               + 'Subscription__c, Eval_Request__c, Business_Unit__c, '
                               + 'Product__r.ProductCode, Product__r.Name, Product__r.Entitlement_Type__c, '
                               + 'Product__r.Entitlement_Product_Code__c, Product__r.Entitlement_Service__c, '
                               + 'Product__r.Tenant_Group__c, Product__r.Provisioning_Service__c, '
                               + 'Product__r.Business_Unit__c, Product__c,  Product_Type__c, '
                               + 'AccountId,  Is_Trial__c,  '
                               + 'Serial_Number__c, Tenant_Id__c,  Instance_Url__c, Product_Config__c, TIMS_License_Number__c, '
                               + ' Quantity__c,  Passthru_Config__c, License_Config__c,'
                               + 'StartDate, EndDate, Status, Version_Number__c, '
                       + 'Unit_of_Measure__c, Type, Transaction_Source__c, Contract_Action__c  '
                               + 'FROM Entitlement ';
            List<Entitlement> entitlemets = Database.query(sentQuery);
            
            List<SBQQ__QuoteLine__c> qlist =  SBQuoteSelector.getQuoteLines(q.Id);
            q.SBQQ__Type__c  = SBConstants.QUOTE_TYPE_RENEWAL;
           ql.Adjusted_To__c= ql1.Id;
            ql.SBQQ__RenewedAsset__c = a.id;
           update ql;
           for (Entitlement ent : entitlemets ) {
                ent.Contract_Action__c = SBConstants.QUOTE_LINE_ACTION_UPGRADE;
               
            }  
            update entitlemets ;
            
            SBEntitlementService.createAdjustedEntitlements( entitlemets , qlist );
            SBEntitlementService.getUpgradeAssetId(ql.Id,  qlist );
            //SBEntitlementSelector.getEntitlementList(String.valueOf(entitlemets[0].id));
             
            
            
            
        }
    }
    
    @isTest
    public static void testSBOrderTriggerEntitilementv7(){
        
        Test.startTest();
        
         System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl());
        
        // Only required to workaround a current code coverage bug in the platform
        MetadataService metaDataService = new MetadataService();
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

               q.SBQQ__Type__c  = SBConstants.QUOTE_TYPE_RENEWAL;
               update q;
                PriceBook2 pb = createPricebook('SB','USD');
                Contract contract = createContract(null,acc.Id,null,'Draft',12,System.today(),
                                                             System.today().addMonths(12),null,pb.Id);
            Test.stopTest();
           
            SBEntitlementService.createEntitlements(order.Id, 'CPQ');
            
            List<Contract> contt = [Select id From Contract];
            
            SBEntitlementService.getParentEntitlements(opp.Id, ql.Id, contt[0].Id);
            
        }
    }
    
     @isTest
    public static void testSBOrderTriggerEntitilementV8(){
        
        Test.startTest();
         System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl());
        
        // Only required to workaround a current code coverage bug in the platform
        MetadataService metaDataService = new MetadataService();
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
                SBQQ__QuoteLine__c ql1 = createQuoteLine(q.Id, product.Id);
                Order order =createOrder(q.Id, acc.Id);
                OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
                
                SBEntitlementService.updateParentEntitlements(new List<OrderItem >{oi}, null,null);
                
                oi.SBQQ__QuoteLine__c = ql.Id;
                update oi;
                order.Status = 'Activated';
                update order;

                order.SBQQ__Contracted__c = true;
                update order;
    
            //SBQQ__Type__c = SBConstants.QUOTE_TYPE_RENEWAL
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
            
            
           
           Entitlement entitlement = new Entitlement();        
          
            entitlement.Quote_Line__c = ql.id;
            entitlement.Quote__c = q.id;
            entitlement.Contract_Action__c = SBConstants.QUOTE_LINE_ACTION_UPGRADE;
            //insert entitlement; 
            
            List<Entitlement> entitlemets = new List<Entitlement>{entitlement };
            
            List<SBQQ__QuoteLine__c> qlist =  SBQuoteSelector.getQuoteLines(q.Id);
            q.SBQQ__Type__c  = SBConstants.QUOTE_TYPE_RENEWAL;
            qlist[0].Adjusted_To__c= ql1.Id;
            qlist[0].SBQQ__RenewedAsset__c = a.id;
            qlist[0].SBQQ__UpgradedAsset__c = a.id;
            update qlist;
            
            
            List<SBQQ__Subscription__c> subList = [Select id From SBQQ__Subscription__c];
            ql.SBQQ__RenewedSubscription__c = subList[0].Id;
            ql.SBQQ__RenewedAsset__c = a.Id;
            update ql;
            
            //SBEntitlementService.createAdjustedEntitlements( entitlemets , qlist );
            SBEntitlementService.createAdjustedEntitlements( entitlemets , qlist );
            SBEntitlementService.getUpgradeAssetId(ql.Id,  qlist );
            //SBEntitlementSelector.getEntitlementList(String.valueOf(entitlemets[0].id));
             
            SBEntitlementService.createEntitlements('11111111111111', 'CPQ');
            
            SBEntitlementService.getTransTypeByProdGroup(null,null,null,null,null,null,null,null,null,null);
            SBEntitlementService.createEntitlementByProdGroup(null,null,null,null,null,null,null,null,null,null,null);
            //SBEntitlementService.getAdjustedEntitlement(qlist[0].Id,entitlemets);
           }
          
            
        }
        
           @isTest
    public static void testSBOrderTriggerEntitilementV9(){
        
        Test.startTest();
         System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl());
        
        // Only required to workaround a current code coverage bug in the platform
        MetadataService metaDataService = new MetadataService();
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
                SBQQ__QuoteLine__c ql1 = createQuoteLine(q.Id, product.Id);
                Order order =createOrder(q.Id, acc.Id);
                OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
                
                SBEntitlementService.updateParentEntitlements(new List<OrderItem >{oi}, null,null);
                
                oi.SBQQ__QuoteLine__c = ql.Id;
                update oi;
                order.Status = 'Activated';
                update order;

                order.SBQQ__Contracted__c = true;
                update order;
                PriceBook2 pb = createPricebook('SB','USD');
                Contract contract = createContract(null,acc.Id,null,'Draft',12,System.today(),
                                                             System.today().addMonths(12),null,pb.Id);
            
                createSubscriptionFromOrderProduct(acc.Id, contract.Id, oi);
    
            //SBQQ__Type__c = SBConstants.QUOTE_TYPE_RENEWAL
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
           
            
            List<SBQQ__Subscription__c> subList = [Select id From SBQQ__Subscription__c];
            
            //SubscriptionHandler.updateSubscription(new List<String>{subList[0].Id},new List<String>{a.Id});
           
        //  SubscriptionHandler.updateRenewedSubscriptions(new List<String>{subList[0].Id},new List<String>{a.Id});
           }
          
            
        }
    
        @isTest
    public static void testSBOrderTriggerEntitilementV10(){
        
        Test.startTest();
         System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl());
        
        // Only required to workaround a current code coverage bug in the platform
        MetadataService metaDataService = new MetadataService();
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
                SBQQ__QuoteLine__c ql1 = createQuoteLine(q.Id, product.Id);
                Order order =createOrder(q.Id, acc.Id);
                OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
                
                SBEntitlementService.updateParentEntitlements(new List<OrderItem >{oi}, null,null);
                
                oi.SBQQ__QuoteLine__c = ql.Id;
                update oi;
                order.Status = 'Activated';
                update order;

                order.SBQQ__Contracted__c = true;
                update order;
    
            //SBQQ__Type__c = SBConstants.QUOTE_TYPE_RENEWAL
            Test.stopTest();
                        Entitlement entitlementObj = new Entitlement(
                Name = 'Entitlement-CPQ-TOD-TOD-PB-2020-06-15 05:46:29',
                CurrencyIsoCode = 'USD',
                AccountId = acc.Id,
                Type = 'Phone Support',
                StartDate =  Date.newInstance(2020, 06, 30),
                EndDate = Date.newInstance(2099, 12, 31),
                Product__c = product.id,
                Sales_Order__c = order.id,
                Business_Unit__c = 'Information Management',
                Contract_Action__c = 'New',
                Entitlement_Group_Id__c = '7d84bb13-f237-bc48-d43c-c1d48d0dbdc5',
                Event_Type__c = 'NEW',
                Fulfillment_Status__c = 'Pending',
                Opportunity__c = opp.id,
                Product_Type__c = 'LICENSE/MAINTENANCE',
                Quantity__c = 1,
                Sales_Order_Item__c = oi.id,
                Serial_Number__c = '742755612252092515',
                Support_Level__c = 'Standard',
                Tenant_ID__c = 'beb7b2f1-ec35-59be-5958-7a05f37364b8',
                Transaction_Source__c = 'CPQ',
                Version_Number__c = 1,
                Quote__c = q.id,
                //Entitlement_Id__c = '74217243-7e1c-b8a1-fb97-67579fff38d1',
                Quote_Line__c = ql.id,
                Quote_Type__c = 'Quote');
             insert entitlementObj;
            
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
            a.Entitlement_ID__c=entitlementObj.id;
            insert a; 
            
            
           
           Entitlement entitlement = new Entitlement();        
          
            entitlement.Quote_Line__c = ql.id;
            entitlement.Quote__c = q.id;
            entitlement.Contract_Action__c = SBConstants.QUOTE_LINE_ACTION_UPGRADE;
            //insert entitlement; 
            
            List<Entitlement> entitlemets = new List<Entitlement>{entitlement };
               entitlemets.add( entitlementObj);
            
            List<SBQQ__QuoteLine__c> qlist =  SBQuoteSelector.getQuoteLines(q.Id);
            q.SBQQ__Type__c  = SBConstants.QUOTE_TYPE_RENEWAL;
            qlist[0].Adjusted_To__c= ql1.Id;
            qlist[0].SBQQ__RenewedAsset__c = a.id;
            qlist[0].SBQQ__UpgradedAsset__c = a.id;
            update qlist[0];
            
                  
            SBEntitlementService.createAdjustedEntitlements( entitlemets , qlist );
            SBEntitlementService.getUpgradeAssetId(ql.Id,  qlist );
            //SBEntitlementSelector.getEntitlementList(String.valueOf(entitlemets[0].id));
             
            SBEntitlementService.createEntitlements('11111111111111', 'CPQ');
            
            SBEntitlementService.getTransTypeByProdGroup(null,null,null,null,null,null,null,null,null,null);
            SBEntitlementService.createEntitlementByProdGroup(null,null,null,null,null,null,null,null,null,null,null);
            //SBEntitlementService.getAdjustedEntitlement(qlist[0].Id,entitlemets);
           }
          
            
        }

    @isTest
    public static void testSBOrderTriggerEntitilement_12_8_2020V1(){
        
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
            SBQQ__QuoteLine__c ql1 = createQuoteLine(q.Id, product.Id);
            Order order =createOrder(q.Id, acc.Id);
            OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
            
            SBEntitlementService.updateParentEntitlements(new List<OrderItem >{oi}, null,null);
            
            oi.SBQQ__QuoteLine__c = ql.Id;
            update oi;
            order.Status = 'Activated';
            update order;

            order.SBQQ__Contracted__c = true;
            update order;

            PriceBook2 pb = createPricebook('SB','USD');
            Contract contract = createContract(null,acc.Id,null,'Draft',12,System.today(),
                System.today().addMonths(12),null,pb.Id);
    
            //SBQQ__Type__c = SBConstants.QUOTE_TYPE_RENEWAL
            Test.stopTest();
                Entitlement entitlementObj = new Entitlement(
                Name = 'Entitlement-CPQ-TOD-TOD-PB-2020-06-15 05:46:29',
                CurrencyIsoCode = 'USD',
                AccountId = acc.Id,
                Type = 'Phone Support',
                StartDate =  Date.newInstance(2020, 06, 30),
                EndDate = Date.newInstance(2099, 12, 31),
                Product__c = product.id,
                Sales_Order__c = order.id,
                Business_Unit__c = 'Information Management',
                Contract_Action__c = 'New',
                Entitlement_Group_Id__c = '7d84bb13-f237-bc48-d43c-c1d48d0dbdc5',
                Event_Type__c = 'NEW',
                Fulfillment_Status__c = 'Pending',
                Opportunity__c = opp.id,
                Product_Type__c = 'LICENSE/MAINTENANCE',
                Quantity__c = 1,
                Sales_Order_Item__c = oi.id,
                Serial_Number__c = '742755612252092515',
                Support_Level__c = 'Standard',
                Tenant_ID__c = 'beb7b2f1-ec35-59be-5958-7a05f37364b8',
                Transaction_Source__c = 'CPQ',
                Version_Number__c = 1,
                Quote__c = q.id,
                //Entitlement_Id__c = '74217243-7e1c-b8a1-fb97-67579fff38d1',
                Quote_Line__c = ql.id,
                Quote_Type__c = 'Quote');
            insert entitlementObj;
            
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
            a.Entitlement_ID__c=entitlementObj.id;
            insert a; 

            List<SBQQ__QuoteLine__c> quoteLineList = SBQuoteSelector.getQuoteLines(q.Id);
            Map<String, Map<String, Object>> pgTransTypeMap = new Map<String, Map<String, Object>>();
            //Map of Entitlement and Provisioning Service names based on Product Group
            Map<String, Map<String, String>> pgServiceMap = new Map<String, Map<String, String>>();
            
            SBEntitlementService.getTransTypeByProdGroup(opp.Id, q.Id, null, order.Id, null, quoteLineList, null,null, null, null);

            SBEntitlementService.getTransTypeByProdGroup(opp.Id, q.Id, SBConstants.QUOTE_TYPE_NEW, order.Id, null, quoteLineList, null,null, pgTransTypeMap, pgServiceMap);
            
            List<Contract> contt = [Select id From Contract];
            SBEntitlementService.getParentEntitlements(opp.Id, q.Id, contt[0].Id);

        }   
    }
    
    @isTest
    public static void testSBOrderTriggerEntitilementPP(){
        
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
            SBQQ__QuoteLine__c ql1 = createQuoteLine(q.Id, product.Id);
            Order order =createOrder(q.Id, acc.Id);
            OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
            
            SBEntitlementService.updateParentEntitlements(new List<OrderItem >{oi}, null,null);
            
            oi.SBQQ__QuoteLine__c = ql.Id;
            update oi;
            order.Status = 'Activated';
            update order;

            order.SBQQ__Contracted__c = true;
            update order;

            PriceBook2 pb = createPricebook('SB','USD');
            Contract contract = createContract(null,acc.Id,null,'Draft',12,System.today(),
                System.today().addMonths(12),null,pb.Id);
    
            //SBQQ__Type__c = SBConstants.QUOTE_TYPE_RENEWAL
            Test.stopTest();
                Entitlement entitlementObj = new Entitlement(
                Name = 'Entitlement-CPQ-TOD-TOD-PB-2020-06-15 05:46:29',
                CurrencyIsoCode = 'USD',
                AccountId = acc.Id,
                Type = 'Phone Support',
                StartDate =  Date.newInstance(2020, 06, 30),
                EndDate = Date.newInstance(2099, 12, 31),
                Product__c = product.id,
                Sales_Order__c = order.id,
                Business_Unit__c = 'Information Management',
                Contract_Action__c = 'New',
                Entitlement_Group_Id__c = '7d84bb13-f237-bc48-d43c-c1d48d0dbdc5',
                Event_Type__c = 'NEW',
                Fulfillment_Status__c = 'Pending',
                Opportunity__c = opp.id,
                Product_Type__c = 'LICENSE/MAINTENANCE',
                Quantity__c = 1,
                Sales_Order_Item__c = oi.id,
                Serial_Number__c = '742755612252092515',
                Support_Level__c = 'Standard',
                Tenant_ID__c = 'beb7b2f1-ec35-59be-5958-7a05f37364b8',
                Transaction_Source__c = 'CPQ',
                Version_Number__c = 1,
                Quote__c = q.id,
                //Entitlement_Id__c = '74217243-7e1c-b8a1-fb97-67579fff38d1',
                Quote_Line__c = ql.id,
                Quote_Type__c = 'Quote');
            insert entitlementObj;
            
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
            a.Entitlement_ID__c=entitlementObj.id;
            insert a; 

            List<SBQQ__QuoteLine__c> quoteLineList = SBQuoteSelector.getQuoteLines(q.Id);
            Map<String, Map<String, Object>> pgTransTypeMap = new Map<String, Map<String, Object>>();
            //Map of Entitlement and Provisioning Service names based on Product Group
            Map<String, Map<String, String>> pgServiceMap = new Map<String, Map<String, String>>();
            
            SBEntitlementService.getTransTypeByProdGroup(opp.Id, q.Id, null, order.Id, null, quoteLineList, null,null, null, null);

            SBEntitlementService.getTransTypeByProdGroup(opp.Id, q.Id, SBConstants.QUOTE_TYPE_AMENDMENT, order.Id, null, quoteLineList, null,null, pgTransTypeMap, pgServiceMap);
            
            List<Contract> contt = [Select id From Contract];
            SBEntitlementService.getParentEntitlements(opp.Id, q.Id, contt[0].Id);

        }   
    }        
    
    @isTest
    public static void testSBOrderTriggerEntitilementPPP(){
        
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
            SBQQ__QuoteLine__c ql1 = createQuoteLine(q.Id, product.Id);
            Order order =createOrder(q.Id, acc.Id);
            OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
            
            SBEntitlementService.updateParentEntitlements(new List<OrderItem >{oi}, null,null);
            
            oi.SBQQ__QuoteLine__c = ql.Id;
            update oi;
            order.Status = 'Activated';
            update order;

            order.SBQQ__Contracted__c = true;
            update order;

            PriceBook2 pb = createPricebook('SB','USD');
            Contract contract = createContract(null,acc.Id,null,'Draft',12,System.today(),
                System.today().addMonths(12),null,pb.Id);
    
            //SBQQ__Type__c = SBConstants.QUOTE_TYPE_RENEWAL
            Test.stopTest();
                Entitlement entitlementObj = new Entitlement(
                Name = 'Entitlement-CPQ-TOD-TOD-PB-2020-06-15 05:46:29',
                CurrencyIsoCode = 'USD',
                AccountId = acc.Id,
                Type = 'Phone Support',
                StartDate =  Date.newInstance(2020, 06, 30),
                EndDate = Date.newInstance(2099, 12, 31),
                Product__c = product.id,
                Sales_Order__c = order.id,
                Business_Unit__c = 'Information Management',
                Contract_Action__c = 'New',
                Entitlement_Group_Id__c = '7d84bb13-f237-bc48-d43c-c1d48d0dbdc5',
                Event_Type__c = 'NEW',
                Fulfillment_Status__c = 'Pending',
                Opportunity__c = opp.id,
                Product_Type__c = 'LICENSE/MAINTENANCE',
                Quantity__c = 1,
                Sales_Order_Item__c = oi.id,
                Serial_Number__c = '742755612252092515',
                Support_Level__c = 'Standard',
                Tenant_ID__c = 'beb7b2f1-ec35-59be-5958-7a05f37364b8',
                Transaction_Source__c = 'CPQ',
                Version_Number__c = 1,
                Quote__c = q.id,
                //Entitlement_Id__c = '74217243-7e1c-b8a1-fb97-67579fff38d1',
                Quote_Line__c = ql.id,
                Quote_Type__c = 'Quote');
            insert entitlementObj;
            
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
            a.Entitlement_ID__c=entitlementObj.id;
            insert a; 

            List<SBQQ__QuoteLine__c> quoteLineList = SBQuoteSelector.getQuoteLines(q.Id);
            Map<String, Map<String, Object>> pgTransTypeMap = new Map<String, Map<String, Object>>();
            //Map of Entitlement and Provisioning Service names based on Product Group
            Map<String, Map<String, String>> pgServiceMap = new Map<String, Map<String, String>>();
            
            SBEntitlementService.getTransTypeByProdGroup(opp.Id, q.Id, null, order.Id, null, quoteLineList, null,null, null, null);

            SBEntitlementService.getTransTypeByProdGroup(opp.Id, q.Id, SBConstants.QUOTE_TYPE_RENEWAL, order.Id, null, quoteLineList, null,null, pgTransTypeMap, pgServiceMap);
            
            List<Contract> contt = [Select id From Contract];
            SBEntitlementService.getParentEntitlements(opp.Id, q.Id, contt[0].Id);

        }   
    }

    @isTest
    public static void testSBOrderTriggerEntitilement_12_8_2020V2(){
        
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
            SBQQ__QuoteLine__c ql1 = createQuoteLine(q.Id, product.Id);
            Order order =createOrder(q.Id, acc.Id);
            OrderItem oi = createOrderItem(product.Id, order.Id, taxRule.Id);
            
            SBEntitlementService.updateParentEntitlements(new List<OrderItem >{oi}, null,null);
            
            oi.SBQQ__QuoteLine__c = ql.Id;
            update oi;
            order.Status = 'Activated';
            update order;

            order.SBQQ__Contracted__c = true;
            update order;

            PriceBook2 pb = createPricebook('SB','USD');
            Contract contract = createContract(null,acc.Id,null,'Draft',12,System.today(),
                System.today().addMonths(12),null,pb.Id);
    
            //SBQQ__Type__c = SBConstants.QUOTE_TYPE_RENEWAL
            Test.stopTest();
                Entitlement entitlementObj = new Entitlement(
                Name = 'Entitlement-CPQ-TOD-TOD-PB-2020-06-15 05:46:29',
                CurrencyIsoCode = 'USD',
                AccountId = acc.Id,
                Type = 'Phone Support',
                StartDate =  Date.newInstance(2020, 06, 30),
                EndDate = Date.newInstance(2099, 12, 31),
                Product__c = product.id,
                Sales_Order__c = order.id,
                Business_Unit__c = 'Information Management',
                Contract_Action__c = 'New',
                Entitlement_Group_Id__c = '7d84bb13-f237-bc48-d43c-c1d48d0dbdc5',
                Event_Type__c = 'NEW',
                Fulfillment_Status__c = 'Pending',
                Opportunity__c = opp.id,
                Product_Type__c = 'LICENSE/MAINTENANCE',
                Quantity__c = 1,
                Sales_Order_Item__c = oi.id,
                Serial_Number__c = '742755612252092515',
                Support_Level__c = 'Standard',
                Tenant_ID__c = 'beb7b2f1-ec35-59be-5958-7a05f37364b8',
                Transaction_Source__c = 'CPQ',
                Version_Number__c = 1,
                Quote__c = q.id,
                //Entitlement_Id__c = '74217243-7e1c-b8a1-fb97-67579fff38d1',
                Quote_Line__c = ql.id,
                Quote_Type__c = 'Quote');
            insert entitlementObj;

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
            a.Entitlement_ID__c=entitlementObj.id;
            insert a; 

            List<SBQQ__QuoteLine__c> quoteLineList = SBQuoteSelector.getQuoteLines(q.Id);
            //Map of Entitlement and Provisioning Service names based on Product Group
            Map<String, Map<String, String>> pgServiceMap = new Map<String, Map<String, String>>{
                'testgroup' => new Map<String,String>{'entitlementService' => null, 'provisioningService'=> null, 'entitlementProductCode' => null}
            };
            Map<String, Map<String, Object>> pgTransTypeMap = new Map<String, Map<String, String>>{
                'testgroup' => new Map<String,String>{'transactionType' => SBConstants.TRANSACTION_TYPE_RENEWAL}
            };

            List<Contract> contt = [Select id From Contract];
            String entIds = '';
                entIds += '\'' + entitlementObj.Id + '\',';
            if (entIds.length() > 0)
                entIds = entIds.substring(0, entIds.length() - 1);
            List<Entitlement> newEntitlements = SBEntitlementSelector.getEntitlementList(entIds);
            SBEntitlementService.publishProvisioningRequest(new List<String>{'testgroup'}, newEntitlements, newEntitlements, pgTransTypeMap, pgServiceMap, true);
                List<String> prodTypes = new List<String>();
                prodTypes.add(entitlementObj.Product_Type__c);
            SBEntitlementSelector.getEntitlementListIdAndProdTypes(new List<String>{entitlementObj.Id},prodTypes);
                SBEntitlementSelector.getEntitlementByQuoteLine(String.valueOf(ql.Id));
        }   
    }     
        
        
    }