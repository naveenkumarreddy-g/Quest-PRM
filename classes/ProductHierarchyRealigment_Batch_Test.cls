@istest(seealldata=false)
public class ProductHierarchyRealigment_Batch_Test {

    private static id opptyId = null;
	private static id endUserId = null;
    private static id contactId = null;
    private static id stateId = null;
    private static id countryId = null;
    private static id quoteId = null;
    private static id pricebookId = null;
    private static id partnerId = null;
    private static id distiId = null;
	private static id productId = null;
    private static id phDP = null;
    private static id phOI = null;
    private static id phIM = null;
    private static id phPM = null;
    

    private static void setup(string currencyCode)
    {
        Country__c ctry = testGenerateData_Q2c.createCountry('United States');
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
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', false));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', false));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CPQQuoteTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', true));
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

        Product_Group__c pg = new Product_Group__c(name = 'SomeGroup', isactive__c = true);
        insert pg;
        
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
    
    public static id createProduct(string prdName, string prdCode, string prdClass, id phId, string prdFamily, string specialEx, decimal price)
    {
        //License, Maintenance, Professional Services, Subscription
        //A, B, C, D, E, F, G
        Product2 prdA = TestGenerateData_Q2C.createProduct(prdName, prdCode, prdClass, phId, prdFamily, specialEx);
        insert prdA;
        prdA.Family = prdFamily;	// For some reason the family keeps resetting to License.
        update prdA;
        
        system.debug('*** ldw createproduct ' + pricebookId + ', ' + prdA.id);
        
        PricebookEntry pe = TestGenerateData_Q2C.createStandardPricebookEntry(prdA.id, price);
        insert pe;
        PricebookEntry pE1 = TestGenerateData_Q2C.createCustomPricebookEntry(pricebookId, prdA.id, price);
        insert pe1;
                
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
    
    private static testmethod void test_queries()
    {
        setup('USD');
        
        test.starttest();
        
        productHierarchyRealignment_Batch.getMaintForwardMaintQuotes();
        productHierarchyRealignment_Batch.getCPQQuotesByQuery(' id = \'' + quoteId + '\' ');
        producthierarchyrealignment_batch.dummy();
        
        test.stoptest();
    }
    
    private static testmethod void test_general()
    {
        //Create test records
        setup('USD');
        
        test.startTest();

        List<SBQQ__QuoteLine__c> qlList = new List<SBQQ__QuoteLine__c>();
        qlList.add(createQuoteLine(quoteId, createProduct('License1', 'LIC-01-01', 'A', phDP, 'License', '', 100.00), 1, 'Perpetual License/Maint.'));
        qlList.add(createQuoteLine(quoteId, createProduct('License2', 'LIC-01-02', 'A', phDP, 'License', '', 200.00), 1, 'Perpetual License/Maint.'));
		insert qlList;

        set<id> quoteIdset = new set<id>();
        quoteIdSet.add(quoteId);
        ProductHierarchyRealignment_Batch.createBatch_general(quoteIdset);

        test.stopTest();
        
        //Nothing to assert just verify code coverage on the return
    }
    
    private static testmethod void test_MaintForwardMaint()
    {
        //Create test records
        setup('USD');
        
        test.startTest();

        List<SBQQ__QuoteLine__c> qlList = new List<SBQQ__QuoteLine__c>();
        qlList.add(createQuoteLine(quoteId, createProduct('License1', 'LIC-01-01', 'A', phDP, 'License', '', 100.00), 1, 'Perpetual License/Maint.'));
        qlList.add(createQuoteLine(quoteId, createProduct('License2', 'LIC-01-02', 'A', phDP, 'License', '', 200.00), 1, 'Perpetual License/Maint.'));
		insert qlList;

        ProductHierarchyRealignment_Batch.testId = quoteId;
        ProductHierarchyRealignment_Batch.createBatch_maint_forwardmaint();

        test.stopTest();
        
        //Nothing to assert just verify code coverage on the return
    }    
    

    private static testmethod void test_ByQuery()
    {
        //Create test records
        setup('USD');
        
        test.startTest();

        List<SBQQ__QuoteLine__c> qlList = new List<SBQQ__QuoteLine__c>();
        qlList.add(createQuoteLine(quoteId, createProduct('License1', 'LIC-01-01', 'A', phDP, 'License', '', 100.00), 1, 'Perpetual License/Maint.'));
        qlList.add(createQuoteLine(quoteId, createProduct('License2', 'LIC-01-02', 'A', phDP, 'License', '', 200.00), 1, 'Perpetual License/Maint.'));
		insert qlList;

        ProductHierarchyRealignment_Batch.createBatch_query('id = \'' + quoteId + '\' ');
        
        test.stopTest();
        
        //Nothing to assert just verify code coverage on the return
    }        
}