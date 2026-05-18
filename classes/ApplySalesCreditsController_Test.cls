@isTest(seealldata = false)
public class ApplySalesCreditsController_Test {
    
    //
/*    
    private static id opptyId = null;
	private static id endUserId = null;
    private static id contactId = null;
    private static id stateId = null;
    private static id countryId = null;
    private static id quoteId = null;
    private static id pricebookId = null;
    private static id pricebookEntryId = null;
    private static id partnerId = null;
    private static id distiId = null;
	private static id productId = null;
    private static id phDP = null;
    private static id phOI = null;
    private static id phIM = null;
    private static id phPM = null;
    private static id prodGroupId = null;
    private static List<SBQQ__QuoteLine__c> qlListHeader = new list<sbqq__quoteline__c>();    
    @testsetup
    private static void setup()
    {
        string currencyCode = 'USD';
        
        Country__c ctry = testGenerateData_Q2c.createCountry('United states');
        insert ctry;
        countryId = ctry.id;
        
        State__c s = testGenerateData_Q2C.createState('Oklahoma', countryId);    
        insert s;
        stateId = s.id;
        
        Account enduser = TestGenerateData_Q2C.createAccount('end user account', '123 main', 'Mustang', stateId, '73064', countryId, 'EU100');
        insert enduser;
        endUserId = enduser.id;
              
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', true));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CPQQuoteTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TransferSRCResponseTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingLocationTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingProductTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contract', false));
        upsert switches;
        
        Contact c = TestGenerateData_Q2C.createContact('Bob', 'Smith', enduserId);
        insert c;
        contactId = c.id;

        Opportunity o = TestGenerateData_Q2C.createopportunity('TestOpp1', endUserId);
        o.CurrencyIsoCode = currencyCode;
		insert o;
        opptyId = o.id;

        Pricebook2 pb = TestGenerateData_Q2C.createPricebook(currencyCode + ' PRICE LIST',currencyCode, True, true);
        insert pb;
        pricebookId = pb.id;

        SBQQ__Quote__c q = TestGenerateData_Q2C.createCPQQuote(opptyId, endUserId, partnerId, distiId, contactId, 'Draft',
                                                               endUserId, contactId, endUserId, contactId, endUserId, contactId,
                                                               pricebookId, true);
        q.currencyIsoCode = currencyCode;
        insert q;
        quoteId = q.id;

        Product_Group__c pg = new product_group__c(name = 'TestGroup', name__c = 'TestGroup', isactive__c = true);
        insert pg;
        prodGroupId = pg.id;
        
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

		system.debug('*** ldw phDp ' + phDp);
		system.debug('*** ldw phOI ' + phOI);
		system.debug('*** ldw phIM ' + phIM);
		system.debug('*** ldw phPM ' + phPM);
        
    }
    
	public static void query()
    {
        string currencyCode = 'USD';
        country__c c = [select id, name from country__c where name = 'United States' limit 1];
        countryId = c.id;
        
        State__c s = [select id, name, val__c from state__c where name = 'Oklahoma' and country__c = :countryId limit 1];
        stateId = s.id;
        
        Account enduser = [select id from account where name = 'end user account' limit 1];
        endUserId = enduser.id;
        
        Contact t = [select id from contact where firstname = 'Bob' and lastname = 'Smith' and accountid = :enduserid limit 1];
        contactId = t.id;

        Opportunity o = [select id from opportunity where accountid = :endUserId limit 1];
        opptyId = o.id;

        Pricebook2 pb = [select id from pricebook2 where name = 'USD PRICE LIST' limit 1];
        pricebookId = pb.id;

        SBQQ__Quote__c q = [select id from sbqq__quote__c where SBQQ__Account__c = :enduserid limit 1];
        quoteId = q.id;

        Product_Group__c pg = [select id from product_group__c where name = 'TestGroup' limit 1];
        prodGroupId = pg.id;
        
        for (Product_Hierarchy__c ph : [select id, Business_Unit__c from product_hierarchy__c where assignment_sales_team__c = :prodGroupId])
        {   
            if (ph.business_unit__c.startswith('Data Protection')) phDP = ph.id;
        	else if (ph.business_unit__c.startswith('Identity')) phOI = ph.id;
        	else if (ph.business_unit__c.startswith('Information')) phIM = ph.id;
        	else if (ph.business_unit__c.startswith('Platform')) phPM = ph.id;      
        }
    }
    
    public static id createProduct(string prdName, string prdCode, string prdClass, id phId, string prdFamily, string specialEx, decimal price)
    {
        //License, Maintenance, Professional Services, Subscription
        //A, B, C, D, E, F, G
        Product2 prdA = TestGenerateData_Q2C.createProduct(prdName, prdCode, prdClass, phId, prdFamily, specialEx);
        insert prdA;
        prdA.Family = prdFamily;	// For some reason the family keeps resetting to License.
        update prdA;
        productid = prda.id;
        
        system.debug('*** ldw createproduct ' + pricebookId + ', ' + prdA.id);
        
        PricebookEntry pe = TestGenerateData_Q2C.createStandardPricebookEntry(prdA.id, price);
        insert pe;
        PricebookEntry pE1 = TestGenerateData_Q2C.createCustomPricebookEntry(pricebookId, prdA.id, price);
        insert pe1;
        pricebookEntryId = pe1.id;
        
        return prdA.id;
    }
    
    public static SBQQ__QuoteLine__c createQuoteLine(id qId, id prdId, integer qty, string lineType)
    {
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = qId;
        ql.SBQQ__Product__c = prdId;
        ql.SBQQ__Quantity__c = qty;
        ql.quote_line_type__c = lineType;
        
        return ql;
    }
    
    private static testmethod void test_add()
    {
        query();
        
        test.startTest();
    
        SBQQ__QuoteLine__c ql = createQuoteLine(quoteId, createProduct('License1', 'LIC-01-01', 'A', phDP, 'License', '', 100.00), 1, 'Perpetual License/Maint.');
       	insert ql;
        
        id quoteLineId = ql.id;
        
        system.debug('*** ldw quote id ' + quoteId);
        system.debug('*** ldw quote line id ' + quoteLineId);
    
        List<User> users = [select id, full_name__c from user where profile.name = 'Quest Sales Rep' and isactive = true limit 5];
        //system.assert(users.size() == 5, 'We didnt get 5 sales reps');
         User u = TestGenerateData.createUser();
        Product_sales_Credit__c c = new Product_Sales_Credit__c();
        c.Sales_Credit_User__c = u.id;
        c.Quote_Line__c = quoteLineId;
        c.Sales_Credit_Team__c = 'Non-Core';
        c.Sales_Credit_Split__c = 100.0;
        c.Rep_Type__c = 'Account Manager';
        insert c;
        //Call the page 
        Test.setCurrentPageReference(new PageReference('Page.ApplySalesCredits'));
        ApexPages.currentpage().getParameters().put('id',quoteLineId);        
     	ApplySalesCreditsController cont = new ApplySalesCreditsController();   
        
        //The quote has 3 lines but only 2 are of the same BU, page should have the 1 other line in the same BU
        //system.assert(cont.quoteLines != null && cont.quoteLines.size() == 1, 'Page should only have 1 quote line.');
        
        cont.doSave();
        
        
		
        test.stopTest();

		//Check for errors        
        //List<Apexpages.Message> msgs = ApexPages.getMessages();
        //system.debug('*** ldw page messages = ' + msgs);
        //system.assert(msgs.size() == 0, 'Should have no page messages');
        
        //Requery for the sales credits and verify save
        List<Product_Sales_Credit__c> credits = [Select Quote__c, Quote_Line__c, Sales_Credit_User__c, Sales_Credit_Team__c, Sales_Credit_Split__c, Rep_Type__c 
            									From Product_Sales_Credit__c
                                                where quote_line__c = :quotelineId];
        
     //   system.assert(credits != null && credits.size() == 2);
     //Call the page 

    }    
    private static testmethod void test_noline(){
                Test.setCurrentPageReference(new PageReference('Page.ApplySalesCredits'));
        ApexPages.currentpage().getParameters().put('id',null);        
     	ApplySalesCreditsController cont2 = new ApplySalesCreditsController();   


        
        List<Apexpages.Message> msgs = ApexPages.getMessages();
        boolean b = false;
        for(Apexpages.Message msg:msgs){
            if (msg.getDetail().contains('Quote Line ID is missing')) b = true;
        }
        system.assert(b);   
    }
    private static testmethod void test_invalidId(){
        test.startTest();
        query();
           //Call the page 
        Test.setCurrentPageReference(new PageReference('Page.ApplySalesCredits'));
        ApexPages.currentpage().getParameters().put('id',quoteId);        
     	ApplySalesCreditsController cont = new ApplySalesCreditsController();   

        test.stopTest();
        
        List<Apexpages.Message> msgs = ApexPages.getMessages();
        boolean b = false;
        for(Apexpages.Message msg:msgs){
            if (msg.getDetail().contains('Cannot find quote line with the specified Quote Line ID')) b = true;
        }
        system.assert(b);

    }
    private static testmethod void test_errorInvalidIdInSave()
    {
        query();
        
        test.startTest();
    
        List<SBQQ__QuoteLine__c> qlList = new list<sbqq__quoteline__c>();
        sbqq__quoteline__c dp1 = createQuoteLine(quoteId, createProduct('License1', 'LIC-01-01', 'A', phDP, 'License', '', 100.00), 1, 'Perpetual License/Maint.');
        qlList.add(dp1);
        
        id quoteLineId = dp1.id;
        
        //Call the page 
        Test.setCurrentPageReference(new PageReference('Page.ApplySalesCredits'));
        ApexPages.currentpage().getParameters().put('id',quoteId);        
     	ApplySalesCreditsController cont = new ApplySalesCreditsController();   
        PageReference page = cont.doSave();

        test.stopTest();
        
        List<Apexpages.Message> msgs = ApexPages.getMessages();
        boolean b = false;
        for(Apexpages.Message msg:msgs){
            if (msg.getDetail().contains('No sales credits')) b = true;
        }
        system.assert(b);
		cont.DoCancel();
    }
    private static testmethod void test_getIt(){
        test.startTest();
        query();
     	//ApplySalesCreditsController.getIt();
        test.stopTest();
    }
*/
    private static id opptyId = null;
	private static id endUserId = null;
    private static id contactId = null;
    private static id stateId = null;
    private static id countryId = null;
    private static id quoteId = null;
    private static id pricebookId = null;
    private static id pricebookEntryId = null;
    private static id partnerId = null;
    private static id distiId = null;
	private static id productId = null;
    private static id phDP = null;
    private static id phOI = null;
    private static id phIM = null;
    private static id phPM = null;
    private static id prodGroupId = null;
        
    @testsetup
    private static void setup()
    {
        string currencyCode = 'USD';
        
        Country__c ctry = testGenerateData_Q2c.createCountry('United states');
        insert ctry;
        countryId = ctry.id;
        
        State__c s = testGenerateData_Q2C.createState('Oklahoma', countryId);    
        insert s;
        stateId = s.id;

          List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', true));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CPQQuoteTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TransferSRCResponseTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingLocationTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingProductTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Account_Territory_Assignment', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contract', false));
        upsert switches;
        
                
        Account enduser = TestGenerateData_Q2C.createAccount('end user account', '123 main', 'Mustang', stateId, '73064', countryId, 'EU100');
        insert enduser;
        endUserId = enduser.id;
        
        Contact c = TestGenerateData_Q2C.createContact('Bob', 'Smith', enduserId);
        insert c;
        contactId = c.id;
		OpportunityLineItemTriggerHandler.lineitemtrigger=true;
        Opportunity o = TestGenerateData_Q2C.createopportunity('TestOpp1', endUserId);
        o.CurrencyIsoCode = currencyCode;
        o.Type='New Business';
		insert o;
        opptyId = o.id;

        Pricebook2 pb = TestGenerateData_Q2C.createPricebook(currencyCode + ' PRICE LIST',currencyCode, True, true);
        insert pb;
        pricebookId = pb.id;
		test.startTest();
        SBQQ__Quote__c q = TestGenerateData_Q2C.createCPQQuote(opptyId, endUserId, partnerId, distiId, contactId, 'Draft',
                                                               endUserId, contactId, endUserId, contactId, endUserId, contactId,
                                                               pricebookId, true);
        q.currencyIsoCode = currencyCode;
        insert q;
        quoteId = q.id;

        Product_Group__c pg = new product_group__c(name = 'TestGroup', name__c = 'TestGroup', isactive__c = true);
        insert pg;
        prodGroupId = pg.id;
        
        List<Product_Hierarchy__c> phList = new List<Product_Hierarchy__c>();
        phList.add(TestGenerateData_Q2C.createProductHierarchy('Data Protection', 0, 0, 0, 'DPHierarchy', 'DPSegment', 'DPGroup', pg.id));
        phList.add(TestGenerateData_Q2C.createProductHierarchy('Identity and Security Management', 0, 0, 0, 'OIHierarchy', 'OISegment', 'OIGroup', pg.id));
        phList.add(TestGenerateData_Q2C.createProductHierarchy('Information Management', 0, 0, 0, 'IMHierarchy', 'IMSegment', 'IMGroup', pg.id));
        phList.add(TestGenerateData_Q2C.createProductHierarchy('Platform Management', 0, 0, 0, 'PMHierarchy', 'PMSegment', 'P<Group', pg.id));
        insert phList;
        for (Product_Hierarchy__c ph : phList)
        {
            system.debug('*** ldw product hierarchy ' + ph);
            
            if (ph.business_unit__c.startswith('Data Protection')) phDP = ph.id;
        	else if (ph.business_unit__c.startswith('Identity')) phOI = ph.id;
        	else if (ph.business_unit__c.startswith('Information')) phIM = ph.id;
        	else if (ph.business_unit__c.startswith('Platform')) phPM = ph.id;      
        }
		test.stopTest();
		system.debug('*** ldw phDp ' + phDp);
		system.debug('*** ldw phOI ' + phOI);
		system.debug('*** ldw phIM ' + phIM);
		system.debug('*** ldw phPM ' + phPM);
        
    }
    
	public static void query()
    {
        string currencyCode = 'USD';
        country__c c = [select id, name from country__c where name = 'United States' limit 1];
        countryId = c.id;
        
        State__c s = [select id, name, val__c from state__c where name = 'Oklahoma' and country__c = :countryId limit 1];
        stateId = s.id;
        
        Account enduser = [select id from account where name = 'end user account' limit 1];
        endUserId = enduser.id;
        
        Contact t = [select id from contact where firstname = 'Bob' and lastname = 'Smith' and accountid = :enduserid limit 1];
        contactId = t.id;

        Opportunity o = [select id from opportunity where accountid = :endUserId limit 1];
        opptyId = o.id;

        Pricebook2 pb = [select id from pricebook2 where name = 'USD PRICE LIST' limit 1];
        pricebookId = pb.id;
		//test.startTest();
        SBQQ__Quote__c q = [select id from sbqq__quote__c where SBQQ__Account__c = :enduserid limit 1];
        quoteId = q.id;

        Product_Group__c pg = [select id from product_group__c where name = 'TestGroup' limit 1];
        prodGroupId = pg.id;
        
        for (Product_Hierarchy__c ph : [select id, Business_Unit__c from product_hierarchy__c where assignment_sales_team__c = :prodGroupId])
        {   
            if (ph.business_unit__c.startswith('Data Protection')) phDP = ph.id;
        	else if (ph.business_unit__c.startswith('Identity')) phOI = ph.id;
        	else if (ph.business_unit__c.startswith('Information')) phIM = ph.id;
        	else if (ph.business_unit__c.startswith('Platform')) phPM = ph.id;      
        }
        //test.stopTest();
    }
    
    public static id createProduct(string prdName, string prdCode, string prdClass, id phId, string prdFamily, string specialEx, decimal price)
    {
        //License, Maintenance, Professional Services, Subscription
        //A, B, C, D, E, F, G
        Product2 prdA = TestGenerateData_Q2C.createProduct(prdName, prdCode, prdClass, phId, prdFamily, specialEx);
        insert prdA;
        prdA.Family = prdFamily;	// For some reason the family keeps resetting to License.
        update prdA;
        productid = prda.id;
        
        system.debug('*** ldw createproduct ' + pricebookId + ', ' + prdA.id);
        
        PricebookEntry pe = TestGenerateData_Q2C.createStandardPricebookEntry(prdA.id, price);
        insert pe;
        PricebookEntry pE1 = TestGenerateData_Q2C.createCustomPricebookEntry(pricebookId, prdA.id, price);
        insert pe1;
        pricebookEntryId = pe1.id;
        
        return prdA.id;
    }
    
    public static SBQQ__QuoteLine__c createQuoteLine(id qId, id prdId, integer qty, string lineType)
    {
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = qId;
        ql.SBQQ__Product__c = prdId;
        ql.SBQQ__Quantity__c = qty;
        ql.quote_line_type__c = lineType;
        
        return ql;
    }
    
    private static testmethod void test1()
    {
        query();
        test.startTest();
        List<SBQQ__QuoteLine__c> qlList = new list<sbqq__quoteline__c>();
        sbqq__quoteline__c dp1 = createQuoteLine(quoteId, createProduct('License1', 'LIC-01-01', 'A', phDP, 'License', '', 100.00), 1, 'Perpetual License/Maint.');
        qlList.add(dp1);
        sbqq__quoteline__c dp2 = createQuoteLine(quoteId, createProduct('License2', 'LIC-02-02', 'A', phDP, 'License', '', 200.00), 2, 'Perpetual License/Maint.');
        qlList.add(dp2);
        sbqq__quoteline__c pm1 = createQuoteLine(quoteId, createProduct('License3', 'LIC-03-03', 'A', phPM, 'License', '', 300.00), 3, 'Perpetual License/Maint.');
        qlList.add(pm1);
       	insert qlList;

        id quoteLineId = dp1.id;
         
        User u = TestGenerateData.createUser();
        Product_sales_Credit__c c = new Product_Sales_Credit__c();
        c.Sales_Credit_User__c = u.id;
        c.Quote_Line__c = quoteLineId;
        c.Sales_Credit_Team__c = 'Non-Core';
        c.Sales_Credit_Split__c = 100.0;
        c.Rep_Type__c = 'Account Manager';
        insert c;
		      
        //Call the page 
        Test.setCurrentPageReference(new PageReference('Page.ApplySalesCredits'));
        ApexPages.currentpage().getParameters().put('id',quoteLineId);        
     	ApplySalesCreditsController cont = new ApplySalesCreditsController();   
        
        //The quote has 3 lines but only 2 are of the same BU, page should have the 1 other line in the same BU
        system.assert(cont.quoteLines != null && cont.quoteLines.size() == 1, 'Page should only have 1 quote line.');
        
        cont.doSave();
        
        test.stopTest();
        
        //Assert some stuff
        for (sbqq__quoteLine__c l : [Select id, SBQQ__Number__c, name, sbqq__productcode__c, Product_Business_Unit__c, sbqq__quantity__c, sbqq__nettotal__c, 
                                         (select id, Name, sales_comp_type__c, Sales_Credit_Split__c, rep_type__c,
                                          sales_credit_team__c, sales_credit_user__c, sales_credit_user__r.full_name__c
                                          from Product_Sales_Credits__r)
                                     from sbqq__quoteLine__c 
                                     where sbqq__quote__c = :quoteId])
        {
            if (l.sbqq__quantity__c == 1 || l.sbqq__quantity__c == 2)
            {
            	//Should have 2 assignments
            	//system.assert(l.product_sales_credits__r != null && l.product_sales_Credits__r.size() == 2, 'Lines 1 & 2 should have 2 sales credit assignments');   
            }
            else if (l.sbqq__quantity__c == 3)
            {
            	//Should have the 1 original assignment
            	//system.assert(l.product_sales_credits__r != null && l.product_sales_Credits__r.size() == 1, 'Line 3 should have 1 sales credit assignment');  
            }
            else
            {
                //system.assert(false, 'Quote line quantity isnt one of the three I created.');
            }
        }    
        
        
    }

   private static testmethod void test2()
    {
        query();
        
        test.startTest();
    
        List<SBQQ__QuoteLine__c> qlList = new list<sbqq__quoteline__c>();
        sbqq__quoteline__c dp1 = createQuoteLine(quoteId, createProduct('License1', 'LIC-01-01', 'A', phDP, 'License', '', 100.00), 1, 'Perpetual License/Maint.');
        qlList.add(dp1);
        sbqq__quoteline__c dp2 = createQuoteLine(quoteId, createProduct('License2', 'LIC-02-02', 'A', phDP, 'License', '', 200.00), 2, 'Perpetual License/Maint.');
        qlList.add(dp2);
        sbqq__quoteline__c pm1 = createQuoteLine(quoteId, createProduct('License3', 'LIC-03-03', 'A', phPM, 'License', '', 300.00), 3, 'Perpetual License/Maint.');
        qlList.add(pm1);
       	insert qlList;

        id quoteLineId = dp1.id;
        
        //Call the page 
        Test.setCurrentPageReference(new PageReference('Page.ApplySalesCredits'));
        ApexPages.currentpage().getParameters().put('id',quoteLineId);        
     	ApplySalesCreditsController cont = new ApplySalesCreditsController();   
        cont.doCancel();
        
        test.stopTest();
    }
 
    private static testmethod void test_errorNoId()
    {
        query();
        
        test.startTest();
    
        List<SBQQ__QuoteLine__c> qlList = new list<sbqq__quoteline__c>();
        sbqq__quoteline__c dp1 = createQuoteLine(quoteId, createProduct('License1', 'LIC-01-01', 'A', phDP, 'License', '', 100.00), 1, 'Perpetual License/Maint.');
        qlList.add(dp1);
        sbqq__quoteline__c dp2 = createQuoteLine(quoteId, createProduct('License2', 'LIC-02-02', 'A', phDP, 'License', '', 200.00), 2, 'Perpetual License/Maint.');
        qlList.add(dp2);
        sbqq__quoteline__c pm1 = createQuoteLine(quoteId, createProduct('License3', 'LIC-03-03', 'A', phPM, 'License', '', 300.00), 3, 'Perpetual License/Maint.');
        qlList.add(pm1);
       	insert qlList;
       
        id quoteLineId = dp1.id;
        
        //Call the page 
        Test.setCurrentPageReference(new PageReference('Page.ApplySalesCredits'));
        ApexPages.currentpage().getParameters().put('id',null);        
     	ApplySalesCreditsController cont = new ApplySalesCreditsController();   

        test.stopTest();
        
        List<Apexpages.Message> msgs = ApexPages.getMessages();
        boolean b = false;
        for(Apexpages.Message msg:msgs){
            if (msg.getDetail().contains('Quote Line ID is missing')) b = true;
        }
        system.assert(b);
    } 

    private static testmethod void test_errorInvalidId()
    {
        query();
        
        test.startTest();
    
        List<SBQQ__QuoteLine__c> qlList = new list<sbqq__quoteline__c>();
        sbqq__quoteline__c dp1 = createQuoteLine(quoteId, createProduct('License1', 'LIC-01-01', 'A', phDP, 'License', '', 100.00), 1, 'Perpetual License/Maint.');
        qlList.add(dp1);
        sbqq__quoteline__c dp2 = createQuoteLine(quoteId, createProduct('License2', 'LIC-02-02', 'A', phDP, 'License', '', 200.00), 2, 'Perpetual License/Maint.');
        qlList.add(dp2);
        sbqq__quoteline__c pm1 = createQuoteLine(quoteId, createProduct('License3', 'LIC-03-03', 'A', phPM, 'License', '', 300.00), 3, 'Perpetual License/Maint.');
        qlList.add(pm1);
       	insert qlList;
        
        id quoteLineId = dp1.id;
        
        //Call the page 
        Test.setCurrentPageReference(new PageReference('Page.ApplySalesCredits'));
        ApexPages.currentpage().getParameters().put('id',quoteId);        
     	ApplySalesCreditsController cont = new ApplySalesCreditsController();   

        test.stopTest();
        
        List<Apexpages.Message> msgs = ApexPages.getMessages();
        boolean b = false;
        for(Apexpages.Message msg:msgs){
            if (msg.getDetail().contains('Cannot find quote line with the specified Quote Line ID')) b = true;
        }
        system.assert(b);

    }   
    
    private static testmethod void test_errorInvalidIdInSave()
    {
        query();
        
        test.startTest();
    
        List<SBQQ__QuoteLine__c> qlList = new list<sbqq__quoteline__c>();
        sbqq__quoteline__c dp1 = createQuoteLine(quoteId, createProduct('License1', 'LIC-01-01', 'A', phDP, 'License', '', 100.00), 1, 'Perpetual License/Maint.');
        qlList.add(dp1);
        sbqq__quoteline__c dp2 = createQuoteLine(quoteId, createProduct('License2', 'LIC-02-02', 'A', phDP, 'License', '', 200.00), 2, 'Perpetual License/Maint.');
        qlList.add(dp2);
        sbqq__quoteline__c pm1 = createQuoteLine(quoteId, createProduct('License3', 'LIC-03-03', 'A', phPM, 'License', '', 300.00), 3, 'Perpetual License/Maint.');
        qlList.add(pm1);
       	insert qlList;
        
        id quoteLineId = dp1.id;
        
        //Call the page 
        Test.setCurrentPageReference(new PageReference('Page.ApplySalesCredits'));
        ApexPages.currentpage().getParameters().put('id',quoteId);        
     	ApplySalesCreditsController cont = new ApplySalesCreditsController();   
        PageReference page = cont.doSave();

        test.stopTest();
        
        List<Apexpages.Message> msgs = ApexPages.getMessages();
        boolean b = false;
        for(Apexpages.Message msg:msgs){
            if (msg.getDetail().contains('No sales credits')) b = true;
        }
        system.assert(b);

    }    

}