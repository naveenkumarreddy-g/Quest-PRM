@isTest(seeAllData=false)
public class OpptyQuoteCloneWithNewAccount_Test {

    //
    private static Opportunity oppty = null;
	private static Account endUser = null;
    private static Contact con = null;
    private static State__c state = null;
    private static Country__c ctry = null;
    private static Pricebook2 pb = null;
    private static PricebookEntry pbe = null;
    private static Account partner = null;
    private static Account disti = null;
    private static SBQQ__Quote__c quote = null;
	private static id productId = null;
    private static id phDP = null;
    private static id phOI = null;
    private static id phIM = null;
    private static id phPM = null;
    private static id prodGroupId = null;
    
    
    private static void setup(string currencyCode, boolean doPartner, boolean doOppty)
    {
        ctry = testGenerateData_Q2c.createCountry('United states');
        insert ctry;
        
        state = testGenerateData_Q2C.createState('Oklahoma', ctry.id);    
        insert state;
        
        enduser = TestGenerateData_Q2C.createAccount('end user account', '123 main', 'Mustang', state.id, '73064', ctry.id, 'EU100');
        insert enduser;
        
        if (doPartner)
        {
            partner = TestGenerateData_Q2C.createPartner('partner account', '456 main', 'Mustang', state.id, '73064', ctry.id, '', 'Gold', 'Reseller');
            insert partner;
        }
        
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', false));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', false));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', false));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CPQQuoteTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TransferSRCResponseTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingLocationTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingProductTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contract', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpptyPartner', true));
        upsert switches;
        
        con = TestGenerateData_Q2C.createContact('Bob', 'Smith', enduser.Id);
        con.LeadSource = 'Cognism';
        insert con;

        if (doOppty)
        {
            oppty = TestGenerateData_Q2C.createopportunity('TestOpp1', endUser.Id);
            oppty.CurrencyIsoCode = currencyCode;
            oppty.Legacy_OpportunityId__c = '1234abcde';
            insert oppty;
        }
        
        pb = TestGenerateData_Q2C.createPricebook(currencyCode + ' PRICE LIST',currencyCode, True, true);
        insert pb;
    }
    
    public static id createProduct(string prdName, string prdCode, string prdClass, string prdFamily, string specialEx, decimal price)
    {
        Product_Group__c pg = new product_group__c(name = 'TestGroup', name__c = 'TestGroup', isactive__c = true);
        insert pg;
        prodGroupId = pg.id;
        
        Product_Hierarchy__c ph = new Product_Hierarchy__c();
        ph = TestGenerateData_Q2C.createProductHierarchy(3, 0, 0, 0, 'PMHierarchy', 'PMSegment', 'PMGroup', pg.id);
        insert ph;

		system.debug('*** ldw phPM ' + phPM);
             
        //License, Maintenance, Professional Services, Subscription
        //A, B, C, D, E, F, G
        Product2 prdA = TestGenerateData_Q2C.createProduct(prdName, prdCode, prdClass, ph.Id, prdFamily, specialEx);
        insert prdA;
        prdA.Family = prdFamily;	// For some reason the family keeps resetting to License.
        update prdA;
        productid = prda.id;
        
        system.debug('*** ldw createproduct ' + pb.id + ', ' + prdA.id);
        
        PricebookEntry pe = TestGenerateData_Q2C.createStandardPricebookEntry(prdA.id, price);
        insert pe;
        pbe = TestGenerateData_Q2C.createCustomPricebookEntry(pb.id, prdA.id, price);
        insert pbe;
        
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

    public static void addLine()
    {
        insert createQuoteLine(quote.Id, createProduct('License1', 'LIC-01-01', 'A', 'License', '', 100.00), 1, 'Perpetual License/Maint.');
    }
    
    private static testmethod void test_contactIds()
    {
		setup('USD', false, false);
              
        test.startTest();
        
        system.debug('*** ldw start');
        
        List<OpptyQuoteCloneWithNewAccount.FlowOutputs> fOut = new List<OpptyQuoteCloneWithNewAccount.FlowOutputs>();
        OpptyQuoteCloneWithNewAccount.FlowInputs fIn = new OpptyQuoteCloneWithNewAccount.FlowInputs();

        system.debug('*** ldw calling get ids');

        fIn.action = 'GetContactIds';
        fIn.accountId = enduser.id;
        fout = OpptyQuoteCloneWithNewAccount.getIds(new list<OpptyQuoteCloneWithNewAccount.FlowInputs>{fIn});
        
        test.stopTest();
        
        system.debug('*** ldw done');       
    }
   
    private static testmethod void test_quoteIds()
    {
		setup('USD', false, true);
        id partnerId = null;
        if (partner != null) partnerId = partner.id;
        
        quote = TestGenerateData_Q2C.createCPQQuote(oppty.Id, endUser.Id, partnerId, null, con.Id, 'Draft',
                                                               endUser.Id, con.Id, endUser.Id, con.Id, endUser.Id, con.Id,
                                                               pb.Id, true);
        quote.currencyIsoCode = 'USD';
        insert quote;
        
        test.startTest();
        
        system.debug('*** ldw start');
        
        List<OpptyQuoteCloneWithNewAccount.FlowOutputs> fOut = new List<OpptyQuoteCloneWithNewAccount.FlowOutputs>();
        OpptyQuoteCloneWithNewAccount.FlowInputs fIn = new OpptyQuoteCloneWithNewAccount.FlowInputs();

        system.debug('*** ldw calling get ids');

        fIn.action = 'GetQuoteIds';
        fIn.opptyId = oppty.Id;
        fout = OpptyQuoteCloneWithNewAccount.getIds(new list<OpptyQuoteCloneWithNewAccount.FlowInputs>{fIn});
        
        test.stopTest();
        
        system.debug('*** ldw done');
    }    
   
    private static testmethod void test_quoteIds_badStatus()
    {
		setup('USD', false, true);
        id partnerId = null;
        if (partner != null) partnerId = partner.id;
        
        quote = TestGenerateData_Q2C.createCPQQuote(oppty.Id, endUser.Id, partnerId, null, con.Id, 'Draft',
                                                               endUser.Id, con.Id, endUser.Id, con.Id, endUser.Id, con.Id,
                                                               pb.Id, true);
        quote.currencyIsoCode = 'USD';
        quote.SBQQ__Status__c = '10 - Held By OM';
        insert quote;
        
        test.startTest();
        
        system.debug('*** ldw start');
        
        List<OpptyQuoteCloneWithNewAccount.FlowOutputs> fOut = new List<OpptyQuoteCloneWithNewAccount.FlowOutputs>();
        OpptyQuoteCloneWithNewAccount.FlowInputs fIn = new OpptyQuoteCloneWithNewAccount.FlowInputs();

        system.debug('*** ldw calling get ids');

        fIn.action = 'GetQuoteIds';
        fIn.opptyId = oppty.Id;
        fout = OpptyQuoteCloneWithNewAccount.getIds(new list<OpptyQuoteCloneWithNewAccount.FlowInputs>{fIn});
        
        test.stopTest();
        
        system.debug('*** ldw done');
    }  
    
    private static testmethod void test_invalidLines()
    {
		setup('USD', false, true);
        id partnerId = null;
        if (partner != null) partnerId = partner.id;
        
        quote = TestGenerateData_Q2C.createCPQQuote(oppty.Id, endUser.Id, partnerId, null, con.Id, 'Draft',
                                                               endUser.Id, con.Id, endUser.Id, con.Id, endUser.Id, con.Id,
                                                               pb.Id, true);
        quote.currencyIsoCode = 'USD';
        insert quote;

        test.startTest();
        
        system.debug('*** ldw start');
        
        addline();
        
        system.debug('*** ldw after add line');
        
        List<OpptyQuoteCloneWithNewAccount.FlowOutputs> fOut = new List<OpptyQuoteCloneWithNewAccount.FlowOutputs>();
        OpptyQuoteCloneWithNewAccount.FlowInputs fIn = new OpptyQuoteCloneWithNewAccount.FlowInputs();

        system.debug('*** ldw calling get ids');

        fIn.action = 'CheckForInvalidQuoteLines';
        fIn.quoteid = quote.id;
        fIn.opptyId = oppty.Id;
        fIn.accountid = enduser.id;
        fout = OpptyQuoteCloneWithNewAccount.getIds(new list<OpptyQuoteCloneWithNewAccount.FlowInputs>{fIn});
        
        test.stopTest();
        
        system.debug('*** ldw done');
    }    
    
    private static testmethod void test_cloneoppty()
    {
		setup('USD', false, true);
        
        test.startTest();
        
        system.debug('*** ldw start');
        
        Account newAcct = testGenerateData.createAccount('cloned Acct', 'Commercial');
        Contact newContact = testGenerateData.createcontact(newAcct.id);
        
        OpptyQuoteCloneWithNewAccount.Response ret = new OpptyQuoteCloneWithNewAccount.Response();

        system.debug('*** ldw calling get ids');

        ret = OpptyQuoteCloneWithNewAccount.ProcessOpptyClone(oppty.Id, newAcct.Id, newContact.Id);
        id clonedOpptyId = ret.clonedOpptyId;
        ret = OpptyQuoteCloneWithNewAccount.ProcessOpptyCloseDate(oppty.id, clonedOpptyId);
        
        test.stopTest();
        
        opportunity oOld = [select id, Legacy_OpportunityId__c from opportunity where id = :oppty.Id limit 1];
        opportunity oNew = [select id, Legacy_OpportunityId__c from opportunity where id = :clonedOpptyId limit 1];
        system.debug('old ' + oOld.Legacy_OpportunityId__c + ', new ' + oNew.Legacy_OpportunityId__c);
        
        system.assert(oNew.Legacy_OpportunityId__c == oOld.Legacy_OpportunityId__c + '-clone', 'legacy id didnt update to be unique');
        
        system.debug('*** ldw done');        
    }     
    
    private static testmethod void test_cloneoppty_asSalesRep()
    {
        OpptyQuoteCloneWithNewAccount.Response ret = new OpptyQuoteCloneWithNewAccount.Response();
            
        User u = [select id from user where profile.name = 'Quest Sales Rep' and isactive = true limit 1];
        system.runas(u)
        {
            
            setup('USD', false, true);
            
            test.startTest();
            
            system.debug('*** ldw start');
            
            Account newAcct = [select id from account where name = 'end user account' limit 1];
            Contact newContact = testGenerateData.createcontact(newAcct.id);
            
            system.debug('*** ldw calling get ids');
            
            ret = OpptyQuoteCloneWithNewAccount.ProcessOpptyClone(oppty.Id, newAcct.Id, newContact.Id);
            
            system.debug('ret = ' + ret);
            
            test.stopTest();
        }
        
        system.assert(ret.success == true, 'clone wasnt successful');
        
        opportunity oOld = [select id, Legacy_OpportunityId__c from opportunity where id = :oppty.Id limit 1];
        opportunity oNew = [select id, Legacy_OpportunityId__c from opportunity where id = :ret.clonedOpptyId limit 1];
        
        system.debug('old ' + oOld.Legacy_OpportunityId__c + ', new ' + oNew.Legacy_OpportunityId__c);        
        system.assert(oNew.Legacy_OpportunityId__c == oOld.Legacy_OpportunityId__c + '-clone', 'legacy id didnt update to be unique');
        
        system.debug('*** ldw done');        
    }  
    
    private static testmethod void test_opptyPartner()
    {
		setup('USD', true, true);
        
        test.startTest();
        
        system.debug('*** ldw start');
        
        Account newAcct = testGenerateData.createAccount('cloned Acct', 'Commercial');
        Contact newContact = testGenerateData.createcontact(newAcct.id);

        Opportunity_Partners__c op = new Opportunity_Partners__c(Opportunity__c = oppty.Id, Partners__c = partner.Id, Partner_Role__c = 'Reseller', Primary__c=true);
        insert op;
            
        OpptyQuoteCloneWithNewAccount.Response ret = new OpptyQuoteCloneWithNewAccount.Response();
		
        system.debug('*** ldw calling get ids');

        ret = OpptyQuoteCloneWithNewAccount.ProcessOpptyClone(oppty.Id, newAcct.Id, newContact.Id);
        id newOpptyId = ret.clonedOpptyId;
        ret = OpptyQuoteCloneWithNewAccount.ProcessOpptyPartners(oppty.Id, newOpptyId);
        test.stopTest();
        
        system.debug('*** ldw done');        
    }     
    
    private static testmethod void test_opptyProduct()
    {
		setup('USD', false, true);
        
        test.startTest();
        
        system.debug('*** ldw start');
        
        createProduct('License1', 'LIC-01-01', 'A', 'License', '', 100.00);
        
        OpportunityLineItem oli = new OpportunityLineItem();
        oli.opportunityId = oppty.id;
        oli.PricebookEntryId = pbe.id;
        oli.Quantity = 100;
        oli.Revenue_Type__c = 'Other';
        oli.UnitPrice = 100.00;
        insert oli;
        
        system.debug('*** ldw after add line');
        
        Account newAcct = testGenerateData.createAccount('cloned Acct', 'Commercial');
        Contact newContact = testGenerateData.createcontact(newAcct.id);

        OpptyQuoteCloneWithNewAccount.Response ret = new OpptyQuoteCloneWithNewAccount.Response();
		
        system.debug('*** ldw calling get ids');

        ret = OpptyQuoteCloneWithNewAccount.ProcessOpptyClone(oppty.Id, newAcct.Id, newContact.Id);
        id newOpptyId = ret.clonedOpptyId;
        ret = OpptyQuoteCloneWithNewAccount.ProcessOpptyProducts(oppty.Id, newOpptyId);
        test.stopTest();
        
        system.debug('*** ldw done');        
    }  
 
    private static testmethod void test_opptyForecastGroups()
    {
		setup('USD', false, true);
        
        test.startTest();
        
        system.debug('*** ldw start');
        
        Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);
        
        Opportunity_Forecast_Group__c ofg = 
            new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Perpetual License', amount__c = 500.00, 
                                              opportunity__c = oppty.Id);        
        insert ofg;
        
        Account newAcct = testGenerateData.createAccount('cloned Acct', 'Commercial');
        Contact newContact = testGenerateData.createcontact(newAcct.id);

        OpptyQuoteCloneWithNewAccount.Response ret = new OpptyQuoteCloneWithNewAccount.Response();
		
        system.debug('*** ldw calling get ids');

        ret = OpptyQuoteCloneWithNewAccount.ProcessOpptyClone(oppty.Id, newAcct.Id, newContact.Id);
        id newOpptyId = ret.clonedOpptyId;
        ret = OpptyQuoteCloneWithNewAccount.ProcessOpptyForecastGroups(oppty.Id, newOpptyId);
        test.stopTest();
        
        system.debug('*** ldw done');        
    } 
    
    private static testmethod void test_cloneQuote()
    {
		setup('USD', true, true);
        id partnerId = null;
        if (partner != null) partnerId = partner.id;
        
        opportunity_partners__c op = new opportunity_partners__c(partners__c = partner.id, opportunity__c = oppty.id, Partner_Role__c = 'Reseller'); 
        insert op;
        
        quote = TestGenerateData_Q2C.createCPQQuote(oppty.Id, endUser.Id, partnerId, null, con.Id, 'Draft',
                                                               endUser.Id, con.Id, endUser.Id, con.Id, endUser.Id, con.Id,
                                                               pb.Id, true);
        
        quote.currencyIsoCode = 'USD';
        insert quote;

        test.startTest();
        
        system.debug('*** ldw start');
        
        addline();
        
        system.debug('*** ldw after add line');

        OpptyQuoteCloneWithNewAccount.Response ret = new OpptyQuoteCloneWithNewAccount.Response();
		
        system.debug('*** ldw calling get ids');

        ret = OpptyQuoteCloneWithNewAccount.ProcessCloneQuote(oppty.id, quote.Id, pb.id);
        test.stopTest();
        
        system.debug('*** ldw done');
    }    
  
    private static testmethod void test_quoteLines()
    {
		setup('USD', false, false);
        id partnerId = null;
        if (partner != null) partnerId = partner.id;
        id opptyId = null;
        if (oppty != null) opptyId = oppty.id;
        
        quote = TestGenerateData_Q2C.createCPQQuote(opptyId, endUser.Id, partnerId, null, con.Id, 'Draft',
                                                               endUser.Id, con.Id, endUser.Id, con.Id, endUser.Id, con.Id,
                                                               pb.Id, true);
        quote.currencyIsoCode = 'USD';
        insert quote;

        test.startTest();
        
        system.debug('*** ldw start');
        
        addline();
        
        system.debug('*** ldw after add line');

        sbqq__quote__c newQuote = TestGenerateData_Q2C.createCPQQuote(opptyId, endUser.Id, partnerId, null, con.Id, 'Draft',
                                                               endUser.Id, con.Id, endUser.Id, con.Id, endUser.Id, con.Id,
                                                               pb.Id, true);
        newQuote.currencyIsoCode = 'USD';
        insert newQuote;
        
        OpptyQuoteCloneWithNewAccount.Response ret = new OpptyQuoteCloneWithNewAccount.Response();
		
        system.debug('*** ldw calling get ids');

		ret = OpptyQuoteCloneWithNewAccount.ProcessQuoteLines(quote.id, newQuote.id, pb.id); 
        system.debug('*** ldw quote lines returned ' + ret.success);
        system.debug('*** ldw quote lines message ' + ret.message);
        
		ret = OpptyQuoteCloneWithNewAccount.ProcessQuoteSalesCredits(newQuote.id, ret.oldQuoteLinesToNew);        
        
        test.stopTest();
        
        system.debug('*** ldw done');
    } 
    
    private static testmethod void test_syncOppty()
    {
		setup('USD', false, true);
        id partnerId = null;
        if (partner != null) partnerId = partner.id;
        
        test.startTest();
        
        system.debug('*** ldw start');
        
        quote = TestGenerateData_Q2C.createCPQQuote(oppty.Id, endUser.Id, partnerId, null, con.Id, 'Draft',
                                                               endUser.Id, con.Id, endUser.Id, con.Id, endUser.Id, con.Id,
                                                               pb.Id, true);
        quote.currencyIsoCode = 'USD';
        insert quote;
        
        addline();
        
        system.debug('*** ldw after add line');

        Account newAcct = testGenerateData.createAccount('cloned Acct', 'Commercial');
        Contact newContact = testGenerateData.createcontact(newAcct.id);

        OpptyQuoteCloneWithNewAccount.Response ret = new OpptyQuoteCloneWithNewAccount.Response();
		
        system.debug('*** ldw calling get ids');

		ret = OpptyQuoteCloneWithNewAccount.ProcessQuoteSync(quote.id);
        test.stopTest();
        
        system.debug('*** ldw done');        
    }       

    private static testmethod void test_cancelOppty()
    {
		setup('USD', false, true);
        
        test.startTest();
        
        system.debug('*** ldw start');
        
        system.debug('*** ldw after add line');

        Account newAcct = testGenerateData.createAccount('cloned Acct', 'Commercial');
        Contact newContact = testGenerateData.createcontact(newAcct.id);

        OpptyQuoteCloneWithNewAccount.Response ret = new OpptyQuoteCloneWithNewAccount.Response();
		
        system.debug('*** ldw calling get ids');

        ret = OpptyQuoteCloneWithNewAccount.ProcessOpptyStatus(oppty.Id);
        
        system.debug('*** ldw done');        
    }  
    
    private static testmethod void test_quotePartners()
    {
		setup('USD', true, true);
        
        quote = TestGenerateData_Q2C.createCPQQuote(oppty.Id, endUser.Id, partner.Id, null, con.Id, 'Draft',
                                                               endUser.Id, con.Id, endUser.Id, con.Id, endUser.Id, con.Id,
                                                               pb.Id, true);
        quote.currencyIsoCode = 'USD';
        insert quote;

        test.startTest();
        
        system.debug('*** ldw start');
        
        addline();
        
        system.debug('*** ldw after add line');

        OpptyQuoteCloneWithNewAccount.Response ret = new OpptyQuoteCloneWithNewAccount.Response();
		
        system.debug('*** ldw calling get ids');

        ret = OpptyQuoteCloneWithNewAccount.ProcessQuotePartners(oppty.id, quote.Id);
        test.stopTest();
        
        system.debug('*** ldw done');
    }       
}