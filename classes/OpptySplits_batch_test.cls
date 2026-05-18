@istest(seealldata=false)
public class OpptySplits_batch_test {

    //
    @testsetup
    private static void setup()
    {
        Country__c ctry = testGenerateData_Q2c.createCountry('United states');
        insert ctry;
        
        State__c s = testGenerateData_Q2C.createState('Oklahoma', ctry.id);    
        insert s;
        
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
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Account_Territory_Assignment', false));
        upsert switches;
        
        Account enduser = TestGenerateData_Q2C.createAccount('end user account', '123 main', 'Mustang', s.id, '73064', ctry.id, 'EU100');
        insert enduser;
        
        Contact c = TestGenerateData_Q2C.createContact('Bob', 'Smith', enduser.id);
        insert c;

        Opportunity o = TestGenerateData_Q2C.createopportunity('TestOpp1', enduser.id);
		insert o;

        Pricebook2 pb = TestGenerateData_Q2C.createPricebook('USD' + ' PRICE LIST', 'USD', True, true);
        insert pb;

        SBQQ__Quote__c q = TestGenerateData_Q2C.createCPQQuote(o.id, enduser.id, null, null, c.id, 'Draft',
                                                               enduser.id, c.id, enduser.id, c.id, enduser.id, c.id,
                                                               pb.id, true);
        insert q;

        Product_Group__c pg = new product_group__c(name = 'TestGroup', name__c = 'TestGroup', isactive__c = true);
        insert pg;
        
        Product_Hierarchy__c ph = TestGenerateData_Q2C.createProductHierarchy(2, 0, 0, 0, 'IMHierarchy', 'IMSegment', 'IMGroup', pg.id);
        insert ph;
        
        createProduct(pb.id, 'License1', 'LIC-01-01', 'A', ph.id, 'License', '', 100.00);

    }
    
    public static id createProduct(id pricebookId, string prdName, string prdCode, string prdClass, id phId, string prdFamily, string specialEx, decimal price)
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
    
    private static void setup2() {
        //Turn off triggers for splits & bookings value setting
		executionFlowUtility.doNotFireTrigger = true;
            
        Trigger_Switch__c ts = [select Trigger_Function__c from trigger_switch__c where name = 'OpportunityHandlerLineItem' limit 1];
        ts.trigger_function__c = true;
        update ts;
        
        product2 p = [select id from product2 where name = 'License1' limit 1];
        sbqq__quote__c q = [select id from sbqq__quote__c where sbqq__account__r.name = 'end user account' limit 1];
        sbqq__quoteline__c ql = new SBQQ__QuoteLine__c(sbqq__quote__c = q.id, SBQQ__Product__c = p.id, SBQQ__Quantity__c = 1, quote_line_type__c = 'Perpetual License/Maint.');
		insert ql;         

        ts.trigger_function__c = false;
        update ts;
    }
    
    private static testmethod void test_bookingsById()
    {
        test.startTest();
                
		setup2();
        
        opportunitylineitem oli = [select id, bookings_value__c, bookings_value_copy__c from opportunitylineitem
                                  where opportunity.account.name = 'end user account' limit 1];
        
        set<id> opptyLineIds = new set<id>();
        opptyLineIds.add(oli.id);
        opptySplits_batch.createBatch_bookingsByIds(opptyLineIds, 1);
        
        test.stoptest();        
    }
    
    private static testmethod void test_bookings()
    {
        test.startTest();
                
		setup2();
        
        opptySplits_batch.createBatch_bookings(1);
        
        test.stoptest();        
    }   
    
    private static testmethod void test_splitsById()
    {
        test.startTest();
                
		setup2();
        
        opportunity o = [select id from opportunity where account.name = 'end user account' limit 1];
        
        set<id> opptyIds = new set<id>();
        opptyIds.add(o.id);
        opptySplits_batch.createBatch_splitsByIds(opptyIds, 1);
        
        test.stoptest();        
    }    
    
    private static testmethod void test_splits()
    {
        test.startTest();
                
		setup2();
        
        opptySplits_batch.createBatch_splits(1);
        
        test.stoptest();        
    }     
    
    private static testmethod void test_full()
    {
        test.startTest();
                
		setup2();
        
        opptySplits_batch.createBatch_full(1);
        
        test.stoptest();        
    }     
    
    public static testmethod void test_scheduler() {
        Test.startTest();

			OpptySplits_Batch_Schedule arorder = new OpptySplits_Batch_Schedule();
        String sch = '0 30 * * * ?'; 
        System.schedule('OpptySplits_Batch_Schedule', sch, arorder);
        
        Test.stopTest();
    }  
}