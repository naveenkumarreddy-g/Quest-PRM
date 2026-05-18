public class ThirdPartyAccounts_Controller
{
    public List<Third_Party_Account__c> thirdPartyAccounts {get; set;}
    public Account currentAccount {get; set;}
    
    public ThirdPartyAccounts_Controller(ApexPages.StandardController stdController)
    {
        currentAccount = (Account)stdController.getRecord();
        currentAccount = [Select Id, Siebel_Row_Id__c from Account where id =: currentAccount.id];
        //thirdPartyAccounts = new List<Third_Party_Account__c>([Select id, Account_Lookup_del__c, Source__c, ID__c, Application__c, Type__c, Name__c, Address__c, City__c, State__c, Country__c, Other_ID__c from Third_Party_Account__c where (Account_Lookup_del__c =: currentAccount.Id) AND (Siebel_Row_ID__c =: currentAccount.Siebel_Row_Id__c ) ]);
        thirdPartyAccounts = new List<Third_Party_Account__c>([Select id, Name,LatteContactId__c,Partner_Type__c, Source__c,siebel_account_row_id__c, LatteOrgId__c, Application__c, Type__c, Name__c, Address__c, City__c, State__c, Country__c, Other_ID__c from Third_Party_Account__c where (siebel_account_row_id__c =: currentAccount.Siebel_Row_Id__c ) LImit 11 ]);
    }

}