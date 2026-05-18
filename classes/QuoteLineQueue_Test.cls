@isTest(seealldata=false)
public class QuoteLineQueue_Test {

    //.
    @testsetup
    private static void setup()
    {
        Country__c ctry = testGenerateData_Q2c.createCountry('United states');
        ctry.Global_Geographic_Region__c = 'NAM';
        insert ctry;
        
        State__c s = testGenerateData_Q2C.createState('Oklahoma', ctry.id);    
        insert s;
        
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));        // if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));      // if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', true));  // if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));      // if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));    // Skip contact role validation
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
        
        list<string> codeSet = getRetriggerCodes();
        Quote_Line_Queue__c qq = new Quote_Line_Queue__c(QuoteId__c = q.id, QuoteLineIdList__c = '', status__c = codeset[0], Action__c = 'QL-Insert', SubAction__c = QuoteLineQueueHelper.EVENT_CREATE_FORECAST_GROUPS);
        insert qq;
        qq = new Quote_Line_Queue__c(QuoteId__c = q.id, QuoteLineIdList__c = '', status__c = codeset[0], Action__c = 'QL-Update', SubAction__c = QuoteLineQueueHelper.EVENT_CREATE_SALES_CREDIT);
        insert qq;
        
    }
    
    public static id createProduct(id pricebookId, string prdName, string prdCode, string prdClass, id phId, string prdFamily, string specialEx, decimal price)
    {
        //License, Maintenance, Professional Services, Subscription
        //A, B, C, D, E, F, G
        Product2 prdA = TestGenerateData_Q2C.createProduct(prdName, prdCode, prdClass, phId, prdFamily, specialEx);
        insert prdA;
        prdA.Family = prdFamily;  // For some reason the family keeps resetting to License.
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
        system.debug('*** ldw4 before ql create');
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        system.debug('*** ldw4 after ql create, before setting fields');
        ql.sbqq__quote__c = qId;
        ql.SBQQ__Product__c = prdId;
        ql.SBQQ__Quantity__c = qty;
        ql.quote_line_type__c = lineType;
        
        system.debug('*** ldw4 returning new ql before insert');
        return ql;
    }

    public static list<string> getRetriggerCodes() {
        list<string> ret = new list<string>();
        for (sb_constant__mdt mdt : [select value__c from sb_constant__mdt 
                                     where module_name__c = 'Quote Line Queue Worker - Retrigger'
                                     order by DeveloperName])
        {
            ret.add(mdt.value__c);
        }
        return ret;
    }   
    
    public static testmethod void Test1_scEvent() {
        
        test.starttest();

        sbqq__quote__c qt = [select id from sbqq__quote__c limit 1];
        product2 p = [select id from product2 where name = 'License1' limit 1];
        sbqq__quoteline__c ql = createQuoteLine(qt.id, p.id, 1, 'Perpetual License/Maint.');
		ql.ACV_Sales_Type__c = 'New';
        insert ql; 

        product_sales_credit__c psc = new product_sales_credit__c();
        psc.Quote_Line__c = ql.id;
        psc.Quote__c = qt.id;
        psc.Sales_Credit_Team__c = 'Core';
        psc.ACV_Type__c = 'New';
        psc.Sales_Credit_Split__c = 100;
        psc.Sales_Credit_User__c = userinfo.getuserid();
        insert psc;
        
        quote_line_queue__c q = new Quote_Line_Queue__c(QuoteId__c = qt.id, QuoteLineIdList__c = '', Action__c = 'QL-Update', SubAction__c = QuoteLineQueueHelper.EVENT_PROCESS_SALES_CREDITS);
        insert q;
            
        QuoteLineQueueHelper.platformEventProcessing = true;
        QuoteLineQueueHelper.platformEventErrorMap = new map<id, string>();
        QuoteLineQueueHelper.throwTestPlatformEventDMLError = true;
        EventBus.publish(new Sales_Credit_Trigger_Event__e(ActivityId__c = q.id, QuoteId__c = q.QuoteId__c, 
                                                                                           Action__c = q.Action__c, SubAction__c = q.SubAction__c));
                
        test.stoptest();
    }
    
    public static testmethod void Test1_qlEvent() {
        list<string> codeSet = getRetriggerCodes();
        string c = codeset[0];
        
        test.starttest();

        sbqq__quote__c qt = [select id from sbqq__quote__c limit 1];
        
        product2 p = [select id from product2 where name = 'License1' limit 1];
        sbqq__quoteline__c ql = createQuoteLine(qt.id, p.id, 1, 'Perpetual License/Maint.');
		ql.ACV_Sales_Type__c = 'New';
        insert ql;  
        
        quote_line_queue__c q = new Quote_Line_Queue__c(QuoteId__c = qt.id, QuoteLineIdList__c = '["' + ql.id + '"]', Action__c = 'QL-Insert', SubAction__c = QuoteLineQueueHelper.EVENT_CREATE_SALES_CREDIT);
        insert q;
            
        EventBus.publish(new Quote_Line_Trigger_Event__e(ActivityId__c = q.id, QuoteId__c = q.QuoteId__c, quotelineidlist__c = q.quotelineidlist__c,
                                                         Action__c = q.Action__c, SubAction__c = q.SubAction__c));
                
        ql.ACV_Sales_Type__c = 'Cross Sell';
        update ql;  
        
        QuoteLineQueueHelper.platformEventProcessing = true;
        QuoteLineQueueHelper.platformEventErrorMap = new map<id, string>();
        QuoteLineQueueHelper.throwTestPlatformEventDMLError = true;
        QuoteLineQueueHelper.handleSalesCreditCreationAsync(new set<id>{qt.id}, 'QL-Update');

        test.stoptest();
    }
    
    public static testmethod void Test1_qlEvent_RenewalSkip() {
        list<string> codeSet = getRetriggerCodes();
        string c = codeset[0];
        
        test.starttest();

        sbqq__quote__c qt = [select id from sbqq__quote__c limit 1];
        
        product2 p = [select id from product2 where name = 'License1' limit 1];
        sbqq__quoteline__c ql = createQuoteLine(qt.id, p.id, 1, 'Perpetual License/Maint.');
		ql.ACV_Sales_Type__c = 'New';
        insert ql;  
        
        quote_line_queue__c q = new Quote_Line_Queue__c(QuoteId__c = qt.id, QuoteLineIdList__c = '["' + ql.id + '"]', Action__c = 'QL-Insert', SubAction__c = 'Skipping this for rewnewal job');
        insert q;
            
        EventBus.publish(new Quote_Line_Trigger_Event__e(ActivityId__c = q.id, QuoteId__c = q.QuoteId__c, quotelineidlist__c = q.quotelineidlist__c,
                                                         Action__c = q.Action__c, SubAction__c = q.SubAction__c));
                
        ql.ACV_Sales_Type__c = 'Cross Sell';
        update ql;  
        
        test.stoptest();
    }
    
    public static testmethod void TestFail_scEvent() {
        test.starttest();

        sbqq__quote__c qt = [select id from sbqq__quote__c limit 1];
        
        quote_line_queue__c q = new Quote_Line_Queue__c(QuoteId__c = qt.id, QuoteLineIdList__c = '', Action__c = 'QL-Update', SubAction__c = QuoteLineQueueHelper.EVENT_PROCESS_SALES_CREDITS);
        insert q;
            
        QuoteLineQueueHelper.throwTestPlatformEventError = true;
        QuoteLineQueueHelper.platformEventProcessing = true;
        QuoteLineQueueHelper.platformEventErrorMap = new map<id, string>();
        EventBus.publish(new Sales_Credit_Trigger_Event__e(ActivityId__c = q.id, QuoteId__c = q.QuoteId__c, 
                                                                                           Action__c = q.Action__c, SubAction__c = q.SubAction__c));
                
        test.stoptest();
    }
    
    public static testmethod void TestFail_qlEvent() {
        test.starttest();

        sbqq__quote__c qt = [select id from sbqq__quote__c limit 1];
        
        product2 p = [select id from product2 where name = 'License1' limit 1];
        sbqq__quoteline__c ql = createQuoteLine(qt.id, p.id, 1, 'Perpetual License/Maint.');
		ql.ACV_Sales_Type__c = 'New';
        insert ql;  
        
        quote_line_queue__c q = new Quote_Line_Queue__c(QuoteId__c = qt.id, QuoteLineIdList__c = '["' + ql.id + '"]', Action__c = 'QL-Insert', SubAction__c = QuoteLineQueueHelper.EVENT_CREATE_SALES_CREDIT);
        insert q;
            
        QuoteLineQueueHelper.throwTestPlatformEventError = true;
        QuoteLineQueueHelper.platformEventProcessing = true;
        QuoteLineQueueHelper.platformEventErrorMap = new map<id, string>();
        EventBus.publish(new Quote_Line_Trigger_Event__e(ActivityId__c = q.id, QuoteId__c = q.QuoteId__c, quotelineidlist__c = q.quotelineidlist__c,
                                                         Action__c = q.Action__c, SubAction__c = q.SubAction__c));
                
        test.stoptest();
    }
    
    public static testmethod void TestFail_qEvent() {
        test.starttest();

        sbqq__quote__c qt = [select id from sbqq__quote__c limit 1];
        
        product2 p = [select id from product2 where name = 'License1' limit 1];
        sbqq__quoteline__c ql = createQuoteLine(qt.id, p.id, 1, 'Perpetual License/Maint.');
		ql.ACV_Sales_Type__c = 'New';
        insert ql;  
        
        quote_line_queue__c q = new Quote_Line_Queue__c(QuoteId__c = qt.id, QuoteLineIdList__c = '["' + ql.id + '"]', Action__c = 'QL-Insert', SubAction__c = QuoteLineQueueHelper.EVENT_CREATE_SALES_CREDIT);
        insert q;
        
        QuoteLineQueueHelper.throwTestPlatformEventError = true;
        QuoteLineQueueHelper.platformEventProcessing = true;
        QuoteLineQueueHelper.platformEventErrorMap = new map<id, string>();
        QuoteLineQueueHelper.handleSalesCreditCreationAsync(new set<id>{qt.id}, 'QL-Insert');
                
        test.stoptest();
    }
    
    public static testmethod void TestQueueable() {
        test.starttest();

		Quote_Line_Queue__c row = new Quote_Line_Queue__c(QuoteId__c = '000000000000000000', SubAction__c = QuoteLineQueueHelper.EVENT_PROCESS_SALES_CREDITS);
        insert row;
        
        System.enqueueJob(new QuoteLineQueueWorker(10));
        
        test.stoptest();
    }
}