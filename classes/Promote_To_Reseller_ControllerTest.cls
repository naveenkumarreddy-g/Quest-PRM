/**************************************************************************************
 * DELL (c) All rights reserved 
 *
 * File: Promote_To_Reseller_ControllerTest.Cls
 
 **************************************************************************************/
@isTest
public class Promote_To_Reseller_ControllerTest
{
    public testMethod static void test1()
    {
        Account testAccount = new Account();
        testAccount.Name = 'Test Account Name 001';
        testAccount.Siebel_Row_Id__c = 'test001';
        testAccount.Type = 'Reseller';
        testAccount.Partner_Level__c = 'Registered';
        testAccount.NS_Partner_Tier__c = 'Registered';
        insert testAccount;

        Third_Party_Account__c testThirdPartyAccount = new Third_Party_Account__c();
        testThirdPartyAccount.Name = 'test TPA';
        testThirdPartyAccount.Type__c = 'Reseller';
        testThirdPartyAccount.Partner_level__c = 'Premier';
        testThirdPartyAccount.Partner_Type__c= 'Service Provider';
        testThirdPartyAccount.Promote_To_Reseller_flag__c= false;
        insert testThirdPartyAccount;
        
        Test.setCurrentPage(Page.Promote_To_Resseller);
        ApexPages.currentPage().getparameters().put('srid', testAccount.Siebel_Row_Id__c);
        ApexPages.currentPage().getparameters().put('id', testThirdPartyAccount.id);
        Promote_To_Reseller_Controller controller = new Promote_To_Reseller_Controller();
        controller.submitflag=false;
        controller.plflag=true;
        
        PageReference returnpage = controller.cancel();
        String returnURL = returnpage.getURL();
        System.assert(returnURL.contains(controller.tparty.Id));
        controller.Submit();
        Third_Party_Account__c resultantThirdparty = [Select Promote_To_Reseller_flag__c from Third_Party_Account__c  where id =: testThirdPartyAccount.Id];
//        System.assert(resultantThirdparty.Promote_To_Reseller_flag__c);
        
        testAccount.NS_Partner_Tier__c = '';
        update testAccount;
        testThirdPartyAccount.Partner_Type__c= null;
        update testThirdPartyAccount;
        controller = new Promote_To_Reseller_Controller();
        
        testAccount.Type = 'Manufacturer';
        update testAccount;
        controller = new Promote_To_Reseller_Controller();
    }
}