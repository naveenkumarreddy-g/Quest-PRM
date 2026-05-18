@isTest (seealldata=false)
public with sharing class RenewalAutomationTest {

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
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', false));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contract', true));
        insert switches;
                     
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

        Contract contr = new Contract(Name = 'testContr', AccountId = enduser.id, Type__c = 'Other', Renewal_Automation_Enabled__c=true, endDate= date.today().adddays(100));
        insert contr;

        SBQQ__Quote__c q = TestGenerateData_Q2C.createCPQQuote(opptyId, endUserId, partnerId, distiId, contactId, 'Draft',
                                                               endUserId, contactId, endUserId, contactId, endUserId, contactId,
                                                               pricebookId, true);
        q.currencyIsoCode = currencyCode;
        q.Effective_Through_End_Date__c = date.today().adddays(+1);
        q.SBQQ__Type__c = 'Renewal';
        q.PSO_Agreement__c = contr.id;
        q.Quote_Comments__c = 'abc';
        insert q;
        quoteId = q.id;
    }
    
    private static testmethod void test1()
    {
        //Create test records
        setup('USD');

        test.startTest();

        RenewalAutomationScheduler rb = new RenewalAutomationScheduler();
        SchedulableContext c;
        rb.execute(c);
        
        Test.stopTest();
    }

    private static testmethod void testForecastbatch() {
        test.startTest();
        RenewalAutomation.createForecastBatch();
        Test.stopTest();
    }

    private static testmethod void testQueuebatch() {
        test.startTest();
        RenewalAutomation ra = new RenewalAutomation();
        ra.startQueueBatch();
        Test.stopTest();
    }

    private static testmethod void testBatchClassMap() {
        test.startTest();
        RenewalAutomation ra = new RenewalAutomation();
		Map<String,Id> classmap = ra.batchClassMap;
        Test.stopTest();
    }
    
    private static testmethod void testForecastQueuebatch() {
        test.startTest();
        RenewalAutomation ra = new RenewalAutomation();
        ra.startForecastQueueBatch();
        Test.stopTest();
    }

    private static testmethod void testContractsReadyCount() {
        RenewalAutomation ra = new RenewalAutomation();
        Integer cnt = ra.queryContractsReadyCount();
        System.assert(cnt != null);
    }

    private static testmethod void testContractForecastReadyCount() {
        RenewalAutomation ra = new RenewalAutomation();
        Integer cnt = ra.getContractForecastReadyCount();
        System.assert(cnt != null);
    }

    private static testmethod void createSingleBatchTest() {
        setup('USD');
        test.startTest();
        Contract ctr = [SELECT Id FROM Contract LIMIT 1];
        try{RenewalAutomation.createSingleBatch(ctr.Id);}catch(Exception e){}
        RenewalAutomation ra = new RenewalAutomation();
        ra.getForecastAutomationQuery();
        RenewalAutomation.getEligibleContractIds();
        Test.stopTest();
    }
    
    private static testmethod void createSingleBatchTest2() {
        setup('USD');
        test.startTest();
        Contract ctr = [SELECT Id FROM Contract LIMIT 1];
        try{RenewalAutomation.createSingleBatch(ctr.Id, true);}catch(Exception e){}
        Test.stopTest();
    }
    
    
    private static testmethod void createSingleBatchTest3() {
        setup('USD');
        test.startTest();
        Contract ctr = [SELECT Id FROM Contract LIMIT 1];
        try{RenewalAutomation.createBatchForContracts(new Set<Id>{ctr.Id}, true);}catch(Exception e){}
        Test.stopTest();
    }


}