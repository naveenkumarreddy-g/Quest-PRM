@istest(SeeAllData=false)
public class SetForecastGroupAmountUSD_batch_Test 
{
    private static id opptyId = null;
	private static id endUserId = null;
    private static id contactId = null;
    private static id stateId = null;
    private static id countryId = null;
    private static id quoteId = null;
    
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
    }
    
    private static testmethod void test_batchJob()
    {
        //Create test records, oppty close is today + 14
        setup('EUR');

        Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);

        test.startTest();
        
        Opportunity_Forecast_Group__c ofg = 
            new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Perpetual License', amount__c = 500.00, 
                                              opportunity__c = opptyid);        
        insert ofg;
        
        opportunitytriggerhandler.runBeforeUpdateOnce = false;
        
        ofg.Amount_USD_at_Oppty_Close__c = 0;
        update ofg;

        opportunitytriggerhandler.runBeforeUpdateOnce = false;
        
        Database.BatchableContext BC;
        SetForecastGroupAmountUSD_batch b = new  SetForecastGroupAmountUSD_batch(2);
        database.executeBatch(b,1);
        ID myBatchJobIDTask = database.executebatch(b);
        
        Test.stopTest();
     
        ofg = [select amount__c, amount_usd_at_oppty_close__c from Opportunity_Forecast_Group__c where id = :ofg.id];
        Opportunity o = [select id, currencyisocode, closedate from opportunity where id = :opptyId];
        decimal divider = 1; 
        for (DatedConversionRate r : [Select ConversionRate, IsoCode, NextStartDate, StartDate from DatedConversionRate where isocode = 'EUR' order by createddate])
        {
                if(o.closedate >= r.StartDate && o.closedate < r.NextStartDate)
                    divider = r.ConversionRate;
        }
        decimal amt = ofg.Amount__c;
        system.debug('*** ldw test calc ' + amt + ', ' + ofg.Amount_USD_at_Oppty_Close__c + ', ' + divider + ', ' + o.closedate);
        system.assert(ofg.Amount_USD_at_Oppty_Close__c == amt.Divide(divider, 2, System.Roundingmode.HALF_EVEN), 'Calculation is wrong ' + amt + ', ' + ofg.Amount_USD_at_Oppty_Close__c + ', ' + divider);
    }
    
    private static testmethod void test_batchJob2()
    {
        //Create test records, oppty close is today + 14
        setup('EUR');

        Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);

        test.startTest();
        
        Opportunity_Forecast_Group__c ofg = 
            new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Perpetual License', amount__c = 500.00, 
                                              opportunity__c = opptyid);        
        insert ofg;
        
        ofg.Amount_USD_at_Oppty_Close__c = 0;
        update ofg;
        
        Database.BatchableContext BC;
        SetForecastGroupAmountUSD_batch b = new  SetForecastGroupAmountUSD_batch(1);
        database.executeBatch(b,1);
        ID myBatchJobIDTask = database.executebatch(b);
        
        Test.stopTest();
     
        ofg = [select amount__c, amount_usd_at_oppty_close__c from Opportunity_Forecast_Group__c where id = :ofg.id];
        Opportunity o = [select id, currencyisocode, closedate from opportunity where id = :opptyId];
        decimal divider = 1; 
        for (DatedConversionRate r : [Select ConversionRate, IsoCode, NextStartDate, StartDate from DatedConversionRate where isocode = 'EUR' order by createddate])
        {
                if(o.closedate >= r.StartDate && o.closedate < r.NextStartDate)
                    divider = r.ConversionRate;
        }
        decimal amt = ofg.Amount__c;
        system.debug('*** ldw test calc ' + amt + ', ' + ofg.Amount_USD_at_Oppty_Close__c + ', ' + divider + ', ' + o.closedate);
        system.assert(ofg.Amount_USD_at_Oppty_Close__c == amt.Divide(divider, 2, System.Roundingmode.HALF_EVEN), 'Calculation is wrong ' + amt + ', ' + ofg.Amount_USD_at_Oppty_Close__c + ', ' + divider);
    }    

    private static testmethod void test_schedule()
    {
        //Create test records, oppty close is today + 14
        setup('EUR');

        Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);

        test.startTest();
        
        Opportunity_Forecast_Group__c ofg = 
            new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Perpetual License', amount__c = 500.00, 
                                              opportunity__c = opptyid);        
        insert ofg;
        
        ofg.Amount_USD_at_Oppty_Close__c = 0;
        update ofg;
        
        SetForecastGroupAmountUSD_Scheduler rb = new SetForecastGroupAmountUSD_Scheduler();
        SchedulableContext c;
        rb.execute(c);
        
        Test.stopTest();
     
    }    
    
    private static testmethod void test_errors()
    {
        //Create test records, oppty close is today + 14
        setup('EUR');

        Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);

        test.startTest();
        
        Opportunity_Forecast_Group__c ofg = 
            new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Perpetual License', amount__c = 500.00, 
                                              opportunity__c = opptyid);        
        insert ofg;
        
        ofg.Amount_USD_at_Oppty_Close__c = 0;
        update ofg;
        
        try {
            Database.BatchableContext BC;
            SetForecastGroupAmountUSD_batch b = new  SetForecastGroupAmountUSD_batch(6);
            database.executeBatch(b,1);
            ID myBatchJobIDTask = database.executebatch(b);
        } catch (Exception ex)
        {
            
        }
        Test.stopTest();
    }    
    
}