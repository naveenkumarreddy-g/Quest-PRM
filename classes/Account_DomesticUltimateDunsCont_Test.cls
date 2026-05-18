@isTest(seealldata = false)
public class Account_DomesticUltimateDunsCont_Test {

    private static testmethod void test_add()
    {
    
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));             // if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));           // if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', true)); // if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));         // if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));       // Skip contact role validation
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CPQQuoteTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TransferSRCResponseTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingLocationTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingProductTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contract', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Account_Territory_Assignment', false));
        upsert switches;
        
        Account a = new account(name='test account', site = 'ok');
        insert a;
        
        test.startTest();
        
        //Call the page 
       PageReference testPage = Page.Account_DomesticUltimateDunsInfo; 
       Test.setCurrentPage(testPage);
       testPage.getParameters().put('Id', String.valueOf(a.Id));
        
       ApexPages.StandardController sc = new  ApexPages.StandardController(a);     
       Account_DomesticUltimateDunsController ext = new Account_DomesticUltimateDunsController(sc);         
         
        test.stopTest();
        
    }    

    private static testmethod void test2()
    {
    
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));             // if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));           // if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', true)); // if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));         // if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));       // Skip contact role validation
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CPQQuoteTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TransferSRCResponseTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingLocationTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingProductTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contract', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Account_Territory_Assignment', false));
        upsert switches;

        Account a = new account();
        
        test.startTest();
        
        //Call the page 
       PageReference testPage = Page.Account_DomesticUltimateDunsInfo; 
       Test.setCurrentPage(testPage);
       testPage.getParameters().put('Id', String.valueOf(a.Id));
        
       ApexPages.StandardController sc = new  ApexPages.StandardController(a);     
       Account_DomesticUltimateDunsController ext = new Account_DomesticUltimateDunsController(sc);         
         
        string msg = ext.ErrorMsg;
        test.stopTest();
        
    }    
}