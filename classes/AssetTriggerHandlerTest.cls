@istest
public class AssetTriggerHandlerTest {
    
    @TestSetup
    static void makeData(){
        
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
                new Trigger_Switch__c (Name = 'CPQQuoteTrigger', Trigger_Function__c = true),
                new Trigger_Switch__c (Name = 'QuoteLineTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Asset', Trigger_Function__c = true)
                };
                    insert triggerSwitch;
        
        Pricebook2 pricebook = new Pricebook2(Name = 'Pricebook', isActive = true);
        insert pricebook;
        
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
        ph.assignment_sales_team__c = pg.id;
        insert ph;
        
        blng__BillingRule__c billingRule = new blng__BillingRule__c(
            Name = 'Test Billing Rule',
            blng__InitialBillingTrigger__c = 'Order Product Activation Date',
            blng__PartialPeriodTreatment__c = 'Separate',
            blng__GenerateInvoices__c = 'Yes',
            blng__Active__c = True
        );
        insert billingRule;
        
        blng__TaxRule__c taxRule = new blng__TaxRule__c	(
            Name = 'Test Tax Rule',
            blng__Active__c = True,
            blng__TaxableYesNo__c = 'No'
        );
        insert taxRule;
        
        blng__RevenueRecognitionRule__c revRecRule = new blng__RevenueRecognitionRule__c(
            Name = 'Test RevRec Rule',
            blng__Active__c = True,
            blng__CreateRevenueSchedule__c = 'No'
        );
        insert revRecRule;
        
        Product2 prodA = new Product2(
            name='AAA-BBB-PB',
            ProductCode = 'AAA-BBB-PB',
            family='License',
            SBQQ__SubscriptionType__c = 'Renewable',
            SBQQ__SubscriptionPricing__c = 'Fixed Price', 
            SBQQ__SubscriptionTerm__c = 12,
            Product_Hierarchy__c = ph.Id, 
            blng__TaxRule__c = taxRule.Id,
            blng__RevenueRecognitionRule__c = revRecRule.Id,
            blng__BillingRule__c = billingRule.Id,
            SBQQ__ChargeType__c = 'Recurring',
            SBQQ__BillingType__c = 'Arrears',
            //SBQQ__BillingFrequency__c = 'Monthly',
            Product_Business_Unit__c = 'Identity and Security Management',
            Product_Solution_Area__c = 'One Identity',
            Product_Family__c = 'User Account Management',
            Product_Interest__c = 'Authentication Services',
            Asset_Creation__c = 'One per quote line'
        );
        insert prodA;
        
        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prodA.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = prodA.Id, Isactive=true, UnitPrice=100);       //USD
        insert pe1; 
        
        
        Account acc = new Account(Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
        insert acc;
        
        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acc.Id;
        insert con;
        
        Opportunity opp = new Opportunity(Name = 'Test', StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id, Competitor_Status__c='No Competition');
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        insert opp;
        
        OpportunityContactRole oppContactRole = new OpportunityContactRole(ContactId=con.Id,OpportunityId=opp.Id,Role='Business User',IsPrimary=true);
        insert oppContactRole;
        
        Opportunity oppSelected = [select id, CurrencyIsoCode from Opportunity where id = :opp.Id];
        System.debug('CurrencyIsoCode ' +opp.CurrencyIsoCode);
        
        // 1 way
        SBQQ__Quote__c q = new SBQQ__Quote__c (
            SBQQ__PricebookId__c = pricebook.id,
            SBQQ__PriceBook__c = pricebook.id,
            SBQQ__Primary__c = true,
            SBQQ__Type__c = 'Quote',
            SBQQ__Account__c = acc.Id,
            SBQQ__Opportunity2__c= oppSelected.Id,
            Bill_To_Account__c=acc.id,
            Ship_To_Account__c=acc.id,
            Business_Unit__c = 'One Identity',
            Active__c=true,
            SBQQ__PaymentTerms__c = 'Net 30',
            Payment_Terms__c = 'Net 30',
            CurrencyIsoCode = oppSelected.CurrencyIsoCode,
            Effective_Through_End_Date__c = System.today().addDays(60),
            Q2C_Created__c = true,
            Quote_Source__c = 'Direct',
            Document_Type__c='Standard',
            Status_Siebel__c='draft',
            SBQQ__StartDate__c = Date.today(),
            SBQQ__EndDate__c = System.today().addDays(180),
            SBQQ__PrimaryContact__c = con.id,
            SBQQ__Status__c = 'Draft',
            Bill_To_Contact__c = con.id,
            Ship_To_Contact__c = con.id,
            End_User_Account__c = acc.id,
            End_User_Contact__c = con.id,
            SBQQ__SubscriptionTerm__c = 12,
            Siebel_Row_Id__c = 'VatTest'
        );
        insert q;
        
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = q.id;
        ql.SBQQ__Product__c = prodA.id;
        ql.SBQQ__Quantity__c = 1;
        ql.SBQQ__StartDate__c = Date.today();
        ql.SBQQ__EndDate__c = Date.today().addYears(1).addDays(-1);
        insert ql;
        
        Entitlement e = new Entitlement();        
        e.Quote_Line__c = ql.id;
        e.Quote__c = q.id;
        e.Contract_Action__c = 'Upgrade';
        e.name = 'my test entitlement';
        e.AccountId = acc.id;
        insert e; 
        
        Order order = new Order(
            AccountId = acc.Id,
            Pricebook2Id = pricebook.id,
            Status = 'Open',
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = q.Id,
            blng__BillingDayOfMonth__c = '10'
        );
        
        insert order;
        
        OrderItem oi = new OrderItem(
            UnitPrice         = 10,
            OrderId           = order.id,
            Quantity          = 1,
            Product2Id        = prodA.Id,
            PricebookEntryId = pE1.Id,
            SBQQ__DefaultSubscriptionTerm__c = 1,
            SBQQ__QuoteLine__c = ql.Id,
            SBQQ__ChargeType__c = 'Recurring',
            SBQQ__BillingType__c = 'Arrears',
            SBQQ__BillingFrequency__c = 'Monthly',
            ServiceDate = Date.today(),
            EndDate = Date.today().addYears(1).addDays(-1)
        );
        insert oi;   
        
    }
    
    
    static testMethod void testOrderCreated() {
        
        TaxApi.TEST_ENABLED = true;
        TaxApi.TEST_SUCCESS = true;
        
        List<SBQQ__Quote__c> quotes = [SELECT Id,SBQQ__Ordered__c FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        
        if (quotes.size()==1) {
            SBQQ__Quote__c quote = quotes[0];
            
            Test.startTest();
            
            List<order> order = [select id,Status, name from order where SBQQ__Quote__c = :quote.Id limit 1];
            order ord=order[0];
            ord.Status='10-Completed';
            update ord;
            Test.stopTest();
        }
    }
    
    
    /*static testmethod void test2()
{
SBQQ__Quote__c quote = [SELECT Id, sbqq__account__c FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
sbqq__quoteline__c ql = [select id from sbqq__quoteline__c where sbqq__quote__c = :quote.id limit 1];
Order o = [select id,Status, name from order where SBQQ__Quote__c = :quote.Id limit 1];
OrderItem oi = [select id, product2id, SBQQ__QuoteLine__c from orderitem where orderid = :o.id limit 1];
AssetService.createAssets(o.Id);
Asset a = new Asset();
a.AccountId = quote.sbqq__account__c;
a.Product2Id = oi.Product2Id;
a.Quantity = 2;
a.Price = 300;
a.PurchaseDate = Date.today();
a.Status = 'Purchased';
a.Description = 'Allocated Spaces';
a.Name = 'Membership Inclusive Training';
a.SBQQ__OrderProduct__c = oi.Id;
a.SBQQ__QuoteLine__c = ql.id;
insert a;       

AssetService.UpdateAsset(oi, a.id, 'Forward Maintenance');
}*/
    static testmethod void test2() {
        // Retrieve the Quote, QuoteLine, and Order records
        SBQQ__Quote__c quote = [SELECT Id, sbqq__account__c FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        SBQQ__QuoteLine__c ql = [SELECT Id FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c = :quote.Id LIMIT 1];
        Order o = [SELECT Id, Status, Name, AccountId FROM Order WHERE SBQQ__Quote__c = :quote.Id LIMIT 1];
        
        // Query for OrderItem and include related fields like SBQQ__QuoteLine__r and Order
        OrderItem oi = [SELECT Id, Quantity, SBQQ__QuoteLine__r.Id, SBQQ__QuoteLine__r.SBQQ__Quote__r.End_User_Account__c, 
                        SBQQ__QuoteLine__r.SBQQ__Quote__r.End_User_Contact__c, SBQQ__QuoteLine__r.SBQQ__StartDate__c, 
                        SBQQ__QuoteLine__r.SBQQ__NetPrice__c, Order.AccountId, Product2Id, EndDate FROM OrderItem WHERE OrderId = :o.Id LIMIT 1];
        
        // Create and insert Asset
        AssetService.createAssets(o.Id);
        Asset a = new Asset();
        a.AccountId = quote.sbqq__account__c;
        a.Product2Id = oi.Product2Id;
        a.Quantity = 2;
        a.Price = 300;
        a.PurchaseDate = Date.today();
        a.Status = 'Purchased';
        a.Description = 'Allocated Spaces';
        a.Name = 'Membership Inclusive Training';
        a.SBQQ__OrderProduct__c = oi.Id;
        a.SBQQ__QuoteLine__c = ql.Id;
        insert a;       
        
        // Call the method to update the Asset
        AssetService.UpdateAsset(oi, a.Id, 'Forward Maintenance');
    }
    
    @isTest
    static void test3() {
        // Retrieve the Quote, QuoteLine, and Order records
        SBQQ__Quote__c quote = [SELECT Id, sbqq__account__c FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        SBQQ__QuoteLine__c ql = [SELECT Id, SBQQ__Quote__r.SBQQ__Type__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c = :quote.Id LIMIT 1];
        Order o = [SELECT Id, Status, Name, AccountId FROM Order WHERE SBQQ__Quote__c = :quote.Id LIMIT 1];
        
        // Query for OrderItem and include related fields like SBQQ__QuoteLine__r and Order
        OrderItem oi = [SELECT Id, Quantity, SBQQ__QuoteLine__r.Id, SBQQ__QuoteLine__r.SBQQ__Quote__r.End_User_Account__c, 
                        SBQQ__QuoteLine__r.SBQQ__Quote__r.End_User_Contact__c, SBQQ__QuoteLine__r.SBQQ__StartDate__c, 
                        SBQQ__QuoteLine__r.SBQQ__NetPrice__c, Order.AccountId, Product2Id, EndDate FROM OrderItem WHERE OrderId = :o.Id LIMIT 1];
        Product2 prod = [SELECT id, Asset_Creation__c FROM Product2 WHERE id =:oi.Product2Id];
        prod.Asset_Creation__c = 'One per unit';
        update prod;
        
        // Create and insert Asset
        AssetService.createAssets(o.Id);
        Asset a = new Asset();
        a.AccountId = quote.sbqq__account__c;
        a.Product2Id = prod.id;
        a.Quantity = 2;
        a.Price = 300;
        a.PurchaseDate = Date.today();
        a.Status = 'Purchased';
        a.Description = 'Allocated Spaces';
        a.Name = 'Membership Inclusive Training';
        a.SBQQ__OrderProduct__c = oi.Id;
        a.SBQQ__QuoteLine__c = ql.Id;
        insert a;      
        
        // Modify the quote line to be part of a Renewal or Amendment (required for 'UpdAssets' to be true)
        ql.SBQQ__Quote__r.SBQQ__Type__c = 'Renewal';  // This triggers 'UpdAssets' to be true
        update ql;
        
        Test.startTest();
        AssetService.createAssets(o.Id);
        Test.stopTest();
        
    }
    
    
}