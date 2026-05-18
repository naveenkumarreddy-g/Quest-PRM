@isTest
public class QuoteDocTest {
    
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
            Start_of_Support__c  = date.newInstance(1900, 1, 1),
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
    public static void testQuoteDocGeneration(){
        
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
         
            Test.startTest();
            
        SBQQ__QuoteTemplate__c qstTemp = new    SBQQ__QuoteTemplate__c(Name = 'Quest');
        insert qstTemp;
        BUbasedTemplateMap__c setting = new BUbasedTemplateMap__c();
        setting.Name = qstTemp.Name;
        setting.Template_Id__c = qstTemp.Id;
        insert setting;
        
        
        SBQQ__QuoteTemplate__c oiTemp = new     SBQQ__QuoteTemplate__c(Name = 'One Identity');
        insert oiTemp;
        BUbasedTemplateMap__c setting2 = new BUbasedTemplateMap__c();
        setting2.Name = oiTemp.Name;
        setting2.Template_Id__c = oiTemp.Id;
        insert setting2;
        
        system.debug('GK-QuoteLines'+ql);
        q.ApprovalStatus__c = 'Approved';
        
        update q;        
        system.debug('GK-Quote-'+q);
        
        
        Id quoteId = q.Id;
        system.debug('Quote Id is: '+ quoteId);
        SBQQ__Quote__c a = [SELECT Id, Name,SBQQ__ShippingCountry__c,Ship_To_Region__c FROM SBQQ__Quote__c WHERE Id=:quoteId];
        system.debug('quote is: '+a);
            
            List<SBQQ__QuoteLine__c> qlList = new List<SBQQ__QuoteLine__c>();
            qlList.add(ql);
            QuoteDocHelper.calcMCPayment(ql,qlList);
        
        PageReference testPage = Page.QuestPreviewDocument;
        testPage.getParameters().put('id',a.id);
        testPage.getParameters().put('shippingcountry',a.SBQQ__ShippingCountry__c);
        testPage.getParameters().put('shippingregion',a.Ship_To_Region__c);
        Test.setCurrentPage(testPage);
        ApexPages.StandardController sc = new ApexPages.StandardController(a);
        QuestPreviewDocumentController testController = new QuestPreviewDocumentController(sc);
        testController.quoteId=a.id;
        testController.getlangValues();
        system.debug('GK: '+testController);
        
        testController.genAndPreview();
        testController.checkBatchStatus();
        testController.goBacktoQuote();
        testController.selectedLanguage = 'Federal';
        q.ApprovalStatus__c = null;
        update q;
        testController.shippingregion = 'NAM';
        testController.shippingcountry = 'Canada';
        testController.setDefaultLanguage();
        testController.shippingregion = 'APJ';
        testController.shippingcountry = 'China';
        testController.setDefaultLanguage();
        testController.shippingregion = 'APJ';
        testController.shippingcountry = 'Japan';
        testController.setDefaultLanguage();    
        testController.shippingregion = 'APJ';
        testController.shippingcountry = 'Malaysia';
        testController.setDefaultLanguage();    
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'France';
        testController.setDefaultLanguage();    
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'Germany';
        testController.setDefaultLanguage();            
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'Italy';
        testController.setDefaultLanguage();   
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'Spain';
        testController.setDefaultLanguage();        
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'England';
        testController.setDefaultLanguage();    
        testController.shippingregion = 'NAM';
        testController.shippingcountry = 'United States';
        testController.setDefaultLanguage(); 
        testController.shippingregion = 'LATAM';
        testController.shippingcountry = 'Brazil';
        testController.setDefaultLanguage();
        testController.shippingregion = 'LATAM';
        testController.shippingcountry = 'Mexico';
        testController.setDefaultLanguage();   
        testController.shippingregion = 'LATAM';
        testController.shippingcountry = 'VI';
        testController.setDefaultLanguage();           
        testController.genAndPreview();
        
            
            Test.stopTest();
           
        }
    }

    @isTest
    public static void testQuoteDoceSign(){
        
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
         
            Test.startTest();
            
        SBQQ__QuoteTemplate__c qstTemp = new    SBQQ__QuoteTemplate__c(Name = 'Quest');
        insert qstTemp;
        BUbasedTemplateMap__c setting = new BUbasedTemplateMap__c();
        setting.Name = qstTemp.Name;
        setting.Template_Id__c = qstTemp.Id;
        insert setting;
        
        
        SBQQ__QuoteTemplate__c oiTemp = new     SBQQ__QuoteTemplate__c(Name = 'One Identity');
        insert oiTemp;
        BUbasedTemplateMap__c setting2 = new BUbasedTemplateMap__c();
        setting2.Name = oiTemp.Name;
        setting2.Template_Id__c = oiTemp.Id;
        insert setting2;
        
        system.debug('GK-QuoteLines'+ql);
        q.ApprovalStatus__c = 'Approved';
        
        update q;        
        system.debug('GK-Quote-'+q);
        
        
        Id quoteId = q.Id;
        system.debug('Quote Id is: '+ quoteId);
        SBQQ__Quote__c a = [SELECT Id, Name,SBQQ__ShippingCountry__c,Ship_To_Region__c FROM SBQQ__Quote__c WHERE Id=:quoteId];
        system.debug('quote is: '+a);
        
  PageReference testPage = Page.QuestSendeSignature;
        testPage.getParameters().put('id',a.id);
        testPage.getParameters().put('shippingcountry',a.SBQQ__ShippingCountry__c);
        testPage.getParameters().put('shippingregion',a.Ship_To_Region__c);
        Test.setCurrentPage(testPage);
        ApexPages.StandardController sc = new ApexPages.StandardController(a);
        QuestSendeSignatureController testController = new QuestSendeSignatureController(sc);
        testController.quoteId=a.id;
        testController.getlangValues();
        system.debug('GK: '+testController);
        
        testController.genAndSend();
        testController.checkBatchStatus();
        testController.goBacktoQuote();
        testController.goBacktoAgreement();
        testController.docId=a.id;
        testController.url='';
        testController.url2='';
        testController.selectedLanguage = 'Federal';
        q.ApprovalStatus__c = null;
        update q;
        testController.shippingregion = 'NAM';
        testController.shippingcountry = 'Canada';
        testController.setDefaultLanguage();
        testController.shippingregion = 'APJ';
        testController.shippingcountry = 'China';
        testController.setDefaultLanguage();
        testController.shippingregion = 'APJ';
        testController.shippingcountry = 'Japan';
        testController.setDefaultLanguage();    
        testController.shippingregion = 'APJ';
        testController.shippingcountry = 'Malaysia';
        testController.setDefaultLanguage();    
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'France';
        testController.setDefaultLanguage();    
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'Germany';
        testController.setDefaultLanguage();            
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'Italy';
        testController.setDefaultLanguage();   
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'Spain';
        testController.setDefaultLanguage();        
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'England';
        testController.setDefaultLanguage();    
        testController.shippingregion = 'NAM';
        testController.shippingcountry = 'United States';
        testController.setDefaultLanguage(); 
        testController.shippingregion = 'LATAM';
        testController.shippingcountry = 'Brazil';
        testController.setDefaultLanguage();
        testController.shippingregion = 'LATAM';
        testController.shippingcountry = 'Mexico';
        testController.setDefaultLanguage();   
        testController.shippingregion = 'LATAM';
        testController.shippingcountry = 'VI';
        testController.setDefaultLanguage();           
        testController.genAndSend();            
            Test.stopTest();
           
        }
    }

}