/**************************************************************************************
 * DELL (c) All rights reserved 
 *
 * File: AllRelatedThirdPartyAcctsController.Cls
 *
 * ------------------------------------------------------------------------------------
 * Version    Developer             Date            Description
 * ------------------------------------------------------------------------------------
 * 1.0        Prakash Mimmaraju     02/04/2015      Initial Version
 *
 **************************************************************************************/
public class AllRelatedThirdPartyAcctsController
{
    public List<Third_Party_Account__c> thirdPartyAccounts {get; set;}
    public Account currentAccount;
    
    public AllRelatedThirdPartyAcctsController(ApexPages.StandardController stdController)
    {
        currentAccount = (Account)stdController.getRecord();
        currentAccount = [Select Id, Siebel_Row_Id__c from Account where id =: currentAccount.id];
        thirdPartyAccounts = new List<Third_Party_Account__c>([Select id, Name,LatteContactId__c,Partner_Type__c, Source__c,siebel_account_row_id__c, LatteOrgId__c, Application__c, Type__c, Name__c, Address__c, City__c, State__c, Country__c, Other_ID__c  from Third_Party_Account__c where (siebel_account_row_id__c =: currentAccount.Siebel_Row_Id__c ) limit 1000]);
    }

}