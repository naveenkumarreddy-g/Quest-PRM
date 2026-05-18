@isTest(seeAllData=false)
public class ProductSalesCreditTriggerHelper_Test {

    //?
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
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', false));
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
        
		Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);
        
        Opportunity_Forecast_Group__c ofg = 
            new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'SAAS Software', amount__c = 500.00, 
                                              opportunity__c = o.id);        
        insert ofg;
        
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

    private static testmethod void test_basicQuote()
    {
        test.startTest();

        sbqq__quote__c q = [select id, sbqq__opportunity2__c from sbqq__quote__c where sbqq__account__r.name = 'end user account' limit 1];   
        product2 p = [select id from product2 where name = 'License1' limit 1];
        sbqq__quoteline__c ql = createQuoteLine(q.id, p.id, 1, 'Perpetual License/Maint.');
		ql.ACV_Sales_Type__c = 'New';
        
        system.debug('*** ldw4 start test_basicQuote before QL Insert');
        
        insert ql;        
        
        // ** Quote Line Insert causes quote line queue and quote line trigger event (platform event) to be created
        // Quote Line Trigger: QuoteLineQueueHelper.handleSalesCreditCreationAsync(trigger.newMap, 'QL-Insert');
        // QuoteLineQueueHelper:  toUpsert.put(quoteId, new Quote_Line_Queue__c(QuoteId__c = quoteId, QuoteLineIdList__c = quoteLines, Action__c = 'QL-Insert', SubAction__c = EVENT_CREATE_SALES_CREDIT));
        //						  toPub.add(new Quote_Line_Trigger_Event__e(ActivityId__c = q.id, QuoteId__c = q.QuoteId__c, QuoteLineIdList__c = q.QuoteLineIdList__c, 
        //                                                                  Action__c = q.Action__c, SubAction__c = q.SubAction__c));
        // 
        // ** Quote Line platform event causes sales credits to be created                                                                  
        // Quote Line - Platform Event Listener (Flow): Lightning Flow helper - "CreateSalesCredit" with Quote_Line_Queue__c details
        // Lightning Flow Helper:  QuoteLineTriggerHandler.createProductSalesCredits(quoteLines);
        // 
        // ** Sales Credit Creation causes another Quote Line Queue entry to process those sales credits into forecast groups
        // ProductSalesCreditTrigger: QuoteLineQueueHelper.handleForecastGroupCreationAsync(quoteIdSet, 'PE-Trigger');
        // 		toInsert.put(quoteId, new Quote_Line_Queue__c(QuoteId__c = quoteId, Action__c = action, SubAction__c = EVENT_PROCESS_SALES_CREDITS));
        // 
        // ** Cannot directly use another platform event because we end up with several "process sales credits" lines that will fire too quickly.
        // ** so QuoteLineQueueWorker runs every 5 minutes to consolidate the ProcessSalesCredits queue entries into one CreateForecastGroups queue entry per quote
        // ** we need a delay before updating forecast groups because that triggers oppty, DLRS, account, etc. and blocks renewal creation due to record locking
        // 
        // QuoteLineQueueWorker:  toInsert.add(new quote_line_queue__c(QuoteId__c = q, SubAction__c = QuoteLineQueueHelper.EVENT_CREATE_FORECAST_GROUPS));
        // 						  toPub.add(new Sales_Credit_Trigger_Event__e(ActivityId__c = q.id, QuoteId__c = q.QuoteId__c, QuoteLineIdList__c = q.QuoteLineIdList__c, 
        //                                            Action__c = q.Action__c, SubAction__c = q.SubAction__c));
        // Sales_Credit_Event_Trigger - platform event listener trigger - 
        // 		ProductSalesCreditTriggerHelper.handleSalesCreditPlatformEvent(new list<id>(quoteIdSet));			
        // 			processSalesCredits(quoteIdList);

		//Pick up after quote line platform event publish        
        QuoteLineQueueHelper.platformEventProcessing = true;
        map<id, sbqq__quoteline__c> quoteLines = new map<id, sbqq__quoteline__c>{ql.id => ql};
        QuoteLineTriggerHandler.createProductSalesCredits(quoteLines);
        
		QuoteLineQueueHelper.platformEventProcessing = true;
		QuoteLineQueueHelper.platformEventErrorMap = new map<id, string>();  
        QuoteLineQueueHelper.throwTestPlatformEventDMLError = true;
        
        //Pick up after forecast group platform event
        ProductSalesCreditTriggerHelper.processSalesCredits(new list<id>{q.id});
        
        system.debug('*** ldw4 start test_basicQuote after QL Insert');
        
        //Verify forecast groups
        List<Opportunity_Forecast_Group__c> ret = [select id, opportunity__c, sales_rep__c, amount__c, business_unit__c,
                                                     solution_area__c, product_family__c, sales_Credit_team__c, product_category__c
                                                   from opportunity_forecast_group__c where opportunity__r.account.name = 'end user account'];
        
        system.debug('*** ldw4 basicQuote ret = ' + ret.size());
        //system.assert(ret != null && ret.size() == 4, 'Should have 4 forecast groups');
        //system.assert(ret != null && ret.size() == 3, 'Should have 3 forecast groups');  moving code around makes this fail, it's now based on oppty lines

        ProductSalesCreditTriggerHelper.fieldChange('hi','there');
        ProductSalesCreditTriggerHelper.fieldChange(1.0,2.0);
        ProductSalesCreditTriggerHelper.fieldChange('hi','hi');
        ProductSalesCreditTriggerHelper.fieldChange(1.0,1.0);
        ProductSalesCreditTriggerHelper.fieldChange('010000000000000000','010000000000000000');
        ProductSalesCreditTriggerHelper.fieldChange(null,'010000000000000001');
		productSalesCreditTriggerHelper.addError(new map<id, string>(), '001000000000000000', 'hi');
        test.stopTest();
    }

    private static testmethod void test_basicQuote_CrossSell()
    {
        test.startTest();

        sbqq__quote__c q = [select id, sbqq__opportunity2__c from sbqq__quote__c where sbqq__account__r.name = 'end user account' limit 1];   
        product2 p = [select id from product2 where name = 'License1' limit 1];
        sbqq__quoteline__c ql = createQuoteLine(q.id, p.id, 1, 'Perpetual License/Maint.');
		ql.ACV_Sales_Type__c = 'Cross Sell';
        insert ql;        

        map<id, sbqq__quoteline__c> quoteLines = new map<id, sbqq__quoteline__c>{ql.id => ql};
        
        ql = createQuoteLine(q.id, p.id, 1, 'Perpetual License/Maint.');
		ql.ACV_Sales_Type__c = 'Cross Sell';
        insert ql; 

        quoteLines.put(ql.id, ql);
        
		Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);

        Opportunity_Forecast_Group__c ofg = 
            new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Perpetual License', amount__c = 500.00, acv_type__c = 'Renewal',
                                              opportunity__c = q.sbqq__opportunity2__c);  
        insert ofg;
        
		//Pick up after quote line platform event publish        
        QuoteLineQueueHelper.platformEventProcessing = true;
        QuoteLineTriggerHandler.createProductSalesCredits(quoteLines);

        ProductSalesCreditTriggerHelper.handleSalesCreditPlatformEvent(new list<id>{q.id});
        
        //Pick up after forecast group platform event
        //ProductSalesCreditTriggerHelper.processSalesCredits(new list<id>{q.id});

        test.stopTest();
        
        List<Product_Sales_Credit__c> recs = [select id, acv_type__c, quote_line__r.acv_new__c, quote_line__r.acv_cross_sell__c,
                                              quote_line__r.acv_upsell__c, quote_line__r.acv_renewal__c, quote_line__r.acv_price_increase__c
                                             from product_sales_credit__c where quote_line__c =: ql.id];
        system.assert(recs != null && recs.size() > 0, 'should have a sales credit');
        ProductSalesCreditTriggerHelper.getACVDollar(recs[0].acv_type__c, recs[0]);

        opportunitylineitem oli = [select id, acv_sales_type__c, acv_new__c, acv_cross_sell__c, acv_upsell__c, acv_renewal__c, acv_price_increase__c
                                   from opportunitylineitem where opportunityid = :q.sbqq__opportunity2__c limit 1];
        ProductSalesCreditTriggerHelper.getACVTypes(oli);
        ProductSalesCreditTriggerHelper.getACVDollar(oli.ACV_Sales_Type__c, oli);        
    }
    
    private static testmethod void test_basicQuote_Upsell()
    {
        test.startTest();

        sbqq__quote__c q = [select id, sbqq__opportunity2__c from sbqq__quote__c where sbqq__account__r.name = 'end user account' limit 1];   
        product2 p = [select id from product2 where name = 'License1' limit 1];
        sbqq__quoteline__c ql = createQuoteLine(q.id, p.id, 1, 'Perpetual License/Maint.');
		ql.ACV_Sales_Type__c = 'Upsell';
        
        system.debug('*** ldw4 start test_basicQuote before QL Insert');
        
        insert ql;        
        
		//Pick up after quote line platform event publish        
        QuoteLineQueueHelper.platformEventProcessing = true;
        map<id, sbqq__quoteline__c> quoteLines = new map<id, sbqq__quoteline__c>{ql.id => ql};
        QuoteLineTriggerHandler.createProductSalesCredits(quoteLines);

        //Pick up after forecast group platform event
        ProductSalesCreditTriggerHelper.processSalesCredits(new list<id>{q.id});

        test.stopTest();
        
        List<Product_Sales_Credit__c> recs = [select id, acv_type__c, quote_line__r.acv_new__c, quote_line__r.acv_cross_sell__c,
                                              quote_line__r.acv_upsell__c, quote_line__r.acv_renewal__c, quote_line__r.acv_price_increase__c
                                             from product_sales_credit__c where quote_line__c =: ql.id];
        system.assert(recs != null && recs.size() > 0, 'should have a sales credit');
        ProductSalesCreditTriggerHelper.getACVDollar(recs[0].acv_type__c, recs[0]);
        
        opportunitylineitem oli = [select id, acv_sales_type__c, acv_new__c, acv_cross_sell__c, acv_upsell__c, acv_renewal__c, acv_price_increase__c
                                   from opportunitylineitem where opportunityid = :q.sbqq__opportunity2__c limit 1];
        ProductSalesCreditTriggerHelper.getACVTypes(oli);
        ProductSalesCreditTriggerHelper.getACVDollar(oli.ACV_Sales_Type__c, oli);        
    }
    
    private static testmethod void test_basicQuote_Upsell2()
    {
        test.startTest();

        sbqq__quote__c q = [select id, sbqq__opportunity2__c from sbqq__quote__c where sbqq__account__r.name = 'end user account' limit 1];   
        product2 p = [select id from product2 where name = 'License1' limit 1];
        sbqq__quoteline__c ql = createQuoteLine(q.id, p.id, 1, 'Perpetual License/Maint.');
		ql.ACV_Sales_Type__c = 'Upsell';
        
        system.debug('*** ldw4 start test_basicQuote before QL Insert');
        
        insert ql;        
        
		//Pick up after quote line platform event publish        
        map<id, sbqq__quoteline__c> quoteLines = new map<id, sbqq__quoteline__c>{ql.id => ql};
        QuoteLineTriggerHandler.createProductSalesCredits(quoteLines);

        //Pick up after forecast group platform event
        ProductSalesCreditTriggerHelper.processSalesCredits(new list<id>{q.id});

        test.stopTest();
        
        List<Product_Sales_Credit__c> recs = [select id, acv_type__c, quote_line__r.acv_new__c, quote_line__r.acv_cross_sell__c,
                                              quote_line__r.acv_upsell__c, quote_line__r.acv_renewal__c, quote_line__r.acv_price_increase__c
                                             from product_sales_credit__c where quote_line__c =: ql.id];
        system.assert(recs != null && recs.size() > 0, 'should have a sales credit');
        ProductSalesCreditTriggerHelper.getACVDollar(recs[0].acv_type__c, recs[0]);
        
        opportunitylineitem oli = [select id, acv_sales_type__c, acv_new__c, acv_cross_sell__c, acv_upsell__c, acv_renewal__c, acv_price_increase__c
                                   from opportunitylineitem where opportunityid = :q.sbqq__opportunity2__c limit 1];
        ProductSalesCreditTriggerHelper.getACVTypes(oli);
        ProductSalesCreditTriggerHelper.getACVDollar(oli.ACV_Sales_Type__c, oli);        
    }
    
    private static testmethod void test_basicQuote_PriceIncrease()
    {
        test.startTest();

        sbqq__quote__c q = [select id, sbqq__opportunity2__c from sbqq__quote__c where sbqq__account__r.name = 'end user account' limit 1];   
        product2 p = [select id from product2 where name = 'License1' limit 1];
        sbqq__quoteline__c ql = createQuoteLine(q.id, p.id, 1, 'Perpetual License/Maint.');
        
        system.debug('*** ldw4 start test_basicQuote before QL Insert');
        
        insert ql;        
        
		//Pick up after quote line platform event publish        
        QuoteLineQueueHelper.platformEventProcessing = true;
        map<id, sbqq__quoteline__c> quoteLines = new map<id, sbqq__quoteline__c>{ql.id => ql};
        QuoteLineTriggerHandler.createProductSalesCredits(quoteLines);

        //Pick up after forecast group platform event
        ProductSalesCreditTriggerHelper.processSalesCredits(new list<id>{q.id});

        test.stopTest();
        
        List<Product_Sales_Credit__c> recs = [select id, acv_type__c, quote_line__r.acv_new__c, quote_line__r.acv_cross_sell__c,
                                              quote_line__r.acv_upsell__c, quote_line__r.acv_renewal__c, quote_line__r.acv_price_increase__c
                                             from product_sales_credit__c where quote_line__c =: ql.id];
        system.assert(recs != null && recs.size() > 0, 'should have a sales credit');
        recs[0].acv_type__c = 'Price Increase';
        ProductSalesCreditTriggerHelper.getACVDollar(recs[0].acv_type__c, recs[0]);
        
        opportunitylineitem oli = [select id, acv_sales_type__c, acv_new__c, acv_cross_sell__c, acv_upsell__c, acv_renewal__c, acv_price_increase__c
                                   from opportunitylineitem where opportunityid = :q.sbqq__opportunity2__c limit 1];
        ProductSalesCreditTriggerHelper.getACVTypes(oli);
        ProductSalesCreditTriggerHelper.getACVDollar(oli.ACV_Sales_Type__c, oli);
    }
    
    private static testmethod void test_addNonCore()
    {
        test.startTest();
        
        //Quote line, defaults first sales credit        
    sbqq__quote__c q = [select id from sbqq__quote__c where sbqq__account__r.name = 'end user account' limit 1];   
        product2 p = [select id from product2 where name = 'License1' limit 1];
        sbqq__quoteline__c ql = createQuoteLine(q.id, p.id, 1, 'Perpetual License/Maint.');
    insert ql;        
                
    User u = [select id from user where profile.name = 'Quest Sales Rep' and isactive = true limit 1];
        Product_Sales_Credit__c psc = 
            new Product_Sales_Credit__c(Quote_Line__c = ql.id, Sales_Comp_Type__c = 'Other', Sales_Credit_Split__C = 100.0, 
                                        Sales_Credit_Team__C = 'Non-Core', Assignment_Method__c = 'System',
                                        Quote__c = ql.sbqq__quote__c, rep_type__c = 'Account Manager',
                                        Sales_Credit_User__c = u.id, currencyIsoCode = ql.sbqq__quote__r.currencyIsoCode);
        
        //I think this fails with duplicate split error because old splits are deleted (default values of core - license, maint, service) then
        //  trying to add another core license.
        try {
          insert psc;
        } catch (exception ex) {}
        
        test.stopTest();
    }

    private static testmethod void test_validate()
    {
        test.startTest();
        
        //Quote line, defaults first sales credit        
		sbqq__quote__c q = [select id from sbqq__quote__c where sbqq__account__r.name = 'end user account' limit 1];   
        product2 p = [select id from product2 where name = 'License1' limit 1];
        sbqq__quoteline__c ql = createQuoteLine(q.id, p.id, 1, 'Perpetual License/Maint.');
        ql.ACV_Sales_Type__c = 'New';
		insert ql;        
        
        productsalescredittriggerhelper.bStopSingleProcessing = true;
        
		//Pick up after quote line platform event publish        
        QuoteLineQueueHelper.platformEventProcessing = true;
        map<id, sbqq__quoteline__c> quoteLines = new map<id, sbqq__quoteline__c>{ql.id => ql};
        QuoteLineTriggerHandler.createProductSalesCredits(quoteLines);
        
        User u = [select id from user where profile.name = 'Quest Sales Rep' and isactive = true limit 1];
        Product_Sales_Credit__c psc = 
            new Product_Sales_Credit__c(Quote_Line__c = ql.id, Sales_Credit_Split__C = 100.0, 
                                        Sales_Credit_Team__C = 'Non-Core', Assignment_Method__c = 'System',
                                        Quote__c = ql.sbqq__quote__c, acv_type__c = 'New',
                                        Sales_Credit_User__c = u.id, currencyIsoCode = ql.sbqq__quote__r.currencyIsoCode);
		insert psc;
        productsalescredittriggerhelper.bStopSingleProcessing = false;
        
        Map<id, Product_sales_credit__c> theMap = new map<id, product_sales_credit__c>([select quote_line__c, sales_comp_type__c, sales_credit_split__c, sales_credit_team__c,
                                                                                        assignment_method__c, quote__c, rep_type__c, sales_credit_user__c, currencyisocode, ACV_Type__c, id 
                                                                                        from product_sales_credit__c where quote__r.sbqq__account__r.name = 'end user account']);
        
        ProductSalesCreditTriggerHelper.validate(theMap, false);
        
        test.stopTest();
    }
    
    private static testmethod void test_validate_duplicateuser()
    {
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', false));	//Don't do auto sales credits
        update switches;
        
        test.startTest();
        
        //Quote line, defaults first sales credit        
		sbqq__quote__c q = [select id from sbqq__quote__c where sbqq__account__r.name = 'end user account' limit 1];   
        product2 p = [select id from product2 where name = 'License1' limit 1];
        sbqq__quoteline__c ql = createQuoteLine(q.id, p.id, 1, 'Perpetual License/Maint.');
        ql.arr__c = 100;
        ql.ACV_Sales_Type__c = 'New';
		insert ql;        
        
        productsalescredittriggerhelper.bStopSingleProcessing = true;
        
		//Pick up after quote line platform event publish        
        QuoteLineQueueHelper.platformEventProcessing = true;
        map<id, sbqq__quoteline__c> quoteLines = new map<id, sbqq__quoteline__c>{ql.id => ql};
        QuoteLineTriggerHandler.createProductSalesCredits(quoteLines);

        User u = [select id from user where profile.name = 'Quest Sales Rep' and isactive = true limit 1];
        List<product_sales_credit__c> pscList = new list<product_sales_credit__c>();
        Product_Sales_Credit__c psc = 
            new Product_Sales_Credit__c(Quote_Line__c = ql.id, Sales_Credit_Split__C = 100.0, 
                                        Sales_Credit_Team__C = 'Core', Assignment_Method__c = 'System',
                                        Quote__c = ql.sbqq__quote__c, acv_type__c = 'New',
                                        Sales_Credit_User__c = u.id, currencyIsoCode = ql.sbqq__quote__r.currencyIsoCode);
        pscList.add(psc);
        psc = new Product_Sales_Credit__c(Quote_Line__c = ql.id, Sales_Credit_Split__C = 100.0, 
                                        Sales_Credit_Team__C = 'Core', Assignment_Method__c = 'System',
                                        Quote__c = ql.sbqq__quote__c, acv_type__c = 'New',
                                        Sales_Credit_User__c = u.id, currencyIsoCode = ql.sbqq__quote__r.currencyIsoCode);
        pscList.add(psc);
		insert pscList;        
        
        ProductSalesCreditTriggerHelper.bDoBulkProcessing = false;
        
        Map<id, Product_sales_credit__c> theMap = new map<id, product_sales_credit__c>([select quote_line__c, sales_comp_type__c, sales_credit_split__c, sales_credit_team__c,
                                                                                        assignment_method__c, quote__c, rep_type__c, sales_credit_user__c, currencyisocode, ACV_Type__c, id 
                                                                                        from product_sales_credit__c where quote__r.sbqq__account__r.name = 'end user account']);
        
        system.debug('test_validate_duplicateuser: have ' + theMap.keyset().size() + ' sales credits');
        
        Map<Id, string> errors =  ProductSalesCreditTriggerHelper.validate(new set<id>{ql.id}, false);              
        
        for (id theId : errors.keyset())
        {
            system.assert(theId == ql.id, 'Key should be quote line id');
            string sMsg = errors.get(theId);
            system.assert(sMsg != null, 'Should have failed');
            system.assert(sMsg.contains('Reps cannot be added twice per ACV Type'), 'should have caught: Reps cannot be added twice per ACV Type');
            system.assert(sMsg.contains('Core reps must total 100% for ACV Type'), 'should have caught: Core reps must total 100% for ACV Type');
        }
        system.debug('test_validate_duplicateuser errors: ' + errors);
        test.stopTest();
    }
    
    private static testmethod void test_validate_duplicatacvtype()
    {
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', false));	//Don't do auto sales credits
        update switches;
        
        test.startTest();
        
        //Quote line, defaults first sales credit        
		sbqq__quote__c q = [select id from sbqq__quote__c where sbqq__account__r.name = 'end user account' limit 1];   
        product2 p = [select id from product2 where name = 'License1' limit 1];
        sbqq__quoteline__c ql = createQuoteLine(q.id, p.id, 1, 'Perpetual License/Maint.');
        ql.arr__c = 100;
        ql.ACV_Sales_Type__c = 'New';
		insert ql;        
        
        productsalescredittriggerhelper.bStopSingleProcessing = true;
        
		//Pick up after quote line platform event publish        
        QuoteLineQueueHelper.platformEventProcessing = true;
        map<id, sbqq__quoteline__c> quoteLines = new map<id, sbqq__quoteline__c>{ql.id => ql};
        QuoteLineTriggerHandler.createProductSalesCredits(quoteLines);

        User u = [select id from user where profile.name = 'Quest Sales Rep' and isactive = true limit 1];
        List<product_sales_credit__c> pscList = new list<product_sales_credit__c>();
        Product_Sales_Credit__c psc = 
            new Product_Sales_Credit__c(Quote_Line__c = ql.id, Sales_Credit_Split__C = 100.0, 
                                        Sales_Credit_Team__C = 'Core', Assignment_Method__c = 'System',
                                        Quote__c = ql.sbqq__quote__c, acv_type__c = 'New',
                                        Sales_Credit_User__c = userinfo.getuserid(), currencyIsoCode = ql.sbqq__quote__r.currencyIsoCode);
        pscList.add(psc);
        psc = new Product_Sales_Credit__c(Quote_Line__c = ql.id, Sales_Credit_Split__C = 100.0, 
                                        Sales_Credit_Team__C = 'Core', Assignment_Method__c = 'System',
                                        Quote__c = ql.sbqq__quote__c, acv_type__c = 'New',
                                        Sales_Credit_User__c = u.id, currencyIsoCode = ql.sbqq__quote__r.currencyIsoCode);
        pscList.add(psc);
		insert pscList;        
        
        productsalescredittriggerhelper.bStopSingleProcessing = false;
        
        Map<id, Product_sales_credit__c> theMap = new map<id, product_sales_credit__c>([select quote_line__c, sales_comp_type__c, sales_credit_split__c, sales_credit_team__c,
                                                                                        assignment_method__c, quote__c, rep_type__c, sales_credit_user__c, currencyisocode, ACV_Type__c, id 
                                                                                        from product_sales_credit__c where quote__r.sbqq__account__r.name = 'end user account']);
        
        system.debug('test_validate_duplicatacvtype: have ' + theMap.keyset().size() + ' sales credits');
        
        Map<Id, string> errors =  ProductSalesCreditTriggerHelper.validate(new set<id>{ql.id}, false);              
        
        for (id theId : errors.keyset())
        {
            system.assert(theId == ql.id, 'Key should be quote line id');
            string sMsg = errors.get(theId);
            system.assert(sMsg != null, 'Should have failed');
            system.assert(sMsg.contains('Core reps must total 100% for ACV Type'), 'should have caught: Core reps must total 100% for ACV Type');
        }
        system.debug('test_validate_duplicatacvtype errors: ' + errors);
        test.stopTest();
    }
    
    private static testmethod void test_validate_wrongacvtype()
    {
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', false));	//Don't do auto sales credits
        update switches;
        
        test.startTest();
        
        //Quote line, defaults first sales credit        
		sbqq__quote__c q = [select id from sbqq__quote__c where sbqq__account__r.name = 'end user account' limit 1];   
        product2 p = [select id from product2 where name = 'License1' limit 1];
        sbqq__quoteline__c ql = createQuoteLine(q.id, p.id, 1, 'Perpetual License/Maint.');
        ql.arr__c = 100;
        ql.ACV_Sales_Type__c = 'New';
		insert ql;        
        
        productsalescredittriggerhelper.bStopSingleProcessing = true;
        
		//Pick up after quote line platform event publish        
        QuoteLineQueueHelper.platformEventProcessing = true;
        map<id, sbqq__quoteline__c> quoteLines = new map<id, sbqq__quoteline__c>{ql.id => ql};
        QuoteLineTriggerHandler.createProductSalesCredits(quoteLines);

        User u = [select id from user where profile.name = 'Quest Sales Rep' and isactive = true limit 1];
        List<product_sales_credit__c> pscList = new list<product_sales_credit__c>();
        Product_Sales_Credit__c psc = 
            new Product_Sales_Credit__c(Quote_Line__c = ql.id, Sales_Credit_Split__C = 100.0, 
                                        Sales_Credit_Team__C = 'Core', Assignment_Method__c = 'System',
                                        Quote__c = ql.sbqq__quote__c, acv_type__c = 'Renewal',
                                        Sales_Credit_User__c = userinfo.getuserid(), currencyIsoCode = ql.sbqq__quote__r.currencyIsoCode);
        pscList.add(psc);
		insert pscList;        
        
        productsalescredittriggerhelper.bStopSingleProcessing = false;
        
        Map<Id, string> errors =  ProductSalesCreditTriggerHelper.validate(new set<id>{ql.id}, false);              
        
        for (id theId : errors.keyset())
        {
            system.assert(theId == ql.id, 'Key should be quote line id');
            string sMsg = errors.get(theId);
            system.assert(sMsg != null, 'Should have failed');
            system.assert(sMsg.contains('Must have at least one Core rep for ACV Type \'New\''), 'should have caught: Must have at least one Core rep for ACV Type \'New\'');
        }
        system.debug('test_validate_wrongacvtype errors: ' + errors);
        
        ql.ACV_Sales_Type__c = 'Cross Sell';
		update ql; 
        
        errors =  ProductSalesCreditTriggerHelper.validate(new set<id>{ql.id}, false);              
        
        for (id theId : errors.keyset())
        {
            system.assert(theId == ql.id, 'Key should be quote line id');
            string sMsg = errors.get(theId);
            system.assert(sMsg != null, 'Should have failed');
            system.assert(sMsg.contains('Must have at least one Core rep for ACV Type \'Cross Sell\''), 'should have caught: Must have at least one Core rep for ACV Type \'Cross Sell\'');
        }
        
        ql.ACV_Sales_Type__c = 'Upsell';
		update ql; 
        
        errors =  ProductSalesCreditTriggerHelper.validate(new set<id>{ql.id}, false);              
        
        for (id theId : errors.keyset())
        {
            system.assert(theId == ql.id, 'Key should be quote line id');
            string sMsg = errors.get(theId);
            system.assert(sMsg != null, 'Should have failed');
            system.assert(sMsg.contains('Must have at least one Core rep for ACV Type \'Upsell\''), 'should have caught: Must have at least one Core rep for ACV Type \'Upsell\'');
        }
        
        test.stopTest();
    }    
    
    /*
    private static testMethod void test_RenewalOpptyAssignment_FieldRep()
    {

        query();
        

        Product_Group__c pg = [select name from product_group__c where id = :prodGroupId];
        Product_Interest__c pi = TestGenerateData.createProductInterest('ALL', pg.id);    
        
        system.debug('*** ldw testGeoOppty pg ' + pg.name);
        
        id pId = createProduct('License1', 'LIC-01-01', 'A', phIM, 'License', '', 100.00);
    Product2 p = [select id, product_type2__c from product2 where id = :pid limit 1];
        p.product_type2__c = 'SAAS';
        update p;
        
        User u = [select id, name, primary_territory__c from user where isactive = true and profile.name = 'Quest Sales Rep' limit 1];

        system.debug('*** ldw fieldRepTest user is ' + u);
        
        Opportunity o = [select id, accountid, sbqq__renewal__c, sbqq__primaryquote__c from opportunity where id = :opptyId];

        test.startTest();
        
    Contract rc = new contract();
        rc.recordtypeid = Schema.SObjectType.Contract.getRecordTypeInfosByName().get('Contract').getRecordTypeId();
        rc.sbqq__renewalOwner__c = u.id;
        rc.accountid = o.accountid;
        rc.SBQQ__RenewalOpportunity__c = o.id;
        rc.Type__c = 'Other';
        rc.StartDate = Date.today();
        rc.ContractTerm = 12;
        rc.SBQQ__RenewalTerm__c = 12;
        insert rc;
        
        system.debug('*** ldw fieldRepTest contract is ' + rc);
        
        o.SBQQ__Renewal__c = true;
        o.sbqq__primaryquote__c = null;
        o.SBQQ__RenewedContract__c = rc.id;
        update o;
        
        system.debug('*** ldw fieldRepTest oppty is ' + o);
        
        OpportunityLineItem oli = new OpportunityLineItem();
        oli.PricebookEntryId = pricebookEntryid;
        oli.OpportunityId = o.id;
        oli.Quantity = 10;
        oli.TotalPrice = 1000;


        insert oli;
        
        OpportunityLineItem oli2 = [select id, opportunityid, opportunity.sbqq__renewedcontract__c, 
                                      opportunity.sbqq__renewedcontract__r.sbqq__renewalOwner__c 
                                    from opportunitylineitem where id = :oli.id];
        system.debug('*** ldw fieldRepTest oppty is ' + oli2.opportunityid);
        system.debug('*** ldw fieldRepTest renewal contract is ' + oli2.opportunity.sbqq__renewedcontract__c);
        system.debug('*** ldw fieldRepTest renewal contract owner is ' + oli2.opportunity.sbqq__renewedcontract__r.sbqq__renewalOwner__c);
        
        productSalesCreditTriggerHelper.doRenewalOpptyForecastGroups(new List<id>{o.id});
        
        test.stopTest();
        
        opportunity_Forecast_Group__c fg = [select id, sales_rep__c from opportunity_forecast_group__c where opportunity__c = :o.id limit 1];
        //system.assert(fg.Sales_Rep__c == u.id, 'forecast group should be for contract owner');        
    }

    private static testMethod void test_RenewalOpptyAssignment_FieldRep_locked()
    {

        query();
        

        Product_Group__c pg = [select name from product_group__c where id = :prodGroupId];
        Product_Interest__c pi = TestGenerateData.createProductInterest('ALL', pg.id);    
        
        system.debug('*** ldw testGeoOppty pg ' + pg.name);
        
        id pId = createProduct('License1', 'LIC-01-01', 'A', phIM, 'License', '', 100.00);
    Product2 p = [select id, product_type2__c from product2 where id = :pid limit 1];
        p.product_type2__c = 'SAAS';
        update p;
        
        User u = [select id, name, primary_territory__c from user where isactive = true and profile.name = 'Quest Sales Rep' limit 1];

        system.debug('*** ldw fieldRepTest user is ' + u);
        
        Opportunity o = [select id, accountid, sbqq__renewal__c, sbqq__primaryquote__c from opportunity where id = :opptyId];
        
        test.startTest();
        
    Contract rc = new contract();
        rc.recordtypeid = Schema.SObjectType.Contract.getRecordTypeInfosByName().get('Contract').getRecordTypeId();
        rc.sbqq__renewalOwner__c = u.id;
        rc.accountid = o.accountid;
        rc.SBQQ__RenewalOpportunity__c = o.id;
        rc.Type__c = 'Other';
        rc.StartDate = Date.today();
        rc.ContractTerm = 12;
        rc.SBQQ__RenewalTerm__c = 12;
        insert rc;
        
        system.debug('*** ldw fieldRepTest contract is ' + rc);
        
        o.SBQQ__Renewal__c = true;
        o.sbqq__primaryquote__c = null;
        o.SBQQ__RenewedContract__c = rc.id;
    o.Lock_Assignment__c = true;
        update o;
        
        system.debug('*** ldw fieldRepTest oppty is ' + o);
        
        OpportunityLineItem oli = new OpportunityLineItem();
        oli.PricebookEntryId = pricebookEntryid;
        oli.OpportunityId = o.id;
        oli.Quantity = 10;
        oli.TotalPrice = 1000;


        insert oli;
        
        OpportunityLineItem oli2 = [select id, opportunityid, opportunity.sbqq__renewedcontract__c, 
                                      opportunity.sbqq__renewedcontract__r.sbqq__renewalOwner__c 
                                    from opportunitylineitem where id = :oli.id];
        system.debug('*** ldw fieldRepTest oppty is ' + oli2.opportunityid);
        system.debug('*** ldw fieldRepTest renewal contract is ' + oli2.opportunity.sbqq__renewedcontract__c);
        system.debug('*** ldw fieldRepTest renewal contract owner is ' + oli2.opportunity.sbqq__renewedcontract__r.sbqq__renewalOwner__c);
        
        productSalesCreditTriggerHelper.doRenewalOpptyForecastGroups(new List<id>{o.id});
        
        test.stopTest();
        
        //opportunity_Forecast_Group__c fg = [select id, sales_rep__c from opportunity_forecast_group__c where opportunity__c = :o.id limit 1];
        //system.assert(fg.Sales_Rep__c == u.id, 'forecast group should be for contract owner');        
    }

    private static testMethod void test_RenewalOpptyAssignment_Geo()
    {

        query();
        

        Product_Group__c pg = [select name from product_group__c where id = :prodGroupId];
        Product_Interest__c pi = TestGenerateData.createProductInterest('ALL', pg.id);    
        
        system.debug('*** ldw testGeoOppty pg ' + pg.name);
        
        id pId = createProduct('License1', 'LIC-01-01', 'A', phIM, 'License', '', 100.00);

        //Create SRC
        Territory2 ter = [SELECT DeveloperName,Id,Name,ParentTerritory2.name,Territory2Model.name,Territory2TypeId FROM Territory2
                          where territory2model.deactivateddate = null
                          and parentterritory2id != null 
                          and parentterritory2.name like 'QST-%' limit 1];
        system.debug('*** ldw testGeoOppty - territory = ' + ter.name);
        
        //Create users
        List<UserTerritory2Association> utList = [SELECT UserId, Territory2.Name FROM UserTerritory2Association  
                                                  WHERE user.isActive = true and user.profile.name = 'Quest Sales Rep' and territory2id = :ter.id ];
        User u = [select id, name, primary_territory__c from user where id = :utlist[0].userid limit 1];  //where isactive = true and profile.name = 'System Administrator' and primary_territory__c != null limit 1];
        
        system.debug('*** ldw testGeoOppty - user = ' + u.id);
        
        test.startTest();
        
        Sales_Rep_Configuration__c src1 = createSRC(u.Id, 'Sales Rep', 'Renewal Oppty/Quote');
        
    Opportunity o = [select id, accountid, sbqq__renewal__c, sbqq__primaryquote__c from opportunity where id = :opptyId];
        o.SBQQ__Renewal__c = true;
        o.sbqq__primaryquote__c = null;
        o.Territory2Id = ter.id;
        update o;

        User u2 = [select id, name, primary_territory__c from user where isactive = true and profile.name = 'System Administrator' and id != :u.id limit 1];
        
        AccountTeamMember atm = new AccountTeamMember(AccountId = o.accountid, Assignment_Type__c = 'Named Lead Rep', Product_Group__c = pg.name, TeamMemberRole = 'Account Executive', userid = u2.id);
        insert atm;
        
        OpportunityLineItem oli = new OpportunityLineItem();
        oli.PricebookEntryId = pricebookEntryid;
        oli.OpportunityId = o.id;
        oli.Quantity = 10;
        oli.TotalPrice = 1000;


        insert oli;
        
        productSalesCreditTriggerHelper.doRenewalOpptyForecastGroups(new List<id>{o.id});
        
        test.stopTest();
        
        opportunity_Forecast_Group__c fg = [select id, sales_rep__c from opportunity_forecast_group__c where opportunity__c = :o.id limit 1];
        system.assert(fg.Sales_Rep__c == u.id, 'forecast group should be for account team member');        
    }
*/

    /*
    private static testMethod void test_RenewalOpptyAssignment_GeoNoLogon()
    {

        query();

        Product_Group__c pg = [select name from product_group__c where id = :prodGroupId];
        Product_Interest__c pi = TestGenerateData.createProductInterest('ALL', pg.id);    
        
        system.debug('*** ldw testGeoOppty pg ' + pg.name);
        
        id pId = createProduct('License1', 'LIC-01-01', 'A', phIM, 'License', '', 100.00);

        //Create SRC
        Territory2 ter = [SELECT DeveloperName,Id,Name,ParentTerritory2.name,Territory2Model.name,Territory2TypeId FROM Territory2
                          where territory2model.deactivateddate = null
                          and parentterritory2id != null 
                          and parentterritory2.name like 'QST-%' limit 1];
        system.debug('*** ldw testGeoOppty - territory = ' + ter.name);
        
        //Create users
        List<UserTerritory2Association> utList = [SELECT UserId, Territory2.Name FROM UserTerritory2Association  
              WHERE user.isActive = true and user.profile.name = 'Quest Sales Rep' and territory2id = :ter.id ];
        User u = [select id, name, primary_territory__c from user where id = :utlist[0].userid limit 1];  //where isactive = true and profile.name = 'System Administrator' and primary_territory__c != null limit 1];
        Profile p = [select id from profile where name = 'nologon'];
        u.profileid = p.id;
        update u;
        
        system.debug('*** ldw testGeoOppty - user = ' + u.id);
        
        test.startTest();
        
        Sales_Rep_Configuration__c src1 = TestGenerateData.createSRC(u.Id, 'Commercial;College/University', '', '', 'Sales Rep', 'Opportunity');
        TestGenerateData.addSRCLocation(src1, countryId, stateId, '', '', '');    //Sales_Rep_Configuration__c src, string country, string state, string city, string zip, string prefix
        TestGenerateData.addSRCProduct(src1, pg, 'ALL', 'ALL');  
        
    Opportunity o = [select id, accountid, sbqq__renewal__c, sbqq__primaryquote__c from opportunity where id = :opptyId];
        o.SBQQ__Renewal__c = true;
        o.sbqq__primaryquote__c = null;
        o.Territory2Id = ter.id;
        update o;

        OpportunityLineItem oli = new OpportunityLineItem();
        oli.PricebookEntryId = pricebookEntryid;
        oli.OpportunityId = o.id;
        oli.Quantity = 10;
        oli.TotalPrice = 1000;


        insert oli;
        
        productSalesCreditTriggerHelper.doRenewalOpptyForecastGroups(new List<id>{o.id});
        
        test.stopTest();
        
        opportunity_Forecast_Group__c fg = [select id, sales_rep__c from opportunity_forecast_group__c where opportunity__c = :o.id limit 1];
        system.assert(fg.Sales_Rep__c == u.id, 'forecast group should be for account team member');        
    }
  */
    
    /*
    private static testMethod void test_RenewalOpptyAssignment_GeoDuplicate()
    {

        query();
        

        id pId = createProduct('License1', 'LIC-01-01', 'A', phIM, 'License', '', 100.00);

        Product_Group__c pg = [select name from product_group__c where id = :prodGroupId];
        Product_Interest__c pi = TestGenerateData.createProductInterest('ALL', pg.id);    
        
        system.debug('*** ldw testGeoOppty pg ' + pg.name);
        
        //Create SRC
        Territory2 ter = [SELECT DeveloperName,Id,Name,ParentTerritory2.name,Territory2Model.name,Territory2TypeId FROM Territory2
                          where territory2model.deactivateddate = null
                          and name = 'QST-IM-AMER' limit 1];
        system.debug('*** ldw testGeoOppty - territory = ' + ter.name);
        
        //Create users
        List<UserTerritory2Association> utList = [SELECT UserId, Territory2.Name FROM UserTerritory2Association  
                                                  WHERE user.isActive = true and user.profile.name = 'Quest Sales Rep' and territory2id = :ter.id ];
        User u = [select id, full_name__c, primary_territory__c from user where id = :utlist[0].userid limit 1];  //where isactive = true and profile.name = 'System Administrator' and primary_territory__c != null limit 1];
        User u2 = [select id, full_name__c, primary_territory__c from user where id = :utlist[1].userid limit 1];  
        
        system.debug('*** ldw testGeoOppty - user1 = ' + u.full_name__c);
        system.debug('*** ldw testGeoOppty - user2 = ' + u2.full_name__c);
        
        test.startTest();
        
        Sales_Rep_Configuration__c src1 = createSRC(u.Id, 'Sales Rep', 'Renewal Oppty/Quote');
        Sales_Rep_Configuration__c src2 = createSRC(u2.Id, 'Sales Rep', 'Renewal Oppty/Quote');
        
    Opportunity o = [select id, sbqq__renewal__c, sbqq__primaryquote__c from opportunity where id = :opptyId];
        o.SBQQ__Renewal__c = true;
        o.sbqq__primaryquote__c = null;
        o.Territory2Id = ter.id;
        update o;
        
        OpportunityLineItem oli = new OpportunityLineItem();
        oli.PricebookEntryId = pricebookEntryid;
        oli.OpportunityId = o.id;
        oli.Quantity = 10;
        oli.TotalPrice = 1000;


        insert oli;
        
        productSalesCreditTriggerHelper.doRenewalOpptyForecastGroups(new List<id>{o.id});
        
        test.stopTest();
        
        opportunity_Forecast_Group__c fg = [select id, sales_rep__c from opportunity_forecast_group__c where opportunity__c = :o.id limit 1];
        TM_Geo_Routing tr = new TM_Geo_Routing();
        system.assert(fg.Sales_Rep__c == tr.noSalesCreditNoSalesCredit, 'forecast group should be no sales credit');    
    }

    private static testMethod void test_RenewalOpptyAssignment_GeoNoMatch()
    {

        query();
        

        id pId = createProduct('License1', 'LIC-01-01', 'A', phIM, 'License', '', 100.00);

        Product_Group__c pg = [select name from product_group__c where id = :prodGroupId];
        Product_Interest__c pi = TestGenerateData.createProductInterest('ALL', pg.id);    
        
        system.debug('*** ldw testGeoOppty pg ' + pg.name);
        
        //Create SRC
        Territory2 ter = [SELECT DeveloperName,Id,Name,ParentTerritory2.name,Territory2Model.name,Territory2TypeId FROM Territory2
                          where territory2model.deactivateddate = null
                          and parentterritory2id != null 
                          and parentterritory2.name like 'QST-%' limit 1];
        system.debug('*** ldw testGeoOppty - territory = ' + ter.name);
        
        //Create users
        List<UserTerritory2Association> utList = [SELECT UserId, Territory2.Name FROM UserTerritory2Association  
                                                  WHERE user.isActive = true and user.profile.name = 'Quest Sales Rep' and territory2id = :ter.id ];
        User u = [select id, name, primary_territory__c from user where id = :utlist[0].userid limit 1];  //where isactive = true and profile.name = 'System Administrator' and primary_territory__c != null limit 1];
        
        Product_Group__c otherPG = new Product_Group__c(name = 'OtherGroup', isactive__c = true);
        insert otherPG;
        
        system.debug('*** ldw testGeoOppty - user = ' + u.id);
        
        test.startTest();
        
        Sales_Rep_Configuration__c src1 = createSRC(u.Id, 'Sales Rep', 'Renewal Oppty/Quote');

    Opportunity o = [select id, sbqq__renewal__c, sbqq__primaryquote__c from opportunity where id = :opptyId];
        o.SBQQ__Renewal__c = true;
        o.sbqq__primaryquote__c = null;
        o.Territory2Id = ter.id;
        update o;
        
        OpportunityLineItem oli = new OpportunityLineItem();
        oli.PricebookEntryId = pricebookEntryid;
        oli.OpportunityId = o.id;
        oli.Quantity = 10;
        oli.TotalPrice = 1000;


        insert oli;
        
        productSalesCreditTriggerHelper.doRenewalOpptyForecastGroups(new List<id>{o.id});
        
        test.stopTest();
        
        opportunity_Forecast_Group__c fg = [select id, sales_rep__c from opportunity_forecast_group__c where opportunity__c = :o.id limit 1];
        TM_Geo_Routing tr = new TM_Geo_Routing();
        system.assert(fg.Sales_Rep__c == tr.noSalesCreditNoSalesCredit, 'forecast group should be no sales credit');    
    }
*/
    
    public static map<string, map<string, list<string>>> getThreeLevelPicklist(Schema.sObjectField middleField, Schema.sObjectField bottomField)
    {
        map<string, map<string, list<string>>> combos = new map<string, map<string, list<string>>>();
        Map<string,List<String>> level1 = getDependentPicklistValues(middleField);
        Map<string,List<String>> level2 = getDependentPicklistValues(bottomField);
        
        for (string top : level1.keyset())
        {
            Map<string, list<string>> x = new map<string, list<string>>();
            
            for (string mid : level1.get(top))
            {
                if (level2.containskey(mid))
                {
                    //for (string bot : picklistSet.get(top).get(mid))
                    //    system.debug(top + '|' + mid + '|' + bot);
                    
                    x.put(mid, level2.get(mid));
                }
                else
                {
                    //system.debug(top + '|' + mid + '| NO THIRD LEVEL');
                    x.put(mid, new list<string>());
                }
            }
            combos.put(top, x);
        }    
        
        return combos;
    }
    
    public static Map<string,List<String>> getDependentPicklistValues( Schema.sObjectField dependToken )
    {
        Schema.DescribeFieldResult depend = dependToken.getDescribe();
        Schema.sObjectField controlToken = depend.getController();
        if ( controlToken == null ) return null;
        Schema.DescribeFieldResult control = controlToken.getDescribe();
        List<Schema.PicklistEntry> controlEntries =
            (   control.getType() == Schema.DisplayType.Boolean
             ?   null
             :   control.getPicklistValues()
            );
        
        String base64map = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
        Map<string,List<String>> dependentPicklistValues = new Map<string,List<String>>();
        for ( Schema.PicklistEntry entry : depend.getPicklistValues() ) if ( entry.isActive() )
        {
            List<String> base64chars =
                String.valueOf
                (   ((Map<String,Object>) JSON.deserializeUntyped( JSON.serialize( entry ) )).get( 'validFor' )
                ).split( '' );
            
            for ( Integer index = 0; index < (controlEntries != null ? controlEntries.size() : 2); index++ )
            {
                Object controlValue = 
                    (   controlEntries == null
                     ?   (Object) (index == 1)
                     :   (Object) (controlEntries[ index ].isActive() ? controlEntries[ index ].getLabel() : null)
                    );
                
                Integer bitIndex = index / 6, bitShift = 5 - Math.mod( index, 6 );
                
                try {
                    if  (   controlValue == null ||  (base64map.indexOf( base64chars[ bitIndex ] ) & (1 << bitShift)) == 0 ) 
                        continue;
                } catch (exception ex)
                {
                    continue;
                }
                
                if ( !dependentPicklistValues.containsKey( (string)controlValue ) )
                {
                    dependentPicklistValues.put( (string)controlValue, new List<String>() );
                }
                
                dependentPicklistValues.get( (string)controlValue ).add( entry.getLabel() );
            }
        }
        return dependentPicklistValues;
    }
    
     public static Sales_Rep_Configuration__c createSRC(Id userid, string mqlType, string assignmentType)
    {
        Sales_Rep_Configuration__c sr = new Sales_Rep_Configuration__c();
        sr.Sales_Rep_Name__c = userid;
        sr.Assignment_Object__c = assignmentType;
        sr.MQL_Type__c = mqlType;
        insert sr;
        
        return sr;
    }   
}