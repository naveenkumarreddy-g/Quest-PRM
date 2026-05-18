@istest(SeeAllData=false)
public class ContractDataFix_Test {
    
    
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
                new Trigger_Switch__c (Name = 'Asset ', Trigger_Function__c = false),
                new Trigger_Switch__c(Name='Contract', Trigger_Function__c=false),
                new Trigger_Switch__c(Name='Subscription', Trigger_Function__c=false)
                };
                    insert triggerSwitch;
        Account acc = createAccount();
        Contact con = createContact(acc.Id);
        Opportunity opp = createOpportunity(acc.Id);
        OpportunityContactRole oppContactRole = createOppContactRole(opp.Id, con.id);
        blng__BillingRule__c billingRule = SBTestDataFactory.createBillingRule();
        blng__TaxRule__c taxRule = SBTestDataFactory.createTaxRule();
        blng__RevenueRecognitionRule__c revRecRule = SBTestDataFactory.createRevenueRecognitionRule();
        createProductSetup();
        product2 pb = createProduct('TOD-TOD-PB', 'USD', billingRule.Id, taxRule.Id, revRecRule.Id);
        product2 ps = createProduct('TOD-TOD-PS', 'USD', billingRule.Id, taxRule.Id, revRecRule.Id);
        product2 ks = createProduct('TOD-TOD-KS', 'USD', billingRule.Id, taxRule.Id, revRecRule.Id);
        product2 pk = createProduct('TOD-TOD-PK', 'USD', billingRule.Id, taxRule.Id, revRecRule.Id);
        
        system.debug('*** LDW HERE ' + PS.productcode);
        system.debug('*** LDW HERE ' + PB.productcode);
        system.debug('*** LDW HERE ' + PK.productcode);
        system.debug('*** LDW HERE ' + KS.productcode);
        
        sbqq__productfeature__c pfPK = createProductFeature('Renewal Maintenance - TOD-TOD-PK', pk.id);
        sbqq__productfeature__c pfPB = createProductFeature('Renewal Maintenance - TOD-TOD-PB', pb.id);
        
        for (sbqq__productfeature__c pf : [select id, name, sbqq__configuredsku__r.productcode from sbqq__productfeature__c])        
        {
            system.debug('*** LDW HERE ' + pf.name + ' ' + pf.sbqq__configuredsku__r.productcode);
        }
        
        createProductOption('Component', pk.id, pb.id, null, true, true);
        createProductOption('Related Product', pk.id, ks.id, pfPK.id, true, false);
        createProductOption('Component', ks.id, ps.id, null, true, false);
        createProductOption('Component', pb.id, ps.id, pfPB.id, false, false);
    }
    
    public static void createProductSetup()
    {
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
    }
    
    // Return product, and create pricebookentry for all active pricebook and selected currency isoCode
    public static Product2 createProduct(string prodName, String isoCode, Id billingRuleId, Id taxRuleId, Id revRecRuleId){
        
        List<PricebookEntry> customPBEntries = new list<PricebookEntry>();
        
        List<Pricebook2> pricebookList =  [SELECT Id, Name FROM Pricebook2 where currencyIsoCode = :isoCode and isActive = true];
        
        Product_HierarchY__c ph = [select id from product_hierarchy__c where name = 'test' limit 1];
        
        Product2 product = new Product2(name=prodName,productCode = prodName, 
                                        family='License',
                                        SBQQ__SubscriptionType__c = 'Renewable',
                                        SBQQ__SubscriptionPricing__c = 'Fixed Price', 
                                        SBQQ__SubscriptionTerm__c = 12, Product_Class__c = 'A', Product_Hierarchy__c = ph.id);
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
    
    public static sbqq__productfeature__c createProductFeature(string pfName, id configuredSKU)
    {
        system.debug('*** LDW HERE - in createProductFeature for ' + pfName);
        
        SBQQ__ProductFeature__c ft = new SBQQ__ProductFeature__c(
            Name = pfName,
            SBQQ__Number__c=1,
            SBQQ__ConfiguredSKU__c=configuredSKU
        );
        insert ft;
        
        system.debug('*** LDW HERE - in createProductFeature returning ' + ft.id);
        return ft;
    }
    
    public static SBQQ__ProductOption__c createProductOption(string type, id configuredSKU, id optionalSKU, id featureId, boolean required, boolean selected){
        SBQQ__ProductOption__c p = new SBQQ__ProductOption__c();
        p.SBQQ__Type__c = type;
        p.SBQQ__ConfiguredSKU__c = configuredSKU;
        p.SBQQ__OptionalSKU__c = optionalSKU;
        p.SBQQ__Quantity__c = 1;
        P.SBQQ__Number__c =1;
        p.sbqq__feature__c = featureid;
        p.SBQQ__Required__c = required;
        p.SBQQ__Selected__c = selected;
        insert p;
        return p;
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
    
    public static asset createAsset(id accountId,
                                    id prodId,
                                    string assetName
                                   ){
                                       Asset a = new Asset();
                                       a.AccountId = accountID;
                                       a.Product2Id = prodId;
                                       a.Quantity = 2;
                                       a.Price = 300;
                                       a.PurchaseDate = Date.today();
                                       a.Status = 'Purchased';
                                       a.Description = 'Asset ' + prodId;
                                       a.Name = assetName;
                                       insert a; 
                                       
                                       system.debug('*** LDW HERE createAsset returning id ' + a.id + ' for product ' + prodId);
                                       return a;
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
    
    
    public static testmethod void test_fixManuallyClonedKS(){
        
        Test.startTest();
        
        Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
        Product2 pPS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PS' LIMIT 1];
        Product2 pPB = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PB' LIMIT 1];
        Product2 pPK = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PK' LIMIT 1];
        Product2 pKS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-KS' LIMIT 1];
        
        system.debug('*** LDW HERE ' + pPS.productcode);
        system.debug('*** LDW HERE ' + pPB.productcode);
        system.debug('*** LDW HERE ' + pPK.productcode);
        system.debug('*** LDW HERE ' + pKS.productcode);
        
        PriceBook2 pb = createPricebook('SB','USD');
        Contract contract = createContract(null,acc.Id,null,'Draft',12,System.today(),
                                           System.today().addMonths(12),null,pb.Id);
        
        asset aPB = createAsset(acc.id, pPB.id, 'pb100');
        asset aPK = createAsset(acc.id, pPK.id, 'pk100');
        aPB.SBQQ__RequiredByAsset__c = aPK.id;
        update aPB;
        
        sbqq__subscription__c s = createSubscription(acc.id, null, 500, pKS.id, contract.id, system.today(), system.today().addmonths(12), null);
        s.Primary_Asset__c = aPK.id;
        update s;
        
        s = [select id, primary_asset__c, primary_asset__r.product2id, primary_asset__r.product2.productcode , sbqq__productid__c, sbqq__product__r.productcode
             from sbqq__subscription__c
             where id = :s.id];
        system.debug('*** LDW HERE ' + s.primary_asset__c + ' ' + s.primary_asset__r.product2id + ' ' + s.primary_asset__r.product2.productcode + ' ' + s.sbqq__product__r.productcode);
        
        for (sbqq__productoption__c po : [select id, sbqq__configuredsku__r.productcode, sbqq__optionalsku__r.productcode, is_renewal_feature__c, sbqq__feature__r.name 
                                          from sbqq__productoption__c
                                          where sbqq__configuredsku__c = :s.primary_asset__r.product2id
                                          and sbqq__optionalsku__c = :s.sbqq__productid__c
                                          and is_renewal_feature__c = true limit 1])
        {                                            
            system.debug('*** LDW HERE ' + po.sbqq__configuredsku__r.productcode + ' ' + po.sbqq__optionalsku__r.productcode + ' ' + po.is_renewal_feature__c + ' ' + po.sbqq__feature__r.name); 
        }
        
        contractdatafix.FixManuallyClonedKSSubscription(s.id);
        
        Test.stopTest();
        
    }
    
    public static testmethod void test_clonePStoMakeKS_PBAsset(){
        
        Test.startTest();
        
        Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
        Product2 pPS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PS' LIMIT 1];
        Product2 pPB = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PB' LIMIT 1];
        Product2 pPK = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PK' LIMIT 1];
        Product2 pKS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-KS' LIMIT 1];
        
        system.debug('*** LDW HERE ' + pPS.productcode);
        system.debug('*** LDW HERE ' + pPB.productcode);
        system.debug('*** LDW HERE ' + pPK.productcode);
        system.debug('*** LDW HERE ' + pKS.productcode);
        
        PriceBook2 pb = createPricebook('SB','USD');
        Contract contract = createContract(null,acc.Id,null,'Draft',12,System.today(),
                                           System.today().addMonths(12),null,pb.Id);
        
        asset aPB = createAsset(acc.id, pPB.id, 'pb100');
        asset aPK = createAsset(acc.id, pPK.id, 'pk100');
        aPB.SBQQ__RequiredByAsset__c = aPK.id;
        update aPB;
        
        sbqq__subscription__c s = createSubscription(acc.id, null, 500, pPS.id, contract.id, system.today(), system.today().addmonths(12), null);
        s.Primary_Asset__c = aPB.id;
        update s;
        
        s = [select id, primary_asset__c, primary_asset__r.product2id, primary_asset__r.product2.productcode , sbqq__productid__c, 
             sbqq__product__r.productcode, primary_asset__r.sbqq__requiredbyasset__r.name
             from sbqq__subscription__c
             where id = :s.id];
        system.debug('*** LDW HERE ' + s.primary_asset__c + ' ' + s.primary_asset__r.product2id + ' ' + s.primary_asset__r.product2.productcode + ' ' + s.sbqq__product__r.productcode);
        
        for (sbqq__productoption__c po : [select id, sbqq__configuredsku__r.productcode, sbqq__optionalsku__r.productcode, is_renewal_feature__c, sbqq__feature__r.name 
                                          from sbqq__productoption__c
                                          where sbqq__configuredsku__c = :s.primary_asset__r.product2id
                                          and sbqq__optionalsku__c = :s.sbqq__productid__c
                                          and is_renewal_feature__c = true limit 1])
        {                                            
            system.debug('*** LDW HERE ' + po.sbqq__configuredsku__r.productcode + ' ' + po.sbqq__optionalsku__r.productcode + ' ' + po.is_renewal_feature__c + ' ' + po.sbqq__feature__r.name); 
        }
        
        id ksId = contractdatafix.ClonePSSubscriptionToMakeKS_PBAsset(s.id);
        contractdatafix.FixPSSubscriptionsUnderKS_PBAsset(ksId, true);
        contractdatafix.FixAssets_PKandChildren(s.primary_asset__r.sbqq__requiredbyasset__r.name, true);
        Test.stopTest();
        
    }
    
    public static testmethod void test_clonePStoMakeKS_PKAsset(){
        
        Test.startTest();
        
        Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
        Product2 pPS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PS' LIMIT 1];
        Product2 pPB = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PB' LIMIT 1];
        Product2 pPK = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PK' LIMIT 1];
        Product2 pKS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-KS' LIMIT 1];
        
        system.debug('*** LDW HERE ' + pPS.productcode);
        system.debug('*** LDW HERE ' + pPB.productcode);
        system.debug('*** LDW HERE ' + pPK.productcode);
        system.debug('*** LDW HERE ' + pKS.productcode);
        
        PriceBook2 pb = createPricebook('SB','USD');
        Contract contract = createContract(null,acc.Id,null,'Draft',12,System.today(),
                                           System.today().addMonths(12),null,pb.Id);
        
        asset aPB = createAsset(acc.id, pPB.id, 'pb100');
        asset aPK = createAsset(acc.id, pPK.id, 'pk100');
        aPB.SBQQ__RequiredByAsset__c = aPK.id;
        update aPB;
        
        sbqq__subscription__c s = createSubscription(acc.id, null, 500, pPS.id, contract.id, system.today(), system.today().addmonths(12), null);
        s.Primary_Asset__c = aPk.id;
        update s;
        
        s = [select id, primary_asset__c, primary_asset__r.product2id, primary_asset__r.product2.productcode , sbqq__productid__c, sbqq__product__r.productcode
             from sbqq__subscription__c
             where id = :s.id];
        system.debug('*** LDW HERE ' + s.primary_asset__c + ' ' + s.primary_asset__r.product2id + ' ' + s.primary_asset__r.product2.productcode + ' ' + s.sbqq__product__r.productcode);
        
        for (sbqq__productoption__c po : [select id, sbqq__configuredsku__r.productcode, sbqq__optionalsku__r.productcode, is_renewal_feature__c, sbqq__feature__r.name 
                                          from sbqq__productoption__c
                                          where sbqq__configuredsku__c = :s.primary_asset__r.product2id
                                          and sbqq__optionalsku__c = :s.sbqq__productid__c
                                          and is_renewal_feature__c = true limit 1])
        {                                            
            system.debug('*** LDW HERE ' + po.sbqq__configuredsku__r.productcode + ' ' + po.sbqq__optionalsku__r.productcode + ' ' + po.is_renewal_feature__c + ' ' + po.sbqq__feature__r.name); 
        }
        
        id ksId = contractdatafix.ClonePSSubscriptionToMakeKS_PKAsset(s.id);
        contractdatafix.FixPSSubscriptionsUnderKS_PKAsset(ksId, true);
        contractdatafix.fixParentProduct_PackComponents(ksId);
        
        try {
            contractDataFix.HowManyChildAssets(ksId, true);
        }
        catch (Exception ex)
        {
            
        }
        
        Test.stopTest();
        
    }
    
    public static testmethod void test_standaloneSubs(){
        
        Test.startTest();
        
        Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
        Product2 pPS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PS' LIMIT 1];
        Product2 pPB = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PB' LIMIT 1];
        Product2 pPK = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PK' LIMIT 1];
        Product2 pKS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-KS' LIMIT 1];
        
        system.debug('*** LDW HERE ' + pPS.productcode);
        system.debug('*** LDW HERE ' + pPB.productcode);
        system.debug('*** LDW HERE ' + pPK.productcode);
        system.debug('*** LDW HERE ' + pKS.productcode);
        
        PriceBook2 pb = createPricebook('SB','USD');
        Contract contract = createContract(null,acc.Id,null,'Draft',12,System.today(),
                                           System.today().addMonths(12),null,pb.Id);
        
        asset aPB = createAsset(acc.id, pPB.id, 'pb100');
        
        sbqq__subscription__c s = createSubscription(acc.id, null, 500, pPS.id, contract.id, system.today(), system.today().addmonths(12), null);
        s.Primary_Asset__c = aPb.id;
        update s;
        
        s = [select id, primary_asset__c, primary_asset__r.product2id, primary_asset__r.product2.productcode , sbqq__productid__c, sbqq__product__r.productcode
             from sbqq__subscription__c
             where id = :s.id];
        system.debug('*** LDW HERE ' + s.primary_asset__c + ' ' + s.primary_asset__r.product2id + ' ' + s.primary_asset__r.product2.productcode + ' ' + s.sbqq__product__r.productcode);
        
        for (sbqq__productoption__c po : [select id, sbqq__configuredsku__r.productcode, sbqq__optionalsku__r.productcode, is_renewal_feature__c, sbqq__feature__r.name 
                                          from sbqq__productoption__c
                                          where sbqq__configuredsku__c = :s.primary_asset__r.product2id
                                          and sbqq__optionalsku__c = :s.sbqq__productid__c
                                          and is_renewal_feature__c = true limit 1])
        {                                            
            system.debug('*** LDW HERE ' + po.sbqq__configuredsku__r.productcode + ' ' + po.sbqq__optionalsku__r.productcode + ' ' + po.is_renewal_feature__c + ' ' + po.sbqq__feature__r.name); 
        }
        
        contractdatafix.FixStandaloneSubscriptions(contract.Id, true);
        contractdatafix.FixAssets_Standalone(contract.id);
        contractdatafix.fixParentProduct_Standalone(contract.id);
        
        Test.stopTest();
        
    }
    
    public static testmethod void test_getAsset(){
        
        Test.startTest();
        
        Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
        Product2 pPS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PS' LIMIT 1];
        Product2 pPB = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PB' LIMIT 1];
        Product2 pPK = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PK' LIMIT 1];
        Product2 pKS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-KS' LIMIT 1];
        
        system.debug('*** LDW HERE ' + pPS.productcode);
        system.debug('*** LDW HERE ' + pPB.productcode);
        system.debug('*** LDW HERE ' + pPK.productcode);
        system.debug('*** LDW HERE ' + pKS.productcode);
        
        PriceBook2 pb = createPricebook('SB','USD');
        Contract contract = createContract(null,acc.Id,null,'Draft',12,System.today(),
                                           System.today().addMonths(12),null,pb.Id);
        
        asset aPB = createAsset(acc.id, pPB.id, 'pb100');
        
        sbqq__subscription__c s = createSubscription(acc.id, null, 500, pPS.id, contract.id, system.today(), system.today().addmonths(12), null);
        s.Primary_Asset__c = aPb.id;
        update s;
        
        s = [select id, primary_asset__c, primary_asset__r.product2id, primary_asset__r.product2.productcode , sbqq__productid__c, sbqq__product__r.productcode
             from sbqq__subscription__c
             where id = :s.id];
        system.debug('*** LDW HERE ' + s.primary_asset__c + ' ' + s.primary_asset__r.product2id + ' ' + s.primary_asset__r.product2.productcode + ' ' + s.sbqq__product__r.productcode);
        
        for (sbqq__productoption__c po : [select id, sbqq__configuredsku__r.productcode, sbqq__optionalsku__r.productcode, is_renewal_feature__c, sbqq__feature__r.name 
                                          from sbqq__productoption__c
                                          where sbqq__configuredsku__c = :s.primary_asset__r.product2id
                                          and sbqq__optionalsku__c = :s.sbqq__productid__c
                                          and is_renewal_feature__c = true limit 1])
        {                                            
            system.debug('*** LDW HERE ' + po.sbqq__configuredsku__r.productcode + ' ' + po.sbqq__optionalsku__r.productcode + ' ' + po.is_renewal_feature__c + ' ' + po.sbqq__feature__r.name); 
        }
        
        contractdatafix.updatePrimaryAssetFromQuoteLine(contract.id, true);
        
        Test.stopTest();
        
    }
    
    public static testmethod void test_convertAsset(){
        
        Test.startTest();
        
        Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
        Product2 pPS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PS' LIMIT 1];
        Product2 pPB = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PB' LIMIT 1];
        Product2 pPK = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PK' LIMIT 1];
        Product2 pKS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-KS' LIMIT 1];
        
        system.debug('*** LDW HERE ' + pPS.productcode);
        system.debug('*** LDW HERE ' + pPB.productcode);
        system.debug('*** LDW HERE ' + pPK.productcode);
        system.debug('*** LDW HERE ' + pKS.productcode);
        
        PriceBook2 pb = createPricebook('SB','USD');
        Contract contract = createContract(null,acc.Id,null,'Draft',12,System.today(),
                                           System.today().addMonths(12),null,pb.Id);
        
        asset aPB = createAsset(acc.id, pPB.id, 'pb100');
        asset aPK = createAsset(acc.id, pPK.id, 'pk100');
        aPB.SBQQ__RequiredByAsset__c = aPK.id;
        update aPB;
        
        sbqq__subscription__c s = createSubscription(acc.id, null, 500, pKS.id, contract.id, system.today(), system.today().addmonths(12), null);
        s.Primary_Asset__c = aPK.id;
        update s;
        
        s = [select id, primary_asset__c, primary_asset__r.product2id, primary_asset__r.product2.productcode , sbqq__productid__c, sbqq__product__r.productcode
             from sbqq__subscription__c
             where id = :s.id];
        system.debug('*** LDW HERE ' + s.primary_asset__c + ' ' + s.primary_asset__r.product2id + ' ' + s.primary_asset__r.product2.productcode + ' ' + s.sbqq__product__r.productcode);
        
        for (sbqq__productoption__c po : [select id, sbqq__configuredsku__r.productcode, sbqq__optionalsku__r.productcode, is_renewal_feature__c, sbqq__feature__r.name 
                                          from sbqq__productoption__c
                                          where sbqq__configuredsku__c = :s.primary_asset__r.product2id
                                          and sbqq__optionalsku__c = :s.sbqq__productid__c
                                          and is_renewal_feature__c = true limit 1])
        {                                            
            system.debug('*** LDW HERE ' + po.sbqq__configuredsku__r.productcode + ' ' + po.sbqq__optionalsku__r.productcode + ' ' + po.is_renewal_feature__c + ' ' + po.sbqq__feature__r.name); 
        }
        
        contractdatafix.convertChildPKAssetToPBAsset(s.id);
        contractdatafix.findAndCloneMissingChildSubs_PART1(s.id, true);
        contractdatafix.findAndCloneMissingChildSubs_PART2(s.id);
        Test.stopTest();
        
    }
    
    public static testmethod void test_breakAsset(){
        
        Test.startTest();
        
        Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
        Product2 pPS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PS' LIMIT 1];
        Product2 pPB = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PB' LIMIT 1];
        Product2 pPK = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PK' LIMIT 1];
        Product2 pKS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-KS' LIMIT 1];
        
        system.debug('*** LDW HERE ' + pPS.productcode);
        system.debug('*** LDW HERE ' + pPB.productcode);
        system.debug('*** LDW HERE ' + pPK.productcode);
        system.debug('*** LDW HERE ' + pKS.productcode);
        
        PriceBook2 pb = createPricebook('SB','USD');
        Contract contract = createContract(null,acc.Id,null,'Draft',12,System.today(),
                                           System.today().addMonths(12),null,pb.Id);
        
        asset aPB = createAsset(acc.id, pPB.id, 'pb100');
        asset aPK = createAsset(acc.id, pPK.id, 'pk100');
        aPB.SBQQ__RequiredByAsset__c = aPK.id;
        update aPB;
        
        sbqq__subscription__c s = createSubscription(acc.id, null, 500, pKS.id, contract.id, system.today(), system.today().addmonths(12), null);
        s.Primary_Asset__c = aPK.id;
        update s;
        
        s = [select id, primary_asset__c, primary_asset__r.product2id, primary_asset__r.product2.productcode , sbqq__productid__c, sbqq__product__r.productcode
             from sbqq__subscription__c
             where id = :s.id];
        system.debug('*** LDW HERE ' + s.primary_asset__c + ' ' + s.primary_asset__r.product2id + ' ' + s.primary_asset__r.product2.productcode + ' ' + s.sbqq__product__r.productcode);
        
        for (sbqq__productoption__c po : [select id, sbqq__configuredsku__r.productcode, sbqq__optionalsku__r.productcode, is_renewal_feature__c, sbqq__feature__r.name 
                                          from sbqq__productoption__c
                                          where sbqq__configuredsku__c = :s.primary_asset__r.product2id
                                          and sbqq__optionalsku__c = :s.sbqq__productid__c
                                          and is_renewal_feature__c = true limit 1])
        {                                            
            system.debug('*** LDW HERE ' + po.sbqq__configuredsku__r.productcode + ' ' + po.sbqq__optionalsku__r.productcode + ' ' + po.is_renewal_feature__c + ' ' + po.sbqq__feature__r.name); 
        }
        
        contractdatafix.disconnectAssetsFromPack(new list<string>{aPB.name} , 'ldw', '12345');
        
        Test.stopTest();
        
    }
    
    public static testmethod void test_missingSub(){
        
        Test.startTest();
        
        Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
        Product2 pPS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PS' LIMIT 1];
        Product2 pPB = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PB' LIMIT 1];
        Product2 pPK = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PK' LIMIT 1];
        Product2 pKS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-KS' LIMIT 1];
        
        system.debug('*** LDW HERE ' + pPS.productcode);
        system.debug('*** LDW HERE ' + pPB.productcode);
        system.debug('*** LDW HERE ' + pPK.productcode);
        system.debug('*** LDW HERE ' + pKS.productcode);
        
        PriceBook2 pb = createPricebook('SB','USD');
        Contract contract = createContract(null,acc.Id,null,'Draft',12,System.today(),
                                           System.today().addMonths(12),null,pb.Id);
        
        asset aPB = createAsset(acc.id, pPB.id, 'pb100');
        asset aPK = createAsset(acc.id, pPK.id, 'pk100');
        aPB.SBQQ__RequiredByAsset__c = aPK.id;
        update aPB;
        
        sbqq__subscription__c s = createSubscription(acc.id, null, 500, pKS.id, contract.id, system.today(), system.today().addmonths(12), null);
        s.Primary_Asset__c = aPK.id;
        update s;
        
        s = [select id, primary_asset__c, primary_asset__r.product2id, primary_asset__r.product2.productcode , sbqq__productid__c, sbqq__product__r.productcode
             from sbqq__subscription__c
             where id = :s.id];
        system.debug('*** LDW HERE ' + s.primary_asset__c + ' ' + s.primary_asset__r.product2id + ' ' + s.primary_asset__r.product2.productcode + ' ' + s.sbqq__product__r.productcode);
        
        for (sbqq__productoption__c po : [select id, sbqq__configuredsku__r.productcode, sbqq__optionalsku__r.productcode, is_renewal_feature__c, sbqq__feature__r.name 
                                          from sbqq__productoption__c
                                          where sbqq__configuredsku__c = :s.primary_asset__r.product2id
                                          and sbqq__optionalsku__c = :s.sbqq__productid__c
                                          and is_renewal_feature__c = true limit 1])
        {                                            
            system.debug('*** LDW HERE ' + po.sbqq__configuredsku__r.productcode + ' ' + po.sbqq__optionalsku__r.productcode + ' ' + po.is_renewal_feature__c + ' ' + po.sbqq__feature__r.name); 
        }
        
        contractdatafix.clonePriorYearSubscriptions_PART1(contract.id, new list<string>{ aPB.name, aPK.name});
        contractdatafix.clonePriorYearSubscriptions_PART2(contract.id, new list<string>{ aPB.name, aPK.name});
        Test.stopTest();
        
    }    
    
    public static testmethod void test_fixProducts(){
        
        Test.startTest();
        
        Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
        Product2 pPS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PS' LIMIT 1];
        Product2 pPB = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PB' LIMIT 1];
        Product2 pPK = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PK' LIMIT 1];
        Product2 pKS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-KS' LIMIT 1];
        
        system.debug('*** LDW HERE ' + pPS.productcode);
        system.debug('*** LDW HERE ' + pPB.productcode);
        system.debug('*** LDW HERE ' + pPK.productcode);
        system.debug('*** LDW HERE ' + pKS.productcode);
        
        PriceBook2 pb = createPricebook('SB','USD');
        Opportunity o = [select id from opportunity where accountid = :acc.id];
        contact con = [select id from contact where accountid = :acc.id];
        sbqq__quote__c q = createquote(acc.id, o.id, con.id);
        sbqq__quoteline__c ql = createQuoteLine(q.id, pPS.id);
        order ord = createorder(q.id, acc.id);
        Contract contract = createContract(null,acc.Id,q.id,'Draft',12,System.today(),
                                           System.today().addMonths(12),ord.id,pb.Id);
        
        asset aPB = createAsset(acc.id, pPB.id, 'pb100');
        asset aPK = createAsset(acc.id, pPK.id, 'pk100');
        aPB.SBQQ__RequiredByAsset__c = aPK.id;
        update aPB;
        
        sbqq__subscription__c s = createSubscription(acc.id, null, 500, pKS.id, contract.id, system.today(), system.today().addmonths(12), null);
        s.Primary_Asset__c = aPK.id;
        update s;
        
        s = [select id, primary_asset__c, primary_asset__r.product2id, primary_asset__r.product2.productcode , sbqq__productid__c, sbqq__product__r.productcode
             from sbqq__subscription__c
             where id = :s.id];
        system.debug('*** LDW HERE ' + s.primary_asset__c + ' ' + s.primary_asset__r.product2id + ' ' + s.primary_asset__r.product2.productcode + ' ' + s.sbqq__product__r.productcode);
        
        for (sbqq__productoption__c po : [select id, sbqq__configuredsku__r.productcode, sbqq__optionalsku__r.productcode, is_renewal_feature__c, sbqq__feature__r.name 
                                          from sbqq__productoption__c
                                          where sbqq__configuredsku__c = :s.primary_asset__r.product2id
                                          and sbqq__optionalsku__c = :s.sbqq__productid__c
                                          and is_renewal_feature__c = true limit 1])
        {                                            
            system.debug('*** LDW HERE ' + po.sbqq__configuredsku__r.productcode + ' ' + po.sbqq__optionalsku__r.productcode + ' ' + po.is_renewal_feature__c + ' ' + po.sbqq__feature__r.name); 
        }
        
        contractdatafix.fixProductAttributes(contract.id, contract.SBQQ__Quote__c, contract.SBQQ__Order__c);
        
        Test.stopTest();
        
    }    
    
    private static testmethod void test_vfPage_PackHeaderAndComponent() {
        Test.startTest();
        
        Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
        Product2 pPS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PS' LIMIT 1];
        Product2 pPB = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PB' LIMIT 1];
        Product2 pPK = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PK' LIMIT 1];
        Product2 pKS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-KS' LIMIT 1];
        
        system.debug('*** LDW HERE ' + pPS.productcode);
        system.debug('*** LDW HERE ' + pPB.productcode);
        system.debug('*** LDW HERE ' + pPK.productcode);
        system.debug('*** LDW HERE ' + pKS.productcode);
        
        PriceBook2 pb = createPricebook('SB','USD');
        Opportunity o = [select id from opportunity where accountid = :acc.id];
        contact con = [select id from contact where accountid = :acc.id];
        sbqq__quote__c q = createquote(acc.id, o.id, con.id);
        sbqq__quoteline__c ql = createQuoteLine(q.id, pPS.id);
        order ord = createorder(q.id, acc.id);
        Contract contract = createContract(null,acc.Id,q.id,'Draft',12,System.today(),
                                           System.today().addMonths(12),ord.id,pb.Id);

        //Pack Header and Component        
        asset aPB = createAsset(acc.id, pPB.id, 'pb100');
        asset aPK = createAsset(acc.id, pPK.id, 'pk100');
        aPB.SBQQ__RequiredByAsset__c = aPK.id;
        update aPB;
        
        sbqq__subscription__c s = createSubscription(acc.id, null, 500, pKS.id, contract.id, system.today(), system.today().addmonths(12), null);
        s.Primary_Asset__c = aPK.id;
        update s;
        s = createSubscription(acc.id, null, 500, pPS.id, contract.id, system.today(), system.today().addmonths(2), null);
        s.Primary_Asset__c = aPB.id;
        update s;
        
        PageReference testPage = Page.ContractDataFixes_VF; 
        Test.setCurrentPage(testPage);
        testPage.getParameters().put('Id', String.valueOf(contract.Id));
        
        ApexPages.StandardController sc = new  ApexPages.StandardController(contract);     
        ContractDataFix ext = new ContractDataFix(sc);    
        list<contractdatafix.asection> test = ext.sectionValues;
        boolean b = ext.showNoSubscriptionsMsg;
        
        ext.linkAction = 'FixComponentAsset';
        ext.linkKey = aPK.id;
        ext.linkSection = ContractDataFix.pack;
        ext.myLinkClick();        
    }

    private static testmethod void test_vfPage_PackComponent() {
        Test.startTest();
        
        Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
        Product2 pPS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PS' LIMIT 1];
        Product2 pPB = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PB' LIMIT 1];
        Product2 pPK = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PK' LIMIT 1];
        Product2 pKS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-KS' LIMIT 1];
        
        system.debug('*** LDW HERE ' + pPS.productcode);
        system.debug('*** LDW HERE ' + pPB.productcode);
        system.debug('*** LDW HERE ' + pPK.productcode);
        system.debug('*** LDW HERE ' + pKS.productcode);
        
        PriceBook2 pb = createPricebook('SB','USD');
        Opportunity o = [select id from opportunity where accountid = :acc.id];
        contact con = [select id from contact where accountid = :acc.id];
        sbqq__quote__c q = createquote(acc.id, o.id, con.id);
        sbqq__quoteline__c ql = createQuoteLine(q.id, pPS.id);
        order ord = createorder(q.id, acc.id);
        Contract contract = createContract(null,acc.Id,q.id,'Draft',12,System.today(),
                                           System.today().addMonths(12),ord.id,pb.Id);

        //Pack Header and Component        
        asset aPB = createAsset(acc.id, pPB.id, 'pb100');
        asset aPK = createAsset(acc.id, pPK.id, 'pk100');
        aPB.SBQQ__RequiredByAsset__c = aPK.id;
        update aPB;
        
        sbqq__subscription__c s = createSubscription(acc.id, null, 500, pPS.id, contract.id, system.today(), system.today().addmonths(12), null);
        s.Primary_Asset__c = aPB.id;
        s.SBQQ__RequiredByProduct__c = pPK.id;
        update s;
        
        PageReference testPage = Page.ContractDataFixes_VF; 
        Test.setCurrentPage(testPage);
        testPage.getParameters().put('Id', String.valueOf(contract.Id));
        
        ApexPages.StandardController sc = new  ApexPages.StandardController(contract);     
        ContractDataFix ext = new ContractDataFix(sc);    
        
        s = [select id, primary_asset__r.sbqq__requiredbyasset__c from sbqq__subscription__c where id = :s.id];
        
        ext.linkAction = 'MissingKSSub';
        ext.linkKey = s.primary_asset__r.sbqq__requiredbyasset__c;
        ext.linkSection = ContractDataFix.component;
        ext.myLinkClick();        
    }

    private static testmethod void test_vfPage_Standalone() {
        Test.startTest();
        
        Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
        Product2 pPS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PS' LIMIT 1];
        Product2 pPB = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PB' LIMIT 1];
        Product2 pPK = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PK' LIMIT 1];
        Product2 pKS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-KS' LIMIT 1];
        
        system.debug('*** LDW HERE ' + pPS.productcode);
        system.debug('*** LDW HERE ' + pPB.productcode);
        system.debug('*** LDW HERE ' + pPK.productcode);
        system.debug('*** LDW HERE ' + pKS.productcode);
        
        PriceBook2 pb = createPricebook('SB','USD');
        Opportunity o = [select id from opportunity where accountid = :acc.id];
        contact con = [select id from contact where accountid = :acc.id];
        sbqq__quote__c q = createquote(acc.id, o.id, con.id);
        sbqq__quoteline__c ql = createQuoteLine(q.id, pPS.id);
        order ord = createorder(q.id, acc.id);
        Contract contract = createContract(null,acc.Id,q.id,'Draft',12,System.today(),
                                           System.today().addMonths(12),ord.id,pb.Id);

        //Pack Header and Component        
        asset aPB = createAsset(acc.id, pPB.id, 'pb100');
        
        sbqq__subscription__c s = createSubscription(acc.id, null, 500, pPS.id, contract.id, system.today(), system.today().addmonths(12), null);
        s.Primary_Asset__c = aPB.id;
        s.SBQQ__OptionLevel__c = 1;
        s.SBQQ__OptionType__c = 'Related Product';
        s.SBQQ__RequiredByProduct__c = pPB.id;
        update s;
        
        PageReference testPage = Page.ContractDataFixes_VF; 
        Test.setCurrentPage(testPage);
        testPage.getParameters().put('Id', String.valueOf(contract.Id));
        
        ApexPages.StandardController sc = new  ApexPages.StandardController(contract);     
        ContractDataFix ext = new ContractDataFix(sc);    
        
        s = [select id, sbqq__optionlevel__c, sbqq__optiontype__c, sbqq__requiredbyproduct__c from sbqq__subscription__c where id = :s.id];
        s.SBQQ__OptionLevel__c = 2;
        s.SBQQ__OptionType__c = 'Component';
        s.SBQQ__RequiredByProduct__c = pPK.id;
        update s;
        
        sc = new  ApexPages.StandardController(contract);     
        ext = new ContractDataFix(sc);  
        
        ext.linkAction = 'FixStandaloneLines';
        ext.linkKey = contract.id;
        ext.linkSection = ContractDataFix.standalone;
        ext.myLinkClick();
        
        ContractDataFix.mySubscription sub = new ContractDataFix.mySubscription();
    }
    
    private static testmethod void test_vfPage_SAAS() {
        Test.startTest();
        
        Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACCOUNT_NAME LIMIT 1];
        Product2 pPS = [SELECT Id, productcode FROM Product2 WHERE Name = 'TOD-TOD-PS' LIMIT 1];
        pPS.productcode = 'TOD-TOD-SAAS';
        pPS.name = 'TOD-TOD-SAAS';
        update pPS;        
        
        system.debug('*** LDW HERE ' + pPS.productcode);
        
        PriceBook2 pb = createPricebook('SB','USD');
        Opportunity o = [select id from opportunity where accountid = :acc.id];
        contact con = [select id from contact where accountid = :acc.id];
        sbqq__quote__c q = createquote(acc.id, o.id, con.id);
        sbqq__quoteline__c ql = createQuoteLine(q.id, pPS.id);
        order ord = createorder(q.id, acc.id);
        Contract contract = createContract(null,acc.Id,q.id,'Draft',12,System.today(),
                                           System.today().addMonths(12),ord.id,pb.Id);

        //Pack Header and Component        
        asset aPB = createAsset(acc.id, pPS.id, 'pb100');
        
        sbqq__subscription__c s = createSubscription(acc.id, null, 500, pPS.id, contract.id, system.today(), system.today().addmonths(12), null);
        s.Primary_Asset__c = aPB.id;
        s.SBQQ__OptionLevel__c = 1;
        s.SBQQ__OptionType__c = 'Related Product';
        s.SBQQ__RequiredByProduct__c = pPS.id;
        update s;
        
        PageReference testPage = Page.ContractDataFixes_VF; 
        Test.setCurrentPage(testPage);
        testPage.getParameters().put('Id', String.valueOf(contract.Id));
        
        ApexPages.StandardController sc = new  ApexPages.StandardController(contract);     
        ContractDataFix ext = new ContractDataFix(sc);    
        
        ext.linkAction = 'FixSaasSub';
        ext.linkKey = contract.id;
        ext.linkSection = ContractDataFix.saas;
        ext.myLinkClick();
        
    }
 
}