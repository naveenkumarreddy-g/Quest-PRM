@isTest
public class Create_MSW_Account_ControllerTest
{
    public testMethod static void testRun()
    {
        Account testAccount = new Account();
        testAccount.Name = 'Test Account Name 001';
        testAccount.Siebel_Row_Id__c = 'test001';
        testAccount.Type = 'Reseller';
        insert testAccount;
        
        Contact testContact = new Contact();
        testContact.FirstName = 'Test Contact FirstName';
        testContact.LastName = 'Test Contact LastName';
        testContact.AccountId = testAccount.Id;
        testContact.Phone = '9000000000';
        //testContact.Email = 'test@test.com';
        //testContact.LatteContactId__c = '1234';
        insert testContact;

        Third_Party_Account__c testThirdPartyAccount = new Third_Party_Account__c();
        testThirdPartyAccount.Name = 'test TPA';
        testThirdPartyAccount.Type__c = 'Reseller';
        testThirdPartyAccount.siebel_account_row_id__c = testAccount.Siebel_Row_Id__c;
        //testThirdPartyAccount.Partner_level__c = 'Premier';
        //testThirdPartyAccount.Partner_Type__c= 'Service Provider';
        //testThirdPartyAccount.Promote_To_Reseller_flag__c= false;
        insert testThirdPartyAccount;
        
        Test.setCurrentpage(Page.Create_New_MSW_Account);
        ApexPages.currentPage().getparameters().put('id', testContact.id);
        Create_MSW_Account_Controller controller = new Create_MSW_Account_Controller(new Apexpages.StandardController(testContact));
        
        controller.getResults();
        controller.CheckRegs();
       boolean d= controller.validateRegex('hello','#@$@');
        controller.cancel();
        controller.submit();
    }
}