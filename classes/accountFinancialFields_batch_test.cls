@istest(SeeAllData=false)
public class accountFinancialFields_batch_test {
    
	private static id parentId = null;
    private static id childId = null;
    private static id stateId = null;
    private static id countryId = null;
    
    private static void setup(string currencyCode)
    {
        Country__c ctry = testGenerateData_Q2c.createCountry('United states');
        insert ctry;
        countryId = ctry.id;
        
        State__c s = testGenerateData_Q2C.createState('Oklahoma', countryId);    
        insert s;
        stateId = s.id;
        
        Account parent = TestGenerateData_Q2C.createAccount('parent account', '123 main', 'Mustang', stateId, '73064', countryId, 'PARENT100');
        insert parent;
        parentId = parent.id;
        
        Account child = TestGenerateData_Q2C.createAccount('child account', '999 main', 'Mustang', stateId, '73064', countryId, 'CHILD100');
        child.parentid = parentid;
        insert child;
        childId = child.id;
        
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', false));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
        upsert switches;
                     
    }
    
    private static testmethod void test1()
    {
        //Create test records
        setup('USD');

        test.startTest();

        Account p = [select id, credit_profile__c, po_required__c from account where id = :parentid];
        p.credit_profile__c = 'Region specific';
        p.po_required__c = true;
        update p;
       
        List<id> acctList = new list<id>();
        acctList.add(parentid);
        accountFinancialFields_batch.updateAccountFinancialFields(acctList);
        
        Test.stopTest();
    }  
}