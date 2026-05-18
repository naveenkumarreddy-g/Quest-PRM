/**************************************************************************************
 * DELL (c) All rights reserved 
 *
 * File: AllRelatedThirdPartyAcctsControllerTest.Cls
 *
 * ------------------------------------------------------------------------------------
 * Version    Developer             Date            Description
 * ------------------------------------------------------------------------------------
 * 1.0        Prakash Mimmaraju     02/04/2015      Test class for 'AllRelatedThirdPartyAcctsController.Cls'
 *
 **************************************************************************************/
@isTest
public class AllRelatedThirdPartyAcctsControllerTest
{
    public static testMethod void AllRelatedThirdPartyAcctsControllerTest()
    {
        Account testAccount = new Account();
        testAccount.Name = 'Test Account Name 001';
        testAccount.Siebel_Row_Id__c = 'test001';
        insert testAccount;

        Third_Party_Account__c testThirdPartyAccount = new Third_Party_Account__c();
        testThirdPartyAccount.Name = 'test TPA';
        testThirdPartyAccount.siebel_account_row_id__c = 'test001';
        insert testThirdPartyAccount;
        
        ApexPages.StandardController stdController = new ApexPages.StandardController(testAccount);
        
        AllRelatedThirdPartyAcctsController controller = new AllRelatedThirdPartyAcctsController(stdController);
        System.assert(!controller.thirdPartyAccounts.isEmpty());
    }
}