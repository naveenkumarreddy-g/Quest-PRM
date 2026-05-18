@istest(seealldata=false)
public class LightningFlowHelper_Test {

    ///*....
    @testSetup static void setup() 
    {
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
                new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =false),
                new Trigger_Switch__c (Name='Asset',Trigger_Function__c  =false),
                new Trigger_Switch__c (Name='CPQQuoteTrigger',Trigger_Function__c  =false),
                new Trigger_Switch__c (Name='TransferSRCResponseTrigger',Trigger_Function__c  =false),
                new Trigger_Switch__c (Name='UserMappingLocationTrigger',Trigger_Function__c  =false),
                new Trigger_Switch__c (Name='UserMappingProductTrigger',Trigger_Function__c  =false),
                new Trigger_Switch__c (Name='Contract',Trigger_Function__c  =false),
                new Trigger_Switch__c (Name='Account_Territory_Assignment',Trigger_Function__c  =false),
                new Trigger_Switch__c (Name='CaseTrigger',Trigger_Function__c  =false)
                };
                    insert triggerSwitch;

        Account a = TestGenerateData.createAccount();
        Contact c = TestGenerateData.createContact(a.id);
        
        List<case> toIns = new list<case>();
        
        List<Support_Product__c> supportProducts = SCP_TestDataFactory.createSupportProducts();
        //SCP_TestDataFactory.createSupportProductAttributes(supportProducts);
        
        toIns.addall(SCP_TestDataFactory.getTechnicalSupportCases(a.Id, c.Id, 'API Test Case', 'Test Case Created In API', 'en_US', 'web', 'Level 1', 1, true));
        
        if (toIns != null && toIns.size() > 0)
            database.insert(toIns, false);
        
        Country__c ctry = testGenerateData_Q2c.createCountry('United states');
        ctry.Global_Geographic_Region__c = 'NAM';
        insert ctry;
        
        State__c s = testGenerateData_Q2C.createState('Oklahoma', ctry.id);    
        insert s;
        
        
        Account enduser = TestGenerateData_Q2C.createAccount('end user account', '123 main', 'Mustang', s.id, '73064', ctry.id, 'EU100');
        insert enduser;
        
        Contact c2 = TestGenerateData_Q2C.createContact('Bob', 'Smith', enduser.id);
        insert c2;

        Opportunity o = TestGenerateData_Q2C.createopportunity('TestOpp1', enduser.id);
        insert o;

        Pricebook2 pb = TestGenerateData_Q2C.createPricebook('USD' + ' PRICE LIST', 'USD', True, true);
        insert pb;

        SBQQ__Quote__c q = TestGenerateData_Q2C.createCPQQuote(o.id, enduser.id, null, null, c2.id, 'Draft',
                                                               enduser.id, c.id, enduser.id, c2.id, enduser.id, c2.id,
                                                               pb.id, true);
        insert q;
     
        Product_Group__c pg = new product_group__c(name = 'TestGroup', name__c = 'TestGroup', isactive__c = true);
        insert pg;
        
        Product_Hierarchy__c ph = TestGenerateData_Q2C.createProductHierarchy(2, 0, 0, 0, 'IMHierarchy', 'IMSegment', 'IMGroup', pg.id);
        insert ph;
        
        createProduct(pb.id, 'License1', 'LIC-01-01', 'A', ph.id, 'License', '', 100.00);

        Quote_Line_Queue__c qlq = new Quote_Line_Queue__c(QuoteId__c = q.id, Action__c = 'Q-Update', 
                                                          SubAction__c = QuoteLineQueueHelper.EVENT_CREATE_SALES_CREDIT, 
                                                          QuoteLineIdList__c = '["a4i000000000000000"]');
        insert qlq;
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

    static testmethod void testInvocable_validateSalesCredit()
    {
        sbqq__quote__c q = [select id from sbqq__quote__c where sbqq__account__r.name = 'end user account' limit 1];   
        product2 p = [select id from product2 where name = 'License1' limit 1];
        sbqq__quoteline__c ql = createQuoteLine(q.id, p.id, 1, 'Perpetual License/Maint.');
        
		ql.ACV_Sales_Type__c = 'New';
        insert ql;         
        
        test.starttest();
        
        User u = [select id from user where profile.name = 'Quest Sales Rep' and isactive = true limit 1];
        Product_Sales_Credit__c psc = 
            new Product_Sales_Credit__c(Quote_Line__c = ql.id, Sales_Credit_Split__C = 100.0, Sales_Credit_Team__C = 'Core', Assignment_Method__c = 'System',
                                        Quote__c = q.id, Sales_Credit_User__c = u.id, acv_type__c = 'Renewal', currencyIsoCode = ql.sbqq__quote__r.currencyIsoCode);
		insert psc;
        
        LightningFlowHelper.InvocableRequest inputs = new LightningFlowHelper.InvocableRequest();
               
        inputs.quoteId = q.id;
        inputs.action = 'ValidateSalesCredits';
        
        List<LightningFlowHelper.InvocableRequest> inputsList = new List<LightningFlowHelper.InvocableRequest>();
        inputsList.add(inputs);
        inputsList.add(inputs);	//duplicate it to check output
        List<LightningFlowHelper.InvocableResponse> outputs = LightningFlowHelper.InvokeService(inputsList);
        
        test.stopTest();
        
        for (integer i=0; i<outputs.size(); i++)
        {
            lightningFlowHelper.invocableResponse r = outputs[i];
            system.debug('output for quote ' + inputsList[i].quoteid + ': ' + r);
        }
    }
    
    static testmethod void testInvocable_refreshRenewal()
    {
        sbqq__quote__c q = [select id from sbqq__quote__c limit 1];
        
        test.starttest();
        
        LightningFlowHelper.InvocableRequest inputs = new LightningFlowHelper.InvocableRequest();
               
        inputs.action = 'RefreshSalesCreditsButton';
		inputs.quoteId = q.id;
        
        List<LightningFlowHelper.InvocableRequest> inputsList = new List<LightningFlowHelper.InvocableRequest>();
        inputsList.add(inputs);
        List<LightningFlowHelper.InvocableResponse> outputs = LightningFlowHelper.InvokeService(inputsList);
        
        test.stopTest();
    }

    static testmethod void testInvocable_createSalesCredit()
    {
        Quote_Line_Queue__c qlq = [select id, subaction__c, quotelineidlist__c from quote_line_queue__c limit 1];
        
        test.starttest();
        
        LightningFlowHelper.InvocableRequest inputs = new LightningFlowHelper.InvocableRequest();
               
        inputs.action = qlq.subaction__c;
		inputs.quoteLineIdList = qlq.QuoteLineIdList__c;
        inputs.queueId = qlq.id;
        
        List<LightningFlowHelper.InvocableRequest> inputsList = new List<LightningFlowHelper.InvocableRequest>();
        inputsList.add(inputs);
        List<LightningFlowHelper.InvocableResponse> outputs = LightningFlowHelper.InvokeService(inputsList);
        
        test.stopTest();
    }
    
    static testmethod void testGetPicklist()
    {
        test.starttest();
        
        string ret = LightningFlowHelper.getPicklistValueBasedonRecordType('Case', 'Type', 'Account_Hierarchy');
        
        test.stopTest();
    }
    
    static testmethod void testInvocable_Error()
    {
        test.starttest();
        
        List<LightningFlowHelper.InvocableRequest> inputsList = new List<LightningFlowHelper.InvocableRequest>();
        inputsList.add(new LightningFlowHelper.InvocableRequest());
        
        List<LightningFlowHelper.InvocableResponse> outputs = LightningFlowHelper.InvokeService(inputsList);
        
        test.stopTest();
    }
    
    static testmethod void testInvocable_Error2()
    {
        test.starttest();
        
        LightningFlowHelper.InvocableRequest inputs = new LightningFlowHelper.InvocableRequest();
               
        inputs.action = 'SendMassEmail';
        
        List<LightningFlowHelper.InvocableRequest> inputsList = new List<LightningFlowHelper.InvocableRequest>();
        inputsList.add(inputs);
        List<LightningFlowHelper.InvocableResponse> outputs = LightningFlowHelper.InvokeService(inputsList);
        
        test.stopTest();
    }
    
    static testmethod void testInvocable_Error3()
    {
        case c = [select id from case limit 1];
        contact cx = [select id from contact limit 1];
        
        test.starttest();
        
        LightningFlowHelper.InvocableRequest inputs = new LightningFlowHelper.InvocableRequest();
               
        inputs.action = 'SendMassEmail';
		inputs.caseId = c.id;
        inputs.contactIdSet = new list<id>{cx.id};
        inputs.emailTemplate = 'SCP Case Subscriber Notification';
        inputs.fromEmail = 'support@quest.com.invalid';  
        
        List<LightningFlowHelper.InvocableRequest> inputsList = new List<LightningFlowHelper.InvocableRequest>();
        inputsList.add(inputs);
        List<LightningFlowHelper.InvocableResponse> outputs = LightningFlowHelper.InvokeService(inputsList);
        
        test.stopTest();
    }
    
    static testmethod void testInvocable_Error4()
    {
        case c = [select id from case limit 1];
        contact cx = [select id from contact limit 1];
        
        test.starttest();
        
        LightningFlowHelper.InvocableRequest inputs = new LightningFlowHelper.InvocableRequest();
               
        inputs.action = 'SendMassEmail';
		inputs.caseId = c.id;
        inputs.contactIdSet = new list<id>{cx.id};
        inputs.emailTemplate = 'SCP Case Subscriber Notification - invalid';
        inputs.fromEmail = 'support@quest.com';  
        
        List<LightningFlowHelper.InvocableRequest> inputsList = new List<LightningFlowHelper.InvocableRequest>();
        inputsList.add(inputs);
        List<LightningFlowHelper.InvocableResponse> outputs = LightningFlowHelper.InvokeService(inputsList);
        
        test.stopTest();
    }
    
    static testmethod void testInvocable_Error5()
    {
        case c = [select id from case limit 1];
        contact cx = [select id from contact limit 1];
        
        test.starttest();
        
        LightningFlowHelper.InvocableRequest inputs = new LightningFlowHelper.InvocableRequest();
               
        inputs.action = 'SendMassEmail';
		inputs.caseId = '001000000000000123';
        inputs.contactIdSet = new list<id>{cx.id};
        inputs.emailTemplate = 'SCP Case Subscriber Notification';
        inputs.fromEmail = 'support@quest.com';  
        
        List<LightningFlowHelper.InvocableRequest> inputsList = new List<LightningFlowHelper.InvocableRequest>();
        inputsList.add(inputs);
        LightningFlowHelper.throwError_Test = true;
        List<LightningFlowHelper.InvocableResponse> outputs = LightningFlowHelper.InvokeService(inputsList);
        
        test.stopTest();
    }
    
    static testmethod void testInvocable_Success()
    {
        case c = [select id from case limit 1];
        contact cx = [select id from contact limit 1];
        
        test.starttest();
        
        LightningFlowHelper.InvocableRequest inputs = new LightningFlowHelper.InvocableRequest();
               
        inputs.action = 'SendMassEmail';
		inputs.caseId = c.id;
        inputs.contactIdSet = new list<id>{cx.id};
        inputs.emailTemplate = 'SCP Case Subscriber Notification';
        inputs.fromEmail = 'support@quest.com';  
        
        List<LightningFlowHelper.InvocableRequest> inputsList = new List<LightningFlowHelper.InvocableRequest>();
        inputsList.add(inputs);
        List<LightningFlowHelper.InvocableResponse> outputs = LightningFlowHelper.InvokeService(inputsList);
        
        test.stopTest();
    }

 
}