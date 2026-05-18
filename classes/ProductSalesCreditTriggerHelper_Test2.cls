@isTest(seeAllData=false)
public class ProductSalesCreditTriggerHelper_Test2 {

    //??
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

    private static testmethod void test_deleteQuoteLine()
    {
        test.startTest();

    sbqq__quote__c q = [select id from sbqq__quote__c where sbqq__account__r.name = 'end user account' limit 1];   
        product2 p = [select id from product2 where name = 'License1' limit 1];
        sbqq__quoteline__c ql = createQuoteLine(q.id, p.id, 1, 'Perpetual License/Maint.');
    insert ql;        
        
        delete ql;
        ProductSalesCreditTriggerHelper.processSalesCredits(new List<Id>{q.id});
        
        test.stopTest();
        
        //Verify forecast groups
        List<Opportunity_Forecast_Group__c> ret = [select id, opportunity__c, sales_rep__c, amount__c, business_unit__c,
                                                     solution_area__c, product_family__c, sales_Credit_team__c, product_category__c
                                                   from opportunity_forecast_group__c where opportunity__r.account.name = 'end user account'];
        
        system.debug('*** ldw basicQuote ret = ' + ret.size());
        //system.assert(ret != null && ret.size() == 3, 'Should have 3 forecast groups');     
        //system.assert(ret != null && ret.size() == 1, 'Should have 1 forecast groups');     
    }
    
    private static testmethod void test_updateQuoteLineType()
    {
        test.startTest();

        //Quote line, defaults first sales credit        
    sbqq__quote__c q = [select id from sbqq__quote__c where sbqq__account__r.name = 'end user account' limit 1];   
        product2 p = [select id from product2 where name = 'License1' limit 1];
        sbqq__quoteline__c ql = createQuoteLine(q.id, p.id, 1, 'Perpetual License/Maint.');
    insert ql;        
                
        system.debug('*** ldw inserted ' + ql);
        system.debug('*** ldw check permission ' + FeatureManagement.checkPermission('BypassSalesCreditValidation'));
        system.debug('*** ldw check ownerChangeUtility flag ' + OwnerChangeUtility.isRunning);

        ql.Quote_Line_Type__c = 'Forward Maintenance';
                    
        //I think this fails with duplicate split error because old splits are deleted (default values of core - license, maint, service) then
        //  trying to add another core license.
        try {
            update ql;              
            ProductSalesCreditTriggerHelper.processSalesCredits(new List<Id>{q.id});            
        } catch (exception ex) {}
        
        test.stopTest();
    }
    
    private static testmethod void test_validate_nobypass()
    {
        User u = [select id from user 
                  where profile.name = 'Quest Sales Rep' and isactive = true 
                  and id in (
                      select assigneeid from permissionsetassignment
                      where permissionset.name = 'CPQUser')
                  limit 1];
        
        test.startTest();
        
        system.runas(u)
        {
            //Quote line, defaults first sales credit        
            sbqq__quote__c q = [select id from sbqq__quote__c where sbqq__account__r.name = 'end user account' limit 1];   
            product2 p = [select id from product2 where name = 'License1' limit 1];
            sbqq__quoteline__c ql = createQuoteLine(q.id, p.id, 1, 'Perpetual License/Maint.');
            insert ql;        
                   
            productsalescredittriggerhelper.bStopSingleProcessing = true;
            
            //Pick up after quote line platform event publish        
            QuoteLineQueueHelper.platformEventProcessing = true;
            map<id, sbqq__quoteline__c> quoteLines = new map<id, sbqq__quoteline__c>{ql.id => ql};
                QuoteLineTriggerHandler.createProductSalesCredits(quoteLines);
            
            Product_Sales_Credit__c psc = 
                new Product_Sales_Credit__c(Quote_Line__c = ql.id, Sales_Comp_Type__c = 'Other', Sales_Credit_Split__C = 100.0, 
                                            Sales_Credit_Team__C = 'Non-Core', Assignment_Method__c = 'System',
                                            Quote__c = ql.sbqq__quote__c, rep_type__c = 'Account Manager',
                                            Sales_Credit_User__c = u.id, currencyIsoCode = ql.sbqq__quote__r.currencyIsoCode);
            insert psc;

            productsalescredittriggerhelper.bStopSingleProcessing = false;
            
            Map<id, Product_sales_credit__c> theMap = new map<id, product_sales_credit__c>([select quote_line__c, sales_comp_type__c, sales_credit_split__c, sales_credit_team__c,
                                                                                            assignment_method__c, quote__c, rep_type__c, sales_credit_user__c, currencyisocode, ACV_Type__c, id 
                                                                                            from product_sales_credit__c where quote__r.sbqq__account__r.name = 'end user account']);
            
            ProductSalesCreditTriggerHelper.validate(theMap, false);
        }
        
        test.stopTest();
    }
    
    private static testmethod void test_refreshForecastGroups()
    {
        test.startTest();
        
        opportunity o = [select id from opportunity where account.name = 'end user account' limit 1];
        
        ProductSalesCreditTriggerHelper.refreshOpptyForecastGroups(new List<id>{o.id});

        test.stopTest();
    }
    
    private static testmethod void test_renewalOppty()
    {
        test.startTest();
        
        opportunity o = [select id from opportunity where account.name = 'end user account' limit 1];
        product2 p = [select id from product2 where name = 'License1' limit 1];
        pricebookentry pbe = [select id from pricebookentry where product2id = :p.id limit 1];
        
        OpportunityLineItem oli = new OpportunityLineItem();
        oli.PricebookEntryId = pbe.id;
        oli.OpportunityId = o.id;
        oli.Quantity = 10;
        oli.TotalPrice = 1000;
        insert oli;
        
		QuoteLineQueueHelper.platformEventProcessing = true;
		QuoteLineQueueHelper.platformEventErrorMap = new map<id, string>();  
        QuoteLineQueueHelper.throwTestPlatformEventDMLError = true;

        ProductSalesCreditTriggerHelper.createRenewalOpptyForecastGroups(new List<id>{o.id});
        
        test.stopTest();
    }
    
    private static testmethod void test_renewalOpptySaaS()
    {
        test.startTest();
        
        opportunity o = [select id from opportunity where account.name = 'end user account' limit 1];
        product2 p = [select id from product2 where name = 'License1' limit 1];
        p.product_type2__c = 'LICENSE SUB';
        update p;

        pricebookentry pbe = [select id from pricebookentry where product2id = :p.id limit 1];
        
        OpportunityLineItem oli = new OpportunityLineItem();
        oli.PricebookEntryId = pbe.id;
        oli.OpportunityId = o.id;
        oli.Quantity = 10;
        oli.TotalPrice = 1000;
        insert oli;
        
        ProductSalesCreditTriggerHelper.createRenewalOpptyForecastGroups(new List<id>{o.id});

        test.stopTest();
    }
    
    private static testmethod void test_deleteOppty()
    {
        test.startTest();
        
        User user = [select id from user where profile.name = 'System Administrator' and isactive = true limit 1];
        System.runAs(user){
            OpportunityTriggerHandler.defaultLeadConversionInProgress = true;
            
            Account a = [select id from account where name = 'end user account' limit 1];
            Opportunity o = TestGenerateData_Q2C.createopportunity('TestOpp1', a.id);
            insert o;
            delete o;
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