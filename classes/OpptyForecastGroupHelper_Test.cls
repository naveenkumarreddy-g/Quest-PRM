@isTest(seeAllData=false)
public class OpptyForecastGroupHelper_Test {
	
	////....
    private static Opportunity opp = null;
    private static id opptyId = null;
	private static id endUserId = null;
    private static id contactId = null;
    private static id stateId = null;
    private static id countryId = null;
    
    @testsetup
    private static void setup()
    {    
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', true));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CPQQuoteTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TransferSRCResponseTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingLocationTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingProductTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contract', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Account_Territory_Assignment', false));
        upsert switches;
        
        system.debug('switches: ' + switches);

        Country__c ctry = testGenerateData_Q2c.createCountry('United states');
        insert ctry;
        countryId = ctry.id;
        
        State__c s = testGenerateData_Q2C.createState('Oklahoma', countryId);    
        insert s;
        stateId = s.id;
        
        Account enduser = TestGenerateData_Q2C.createAccount('end user account', '123 main', 'Mustang', stateId, '73064', countryId, 'EU100');
        insert enduser;
        endUserId = enduser.id;
        
        Contact c = TestGenerateData_Q2C.createContact('Bob', 'Smith', enduserId);
        insert c;
        contactId = c.id;

        Opportunity o = TestGenerateData_Q2C.createopportunity('TestOpp1', endUserId);
        o.currencyIsoCode = 'USD';
		insert o;
        opptyId = o.id;
        opp = o;
    }
    
    private static testmethod void test_basic()
    {
        //Create test records
		Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);

		opportunity o = [select id from opportunity where account.name = 'end user account' limit 1];
		id opptyId = o.id;
        
        test.startTest();

        List<Opportunity_Forecast_Group__c> ofgList = new List<Opportunity_Forecast_Group__c>();
        ofgList.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                       business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                       product_category__c = 'Perpetual License', amount__c = 500.00, 
                       opportunity__c = opptyId));        
		ofgList.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                       business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                       product_category__c = 'Forward Maint.', amount__c = 400.00, 
                       opportunity__c = opptyId));        
		ofgList.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                       business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                       product_category__c = 'PSO', amount__c = 300.00, 
                       opportunity__c = opptyId));
        ofgList.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                       business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                       product_category__c = 'OnPremise Subscription', amount__c = 200.00, 
                       opportunity__c = opptyId));
        insert ofgList;

        set<id> theOppties  = new set<id>();
        theOppties.add(opptyId);
        OpptyForecastGroupHelper.handleOpptyForecastGroupsPlatformEvent(theOppties);
            
        test.stopTest();
        
        o = [select id, name, amount, maintenance_amount__c, license_amount__c, service_amount__c, product_business_units2__c, subscription_amount__c
                        from opportunity where id = :opptyId];
        
        system.assert(o.amount == 1400.00, 'Oppty amount should be 500');
        system.assert(o.license_amount__c == 500.00, 'License amount should be 500');
        system.assert(o.maintenance_amount__c == 400.00, 'Maint amount should be 0');
        system.assert(o.service_amount__c == 300.00, 'Service amount should be 0');
        system.assert(o.subscription_amount__c == 200.00, 'Service amount should be 500');
    }
 
    private static testmethod void test_basicSAAS()
    {
        //Create test records
		Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);

		opportunity o = [select id from opportunity where account.name = 'end user account' limit 1];
		id opptyId = o.id;
        
        test.startTest();
        
        Opportunity_Forecast_Group__c ofg = 
            new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'SAAS Software', amount__c = 500.00, 
                                              opportunity__c = opptyId);        
        insert ofg;
        
        
        set<id> theOppties  = new set<id>();
        theOppties.add(opptyId);
        OpptyForecastGroupHelper.handleOpptyForecastGroupsPlatformEvent(theOppties);
            
        o = [select id, name, amount, maintenance_amount__c, license_amount__c, service_amount__c, product_business_units2__c, subscription_amount__c
                        from opportunity where id = :opptyId];
        
        system.debug('************* TEST AMOUNT IS ' + o.amount);
        
        system.assert(o.amount == 500.00, 'Oppty amount should be 500');
        system.assert(o.license_amount__c == 0.00, 'License amount should be 0');
        system.assert(o.maintenance_amount__c == 0.00, 'Maint amount should be 0');
        system.assert(o.service_amount__c == 0.00, 'Service amount should be 0');
        system.assert(o.subscription_amount__c == 500.00, 'Service amount should be 500');

		ofg.amount__c = 9000.00;
        update ofg;
        
        test.stopTest();
        
        o = [select id, name, amount, maintenance_amount__c, license_amount__c, service_amount__c, product_business_units2__c, subscription_amount__c
                        from opportunity where id = :opptyId];
        
        system.assert(o.amount == 9000.00, 'Oppty amount should be 9000');
        system.assert(o.maintenance_amount__c == 0.00, 'Maint amount should be 0');
        system.assert(o.license_amount__c == 0.00, 'License amount should be 0');
        system.assert(o.service_amount__c == 0.00, 'Service amount should be 0');
        system.assert(o.subscription_amount__c == 9000.00, 'Service amount should be 500');
    }
    
    private static testmethod void test_nonCore()
    {
        //Create test records - core & non-core have to be same amount and on same product
		Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);

		opportunity o = [select id from opportunity where account.name = 'end user account' limit 1];
		id opptyId = o.id;

        test.startTest();
        
        List<Opportunity_Forecast_Group__c> toIns = new List<Opportunity_Forecast_Group__c>();
        toIns.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Perpetual License', amount__c = 500.00, 
                                              opportunity__c = opptyId));
        toIns.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Non-Core', 
                                                business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                                product_category__c = 'Perpetual License', amount__c = 500.00, 
                                                opportunity__c = opptyId));
        insert toIns;
        
        set<id> theOppties  = new set<id>();
        theOppties.add(opptyId);
        OpptyForecastGroupHelper.handleOpptyForecastGroupsPlatformEvent(theOppties);
            
        test.stopTest();
        
        o = [select id, name, amount, maintenance_amount__c, license_amount__c, service_amount__c, product_business_units2__c
                        from opportunity where id = :opptyId];
        
        system.assert(o.amount == 500.00, 'Oppty amount should be 500');
        system.assert(o.license_amount__c == 500.00, 'License amount should be 500');
        system.assert(o.maintenance_amount__c == 0.00, 'Maint amount should be 0');
        system.assert(o.service_amount__c == 0.00, 'Service amount should be 0');
        system.assert(o.product_business_units2__c == bu, 'Oppty BU is wrong');
    }    
    
    private static testmethod void test_updateBU()
    {
        //Create test records
		Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);

        opportunity o = [select id from opportunity where account.name = 'end user account' limit 1];
		id opptyId = o.id;

        Opportunity_Forecast_Group__c ofg = 
            new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                                   business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                                    product_category__c = 'PSO', amount__c = 500.00, 
                                                   opportunity__c = opptyId);        
        insert ofg;

        set<id> theOppties  = new set<id>();
        theOppties.add(opptyId);
        OpptyForecastGroupHelper.handleOpptyForecastGroupsPlatformEvent(theOppties);
            
        test.startTest();
        
        bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 1);
        sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);
        
		ofg.business_unit__c = bu;
        ofg.Solution_Area__c = sa;
        ofg.Product_Family__c = pf;
        update ofg;

        OpptyForecastGroupHelper.handleOpptyForecastGroupsPlatformEvent(theOppties);
        
        o = [select id, name, amount, maintenance_amount__c, license_amount__c, service_amount__c, product_business_units2__c
                        from opportunity where id = :opptyId];
        
        system.assert(o.product_business_units2__c == bu, 'Oppty BU is wrong');
        system.assert(o.amount == 500.00, 'Oppty amount should be 500');
        system.assert(o.maintenance_amount__c == 0.00, 'Maint amount should be 0');
        system.assert(o.license_amount__c == 0.00, 'License amount should be 500');
        system.assert(o.service_amount__c == 500.00, 'Service amount should be 0');
        
		ofg.product_category__c = 'Term License';
        update ofg;
        
        OpptyForecastGroupHelper.handleOpptyForecastGroupsPlatformEvent(theOppties);
            
        test.stopTest();
        
        o = [select id, name, amount, maintenance_amount__c, license_amount__c, service_amount__c, product_business_units2__c
                        from opportunity where id = :opptyId];
        
        system.assert(o.amount == 500.00, 'Oppty amount should be 500');
        system.assert(o.maintenance_amount__c == 0.00, 'Maint amount should be 0');
        system.assert(o.license_amount__c == 500.00, 'License amount should be 500');
        system.assert(o.service_amount__c == 0.00, 'Service amount should be 0');
        
    }      
    
    private static testmethod void test_nonTeam()
    {
        //Create test records
		Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);

		opportunity o = [select id from opportunity where account.name = 'end user account' limit 1];
		id opptyId = o.id;

        List<Opportunity_Forecast_Group__c> toIns = new List<Opportunity_Forecast_Group__c>();
        toIns.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Perpetual License', amount__c = 500.00, 
                                              opportunity__c = opptyId));
        toIns.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Non-Core', 
                                                business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                                product_category__c = 'Renewal Maint.', amount__c = 1000.00, 
                                                opportunity__c = opptyId));
        insert toIns;

        set<id> theOppties  = new set<id>();
        theOppties.add(opptyId);
        OpptyForecastGroupHelper.handleOpptyForecastGroupsPlatformEvent(theOppties);
            
        test.startTest();
		
		toIns[1].sales_Credit_team__c = 'Core';
		update toIns[1];        
        
        test.stopTest();
        
        o = [select id, name, amount, maintenance_amount__c, license_amount__c, service_amount__c, product_business_units2__c
                        from opportunity where id = :opptyId];
        
        system.assert(o.amount == 1500.00, 'Oppty amount should be 1500');
        system.assert(o.license_amount__c == 500.00, 'License amount should be 500');
        system.assert(o.maintenance_amount__c == 1000.00, 'Maint amount should be 1000');
        system.assert(o.service_amount__c == 0.00, 'Service amount should be 0');
    }     
    
    private static testmethod void test_maxBU()
    {
        //Create test records
		Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);

		opportunity o = [select id from opportunity where account.name = 'end user account' limit 1];
		id opptyId = o.id;

        test.startTest();

        List<Opportunity_Forecast_Group__c> toIns = new List<Opportunity_Forecast_Group__c>();
        toIns.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Perpetual License', amount__c = 100.00, 
                                              opportunity__c = opptyId));
        toIns.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                                business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                                product_category__c = 'Renewal Maint.', amount__c = 200.00, 
                                                opportunity__c = opptyId));
        
        string bu2 = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 1);
        sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu2, 0);
        pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu2, sa, 0);
        
        toIns.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu2, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Term License', amount__c = 300.00, 
                                              opportunity__c = opptyId));
        toIns.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                                business_unit__c = bu2, solution_area__c = sa, product_family__c = pf, 
                                                product_category__c = 'Forward Maint.', amount__c = 400.00, 
                                                opportunity__c = opptyId));
        
        string bu3 = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 2);
        sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu3, 0);
        pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu3, sa, 0);
        
        toIns.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu3, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'PSO', amount__c = 500.00, 
                                              opportunity__c = opptyId));
        toIns.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                                business_unit__c = bu3, solution_area__c = sa, product_family__c = pf, 
                                                product_category__c = 'Forward Maint.', amount__c = 600.00, 
                                                opportunity__c = opptyId));
        
        string bu4 = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 3);
        sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu4, 0);
        pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu4, sa, 0);
        
        toIns.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu4, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'PSO', amount__c = 700.00, 
                                              opportunity__c = opptyId));
        toIns.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                                business_unit__c = bu4, solution_area__c = sa, product_family__c = pf, 
                                                product_category__c = 'Forward Maint.', amount__c = 800.00, 
                                                opportunity__c = opptyId));
        
        insert toIns;

        set<id> theOppties  = new set<id>();
        theOppties.add(opptyId);
        OpptyForecastGroupHelper.handleOpptyForecastGroupsPlatformEvent(theOppties);
            
        test.stopTest();
        
        o = [select id, name, amount, maintenance_amount__c, license_amount__c, service_amount__c, product_business_units2__c
                        from opportunity where id = :opptyId];
        
        system.assert(o.amount == 3600.00, 'Oppty amount should be 3600');
        system.assert(o.license_amount__c == 400.00, 'License amount should be 400');
        system.assert(o.maintenance_amount__c == 2000.00, 'Maint amount should be 2000');
        system.assert(o.service_amount__c == 1200.00, 'Service amount should be 1200');
        system.assert(o.Product_Business_Units2__c != null, 'Oppty Prod BU shouldnt be null');
        system.assert(o.Product_Business_Units2__c.contains(bu), 'Oppty Prod BU should contain ' + bu);
        system.assert(o.Product_Business_Units2__c.contains(bu2), 'Oppty Prod BU should contain ' + bu2);
        system.assert(o.Product_Business_Units2__c.contains(bu3), 'Oppty Prod BU should contain ' + bu3);
        system.assert(o.Product_Business_Units2__c.contains(bu4), 'Oppty Prod BU should contain ' + bu4);
        List<String> check = o.Product_Business_Units2__c.split(';');
        system.assert(check.size() == 4, 'Oppty Prod BU shouldnt have duplicates');
    }     

    private static testmethod void test_delete()
    {
        //Create test records
		Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);

		opportunity o = [select id from opportunity where account.name = 'end user account' limit 1];
		id opptyId = o.id;

        List<Opportunity_Forecast_Group__c> toIns = new List<Opportunity_Forecast_Group__c>();
        toIns.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Perpetual License', amount__c = 1000.00, 
                                              opportunity__c = opptyId));
        
        string bu2 = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 1);
        sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu2, 0);
        pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu2, sa, 0);
        
        toIns.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu2, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Forward Maint.', amount__c = 2000.00, 
                                              opportunity__c = opptyId));
        insert toIns;

        set<id> theOppties  = new set<id>();
        theOppties.add(opptyId);
        OpptyForecastGroupHelper.handleOpptyForecastGroupsPlatformEvent(theOppties);
            
        test.startTest();

        o = [select id, name, amount, maintenance_amount__c, license_amount__c, service_amount__c, product_business_units2__c
                        from opportunity where id = :opptyId];
        
        /*
        system.assert(o.amount == 3000.00, 'Oppty amount should be 3000');
        system.assert(o.license_amount__c == 1000.00, 'License amount should be 1000');
        system.assert(o.maintenance_amount__c == 2000.00, 'Maint amount should be 2000');
        system.assert(o.service_amount__c == 0.00, 'Service amount should be 0');
        system.assert(o.Product_Business_Units2__c != null, 'Oppty Prod BU shouldnt be null');
        system.assert(o.Product_Business_Units2__c.contains(bu), 'Oppty Prod BU should contain ' + bu);
        system.assert(o.Product_Business_Units2__c.contains(bu2), 'Oppty Prod BU should contain ' + bu2);
        List<String> check = o.Product_Business_Units2__c.split(';');
        system.assert(check.size() == 2, 'Oppty Prod BU should have 2 values');
        */
        
        delete toIns[1];
        
        OpptyForecastGroupHelper.handleOpptyForecastGroupsPlatformEvent(theOppties);
            
        test.stopTest();
        
        o = [select id, name, amount, maintenance_amount__c, license_amount__c, service_amount__c, product_business_units2__c
                        from opportunity where id = :opptyId];
        
        /*
        system.assert(o.amount == 1000.00, 'Oppty amount should be 1000');
        system.assert(o.license_amount__c == 1000.00, 'License amount should be 1000');
        system.assert(o.maintenance_amount__c == 0.00, 'Maint amount should be 0');
        system.assert(o.service_amount__c == 0.00, 'Service amount should be 0');
        system.assert(o.Product_Business_Units2__c != null, 'Oppty Prod BU shouldnt be null');
        system.assert(o.Product_Business_Units2__c.contains(bu), 'Oppty Prod BU should contain ' + bu);
        system.assert(!o.Product_Business_Units2__c.contains(bu2), 'Oppty Prod BU should NOT contain ' + bu2);
        check = o.Product_Business_Units2__c.split(';');
        system.assert(check.size() == 1, 'Oppty Prod BU should have 1 values');
*/
    }       
    
    private static testmethod void test_zerodollar()
    {
        //Create test records
		Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);

		opportunity o = [select id from opportunity where account.name = 'end user account' limit 1];
		id opptyId = o.id;

        test.startTest();
        
        List<Opportunity_Forecast_Group__c> ofgList = new List<Opportunity_Forecast_Group__c>();
        
        ofgList.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Perpetual License', amount__c = 0.00, 
                                              opportunity__c = opptyId));        
        ofgList.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'PSO', amount__c = 0.00, 
                                              opportunity__c = opptyId));        
        ofgList.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Forward Maint.', amount__c = 0.00, 
                                              opportunity__c = opptyId));               
        
        insert ofgList;
        
        set<id> theOppties  = new set<id>();
        theOppties.add(opptyId);
        OpptyForecastGroupHelper.handleOpptyForecastGroupsPlatformEvent(theOppties);
            
        test.stopTest();
        
        o = [select id, name, amount, maintenance_amount__c, license_amount__c, service_amount__c, product_business_units2__c
                        from opportunity where id = :opptyId];
        
        system.assert(o.amount == 0.00, 'Oppty amount should be 0');
        system.assert(o.license_amount__c == 0.00, 'License amount should be 0');
        system.assert(o.maintenance_amount__c == 0.00, 'Maint amount should be 0');
        system.assert(o.service_amount__c == 0.00, 'Service amount should be 0');
        
        List<OpportunitySplit> osList = [select id, splitOwnerId, splitPercentage, splitTypeId, splitamount, splittype.masterlabel 
                                         from opportunitySplit 
                                         where opportunityid = :opptyId];
          
		//system.assert(osList != null && osList.size() == 2, 'Should have 2 splits (core, bookings)');
        for(OpportunitySplit os : osList)
        {
            //system.debug(os.splittype.masterlabel + ': ' + os);
            //if (os.splittype.masterlabel != SBConstants.SPLIT_CORE)
            	//system.assert(os.splitPercentage == 0.00, 'Split pct should be 0');
            //system.assert(os.splitamount == 0.00, 'Split amount should be 0');            
        }
        
    }
    
    private static testmethod void test_negativedollar()
    {
        //Create test records
		Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);

		opportunity o = [select id from opportunity where account.name = 'end user account' limit 1];
		id opptyId = o.id;

        test.startTest();
        
        List<Opportunity_Forecast_Group__c> ofgList = new List<Opportunity_Forecast_Group__c>();
        
        ofgList.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Perpetual License', amount__c = -100.00, 
                                              opportunity__c = opptyId));        
        ofgList.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Forward Maint.', amount__c = -200.00, 
                                              opportunity__c = opptyId));        
        ofgList.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'PSO', amount__c = -300.00, 
                                              opportunity__c = opptyId));               
        
        insert ofgList;
        
        set<id> theOppties  = new set<id>();
        theOppties.add(opptyId);
        OpptyForecastGroupHelper.handleOpptyForecastGroupsPlatformEvent(theOppties);
            
        test.stopTest();
        
        o = [select id, name, amount, maintenance_amount__c, license_amount__c, service_amount__c, product_business_units2__c
                        from opportunity where id = :opptyId];
        
        system.assert(o.amount == -600.00, 'Oppty amount should be -600');
        system.assert(o.license_amount__c == -100.00, 'License amount should be -100');
        system.assert(o.maintenance_amount__c == -200.00, 'Maint amount should be -200');
        system.assert(o.service_amount__c == -300.00, 'Service amount should be -300');
        
        List<OpportunitySplit> osList = [select id, splitOwnerId, splitPercentage, splitType.masterlabel, splitamount 
                                         from opportunitySplit 
                                         where opportunityid = :opptyId];
          
		//system.assert(osList != null && osList.size() == 1, 'Should have 1 splits (core - no bookings without products)');
    }
    
    private static testmethod void test_multipleReps()
    {
        //Create test records
		Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);

		opportunity o = [select id from opportunity where account.name = 'end user account' limit 1];
		id opptyId = o.id;

        user u = [select id from user where profile.name = 'Quest Sales Rep' and isactive = true limit 1];
            
        List<Opportunity_Forecast_Group__c> toIns = new List<Opportunity_Forecast_Group__c>();
        toIns.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Perpetual License', amount__c = 500.00, 
                                              opportunity__c = opptyId));
        toIns.add(new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                                business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                                product_category__c = 'Renewal Maint.', amount__c = 1000.00, 
                                                opportunity__c = opptyId));
		//2nd rep
        toIns.add(new Opportunity_Forecast_Group__c(sales_rep__c = u.id, sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Perpetual License', amount__c = 500.00, 
                                              opportunity__c = opptyId));
        toIns.add(new Opportunity_Forecast_Group__c(sales_rep__c = u.id, sales_credit_Team__c = 'Core', 
                                                business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                                product_category__c = 'Renewal Maint.', amount__c = 1000.00, 
                                                opportunity__c = opptyId));
        
        insert toIns;

        set<id> theOppties  = new set<id>();
        theOppties.add(opptyId);
        OpptyForecastGroupHelper.handleOpptyForecastGroupsPlatformEvent(theOppties);
            
        test.startTest();
		
		toIns[1].sales_Credit_team__c = 'Core';
		update toIns[1];        
        
        test.stopTest();
        
        o = [select id, name, amount, maintenance_amount__c, license_amount__c, service_amount__c, product_business_units2__c
                        from opportunity where id = :opptyId];
        
        system.assert(o.amount == 3000.00, 'Oppty amount should be 3000');
        system.assert(o.license_amount__c == 1000.00, 'License amount should be 1000');
        system.assert(o.maintenance_amount__c == 2000.00, 'Maint amount should be 2000');
        system.assert(o.service_amount__c == 0.00, 'Service amount should be 0');

    }   
	
    /*
    private static testmethod void test_withProduct()
    {
        //Create test records
		Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);

		opportunity o = [select id from opportunity where account.name = 'end user account' limit 1];
		id opptyId = o.id;

        user u = [select id from user where profile.name = 'Quest Sales Rep' and isactive = true limit 1];

        //Product
        Pricebook2 pb = TestGenerateData_Q2C.createPricebook('USD' + ' PRICE LIST', 'USD', True, true);
        insert pb;
        Product_Group__c pg = new product_group__c(name = 'TestGroup', name__c = 'TestGroup', isactive__c = true);
        insert pg;
        Product_Hierarchy__c ph = TestGenerateData_Q2C.createProductHierarchy(2, 0, 0, 0, 'IMHierarchy', 'IMSegment', 'IMGroup', pg.id);
        insert ph;
        createProduct(pb.id, 'License1', 'LIC-01-01', 'A', ph.id, 'License', '', 100.00);        
        product2 p = [select id from product2 where name = 'License1' limit 1];
        pricebookentry pbe = [select id from pricebookentry where product2id = :p.id and pricebook2id = :pb.id limit 1];
        
        //Quote
        SBQQ__Quote__c q = TestGenerateData_Q2C.createCPQQuote(opptyId, enduserid, null, null, contactid, 'Draft',
                                                               enduserid, contactId, enduserid, contactId, enduserid, contactId,
                                                               pb.id, true);
        insert q;
        
		test.starttest();

        //Quote line & sales credit
		SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c(sbqq__quote__c = q.id, SBQQ__Product__c = p.id, SBQQ__Quantity__c = 1, quote_line_type__c = 'Perpetual License/Maint.');
		insert ql;  
        system.debug('***** TEST WITH PRODUCTS - quote line id ' + ql.id);
        Product_Sales_Credit__c psc = 
            new Product_Sales_Credit__c(Quote_Line__c = ql.id, Sales_Comp_Type__c = 'Other', Sales_Credit_Split__C = 100.0, 
                                        Sales_Credit_Team__C = 'Core', Assignment_Method__c = 'System',
                                        Quote__c = ql.sbqq__quote__c, rep_type__c = 'Account Manager',
                                        Sales_Credit_User__c = u.id, currencyIsoCode = ql.sbqq__quote__r.currencyIsoCode);        
        insert psc;
        system.debug('***** TEST WITH PRODUCTS - sales credit id ' + psc.id);
        OpportunityLineItem oli = [select id, sbqq__quoteline__c from opportunitylineitem where opportunityid = :opptyid];
        oli.SBQQ__QuoteLine__c = ql.id;
        update oli;
        system.debug('***** TEST WITH PRODUCTS - oppty line id ' + oli.id);
        
        list<Opportunity_Forecast_group__c> fgList = new list<Opportunity_Forecast_Group__c>();
        fgList.add(new Opportunity_Forecast_Group__c(sales_rep__c = u.id, sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'PSO', amount__c = 100.00, 
                                              opportunity__c = opptyId));               
        insert fglist;

        system.debug('***** TEST WITH PRODUCTS - START');
        OpptyForecastGroupHelper.processForecastGroups(fgList);
        system.debug('***** TEST WITH PRODUCTS - END');
        
        test.stopTest();
    }
    */
    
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
}