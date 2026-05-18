/**************************************************************************************
 * DELL (c) All rights reserved 
 *
 * File: ThirdPartyAccounts_ControllerTest.Cls
 *
 * ------------------------------------------------------------------------------------
 * Version    Developer             Date            Description
 * ------------------------------------------------------------------------------------
 * 1.0        Prakash Mimmaraju     02/04/2015      Test class for 'ThirdPartyAccounts_Controller.Cls'
 *
 **************************************************************************************/
@isTest
public class ThirdPartyAccounts_ControllerTest
{
    public static testmethod void ThirdPartyAccounts_Controller()
    {
        Account testAccount = new Account();
        testAccount.Name = 'Test Account Name 001';
        testAccount.Siebel_Row_Id__c = 'test001';
        insert testAccount;
        
        Third_Party_Account__c testThirdPartyAccount = new Third_Party_Account__c();
        testThirdPartyAccount.siebel_account_row_id__c = 'test001';
        insert testThirdPartyAccount;
        
        ApexPages.StandardController stdController = new ApexPages.StandardController(testAccount);
        ThirdPartyAccounts_Controller controller = new ThirdPartyAccounts_Controller(stdController);
        System.assert(!controller.thirdPartyAccounts.isEmpty());
    }
}