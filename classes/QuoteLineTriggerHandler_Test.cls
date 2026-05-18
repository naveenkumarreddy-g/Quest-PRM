/**
 * Test class for QuoteLineTriggerHandler apex class
 */
@isTest(seealldata=false)
public class QuoteLineTriggerHandler_Test {
    
    ////.....*..!!..
    public static id phDP = null;
    public static id phOI = null;
    public static id phIM = null;
    public static id phPM = null;
    public static id pgId = null;
    public static id piId = null;
    
    @testsetup
    private static void setup()
    {
        executionflowutility.donotfirequotetrigger = true;

        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TaskBeforeSwitch', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TaskAfterSwitch', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Activity_Territory_Assignment', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('LeadTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpptyPartner', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', false));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', true));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', false));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', true));		// Skip contact role validation
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CPQQuoteTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', false));	//manually call sales credits
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TransferSRCResponseTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingLocationTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingProductTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contract', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Account_Territory_Assignment', false));
        upsert switches;

        Country__c c1 = new Country__c(Name='United States',Active__c=true, Global_Geographic_Region__c = 'NAM');
        insert c1;
        
        State__c s1 = new state__c(name = 'Texas', country__c = c1.id);
        insert s1;
        
        Account a =new Account(Name='TestAccount',BillingCity='Plano',Phone='235-345-4564',BillingPostalCode='75043',Siebel_Row_Id__c='1-AX4BC4',billingCountry='United States', BillingState = 'Texas', BillingSTreet = '123 main');
        insert a;
         
        Contact con = new Contact(FirstName='test', LastName='test', AccountId = a.Id);
        insert con;  

        Opportunity opp=new Opportunity(Name='TestOpp',StageName='01 - Prospecting',CloseDate=System.today(),ForecastCategoryName='Pipeline',AccountId=a.id, currencyIsoCode = 'GBP');
        insert opp;
        
        Pricebook2 pb = new Pricebook2(Name='Custom Pricebook', isActive=true, currencyIsoCode = 'USD');
        insert pb;

        Pricebook2 pbGBP = new Pricebook2(Name='Custom Pricebook', isActive=true, currencyIsoCode = 'GBP');
        insert pbGBP;

        Product_Group__c pg = new Product_Group__c(name = 'SomeGroup', isactive__c = true);
        insert pg;
        pgId = pg.id;
        
        Product_Interest__c pi = TestGenerateData.createProductInterest('ALL', pg.id);   
        piId = pi.id;
        
        List<Product_Hierarchy__c> phList = new List<Product_Hierarchy__c>();
        phList.add(TestGenerateData_Q2C.createProductHierarchy(0, 0, 0, 0, 'DPHierarchy', 'DPSegment', 'DPGroup', pg.id));
        phList.add(TestGenerateData_Q2C.createProductHierarchy(1, 0, 0, 0, 'OIHierarchy', 'OISegment', 'OIGroup', pg.id));
        phList.add(TestGenerateData_Q2C.createProductHierarchy(2, 0, 0, 0, 'IMHierarchy', 'IMSegment', 'IMGroup', pg.id));
        phList.add(TestGenerateData_Q2C.createProductHierarchy(3, 0, 0, 0, 'PMHierarchy', 'PMSegment', 'P<Group', pg.id));
        insert phList;
        for (Product_Hierarchy__c ph : phList)
        {
            system.debug('*** ldw product hierarchy ' + ph);
            
            if (ph.business_unit__c.startswith('Data Protection')) phDP = ph.id;
        	else if (ph.business_unit__c.startswith('Identity')) phOI = ph.id;
        	else if (ph.business_unit__c.startswith('Information')) phIM = ph.id;
        	else if (ph.business_unit__c.startswith('Platform')) phPM = ph.id;      
        }
        
        Product2 product = new Product2(name='AAA-BBB-PB',family='License', SBQQ__SubscriptionTerm__c = 12);
        product.product_hierarchy__c = phpm;
        insert product;
        
        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = product.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = product.Id, Isactive=true, UnitPrice=100);		//USD
        insert pe1;        
        PricebookEntry pE2 = new PricebookEntry(PriceBook2id = pbGBP.id, Product2Id = product.Id, Isactive=true, UnitPrice=500);	//GBP
        insert pe2;        
        
        
        //GK
        
        Product2 product3 = new Product2(name='GK1-AAA-BBB-PB',family='License', SBQQ__SubscriptionTerm__c = 12);
        insert product3;
        
        PricebookEntry pe3 = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = product3.Id, Isactive=true, UnitPrice=100);
        insert pe3;
        PricebookEntry pE13 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = product3.Id, Isactive=true, UnitPrice=100);		//USD
        insert pe13;    

        Product2 product4 = new Product2(name='GK2-AAA-BBB-PB',family='License', SBQQ__SubscriptionTerm__c = 12);
        insert product4;
        
        PricebookEntry pe4 = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = product4.Id, Isactive=true, UnitPrice=100);
        insert pe4;
        PricebookEntry pE14 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = product4.Id, Isactive=true, UnitPrice=100);		//USD
        insert pe14;  
        
        SBQQ__ProductOption__c popt1 = new 	SBQQ__ProductOption__c(SBQQ__Number__c=100,SBQQ__ConfiguredSKU__c=product.Id,SBQQ__OptionalSKU__c=product3.Id,SBQQ__Type__c='Component',SBQQ__Selected__c=true);
        SBQQ__ProductOption__c popt2 = new 	SBQQ__ProductOption__c(SBQQ__Number__c=200,SBQQ__ConfiguredSKU__c=product.Id,SBQQ__OptionalSKU__c=product4.Id,SBQQ__Type__c='Component',SBQQ__Selected__c=true);
        insert popt1;
        insert popt2;
        //GK
        
        SBQQ__Quote__c q = new SBQQ__Quote__c (
            SBQQ__PricebookId__c = pb.id,
            Quote_Name__c = 'TestQuote123Test',
            Siebel_Row_Id__c='3000-Test',
            Quote_Number__c = 'TestQuote123Test',
            Revision__c= 1, 
            SBQQ__Primary__c = true,
            SBQQ__Opportunity2__c= opp.Id,
            Bill_To_Account__c=a.id,
            Ship_To_Account__c=a.id,
            Active__c=true,
            Status_Siebel__c='draft',
            ApprovalStatus__c='Approved',
            Estimated_Tax__c=null,
            Oracle_VAT_Status__c='',
            Ship_To_Tax_Area_Id__c='',
            Bill_To_Oracle_Customer__c='',
            VAT_Registration_Number__c='',
            Doc_Cloud_Upload_Status__c=false,
            SBQQ__StartDate__c=Date.today(),
            SBQQ__PrimaryContact__c = con.id,
            SBQQ__Status__c = 'Draft',
            Bill_To_Contact__c = con.id,
            Ship_To_Contact__c = con.id,
            End_User_Account__c = a.id,
            End_User_Contact__c = con.id,
            business_unit__c = 'Quest'
        );
        insert q;
        
    }
    
    @isTest static void test_insertQuoteLine()
    {
        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = '3000-Test' LIMIT 1];
        System.assertEquals(1, quotes.size(), 'Quote could not be found for test "testAssignMaintainenceDates"');

        List<Product2> products = [SELECT Id FROM Product2 WHERE Name = 'AAA-BBB-PB' LIMIT 1];
        System.assertEquals(1, products.size(), 'Product AAA-BBB-PB could not be found for test "testAssignMaintainenceDates"');

        SBQQ__Quote__c q = quotes[0];
        Product2 p = products[0];

        Test.startTest();

        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = q.Id;
        ql.SBQQ__Product__c = p.id;
        ql.SBQQ__Quantity__c = 1;
        ql.ACV_Sales_Type__c = 'Upsell';
		insert ql;
        
		QuoteLineQueueHelper.platformEventProcessing = true;
		QuoteLineQueueHelper.platformEventErrorMap = new map<id, string>();  
        
        QuoteLineTriggerHandler.createProductSalesCredits(new Map<Id, SBQQ__QuoteLine__c>{ql.id => ql});
        
		Test.stopTest();        
        
        List<product_sales_credit__c> check = [select id, acv_type__c from product_sales_Credit__c where quote__c = :q.id];
        system.assert(check.size() == 1, 'Should have 1 default sales credit');
        system.assert(check[0].acv_type__c == 'Upsell', 'Should be upsell');
    }
    
    @isTest static void test_updateQuoteLine()
    {
        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = '3000-Test' LIMIT 1];
        System.assertEquals(1, quotes.size(), 'Quote could not be found for test "testAssignMaintainenceDates"');

        List<Product2> products = [SELECT Id FROM Product2 WHERE Name = 'AAA-BBB-PB' LIMIT 1];
        System.assertEquals(1, products.size(), 'Product AAA-BBB-PB could not be found for test "testAssignMaintainenceDates"');

        SBQQ__Quote__c q = quotes[0];
        Product2 p = products[0];

        Test.startTest();

        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = q.Id;
        ql.SBQQ__Product__c = p.id;
        ql.SBQQ__Quantity__c = 1;
        ql.acv_sales_type__c = 'New';
		insert ql;

        QuoteLineQueueHelper.platformEventProcessing = true;
		QuoteLineQueueHelper.platformEventErrorMap = new map<id, string>();  
        
        QuoteLineTriggerHandler.createProductSalesCredits(new Map<Id, SBQQ__QuoteLine__c>{ql.id => ql});

        List<product_sales_credit__c> check = [select id, acv_type__c from product_sales_Credit__c where quote__c = :q.id];
        system.assert(check.size() == 1, 'Should have 1 default sales credit');
        system.assert(check[0].acv_type__c == 'New', 'Should be new');
        
        ql.SBQQ__Quantity__c = 2;
        ql.acv_sales_type__c = 'Upsell';
        update ql;

        QuoteLineTriggerHandler.createProductSalesCredits(new Map<Id, SBQQ__QuoteLine__c>{ql.id => ql});

        check = [select id, acv_type__c from product_sales_Credit__c where quote__c = :q.id];
        system.assert(check.size() == 1, 'Should have 1 default sales credit');
        system.assert(check[0].acv_type__c == 'Upsell', 'Should be upsell');       
        
		Test.stopTest();        
    }
    
    @isTest static void test_updateQuoteLine2()
    {
        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = '3000-Test' LIMIT 1];
        System.assertEquals(1, quotes.size(), 'Quote could not be found for test "testAssignMaintainenceDates"');

        List<Product2> products = [SELECT Id FROM Product2 WHERE Name = 'AAA-BBB-PB' LIMIT 1];
        System.assertEquals(1, products.size(), 'Product AAA-BBB-PB could not be found for test "testAssignMaintainenceDates"');

        SBQQ__Quote__c q = quotes[0];
        Product2 p = products[0];

        Test.startTest();

        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = q.Id;
        ql.SBQQ__Product__c = p.id;
        ql.SBQQ__Quantity__c = 1;
        ql.acv_sales_type__c = 'New';
		insert ql;

        QuoteLineTriggerHandler.createProductSalesCredits(new Map<Id, SBQQ__QuoteLine__c>{ql.id => ql});

        List<product_sales_credit__c> check = [select id, acv_type__c from product_sales_Credit__c where quote__c = :q.id];
        system.assert(check.size() == 1, 'Should have 1 default sales credit');
        system.assert(check[0].acv_type__c == 'New', 'Should be new');
        
        ql.SBQQ__Quantity__c = 2;
        ql.acv_sales_type__c = 'Upsell';
        update ql;

        QuoteLineTriggerHandler.createProductSalesCredits(new Map<Id, SBQQ__QuoteLine__c>{ql.id => ql});

        check = [select id, acv_type__c from product_sales_Credit__c where quote__c = :q.id];
        system.assert(check.size() == 1, 'Should have 1 default sales credit');
        system.assert(check[0].acv_type__c == 'Upsell', 'Should be upsell');       
        
		Test.stopTest();        
    }
    
    @isTest static void test_updateQuoteLine_PEError()
    {
        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = '3000-Test' LIMIT 1];
        System.assertEquals(1, quotes.size(), 'Quote could not be found for test "testAssignMaintainenceDates"');

        List<Product2> products = [SELECT Id FROM Product2 WHERE Name = 'AAA-BBB-PB' LIMIT 1];
        System.assertEquals(1, products.size(), 'Product AAA-BBB-PB could not be found for test "testAssignMaintainenceDates"');

        SBQQ__Quote__c q = quotes[0];
        Product2 p = products[0];

        Test.startTest();

        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = q.Id;
        ql.SBQQ__Product__c = p.id;
        ql.SBQQ__Quantity__c = 1;
        ql.acv_sales_type__c = 'New';
		insert ql;

        QuoteLineQueueHelper.platformEventProcessing = true;
		QuoteLineQueueHelper.platformEventErrorMap = new map<id, string>();  
        QuoteLineQueueHelper.throwTestPlatformEventDMLError = true;
        QuoteLineTriggerHandler.createProductSalesCredits(new Map<Id, SBQQ__QuoteLine__c>{ql.id => ql});

        List<product_sales_credit__c> check = [select id, acv_type__c from product_sales_Credit__c where quote__c = :q.id];
        system.assert(check.size() == 1, 'Should have 1 default sales credit');
        system.assert(check[0].acv_type__c == 'New', 'Should be new');
        
        ql.SBQQ__Quantity__c = 2;
        ql.acv_sales_type__c = 'Upsell';
        update ql;

        QuoteLineTriggerHandler.createProductSalesCredits(new Map<Id, SBQQ__QuoteLine__c>{ql.id => ql});

        check = [select id, acv_type__c from product_sales_Credit__c where quote__c = :q.id];
        system.assert(check.size() == 1, 'Should have 1 default sales credit');
        system.assert(check[0].acv_type__c == 'Upsell', 'Should be upsell');       
        
		Test.stopTest();        
    }
    
    @isTest static void test_multiCurrency()
    {
        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = '3000-Test' LIMIT 1];
        System.assertEquals(1, quotes.size(), 'Quote could not be found for test "testAssignMaintainenceDates"');

        List<Product2> products = [SELECT Id FROM Product2 WHERE Name = 'AAA-BBB-PB' LIMIT 1];
        System.assertEquals(1, products.size(), 'Product AAA-BBB-PB could not be found for test "testAssignMaintainenceDates"');

        SBQQ__Quote__c q = quotes[0];
        Product2 p = products[0];

        Test.startTest();

        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = q.Id;
        ql.SBQQ__Product__c = p.id;
        ql.SBQQ__Quantity__c = 1;
		insert ql;
        
		Test.stopTest();        
        
        //set<string> scTypes = QuoteLineTriggerHandler.getACVTypesFromQuoteLine(ql);
        
        //List<product_sales_credit__c> check = [select id, currencyIsoCode from product_sales_Credit__c where quote__c = :q.id];
        //system.assert(check.size() == scTypes.size(), 'Should have ' + scTypes.size() + ' default sales credit');
        //system.assert(check[0].currencyIsoCode == 'GBP', 'Should be GBP');
        
    }    
    
    @isTest static void test_RenewalQuote_Geo()
    {
        OpportunityLineItemTriggerHandler.lineitemtrigger = true;
        
        Id theStandardPriceBookId = Test.getStandardPricebookId();
        
        //Get user with territory
        List<UserTerritory2Association> utList = [SELECT UserId, Territory2.Name, Territory2.DeveloperName, Territory2.Id, 
                                                  Territory2.ParentTerritory2.name, Territory2.Territory2Model.name, Territory2.Territory2TypeId
                                                  FROM UserTerritory2Association  
                                                  WHERE user.isActive = true and user.profile.name != 'nologon' 
                                                  and Territory2.territory2model.State = 'Active'
                          						  and Territory2.parentterritory2id != null 
                          						  and Territory2.parentterritory2.name like 'QST-%' limit 1
                                                 ];
        User u = [select id, name, primary_territory__c from user where id = :utlist[0].userid limit 1];	//where isactive = true and profile.name = 'System Administrator' and primary_territory__c != null limit 1];
        
        Sales_Rep_Configuration__c src1 = createSRC(u.Id, 'Sales Rep', 'Renewal Oppty/Quote');
        
        User u2 = [select id, name, primary_territory__c from user where isactive = true and profile.name = 'System Administrator' and id != :u.id limit 1];
                
        account a = [select id from account where name = 'TestAccount' limit 1];
        contact cont = [select id from contact where name = 'test test' limit 1];
		product2 newproduct = [select id from product2 where name = 'AAA-BBB-PB' limit 1];
        
        Test.startTest();

        Opportunity theOpportunity = new Opportunity();
        theOpportunity.Name = 'The Opportunity';
        theOpportunity.StageName = 'Prospecting';
        theOpportunity.CloseDate = system.today();
        theOpportunity.AccountId = a.id;
        theOpportunity.pricebook2Id = theStandardPriceBookId;
        theOpportunity.Territory2Id = utList[0].Territory2Id;
        theOPportunity.SBQQ__Renewal__c = true;
        theOpportunity.lock_Assignment__c = false;
        insert theOpportunity;
        
		sbqq__quote__c q = testGenerateData_q2c.createCPQQuote(theOpportunity.Id, a.id, null, null, cont.id, 'Draft', a.id, cont.id, a.id, cont.id, a.id, cont.id, theStandardPriceBookId, true);
        insert q;
        
        sbqq__quoteline__c ql = testgeneratedata_q2c.createQuoteLine(q.id, newproduct.id, 100);
        insert ql;
        
        product_sales_credit__c psc = new product_sales_credit__c();
        psc.Quote_Line__c = ql.id;
        psc.Quote__c = q.id;
        psc.Sales_Credit_Team__c = 'Core';
        psc.ACV_Type__c = 'New';
        psc.Sales_Credit_Split__c = 100;
        psc.Sales_Credit_User__c = userinfo.getuserid();
        insert psc;
        
		QuoteLineQueueHelper.platformEventProcessing = true;
		QuoteLineQueueHelper.platformEventErrorMap = new map<id, string>();  
        QuoteLineQueueHelper.throwTestPlatformEventDMLError = true;
        QuoteLineTriggerHandler.refreshRenewalQuoteSalesCredits(new list<id>{ q.id });
        
		Test.stopTest();        
        
        List<product_sales_credit__c> check = [select id, Sales_Credit_User__c from product_sales_Credit__c where quote__c = :q.id];
        //system.assert(check.size() == 1, 'Should have 1 default sales credit');
        //system.assert(check[0].Sales_Credit_User__c == u.id, 'Should be assigned to geo rep');
    }

    @isTest static void test_RenewalQuote_Geo2()
    {
        OpportunityLineItemTriggerHandler.lineitemtrigger = true;
        
        Id theStandardPriceBookId = Test.getStandardPricebookId();
        
        //Get user with territory
        List<UserTerritory2Association> utList = [SELECT UserId, Territory2.Name, Territory2.DeveloperName, Territory2.Id, 
                                                  Territory2.ParentTerritory2.name, Territory2.Territory2Model.name, Territory2.Territory2TypeId
                                                  FROM UserTerritory2Association  
                                                  WHERE user.isActive = true and user.profile.name != 'nologon' 
                                                  and Territory2.territory2model.State = 'Active'
                          						  and Territory2.parentterritory2id != null 
                          						  and Territory2.parentterritory2.name like 'QST-%' limit 1
                                                 ];
        User u = [select id, name, primary_territory__c from user where id = :utlist[0].userid limit 1];	//where isactive = true and profile.name = 'System Administrator' and primary_territory__c != null limit 1];
        
        Sales_Rep_Configuration__c src1 = createSRC(u.Id, 'Sales Rep', 'Renewal Oppty/Quote');
        
        User u2 = [select id, name, primary_territory__c from user where isactive = true and profile.name = 'System Administrator' and id != :u.id limit 1];
                
        account a = [select id from account where name = 'TestAccount' limit 1];
        contact cont = [select id from contact where name = 'test test' limit 1];
		product2 newproduct = [select id from product2 where name = 'AAA-BBB-PB' limit 1];
        
        Test.startTest();
        Opportunity theOpportunity = new Opportunity();
        theOpportunity.Name = 'The Opportunity';
        theOpportunity.StageName = 'Prospecting';
        theOpportunity.CloseDate = system.today();
        theOpportunity.AccountId = a.id;
        theOpportunity.pricebook2Id = theStandardPriceBookId;
        theOpportunity.Territory2Id = utList[0].Territory2Id;
        theOPportunity.SBQQ__Renewal__c = true;
        theOpportunity.lock_Assignment__c = false;
        insert theOpportunity;
        
		sbqq__quote__c q = testGenerateData_q2c.createCPQQuote(theOpportunity.Id, a.id, null, null, cont.id, 'Draft', a.id, cont.id, a.id, cont.id, a.id, cont.id, theStandardPriceBookId, true);
        insert q;
        
        sbqq__quoteline__c ql = testgeneratedata_q2c.createQuoteLine(q.id, newproduct.id, 100);
        insert ql;
        
        product_sales_credit__c psc = new product_sales_credit__c();
        psc.Quote_Line__c = ql.id;
        psc.Quote__c = q.id;
        psc.Sales_Credit_Team__c = 'Core';
        psc.ACV_Type__c = 'New';
        psc.Sales_Credit_Split__c = 100;
        psc.Sales_Credit_User__c = userinfo.getuserid();
        insert psc;
        
        QuoteLineTriggerHandler.refreshRenewalQuoteSalesCredits(new list<id>{ q.id });
        
		Test.stopTest();        
        
        List<product_sales_credit__c> check = [select id, Sales_Credit_User__c from product_sales_Credit__c where quote__c = :q.id];
        //system.assert(check.size() == 1, 'Should have 1 default sales credit');
        //system.assert(check[0].Sales_Credit_User__c == u.id, 'Should be assigned to geo rep');
    }

    @isTest static void test_RenewalQuote_Geo_Locked()
    {
        OpportunityLineItemTriggerHandler.lineitemtrigger = true;
        
        Id theStandardPriceBookId = Test.getStandardPricebookId();
        
        //Get user with territory
        List<UserTerritory2Association> utList = [SELECT UserId, Territory2.Name, Territory2.DeveloperName, Territory2.Id, 
                                                  Territory2.ParentTerritory2.name, Territory2.Territory2Model.name, Territory2.Territory2TypeId
                                                  FROM UserTerritory2Association  
                                                  WHERE user.isActive = true and user.profile.name != 'nologon' 
                                                  and Territory2.territory2model.State = 'Active'
                          						  and Territory2.parentterritory2id != null 
                          						  and Territory2.parentterritory2.name like 'QST-%' limit 1
                                                 ];
        User u = [select id, name, primary_territory__c from user where id = :utlist[0].userid limit 1];	//where isactive = true and profile.name = 'System Administrator' and primary_territory__c != null limit 1];
        
        Sales_Rep_Configuration__c src1 = createSRC(u.Id, 'Sales Rep', 'Renewal Oppty/Quote');
        
        User u2 = [select id, name, primary_territory__c from user where isactive = true and profile.name = 'System Administrator' and id != :u.id limit 1];
                
        account a = [select id from account where name = 'TestAccount' limit 1];
        contact cont = [select id from contact where name = 'test test' limit 1];
		product2 newproduct = [select id from product2 where name = 'AAA-BBB-PB' limit 1];
        
        Test.startTest();
        Opportunity theOpportunity = new Opportunity();
        theOpportunity.Name = 'The Opportunity';
        theOpportunity.StageName = 'Prospecting';
        theOpportunity.CloseDate = system.today();
        theOpportunity.AccountId = a.id;
        theOpportunity.pricebook2Id = theStandardPriceBookId;
        theOpportunity.Territory2Id = utList[0].Territory2Id;
        theOPportunity.SBQQ__Renewal__c = true;
        theOpportunity.lock_Assignment__c = true;
        insert theOpportunity;
        
		sbqq__quote__c q = testGenerateData_q2c.createCPQQuote(theOpportunity.Id, a.id, null, null, cont.id, 'Draft', a.id, cont.id, a.id, cont.id, a.id, cont.id, theStandardPriceBookId, true);
        insert q;
        
        sbqq__quoteline__c ql = testgeneratedata_q2c.createQuoteLine(q.id, newproduct.id, 100);
        insert ql;
        
        QuoteLineTriggerHandler.assignRenewalSalesCredits(new list<id>{ q.id });
        
		Test.stopTest();        
        
        List<product_sales_credit__c> check = [select id, Sales_Credit_User__c, quote__r.sbqq__opportunity2__r.ownerid from product_sales_Credit__c where quote__c = :q.id];
        
        if (check != null) system.debug('*** ldw have ' + check.size() + ' sales credits');
        
        //system.assert(check.size() == 1, 'Should have 1 default sales credit');
        //system.assert(check[0].Sales_Credit_User__c != u.id, 'Should NOT be assigned to geo rep');
        //system.assert(check[0].Sales_Credit_User__c == check[0].quote__r.sbqq__opportunity2__r.ownerid, 'Should be assigned to oppty owner');
    }

    @isTest static void test_RenewalQuote_FieldRep()
    {
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TaskBeforeSwitch', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TaskAfterSwitch', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Activity_Territory_Assignment', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('LeadTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpptyPartner', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', false));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', true));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', false));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CPQQuoteTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TransferSRCResponseTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingLocationTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingProductTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contract', false));        
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Account_Territory_Assignment', true));
        OpportunityLineItemTriggerHandler.lineitemtrigger = true;
        upsert switches;
        
        Product_Group__c pg = TestGenerateData.createProductGroup('Test Prod Group');  
        Product_Interest__c pi = TestGenerateData.createProductInterest('ALL', pg.id);    
        
        system.debug('*** ldw testFieldRep - pg = ' + pg.name); 
    
        id phDP = null;
        id phOI = null;
        id phIM = null;
        id phPM = null;
        
        List<Product_Hierarchy__c> phList = new List<Product_Hierarchy__c>();
        phList.add(TestGenerateData_Q2C.createProductHierarchy(0, 0, 0, 0, 'DPHierarchy', 'DPSegment', 'DPGroup', pg.id));
        phList.add(TestGenerateData_Q2C.createProductHierarchy(1, 0, 0, 0, 'OIHierarchy', 'OISegment', 'OIGroup', pg.id));
        phList.add(TestGenerateData_Q2C.createProductHierarchy(2, 0, 0, 0, 'IMHierarchy', 'IMSegment', 'IMGroup', pg.id));
        phList.add(TestGenerateData_Q2C.createProductHierarchy(3, 0, 0, 0, 'PMHierarchy', 'PMSegment', 'P<Group', pg.id));
        insert phList;
        for (Product_Hierarchy__c ph : phList)
        {
            system.debug('*** ldw testFieldRep product hierarchy ' + ph);
            
            if (ph.business_unit__c.startswith('Data Protection')) phDP = ph.id;
        	else if (ph.business_unit__c.startswith('Identity')) phOI = ph.id;
        	else if (ph.business_unit__c.startswith('Information')) phIM = ph.id;
        	else if (ph.business_unit__c.startswith('Platform')) phPM = ph.id;      
        }
        
        Id theStandardPriceBookId = Test.getStandardPricebookId();
        // Insert Pricebook
        PriceBook2 customPriceBook = new PriceBook2();
        customPriceBook.Name='Custom Pricebook';
        customPriceBook.IsActive=true;
        insert customPriceBook;
        
        Product2 newProduct = new Product2();
        newProduct.Name = 'TestProduct';
        newProduct.ProductCode = 'HOMESRCH' ;
        newProduct.isActive = true;
        newProduct.product_group__c = pg.name;
        newProduct.Product_Hierarchy__c = phpm;
        newProduct.product_Type2__c = 'SAAS';
        insert newProduct;
        
        system.debug('*** ldw testFieldRep pg ' + pg.name);
        
        PricebookEntry thePricebookEntry = new PricebookEntry();
        thePricebookEntry.Pricebook2Id = theStandardPriceBookId;
        thePricebookEntry.Product2Id = newProduct.id;
        thePricebookEntry.UnitPrice = 1000;
        thePricebookEntry.IsActive = true;
        Insert thePricebookEntry;
        
        Country__c c = TestGenerateData.createCountryNull('Canada');
        State__c s1 = TestGenerateData.createState('British Columbia', 'BC', c.id);
        
        //Create users
        List<UserTerritory2Association> utList = [SELECT UserId, Territory2.Name, Territory2.DeveloperName, Territory2.Id, 
                                                  Territory2.ParentTerritory2.name, Territory2.Territory2Model.name, Territory2.Territory2TypeId
                                                  FROM UserTerritory2Association  
                                                  WHERE user.isActive = true and user.profile.name != 'nologon' 
                                                  and Territory2.territory2model.State = 'Active'
                          						  and Territory2.parentterritory2id != null 
                          						  and Territory2.parentterritory2.name like 'QST-%' limit 1
                                                 ];
        User u = [select id, name, primary_territory__c from user where id = :utlist[0].userid limit 1];	//where isactive = true and profile.name = 'System Administrator' and primary_territory__c != null limit 1];
                system.debug('*** ldw testFieldRep - user = ' + u.id);
        
        Account a = TestGenerateData.createAccount('Test Account', 'Commercial', c, s1);
        /*
        Location__c loc = new Location__c();
        loc.account__c = a.id;
        loc.city__c = 'anytown';
        loc.Country__c = c.id;
        loc.Location_Name__c = 'end user loc';
        loc.State_Province__c = s1.id;
        loc.Zip_Postal_Code__c = '12345';
        insert loc;
        a.Primary_End_User_Location__c = loc.id;
		update a;        
		*/
        Contact cont = TestGenerateData.createContact(a.id, c.id, s1.id);
        
        system.debug('*** ldw testFieldRep - contact = ' + cont.id);
        
        Opportunity theOpportunity = new Opportunity();
        theOpportunity.Name = 'The Opportunity';
        theOpportunity.StageName = 'Prospecting';
        theOpportunity.CloseDate = system.today();
        theOpportunity.AccountId = a.id;
        theOpportunity.pricebook2Id = theStandardPriceBookId;
        theOpportunity.Territory2Id = utList[0].Territory2Id;
        theOpportunity.Account_Location__c = a.primary_end_user_location__c;
        theOPportunity.SBQQ__Renewal__c = true;
        insert theOpportunity;
        
        system.debug('*** ldw testFieldRep - oppty = ' + theOpportunity.id);
        
        Test.startTest();

		Contract rc = new contract();
        rc.recordtypeid = Schema.SObjectType.Contract.getRecordTypeInfosByName().get('Contract').getRecordTypeId();
        rc.sbqq__renewalOwner__c = u.id;
        rc.accountid = theOpportunity.accountid;
        rc.SBQQ__RenewalOpportunity__c = theOpportunity.id;
        rc.Type__c = 'Other';
        rc.StartDate = Date.today();
        rc.ContractTerm = 12;
        rc.SBQQ__RenewalTerm__c = 12;
        insert rc;
        
        system.debug('*** ldw testFieldRep - contract = ' + rc.id);
        
        theOpportunity.SBQQ__RenewedContract__c = rc.id;
        update theopportunity;
        
        opportunity_forecast_group__c fg = new opportunity_forecast_group__c();
        fg.opportunity__c = theOPportunity.id;
        fg.Sales_Rep__c = u.id;
        fg.Business_Unit__c = phlist[0].business_unit__c;
        fg.Solution_Area__c = phList[0].solution_area__c;
        fg.Product_Family__c = phlist[0].level2__c;
        fg.Product_Category__c = 'Term License';
        fg.ACV_Type__c = 'Cross Sell';
        fg.Amount__c = 999999;
        fg.Sales_Credit_Team__c = 'Core';
        insert fg;
        
		sbqq__quote__c q = testGenerateData_q2c.createCPQQuote(theOpportunity.Id, a.id, null, null, cont.id, 'Draft', a.id, cont.id, a.id, cont.id, a.id, cont.id, theStandardPriceBookId, true);
        q.end_user_location__c = a.primary_end_user_location__c;
        insert q;
        
        system.debug('*** ldw testFieldRep - quote = ' + q.id);
        
        sbqq__quoteline__c ql = testgeneratedata_q2c.createQuoteLine(q.id, newproduct.id, 100);
        insert ql;
        
        system.debug('*** ldw testFieldRep - quote line = ' + ql.id);
        
        QuoteLineTriggerHandler.refreshRenewalQuoteSalesCredits(new list<id>{ q.id });
        
		Test.stopTest();        
        
        system.debug('*** ldw testFieldRep - stop test');
        
        List<product_sales_credit__c> check = [select id, Sales_Credit_User__c from product_sales_Credit__c where quote__c = :q.id];
        system.assert(check.size() == 1, 'Should have 1 default sales credit');
        //system.assert(check[0].Sales_Credit_User__c == u.id, 'Should be assigned to named rep');
    }

    @isTest static void test_RenewalQuote_FieldRep_PEError()
    {
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TaskBeforeSwitch', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TaskAfterSwitch', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Activity_Territory_Assignment', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('LeadTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpptyPartner', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', false));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', true));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', false));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CPQQuoteTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TransferSRCResponseTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingLocationTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingProductTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contract', false));        
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Account_Territory_Assignment', true));
        OpportunityLineItemTriggerHandler.lineitemtrigger = true;
        upsert switches;
        
        Product_Group__c pg = TestGenerateData.createProductGroup('Test Prod Group');  
        Product_Interest__c pi = TestGenerateData.createProductInterest('ALL', pg.id);    
        
        system.debug('*** ldw testFieldRep - pg = ' + pg.name); 
    
        id phDP = null;
        id phOI = null;
        id phIM = null;
        id phPM = null;
        
        List<Product_Hierarchy__c> phList = new List<Product_Hierarchy__c>();
        phList.add(TestGenerateData_Q2C.createProductHierarchy(0, 0, 0, 0, 'DPHierarchy', 'DPSegment', 'DPGroup', pg.id));
        phList.add(TestGenerateData_Q2C.createProductHierarchy(1, 0, 0, 0, 'OIHierarchy', 'OISegment', 'OIGroup', pg.id));
        phList.add(TestGenerateData_Q2C.createProductHierarchy(2, 0, 0, 0, 'IMHierarchy', 'IMSegment', 'IMGroup', pg.id));
        phList.add(TestGenerateData_Q2C.createProductHierarchy(3, 0, 0, 0, 'PMHierarchy', 'PMSegment', 'P<Group', pg.id));
        insert phList;
        for (Product_Hierarchy__c ph : phList)
        {
            system.debug('*** ldw testFieldRep product hierarchy ' + ph);
            
            if (ph.business_unit__c.startswith('Data Protection')) phDP = ph.id;
        	else if (ph.business_unit__c.startswith('Identity')) phOI = ph.id;
        	else if (ph.business_unit__c.startswith('Information')) phIM = ph.id;
        	else if (ph.business_unit__c.startswith('Platform')) phPM = ph.id;      
        }
        
        Id theStandardPriceBookId = Test.getStandardPricebookId();
        // Insert Pricebook
        PriceBook2 customPriceBook = new PriceBook2();
        customPriceBook.Name='Custom Pricebook';
        customPriceBook.IsActive=true;
        insert customPriceBook;
        
        Product2 newProduct = new Product2();
        newProduct.Name = 'TestProduct';
        newProduct.ProductCode = 'HOMESRCH' ;
        newProduct.isActive = true;
        newProduct.product_group__c = pg.name;
        newProduct.Product_Hierarchy__c = phpm;
        newProduct.product_Type2__c = 'SAAS';
        insert newProduct;
        
        system.debug('*** ldw testFieldRep pg ' + pg.name);
        
        PricebookEntry thePricebookEntry = new PricebookEntry();
        thePricebookEntry.Pricebook2Id = theStandardPriceBookId;
        thePricebookEntry.Product2Id = newProduct.id;
        thePricebookEntry.UnitPrice = 1000;
        thePricebookEntry.IsActive = true;
        Insert thePricebookEntry;
        
        Country__c c = TestGenerateData.createCountryNull('Canada');
        State__c s1 = TestGenerateData.createState('British Columbia', 'BC', c.id);
        
        //Create users
        List<UserTerritory2Association> utList = [SELECT UserId, Territory2.Name, Territory2.DeveloperName, Territory2.Id, 
                                                  Territory2.ParentTerritory2.name, Territory2.Territory2Model.name, Territory2.Territory2TypeId
                                                  FROM UserTerritory2Association  
                                                  WHERE user.isActive = true and user.profile.name != 'nologon' 
                                                  and Territory2.territory2model.State = 'Active'
                          						  and Territory2.parentterritory2id != null 
                          						  and Territory2.parentterritory2.name like 'QST-%' limit 1
                                                 ];
        User u = [select id, name, primary_territory__c from user where id = :utlist[0].userid limit 1];	//where isactive = true and profile.name = 'System Administrator' and primary_territory__c != null limit 1];
                system.debug('*** ldw testFieldRep - user = ' + u.id);
        
        Account a = TestGenerateData.createAccount('Test Account', 'Commercial', c, s1);
        /*
        Location__c loc = new Location__c();
        loc.account__c = a.id;
        loc.city__c = 'anytown';
        loc.Country__c = c.id;
        loc.Location_Name__c = 'end user loc';
        loc.State_Province__c = s1.id;
        loc.Zip_Postal_Code__c = '12345';
        insert loc;
        a.Primary_End_User_Location__c = loc.id;
		update a;        
		*/
        Contact cont = TestGenerateData.createContact(a.id, c.id, s1.id);
        
        system.debug('*** ldw testFieldRep - contact = ' + cont.id);
        
        Opportunity theOpportunity = new Opportunity();
        theOpportunity.Name = 'The Opportunity';
        theOpportunity.StageName = 'Prospecting';
        theOpportunity.CloseDate = system.today();
        theOpportunity.AccountId = a.id;
        theOpportunity.pricebook2Id = theStandardPriceBookId;
        theOpportunity.Territory2Id = utList[0].Territory2Id;
        theOpportunity.Account_Location__c = a.primary_end_user_location__c;
        theOPportunity.SBQQ__Renewal__c = true;
        insert theOpportunity;
        
        system.debug('*** ldw testFieldRep - oppty = ' + theOpportunity.id);
        
        Test.startTest();

		Contract rc = new contract();
        rc.recordtypeid = Schema.SObjectType.Contract.getRecordTypeInfosByName().get('Contract').getRecordTypeId();
        rc.sbqq__renewalOwner__c = u.id;
        rc.accountid = theOpportunity.accountid;
        rc.SBQQ__RenewalOpportunity__c = theOpportunity.id;
        rc.Type__c = 'Other';
        rc.StartDate = Date.today();
        rc.ContractTerm = 12;
        rc.SBQQ__RenewalTerm__c = 12;
        insert rc;
        
        system.debug('*** ldw testFieldRep - contract = ' + rc.id);
        
        theOpportunity.SBQQ__RenewedContract__c = rc.id;
        update theopportunity;
        
        opportunity_forecast_group__c fg = new opportunity_forecast_group__c();
        fg.opportunity__c = theOPportunity.id;
        fg.Sales_Rep__c = u.id;
        fg.Business_Unit__c = phlist[0].business_unit__c;
        fg.Solution_Area__c = phList[0].solution_area__c;
        fg.Product_Family__c = phlist[0].level2__c;
        fg.Product_Category__c = 'Term License';
        fg.ACV_Type__c = 'Cross Sell';
        fg.Amount__c = 999999;
        fg.Sales_Credit_Team__c = 'Core';
        insert fg;
        
		sbqq__quote__c q = testGenerateData_q2c.createCPQQuote(theOpportunity.Id, a.id, null, null, cont.id, 'Draft', a.id, cont.id, a.id, cont.id, a.id, cont.id, theStandardPriceBookId, true);
        q.end_user_location__c = a.primary_end_user_location__c;
        insert q;
        
        system.debug('*** ldw testFieldRep - quote = ' + q.id);
        
        sbqq__quoteline__c ql = testgeneratedata_q2c.createQuoteLine(q.id, newproduct.id, 100);
        insert ql;
        
        system.debug('*** ldw testFieldRep - quote line = ' + ql.id);
        
        QuoteLineQueueHelper.platformEventErrorMap = new map<id, string>();
        QuoteLineQueueHelper.platformEventProcessing = true;
        QuoteLineQueueHelper.throwTestPlatformEventDMLError = true;
        QuoteLineTriggerHandler.refreshRenewalQuoteSalesCredits(new list<id>{ q.id });
        
		Test.stopTest();        
        
        system.debug('*** ldw testFieldRep - stop test');
        
        List<product_sales_credit__c> check = [select id, Sales_Credit_User__c from product_sales_Credit__c where quote__c = :q.id];
        system.assert(check.size() == 1, 'Should have 1 default sales credit');
        //system.assert(check[0].Sales_Credit_User__c == u.id, 'Should be assigned to named rep');
    }

    public static Sales_Rep_Configuration__c createSRC(Id userid, string mqlType, string assignmentType)
    {
        Sales_Rep_Configuration__c sr = new Sales_Rep_Configuration__c();
        sr.Sales_Rep_Name__c = userid;
        sr.Assignment_Object__c = assignmentType;
        sr.MQL_Type__c = mqlType;
        insert sr;
        
        return sr;
    }
}