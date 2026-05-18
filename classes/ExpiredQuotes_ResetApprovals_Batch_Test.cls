@istest(SeeAllData=false)
public class ExpiredQuotes_ResetApprovals_Batch_Test {
    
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
        q.ApprovalStatus__c = 'Pending';
        q.Effective_Through_End_Date__c = date.today().adddays(-1);
        q.SBQQ__Status__c = '2 - Approved by Mgmt';
        q.Internal_Comment__c = 'something';
        insert q;
        quoteId = q.id;

        User u = testGenerateData.createSalesOpUser();
        
        sbaa__Approver__c v = new sbaa__Approver__c();
        v.name = 'Test Approver';
        v.sbaa__User__c = u.id;
        insert v;
        
        SBAA__Approval__c app = new SBAA__Approval__c();
        app.cpq_quote__c = q.id;
        app.sbaa__approvalstep__c = 1;
        app.sbaa__status__c = 'Requested';
        app.sbaa__recordfield__c = 'CPQ_Quote__c';
        app.ownerid = u.id;
        app.sbaa__assignedto__c = u.id;
        insert app;        
    }
    
    private static testmethod void test_exiredQuote_minus8()
    {
        //Create test records
        setup('USD');

        test.startTest();

        Trigger_Switch__c settings = Trigger_Switch__c.getInstance('Product Sales Credit');
        settings.Trigger_Function__c = false;
        update settings;
        
        //Database.BatchableContext BC;
        //Clear_Territory_Flag_Batch b = new  Clear_Territory_Flag_Batch();
        //database.executeBatch(b,500);
        //ID myBatchJobIDTask = database.executebatch(b);
        
        sbqq__quote__c q = [select id, effective_through_end_date__c 
                            from sbqq__quote__c where id = :quoteId limit 1 ];        
        q.effective_through_end_date__c = date.today().adddays(-8);
        q.Bypass_Approval__c = true;
        q.Bypass_Approval_Date__c = Date.today();
        q.bypass_approval_user__c = userinfo.getuserid();
        q.SubmittedDate__c = Date.today();
        q.SubmittedUser__c = userInfo.getuserid();
        q.Quote_Approval_Date__c = date.today();
        update q;
        
        ExpiredQuotes_ResetApprovals_Scheduler rb = new ExpiredQuotes_ResetApprovals_Scheduler();
        SchedulableContext c;
        rb.execute(c);
        
        Test.stopTest();
     
        q = [select id, name, SBQQ__Status__c, ApprovalStatus__c, recordtypeid, bypass_approval__c, bypass_approval_date__c, bypass_approval_user__c,
                     submittedDate__c, submittedUser__c, Quote_Approval_Date__c, recordtype.developername, 
                     (select id, name, sbaa__status__c, sbaa__CommentsLong__c from approvals__r)
             from sbqq__quote__c where id = :quoteId limit 1 ];
        
        system.assert(q.ApprovalStatus__c == '' || q.ApprovalStatus__c == null, 'Approval status should be blank');
        system.assert(q.SBQQ__Status__c == 'Draft', 'Quote Status should be draft');
        system.assert(q.recordtype.developername == 'Quote', 'record type should be quote.');
        for (sbaa__approval__c a : q.approvals__r)
        {
            system.assert(a.sbaa__status__c == 'Rejected', 'Approval should be rejected');
        }
        
        system.assert(q.bypass_approval__c == false, 'bypass_approval__c not reset');
        system.assert(q.bypass_approval_date__c == null, 'bypass_approval_date__c not reset');
        system.assert(q.bypass_approval_user__c == null, 'bypass_approval_user__c not reset');
        system.assert(q.submittedDate__c == null, 'submittedDate__c not reset');
        system.assert(q.submittedUser__c == null, 'submittedUser__c not reset');
        system.assert(q.Quote_Approval_Date__c == null, 'Quote_Approval_Date__c not reset');
        
    }
    
    private static testmethod void test_exiredQuote_yesterday()
    {
        //Create test records
        setup('USD');

        test.startTest();

        Trigger_Switch__c settings = Trigger_Switch__c.getInstance('Product Sales Credit');
        settings.Trigger_Function__c = false;
        update settings;
        
        //Database.BatchableContext BC;
        //Clear_Territory_Flag_Batch b = new  Clear_Territory_Flag_Batch();
        //database.executeBatch(b,500);
        //ID myBatchJobIDTask = database.executebatch(b);
        
        ExpiredQuotes_ResetApprovals_Scheduler rb = new ExpiredQuotes_ResetApprovals_Scheduler();
        SchedulableContext c;
        rb.execute(c);
        
        Test.stopTest();
     
        sbqq__quote__c q = [select id, ApprovalStatus__c, SBQQ__Status__c, (select id, sbaa__status__c from approvals__r) 
                            from sbqq__quote__c where id = :quoteId limit 1 ];
        
        system.assert(q.ApprovalStatus__c == 'Pending', 'Approval status should be Pending');
        system.assert(q.SBQQ__Status__c == '2 - Approved by Mgmt', 'Quote Status should be 2 - Approved by Mgmt');
        for (sbaa__approval__c a : q.approvals__r)
        {
            system.assert(a.sbaa__status__c == 'Requested', 'Approval should be rejected');
        }
    }
    
    private static testmethod void test_unexpiredQuote()
    {
        //Create test records
        setup('USD');

        test.startTest();

        Trigger_Switch__c settings = Trigger_Switch__c.getInstance('Product Sales Credit');
        settings.Trigger_Function__c = false;
        update settings;
        
        //Database.BatchableContext BC;
        //Clear_Territory_Flag_Batch b = new  Clear_Territory_Flag_Batch();
        //database.executeBatch(b,500);
        //ID myBatchJobIDTask = database.executebatch(b);
        
        sbqq__quote__c q = [select id, effective_through_end_date__c 
                            from sbqq__quote__c where id = :quoteId limit 1 ];        
        q.effective_through_end_date__c = date.today().adddays(15);
        update q;
        
        ExpiredQuotes_ResetApprovals_Scheduler rb = new ExpiredQuotes_ResetApprovals_Scheduler();
        SchedulableContext c;
        rb.execute(c);
        
        Test.stopTest();
     
        q = [select id, ApprovalStatus__c, SBQQ__Status__c, (select id, sbaa__status__c from approvals__r) 
                            from sbqq__quote__c where id = :quoteId limit 1 ];
        
        system.assert(q.ApprovalStatus__c == 'Pending', 'Approval status should be Pending');
        system.assert(q.SBQQ__Status__c == '2 - Approved by Mgmt', 'Quote Status should be 2 - Approved by Mgmt');
        for (sbaa__approval__c a : q.approvals__r)
        {
            system.assert(a.sbaa__status__c == 'Requested', 'Approval should be rejected');
        }
    }

    private static testmethod void test_exiredQuote_minus8_status5()
    {
        //Create test records
        setup('USD');

        test.startTest();

        Trigger_Switch__c settings = Trigger_Switch__c.getInstance('Product Sales Credit');
        settings.Trigger_Function__c = false;
        update settings;
        
        //Database.BatchableContext BC;
        //Clear_Territory_Flag_Batch b = new  Clear_Territory_Flag_Batch();
        //database.executeBatch(b,500);
        //ID myBatchJobIDTask = database.executebatch(b);
        
        sbqq__quote__c q = [select id, effective_through_end_date__c 
                            from sbqq__quote__c where id = :quoteId limit 1 ];        
        q.effective_through_end_date__c = date.today().adddays(-8);
        q.ApprovalStatus__c = 'Approved';
        q.sbqq__status__c = '5 - Pending Order Creation';
        update q;
        
        ExpiredQuotes_ResetApprovals_Scheduler rb = new ExpiredQuotes_ResetApprovals_Scheduler();
        SchedulableContext c;
        rb.execute(c);
        
        Test.stopTest();
     
        q = [select id, ApprovalStatus__c, SBQQ__Status__c, (select id, sbaa__status__c from approvals__r) 
                            from sbqq__quote__c where id = :quoteId limit 1 ];
        
        system.assert(q.ApprovalStatus__c == 'Approved', 'Approval status should be Approved');
        system.assert(q.SBQQ__Status__c == '5 - Pending Order Creation', 'Quote Status should be 5 - Pending Order Creation');
        for (sbaa__approval__c a : q.approvals__r)
        {
            system.assert(a.sbaa__status__c == 'Requested', 'Approval should be Requested');
        }
    }
    
    private static testmethod void test_mixedCurrencies()
    {
        //Create test records
        setup('USD');

        test.startTest();

        Trigger_Switch__c settings = Trigger_Switch__c.getInstance('Product Sales Credit');
        settings.Trigger_Function__c = false;
        update settings;
        
        sbqq__quote__c q = [select id, currencyisocode, sbqq__primary__c 
                            from sbqq__quote__c where id = :quoteId limit 1 ];        
        q.Effective_Through_End_Date__c = date.today().adddays(-10);
        q.SBQQ__Primary__c = false;
        q.currencyIsoCode = 'GBP';
        update q;
        
        //Verify that quote is one currency oppty is other
        q = [select id, currencyisocode, sbqq__opportunity2__r.currencyisocode, prevent_approval__c, approvalstatus__c 
                            from sbqq__quote__c where id = :quoteId limit 1 ];  
        system.assert(q.currencyisocode == 'GBP' && q.sbqq__opportunity2__r.currencyisocode == 'USD', 'Currencies arent mixed');
        system.assert(q.Prevent_Approval__c == true, 'prevent approval should be set');
        system.assert(q.approvalstatus__c != null && q.approvalstatus__c != '', 'Approval status should not be blank.');
        
        Database.BatchableContext BC;
        ExpiredQuotes_ResetApprovals_Batch b = new  ExpiredQuotes_ResetApprovals_Batch();
        database.executeBatch(b,1);
        ID myBatchJobIDTask = database.executebatch(b);
        
        Test.stopTest();
     
        q = [select id, ApprovalStatus__c, SBQQ__Status__c, recordtype.developername, (select id, sbaa__status__c from approvals__r) 
                            from sbqq__quote__c where id = :quoteId limit 1 ];
        
        system.assert(q.ApprovalStatus__c == '' || q.ApprovalStatus__c == null, 'Approval status should be blank');
        system.assert(q.SBQQ__Status__c == 'Draft', 'Quote Status should be draft');
        system.assert(q.recordtype.developername == 'Quote', 'record type should be quote.');
        for (sbaa__approval__c a : q.approvals__r)
        {
            system.assert(a.sbaa__status__c == 'Rejected', 'Approval should be rejected');
        }
    }  
}