/*
* Created by Alex on 17.07.2019.
*/
@IsTest(seealldata=false)
public class LookupComponentController_Test {
    
    @testsetup
    private static void setup()
    {
        string currencyCode = 'USD';
        
        Country__c ctry = testGenerateData_Q2c.createCountry('United states');
        insert ctry;
        
        State__c s = testGenerateData_Q2C.createState('Oklahoma', ctry.id);    
        insert s;
        
        Account enduser = TestGenerateData_Q2C.createAccount('end user account', '123 main', 'Mustang', s.id, '73064', ctry.id, 'EU100');
        insert enduser;
        
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', true));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CPQQuoteTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TransferSRCResponseTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingLocationTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingProductTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contract', false));
        upsert switches;
        
        Contact c = TestGenerateData_Q2C.createContact('Bob', 'Smith', enduser.Id);
        insert c;
        
        Opportunity o = TestGenerateData_Q2C.createopportunity('TestOpp1', endUser.Id);
        o.CurrencyIsoCode = currencyCode;
        insert o;
        
        SBQQ__Quote__c q = TestGenerateData_Q2C.createCPQQuote(o.id, endUser.Id, null, null, c.id, 'Draft',
                                                               endUser.Id, c.id, endUser.Id, c.id, endUser.Id, c.id,
                                                               null, true);
        q.currencyIsoCode = currencyCode;
        insert q;
        
    }
    
    @IsTest
    static void test_LookupComponentController(){
        SBQQ__Quote__c q = [select id, bill_to_account__c, ship_to_account__c, end_user_account__c, bill_to_contact__c, ship_to_contact__c, end_user_contact__c
                            from sbqq__quote__c limit 1];
        
        test.startTest();

        LookupComponentController controller = new LookupComponentController();
        controller.pReloadUrl = '/';
        controller.pAccountId = q.Bill_To_Account__c;
        controller.pFieldName = 'Bill_To_Contact__c';
        controller.pObjectName = 'SBQQ__Quote__c';
        controller.setPRecordId(q.id);
        
        controller.getPRecordId();
        controller.realoadPage();
        
        controller.clearField();
        test.stopTest();
    }
    
    @IsTest
    static void test_LookupController(){
        SBQQ__Quote__c q = [select id, bill_to_account__c, ship_to_account__c, end_user_account__c, bill_to_contact__c, ship_to_contact__c, end_user_contact__c
                            from sbqq__quote__c limit 1];
        
		system.debug('*** ldw test quote bill to account ' + q.Bill_To_Account__c);
        
        PageReference page = Page.Lookup;
        Test.setCurrentPage(page);
        
        // Put Id into the current page Parameters
        ApexPages.currentPage().getParameters().put('parentId',q.id);
        ApexPages.currentPage().getParameters().put('lookup', 'Contact');
        ApexPages.currentPage().getParameters().put('AccountId',q.Bill_To_Account__c);
        ApexPages.currentPage().getParameters().put('fn','Bill_To_Contact__c');
        ApexPages.currentPage().getParameters().put('val', '');
        
        Test.startTest(); 
        LookupController controller = new LookupController();
        controller.getDisplayFields();
        controller.setLookupId();
        controller.getRecords();
        controller.search();
        Test.stopTest();   
        
    }
    
    @IsTest
    static void test_LookupParentController(){
        ApexPages.StandardController std = new ApexPages.StandardController(new SBQQ__Quote__c());
        LookupParentController cntr  = new LookupParentController(std);
        cntr.realoadPage();
    }
}