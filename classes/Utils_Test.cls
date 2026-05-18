@isTest(seeAllData=false)
public class Utils_Test {

    @isTest static void test_changeMethods () {

        Object n = 'nottest';
        Object o = 'nottest';

        Boolean r = Utils.hasChangesTo('test', n, o);
        System.assertEquals(false, r);
    }

    private static testmethod void test_errorlog()
    {
        test.startTest();
        
        try
        {
            throw new applicationException('TEST MESSAGE FOR UTILS_TEST');
        }            
        catch(applicationException ex)
        {
            Utils.addErrorInLogForException(ex, 'UTILS_TEST');
        }
        
        database.insert(Utils.getErrorLogObj('UTILS_TEST2', 'THIS IS ANOTHER TEST', 'Low'));
        
        test.stopTest();
        
        ErrorLog__c err = [select id, Description__c, source__c from errorLog__c where source__c = 'UTILS_TEST' limit 1];
        system.assert(err != null, 'Couldnt find error message');
        
        err = [select id, Description__c, source__c from errorLog__c where source__c = 'UTILS_TEST2' limit 1];
        system.assert(err != null, 'Couldnt find error message 2');
    }
 
    private static testmethod void testTriggerSwitches()
    {
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Lead_Account_Group_Assignment', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Lead_Territory_Assignment', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Response_Account_Group_Assignment', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Response_Territory_Assignment', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Account_Account_Group_Assignment', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Account_Territory_Assignment', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('AccGrpProdGrp_Product_Criteria_Update', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Activity_Territory_Assignment', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Email_Criteria_Product_Criteria_Update', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('NameCriteria_AccGrpMasterPrCrit_Update', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('DomCriteria_AccGrpMasterPrCrit_Update', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OOBTerritory_To_CustomTerritory_Update', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Opportunity_Territory_Assignment', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Partner_Role_Validation', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('DomainCriteriaAssignment', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Prod_Line_Item_PI_Assignment', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Prod_Line_Item_AG_Assignment', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Prod_Line_Item_Territory_Assignment', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Dell_Opportunity_Integration', true));				
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('DellIntegrationObjectPopulation', true));				
        upsert switches;
        
        system.assert(Utils.isLeadAccountGroupAssignmentOn() == true, 'Flag should be true');
        system.assert(Utils.isLeadTerritoryAssignmentOn() == true, 'Flag should be true');
        system.assert(Utils.isResponseAccountGroupAssignmentOn() == true, 'Flag should be true');
        system.assert(Utils.isResponseTerritoryAssignmentOn() == true, 'Flag should be true');
        system.assert(Utils.isAccountAccountGroupAssignmentOn() == true, 'Flag should be true');
        system.assert(Utils.isAccountTerritoryAssignmentOn() == true, 'Flag should be true');
        system.assert(Utils.isAccGrpProdGrpProductCriteriaUpdateOn() == true, 'Flag should be true');
        system.assert(Utils.isActivityTerritoryAssignmentOn() == true, 'Flag should be true');
        system.assert(Utils.isEmailCriteriaProductCriteriaUpdateOn() == true, 'Flag should be true');
        system.assert(Utils.isNameCriteteriaUpdateOn() == true, 'Flag should be true');
        system.assert(Utils.isDomainCriteriaProductCriteriaUpdateOn() == true, 'Flag should be true');
        system.assert(Utils.isOObTerritoryToCustomTerritoryUpdateOn() == true, 'Flag should be true');
        system.assert(Utils.isOpportunityTerritoryAssignmentOn() == true, 'Flag should be true');
        system.assert(Utils.isContactRoleValidationOn() == true, 'Flag should be true');
        system.assert(Utils.isPartnerRoleValidationOn() == true, 'Flag should be true');
        system.assert(Utils.isDomainAssignmentOn() == true, 'Flag should be true');
        system.assert(Utils.isProdLineItemProdInterestAssignmentOn() == true, 'Flag should be true');
        system.assert(Utils.isProdLineItemAccGroupAssignmentOn() == true, 'Flag should be true');
        system.assert(Utils.isProdLineItemTerritoryAssignmentOn() == true, 'Flag should be true');
        system.assert(Utils.isDellOpportunityIntegrationOn() == true, 'Flag should be true');
        system.assert(Utils.isDellIntegrationObjectPopulationOn() == true, 'Flag should be true');
        
        Utils.setAccountAccountGroupAssignmentSwitch(false);
        Utils.setAccountTerritoryAssignmentSwitch(false);
        //system.assert(Utils.isAccountAccountGroupAssignmentOn() == false, 'Flag should be true');
        //system.assert(Utils.isAccountTerritoryAssignmentOn() == false, 'Flag should be true');

        ServerDomainURL__c dom = new ServerDomainURL__c();
        dom.name = 'Org_Domain';
        dom.URL__c = 'TEST_URL';
        insert dom;
        system.assert(Utils.getServerURL() == 'TEST_URL', 'wrong server url');
    }
    
    public static testmethod void testPhone()
    {
        Contact c = new contact(firstname = 'Linnae', lastname = 'Wright', phone = '1-405-555-1212 x1234');
        insert c;
        
        system.debug(Utils.GetPhoneNumPart(c.Phone, Utils.PhoneNumberParts.CountryCode));
        system.debug(Utils.GetPhoneNumPart(c.Phone, Utils.PhoneNumberParts.areaCode));
        system.debug(Utils.GetPhoneNumPart(c.Phone, Utils.PhoneNumberParts.MainNumber));
        system.debug(Utils.GetPhoneNumPart(c.Phone, Utils.PhoneNumberParts.Extension));
        
        system.assert(Utils.GetPhoneNumPart(c.Phone, Utils.PhoneNumberParts.CountryCode) == '1', 'Wrong CountryCode');
        system.assert(Utils.GetPhoneNumPart(c.Phone, Utils.PhoneNumberParts.areaCode) == '405', 'Wrong areaCode');
        system.assert(Utils.GetPhoneNumPart(c.Phone, Utils.PhoneNumberParts.MainNumber) == '555-1212', 'Wrong MainNumber');
        system.assert(Utils.GetPhoneNumPart(c.Phone, Utils.PhoneNumberParts.Extension) == '1234', 'Wrong Extension');
        
    }
    
    public static testmethod void testPicklists()
    {
        map<string, map<string, list<string>>> ret = Utils.getThreeLevelPicklist(Product_Hierarchy__c.Solution_Area__c, Product_Hierarchy__c.Level2__c);
        for (string t : ret.keyset())
        {
            system.debug('top : ' + t);
            for (string m : ret.get(t).keyset())
            {
                system.debug('middle : ' + m);
                for (string b : ret.get(t).get(m))
                {
                    system.debug('bottom : ' + b);
                }
                
            }
        }
    }
    
    public static testmethod void testMisc()
    {
        Utils.getRecordTypeIdMap('Account');
        Utils.getRecordTypes('Account');
        Utils.getCurrencySettings();
        Utils.getCurrencyMapByCode();
    }
    
    public static testMethod void testPicklists_2()
    {
        string valueStartsWith = '87';
        Map<object,List<String>> values = utils.getDependentPicklistValues(account.Industry_Vertical_Main_Category__c);
        
        for (object c : values.keyset())
        {
            system.debug('controlling value: ' + c);
        	for (string d : values.get(c))
            {
                system.debug('dependent value: ' + d);
                if (d != null && d.length() >= valueStartsWith.length() && d.left(valueStartsWith.length()) == valueStartsWith)
                {
                    system.debug('found ' + c + ' : ' + d);
                    
                }
            }
        }
    }
}