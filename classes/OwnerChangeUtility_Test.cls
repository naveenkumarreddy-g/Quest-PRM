@isTest
public class OwnerChangeUtility_Test {
    
    static testMethod void testQuoteOwnerChange() {

        TestGenerateData.createTriggerSwitch('Oppty Forecast Product', false);      // if true then exit
        TestGenerateData.createTriggerSwitch('OpportunityHandler', true);      // if true then exit
        TestGenerateData.createTriggerSwitch('Product Sales Credit', true);      // if false then exit
        TestGenerateData.createTriggerSwitch('OpportunityHandlerLineItem', false);  // if true then exit
        TestGenerateData.createTriggerSwitch('Contact_Role_Validation', false);  // if true then exit
        TestGenerateData.createTriggerSwitch('QuoteLineTrigger', true);		  // if false then exit
        
        Account testAcc = new Account(Name='Test');
        insert testAcc;
        Contact testCon = new Contact(AccountId = testAcc.Id, FirstName = 'Test', LastName = 'test');
        insert testCon;
        
        List<User> otherOwners = [SELECT Id FROM User WHERE Id != :UserInfo.getUserId() AND IsActive = true LIMIT 2];

        //Create test records
        Opportunity testOpp = new Opportunity();
        testOpp.AccountId = testAcc.Id;
        testOpp.CloseDate = system.today().addDays(14);
        testOpp.StageName = 'Prospect';
        testOpp.Name = 'testOpp' ;
        insert testOpp;
        
        
        Pricebook2 pb = new Pricebook2(name='US PRICE LIST', CurrencyIsoCode = 'USD', isActive=True, hidden__c = true);
        insert pb;
        
        Product2 testProduct = new Product2(IsActive = true, ProductCode ='123N', Name='test', Product_Business_Unit__c='Information Management', Product_Solution_Area__c='Database Management', Product_Family__c ='Cloud', Family='License');
        insert testProduct;
        
        SBQQ__Quote__c q = new SBQQ__Quote__c();
        q.sbqq__opportunity2__c = testOpp.Id;
        q.SBQQ__Account__c = testAcc.Id;
        q.SBQQ__StartDate__c = Date.today();
        q.SBQQ__PricebookId__c = pb.id;
        q.SBQQ__Primary__c = true;
        q.Bill_To_Account__c = testAcc.Id;
        q.Bill_To_Contact__c = testCon.Id;
        q.Ship_To_Account__c = testAcc.Id;
        q.Ship_To_Contact__c = testCon.Id;
        q.End_User_Account__c = testAcc.Id;
        q.End_User_Contact__c = testCon.Id;
        q.SBQQ__PrimaryContact__c = testCon.Id;
        q.SBQQ__Status__c = 'Draft';
        q.OwnerId = UserInfo.getUserId();
        insert q;
        
        List<SBQQ__QuoteLine__c> qlis = new List<SBQQ__QuoteLine__c>();
        qlis.add(new SBQQ__QuoteLine__c(SBQQ__Quote__c = q.Id, SBQQ__Product__c = testProduct.Id, SBQQ__Quantity__c = 1));
        qlis.add(new SBQQ__QuoteLine__c(SBQQ__Quote__c = q.Id, SBQQ__Product__c = testProduct.Id, SBQQ__Quantity__c = 1));
        qlis.add(new SBQQ__QuoteLine__c(SBQQ__Quote__c = q.Id, SBQQ__Product__c = testProduct.Id, SBQQ__Quantity__c = 1));
        qlis.add(new SBQQ__QuoteLine__c(SBQQ__Quote__c = q.Id, SBQQ__Product__c = testProduct.Id, SBQQ__Quantity__c = 1));
        qlis.add(new SBQQ__QuoteLine__c(SBQQ__Quote__c = q.Id, SBQQ__Product__c = testProduct.Id, SBQQ__Quantity__c = 1));
        insert qlis;
        
        OwnerChangeUtility.isRunning = true;
        delete [SELECT Id FROM Product_Sales_Credit__c WHERE Sales_Credit_User__c = :UserInfo.getUserId()];
        
        List<Product_Sales_Credit__c> pscList = new List<Product_Sales_Credit__c>();
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[0].Id, Sales_Credit_User__c = UserInfo.getUserId(), Sales_Credit_Team__c = 'Core', Sales_Credit_Split__c = 50));
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[1].Id, Sales_Credit_User__c = UserInfo.getUserId(), Sales_Credit_Team__c = 'Core', Sales_Credit_Split__c = 100));
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[2].Id, Sales_Credit_User__c = UserInfo.getUserId(), Sales_Credit_Team__c = 'Non-Core', Sales_Credit_Split__c = 50));
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[3].Id, Sales_Credit_User__c = UserInfo.getUserId(), Sales_Credit_Team__c = 'Non-Core', Sales_Credit_Split__c = 51));
        
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[0].Id, Sales_Credit_User__c = otherOwners[0].Id, Sales_Credit_Team__c = 'Core', Sales_Credit_Split__c = 50));
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[1].Id, Sales_Credit_User__c = otherOwners[0].Id, Sales_Credit_Team__c = 'Non-Core', Sales_Credit_Split__c = 50));
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[2].Id, Sales_Credit_User__c = otherOwners[0].Id, Sales_Credit_Team__c = 'Core', Sales_Credit_Split__c = 100));
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[3].Id, Sales_Credit_User__c = otherOwners[0].Id, Sales_Credit_Team__c = 'Non-Core', Sales_Credit_Split__c = 50));
        
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[3].Id, Sales_Credit_User__c = otherOwners[1].Id, Sales_Credit_Team__c = 'Core', Sales_Credit_Split__c = 100));
        insert pscList;
        
        OpportunityTriggerHandler.skipTriggerProcessing = false;
        Test.startTest();
        q.OwnerId = otherOwners[0].Id;
        OwnerChangeUtility.isRunning = false;
        CPQQuoteTriggerHandler.runAfterUpdateOnce = true;
        update q;
        Test.stopTest();
        
        //System.assertEquals(otherOwners[0].Id, [SELECT OwnerId FROM Opportunity WHERE Id = :testOpp.Id].OwnerId); // is new owner
        //System.assertEquals(new List<Product_Sales_Credit__c>(), [SELECT Id FROM Product_Sales_Credit__c WHERE Id = :pscList[2].Id]); // is deleted
        //System.assertEquals(51, [SELECT Id, Sales_Credit_Split__c  FROM Product_Sales_Credit__c WHERE Id = :pscList[7].Id].Sales_Credit_Split__c); // reassigned split
    }

    static testMethod void testOpptyOwnerChange() {

        TestGenerateData.createTriggerSwitch('Oppty Forecast Product', false);      // if true then exit
        TestGenerateData.createTriggerSwitch('OpportunityHandler', true);      // if true then exit
        TestGenerateData.createTriggerSwitch('Product Sales Credit', true);      // if false then exit
        TestGenerateData.createTriggerSwitch('OpportunityHandlerLineItem', false);  // if true then exit
        TestGenerateData.createTriggerSwitch('Contact_Role_Validation', false);  // if true then exit
        TestGenerateData.createTriggerSwitch('QuoteLineTrigger', true);		  // if false then exit
        
        Account testAcc = new Account(Name='Test');
        insert testAcc;
        Contact testCon = new Contact(AccountId = testAcc.Id, FirstName = 'Test', LastName = 'test');
        insert testCon;
        
        List<User> otherOwners = [SELECT Id FROM User WHERE Id != :UserInfo.getUserId() AND IsActive = true and profile.name = 'Quest Sales Rep' and id != :UserInfo.getuserid() LIMIT 2];

        //Create test records
        Opportunity testOpp = new Opportunity();
        testOpp.AccountId = testAcc.Id;
        testOpp.CloseDate = system.today().addDays(14);
        testOpp.StageName = 'Prospect';
        testOpp.Name = 'testOpp' ;
        testopp.ownerid = UserInfo.getuserid();
        insert testOpp;
        
		Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);

        Opportunity_Forecast_Group__c ofg = 
            new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Perpetual License', amount__c = 500.00, 
                                              opportunity__c = testOpp.id);  
        insert ofg;
        
        test.startTest();
        
        system.debug('============= updating oppty owner in test ===============');

        OpportunityTriggerHandler.runAfterUpdateOnce = true;
        testOpp.OwnerId = otherOwners[0].id;
        update testOpp;

        system.debug('============= done updating oppty owner in test ===============');

        test.stopTest();
        
        ofg = [select id, sales_rep__c from opportunity_forecast_group__c where opportunity__c = :testOpp.id limit 1];
        system.assert(ofg.sales_rep__c == otherOwners[0].id, 'Incorrect sales rep on the forecast group.');
    }
    
    static testMethod void testOpptyOwnerChange_Fail() {

        TestGenerateData.createTriggerSwitch('Oppty Forecast Product', false);      // if true then exit
        TestGenerateData.createTriggerSwitch('OpportunityHandler', true);      // if true then exit
        TestGenerateData.createTriggerSwitch('Product Sales Credit', true);      // if false then exit
        TestGenerateData.createTriggerSwitch('OpportunityHandlerLineItem', false);  // if true then exit
        TestGenerateData.createTriggerSwitch('Contact_Role_Validation', false);  // if true then exit
        TestGenerateData.createTriggerSwitch('QuoteLineTrigger', true);		  // if false then exit
        
        Account testAcc = new Account(Name='Test');
        insert testAcc;
        Contact testCon = new Contact(AccountId = testAcc.Id, FirstName = 'Test', LastName = 'test');
        insert testCon;
        
        List<User> otherOwners = [SELECT Id FROM User WHERE Id != :UserInfo.getUserId() AND IsActive = true and profile.name = 'Quest Sales Rep' and id != :UserInfo.getuserid() LIMIT 2];

        //Create test records
        Opportunity testOpp = new Opportunity();
        testOpp.AccountId = testAcc.Id;
        testOpp.CloseDate = system.today().addDays(14);
        testOpp.StageName = 'Prospect';
        testOpp.Name = 'testOpp' ;
        testopp.ownerid = UserInfo.getuserid();
        insert testOpp;
        
		Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);

        Opportunity_Forecast_Group__c ofg = 
            new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Perpetual License', amount__c = 500.00, 
                                              opportunity__c = testOpp.id);  
        insert ofg;
        
        test.startTest();
        
        system.debug('============= updating oppty owner in test ===============');

        QuoteLineQueueHelper.platformEventProcessing = true;
        QuoteLineQueueHelper.throwTestPlatformEventError = true;
        OpportunityTriggerHandler.runAfterUpdateOnce = true;
        testOpp.OwnerId = otherOwners[0].id;
        update testOpp;

        system.debug('============= done updating oppty owner in test ===============');

        test.stopTest();
        
        ofg = [select id, sales_rep__c from opportunity_forecast_group__c where opportunity__c = :testOpp.id limit 1];
        system.assert(ofg.sales_rep__c == otherOwners[0].id, 'Incorrect sales rep on the forecast group.');
    }
    
    static testMethod void testOpptyOwnerChangeWithQuote() {

        TestGenerateData.createTriggerSwitch('Oppty Forecast Product', false);      // if true then exit
        TestGenerateData.createTriggerSwitch('OpportunityHandler', true);      // if true then exit
        TestGenerateData.createTriggerSwitch('Product Sales Credit', true);      // if false then exit
        TestGenerateData.createTriggerSwitch('OpportunityHandlerLineItem', false);  // if true then exit
        TestGenerateData.createTriggerSwitch('Contact_Role_Validation', false);  // if true then exit
        TestGenerateData.createTriggerSwitch('QuoteLineTrigger', true);		  // if false then exit
        
        Account testAcc = new Account(Name='Test');
        insert testAcc;
        Contact testCon = new Contact(AccountId = testAcc.Id, FirstName = 'Test', LastName = 'test');
        insert testCon;
        
        List<User> otherOwners = [SELECT Id FROM User WHERE Id != :UserInfo.getUserId() AND IsActive = true and profile.name = 'Quest Sales Rep' and id != :UserInfo.getUserId() LIMIT 2];

        //Create test records
        Opportunity testOpp = new Opportunity();
        testOpp.AccountId = testAcc.Id;
        testOpp.CloseDate = system.today().addDays(14);
        testOpp.StageName = 'Prospect';
        testOpp.Name = 'testOpp' ;
        testOpp.ownerid = UserInfo.getuserId();
        insert testOpp;
        
        
        Pricebook2 pb = new Pricebook2(name='US PRICE LIST', CurrencyIsoCode = 'USD', isActive=True, hidden__c = true);
        insert pb;
        
        Product2 testProduct = new Product2(IsActive = true, ProductCode ='123N', Name='test', Product_Business_Unit__c='Information Management', Product_Solution_Area__c='Database Management', Product_Family__c ='Cloud', Family='License');
        insert testProduct;
        
        SBQQ__Quote__c q = new SBQQ__Quote__c();
        q.sbqq__opportunity2__c = testOpp.Id;
        q.SBQQ__Account__c = testAcc.Id;
        q.SBQQ__StartDate__c = Date.today();
        q.SBQQ__PricebookId__c = pb.id;
        q.SBQQ__Primary__c = true;
        q.Bill_To_Account__c = testAcc.Id;
        q.Bill_To_Contact__c = testCon.Id;
        q.Ship_To_Account__c = testAcc.Id;
        q.Ship_To_Contact__c = testCon.Id;
        q.End_User_Account__c = testAcc.Id;
        q.End_User_Contact__c = testCon.Id;
        q.SBQQ__PrimaryContact__c = testCon.Id;
        q.SBQQ__Status__c = 'Draft';
        q.OwnerId = UserInfo.getUserId();
        insert q;
        
        List<SBQQ__QuoteLine__c> qlis = new List<SBQQ__QuoteLine__c>();
        qlis.add(new SBQQ__QuoteLine__c(SBQQ__Quote__c = q.Id, SBQQ__Product__c = testProduct.Id, SBQQ__Quantity__c = 1));
        qlis.add(new SBQQ__QuoteLine__c(SBQQ__Quote__c = q.Id, SBQQ__Product__c = testProduct.Id, SBQQ__Quantity__c = 1));
        qlis.add(new SBQQ__QuoteLine__c(SBQQ__Quote__c = q.Id, SBQQ__Product__c = testProduct.Id, SBQQ__Quantity__c = 1));
        qlis.add(new SBQQ__QuoteLine__c(SBQQ__Quote__c = q.Id, SBQQ__Product__c = testProduct.Id, SBQQ__Quantity__c = 1));
        qlis.add(new SBQQ__QuoteLine__c(SBQQ__Quote__c = q.Id, SBQQ__Product__c = testProduct.Id, SBQQ__Quantity__c = 1));
        insert qlis;
        
        OwnerChangeUtility.isRunning = true;
        delete [SELECT Id FROM Product_Sales_Credit__c WHERE Sales_Credit_User__c = :UserInfo.getUserId()];
        
        List<Product_Sales_Credit__c> pscList = new List<Product_Sales_Credit__c>();
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[0].Id, Sales_Credit_User__c = UserInfo.getUserId(), Sales_Credit_Team__c = 'Core', Sales_Credit_Split__c = 50));
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[1].Id, Sales_Credit_User__c = UserInfo.getUserId(), Sales_Credit_Team__c = 'Core', Sales_Credit_Split__c = 100));
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[2].Id, Sales_Credit_User__c = UserInfo.getUserId(), Sales_Credit_Team__c = 'Non-Core', Sales_Credit_Split__c = 50));
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[3].Id, Sales_Credit_User__c = UserInfo.getUserId(), Sales_Credit_Team__c = 'Non-Core', Sales_Credit_Split__c = 51));
        
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[0].Id, Sales_Credit_User__c = otherOwners[0].Id, Sales_Credit_Team__c = 'Core', Sales_Credit_Split__c = 50));
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[1].Id, Sales_Credit_User__c = otherOwners[0].Id, Sales_Credit_Team__c = 'Non-Core', Sales_Credit_Split__c = 50));
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[2].Id, Sales_Credit_User__c = otherOwners[0].Id, Sales_Credit_Team__c = 'Core', Sales_Credit_Split__c = 100));
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[3].Id, Sales_Credit_User__c = otherOwners[0].Id, Sales_Credit_Team__c = 'Non-Core', Sales_Credit_Split__c = 50));
        
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[3].Id, Sales_Credit_User__c = otherOwners[1].Id, Sales_Credit_Team__c = 'Core', Sales_Credit_Split__c = 100));
        insert pscList;
        
        test.startTest();
        
        system.debug('============= updating oppty owner in test ===============');

        OpportunityTriggerHandler.runAfterUpdateOnce = true;
        testOpp.OwnerId = otherOwners[0].id;
        update testOpp;

        system.debug('============= done updating oppty owner in test ===============');

        test.stopTest();
        
        //System.assertEquals(otherOwners[0].Id, [SELECT OwnerId FROM Opportunity WHERE Id = :testOpp.Id].OwnerId); // is new owner
        //System.assertEquals(new List<Product_Sales_Credit__c>(), [SELECT Id FROM Product_Sales_Credit__c WHERE Id = :pscList[2].Id]); // is deleted
        //System.assertEquals(51, [SELECT Id, Sales_Credit_Split__c  FROM Product_Sales_Credit__c WHERE Id = :pscList[7].Id].Sales_Credit_Split__c); // reassigned split
    }  
    
    static testMethod void testOpptyOwnerChangeWithQuote_Fail() {

        TestGenerateData.createTriggerSwitch('Oppty Forecast Product', false);      // if true then exit
        TestGenerateData.createTriggerSwitch('OpportunityHandler', true);      // if true then exit
        TestGenerateData.createTriggerSwitch('Product Sales Credit', true);      // if false then exit
        TestGenerateData.createTriggerSwitch('OpportunityHandlerLineItem', false);  // if true then exit
        TestGenerateData.createTriggerSwitch('Contact_Role_Validation', false);  // if true then exit
        TestGenerateData.createTriggerSwitch('QuoteLineTrigger', true);		  // if false then exit
        
        Account testAcc = new Account(Name='Test');
        insert testAcc;
        Contact testCon = new Contact(AccountId = testAcc.Id, FirstName = 'Test', LastName = 'test');
        insert testCon;
        
        List<User> otherOwners = [SELECT Id FROM User WHERE Id != :UserInfo.getUserId() AND IsActive = true and profile.name = 'Quest Sales Rep' and id != :UserInfo.getUserId() LIMIT 2];

        //Create test records
        Opportunity testOpp = new Opportunity();
        testOpp.AccountId = testAcc.Id;
        testOpp.CloseDate = system.today().addDays(14);
        testOpp.StageName = 'Prospect';
        testOpp.Name = 'testOpp' ;
        testOpp.ownerid = UserInfo.getuserId();
        insert testOpp;
        
        
        Pricebook2 pb = new Pricebook2(name='US PRICE LIST', CurrencyIsoCode = 'USD', isActive=True, hidden__c = true);
        insert pb;
        
        Product2 testProduct = new Product2(IsActive = true, ProductCode ='123N', Name='test', Product_Business_Unit__c='Information Management', Product_Solution_Area__c='Database Management', Product_Family__c ='Cloud', Family='License');
        insert testProduct;
        
        SBQQ__Quote__c q = new SBQQ__Quote__c();
        q.sbqq__opportunity2__c = testOpp.Id;
        q.SBQQ__Account__c = testAcc.Id;
        q.SBQQ__StartDate__c = Date.today();
        q.SBQQ__PricebookId__c = pb.id;
        q.SBQQ__Primary__c = true;
        q.Bill_To_Account__c = testAcc.Id;
        q.Bill_To_Contact__c = testCon.Id;
        q.Ship_To_Account__c = testAcc.Id;
        q.Ship_To_Contact__c = testCon.Id;
        q.End_User_Account__c = testAcc.Id;
        q.End_User_Contact__c = testCon.Id;
        q.SBQQ__PrimaryContact__c = testCon.Id;
        q.SBQQ__Status__c = 'Draft';
        q.OwnerId = UserInfo.getUserId();
        insert q;
        
        List<SBQQ__QuoteLine__c> qlis = new List<SBQQ__QuoteLine__c>();
        qlis.add(new SBQQ__QuoteLine__c(SBQQ__Quote__c = q.Id, SBQQ__Product__c = testProduct.Id, SBQQ__Quantity__c = 1));
        qlis.add(new SBQQ__QuoteLine__c(SBQQ__Quote__c = q.Id, SBQQ__Product__c = testProduct.Id, SBQQ__Quantity__c = 1));
        qlis.add(new SBQQ__QuoteLine__c(SBQQ__Quote__c = q.Id, SBQQ__Product__c = testProduct.Id, SBQQ__Quantity__c = 1));
        qlis.add(new SBQQ__QuoteLine__c(SBQQ__Quote__c = q.Id, SBQQ__Product__c = testProduct.Id, SBQQ__Quantity__c = 1));
        qlis.add(new SBQQ__QuoteLine__c(SBQQ__Quote__c = q.Id, SBQQ__Product__c = testProduct.Id, SBQQ__Quantity__c = 1));
        insert qlis;
        
        OwnerChangeUtility.isRunning = true;
        delete [SELECT Id FROM Product_Sales_Credit__c WHERE Sales_Credit_User__c = :UserInfo.getUserId()];
        
        List<Product_Sales_Credit__c> pscList = new List<Product_Sales_Credit__c>();
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[0].Id, Sales_Credit_User__c = UserInfo.getUserId(), Sales_Credit_Team__c = 'Core', Sales_Credit_Split__c = 50));
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[1].Id, Sales_Credit_User__c = UserInfo.getUserId(), Sales_Credit_Team__c = 'Core', Sales_Credit_Split__c = 100));
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[2].Id, Sales_Credit_User__c = UserInfo.getUserId(), Sales_Credit_Team__c = 'Non-Core', Sales_Credit_Split__c = 50));
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[3].Id, Sales_Credit_User__c = UserInfo.getUserId(), Sales_Credit_Team__c = 'Non-Core', Sales_Credit_Split__c = 51));
        
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[0].Id, Sales_Credit_User__c = otherOwners[0].Id, Sales_Credit_Team__c = 'Core', Sales_Credit_Split__c = 50));
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[1].Id, Sales_Credit_User__c = otherOwners[0].Id, Sales_Credit_Team__c = 'Non-Core', Sales_Credit_Split__c = 50));
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[2].Id, Sales_Credit_User__c = otherOwners[0].Id, Sales_Credit_Team__c = 'Core', Sales_Credit_Split__c = 100));
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[3].Id, Sales_Credit_User__c = otherOwners[0].Id, Sales_Credit_Team__c = 'Non-Core', Sales_Credit_Split__c = 50));
        
        pscList.add(new Product_Sales_Credit__c(Quote__c = q.Id, Quote_Line__c = qlis[3].Id, Sales_Credit_User__c = otherOwners[1].Id, Sales_Credit_Team__c = 'Core', Sales_Credit_Split__c = 100));
        insert pscList;
        
        test.startTest();
        
        system.debug('============= updating oppty owner in test ===============');

        QuoteLineQueueHelper.platformEventProcessing = true;
        QuoteLineQueueHelper.throwTestPlatformEventError = true;
        OpportunityTriggerHandler.runAfterUpdateOnce = true;
        testOpp.OwnerId = otherOwners[0].id;
        update testOpp;

        system.debug('============= done updating oppty owner in test ===============');

        test.stopTest();
        
        //System.assertEquals(otherOwners[0].Id, [SELECT OwnerId FROM Opportunity WHERE Id = :testOpp.Id].OwnerId); // is new owner
        //System.assertEquals(new List<Product_Sales_Credit__c>(), [SELECT Id FROM Product_Sales_Credit__c WHERE Id = :pscList[2].Id]); // is deleted
        //System.assertEquals(51, [SELECT Id, Sales_Credit_Split__c  FROM Product_Sales_Credit__c WHERE Id = :pscList[7].Id].Sales_Credit_Split__c); // reassigned split
    }    

}