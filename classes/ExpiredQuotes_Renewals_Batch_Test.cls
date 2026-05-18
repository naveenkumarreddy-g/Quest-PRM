@istest(SeeAllData=false)
public class ExpiredQuotes_Renewals_Batch_Test {
    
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
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));        // if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));      // if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', false));  // if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));      // if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));    // Skip contact role validation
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
        q.Effective_Through_End_Date__c = date.today().adddays(+1);
        q.SBQQ__Type__c = 'Renewal';
        insert q;
        quoteId = q.id;
     
    }
    
    private static testmethod void test_exiredQuote_minus91_nonprimary()
    {
        //Create test records
        setup('USD');

        test.startTest();

        Trigger_Switch__c settings = Trigger_Switch__c.getInstance('Product Sales Credit');
        settings.Trigger_Function__c = false;
        update settings;
        
        sbqq__quote__c q = [select id, effective_through_end_date__c from sbqq__quote__c where id = :quoteid limit 1];
        q.Effective_Through_End_Date__c = date.today().adddays(-181);
        q.sbqq__primary__c = false;
        update q;
            
        ExpiredQuotes_Renewals_Scheduler rb = new ExpiredQuotes_Renewals_Scheduler();
        SchedulableContext c;
        rb.execute(c);
        
        Test.stopTest();
     
        opportunity o = [select id, stagename, Lost_Reason__c from opportunity where id = :opptyId limit 1 ];
        system.debug('*** ldw nonprimary - oppty: ' + o.stagename + ', ' + o.Lost_Reason__c);
        system.assert(o != null && o.stagename != 'Closed Lost' && o.Lost_Reason__c != 'Other', 'oppty is not closed when its the non primary quote');
        
        q = [select id, sbqq__status__c, Lost_Revenue_Reason__c from sbqq__quote__c where id = :q.id];        
        system.debug('*** ldw nonprimary - quote: ' + q.sbqq__status__c + ', ' + q.Lost_Revenue_Reason__c);
        system.assert(q != null && q.sbqq__status__c == '7 - Cancelled' && q.Lost_Revenue_Reason__c == 'System Automated Loss', 'quote is closed when its the non primary quote');
    }
    
    private static testmethod void test_exiredQuote_minus91_nonprimarynoOppty()
    {
        //Create test records
        setup('USD');

        test.startTest();

        Trigger_Switch__c settings = Trigger_Switch__c.getInstance('Product Sales Credit');
        settings.Trigger_Function__c = false;
        update settings;
        
        sbqq__quote__c q = [select id, sbqq__opportunity2__c, effective_through_end_date__c from sbqq__quote__c where id = :quoteid limit 1];
        q.Effective_Through_End_Date__c = date.today().adddays(-181);
        q.sbqq__primary__c = false;
        q.SBQQ__Opportunity2__c = null;
        update q;
            
        ExpiredQuotes_Renewals_Scheduler rb = new ExpiredQuotes_Renewals_Scheduler();
        SchedulableContext c;
        rb.execute(c);
        
        Test.stopTest();
     
        opportunity o = [select id, stagename, Lost_Reason__c from opportunity where id = :opptyId limit 1 ];
        system.debug('*** ldw nonprimary - oppty: ' + o.stagename + ', ' + o.Lost_Reason__c);
        system.assert(o != null && o.stagename != 'Closed Lost' && o.Lost_Reason__c != 'Other', 'oppty is not closed when its the non primary quote');
        
        q = [select id, sbqq__status__c, Lost_Revenue_Reason__c from sbqq__quote__c where id = :q.id];        
        system.debug('*** ldw nonprimary - quote: ' + q.sbqq__status__c + ', ' + q.Lost_Revenue_Reason__c);
        system.assert(q != null && q.sbqq__status__c == '7 - Cancelled' && q.Lost_Revenue_Reason__c == 'System Automated Loss', 'quote is closed when its the non primary quote');
    }
    
    private static testmethod void test_exiredQuote_minus91_primary()
    {
        //Create test records
        setup('USD');

        test.startTest();

        Trigger_Switch__c settings = Trigger_Switch__c.getInstance('Product Sales Credit');
        settings.Trigger_Function__c = false;
        update settings;
        
        sbqq__quote__c q = [select id, effective_through_end_date__c from sbqq__quote__c where id = :quoteid limit 1];
        q.Effective_Through_End_Date__c = date.today().adddays(-181);
        q.sbqq__primary__c = true;
        update q;
            
        ExpiredQuotes_Renewals_Scheduler rb = new ExpiredQuotes_Renewals_Scheduler();
        SchedulableContext c;
        rb.execute(c);
        
        Test.stopTest();
     
        opportunity o = [select id, stagename, Lost_Reason__c from opportunity where id = :opptyId limit 1 ];
        system.debug('*** ldw primary - oppty: ' + o.stagename + ', ' + o.Lost_Reason__c);
        
        system.assert(o != null && o.stagename == 'Closed Lost' && o.Lost_Reason__c == 'Other', 'oppty should have been closed');
    }
    
    private static testmethod void test_exiredQuote_yesterday()
    {
        //Create test records
        setup('USD');

        test.startTest();

        Trigger_Switch__c settings = Trigger_Switch__c.getInstance('Product Sales Credit');
        settings.Trigger_Function__c = false;
        update settings;
        
        sbqq__quote__c q = [select id, effective_through_end_date__c from sbqq__quote__c where id = :quoteid limit 1];
        q.Effective_Through_End_Date__c = date.today().adddays(-1);
        update q;
            
        ExpiredQuotes_Renewals_Scheduler rb = new ExpiredQuotes_Renewals_Scheduler();
        SchedulableContext c;
        rb.execute(c);
        
        Test.stopTest();
     
        opportunity o = [select id, stagename, Lost_Reason__c from opportunity where id = :opptyId limit 1 ];
        
        system.assert(o != null && o.stagename != 'Closed Lost' && o.Lost_Reason__c != 'Other', 'oppty should NOT have been closed');
    }
    
}