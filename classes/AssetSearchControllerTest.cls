@isTest public class AssetSearchControllerTest {
//Gokulnath K
//For ITQTC-2620 Account based Asset Search/Sync GUI	
    @isTest static void AssetSearch(){
        insert new Trigger_Switch__c(Name='Asset',Trigger_Function__c=false);
        
        Account newAccount = new Account();
        Account newAccount2 = new Account();
        Country__c newCountry = new Country__c();
        Asset newAsset = new Asset();
        Asset newAsset2 = new Asset();
        
        newCountry.Name = 'Brazill';
        newCountry.Active__c = true;
        insert newCountry;
        
        newAccount.Name= 'Quest Test Account';
        newAccount.Street__c= 'Test Street';
        newAccount.City__c= 'bangalore';
        newAccount.Country__c= newCountry.Id;
        newAccount.Phone= 'bangalore';
		newAccount.Phone= 'bangalore';
        newAccount.Siebel_Row_Id__c = '1-46S2LG';
        insert newAccount;
        
        newAccount2.Name= 'IGOTIT Test Account';
        newAccount2.Street__c= 'Test Street';
        newAccount2.City__c= 'bangalore';
        newAccount2.Country__c= newCountry.Id;
        newAccount2.Phone= 'bangalore';
		newAccount2.Phone= 'bangalore';
        newAccount2.Siebel_Row_Id__c = '1-46S78G';
        insert newAccount2;
                
        newAsset.Name='11111';
        newAsset.AccountId= newAccount.Id;
        newAsset.Oracle_Order__c='11111';
        newAsset.SFDC_Order__c='11111';
        newAsset.Siebel_Order_Number__c='11111';
        newAsset.Oracle_Invoice_Number__c='11111';
		insert newAsset;
        
        newAsset2.Name='11112';
        newAsset2.AccountId= newAccount2.Id;
        newAsset2.Oracle_Order__c='11112';
        newAsset2.SFDC_Order__c='11112';
        newAsset2.Siebel_Order_Number__c='11112';
        newAsset2.Oracle_Invoice_Number__c='11112';
        insert newAsset2;
        
        for(integer i=11120; i<11140; i++){
            Asset newAsset3 = new Asset();
            newAsset3.Name = String.valueOf(i);
            newAsset3.AccountId=newAccount.Id;
            insert newAsset3;
          }
        
        Test.StartTest(); 
        AssetSearchController AsCon = new AssetSearchController();
        AsCon.searchAcc();
     
        AsCon.astName = '111';
        AsCon.SFDCOrder = '111';
        AsCon.SiebelOrderNumber = '111';
        AsCon.OracleInvoiceNumber = '111';
        AsCon.AcctName = 'Qu';
        
        AsCon.searchAcc();
        AsCon.clear();
        
        AsCon.AcctName = 'Quest';
        AsCon.searchAcc();
        
        Ascon.next();
        AsCon.previous();
        Ascon.next();
        AsCon.FirstPage();
        AsCon.LastPage();
        AsCon.getprev();
        AsCon.getnxt();
  
        AsCon.addActId();
        AsCon.removeActId();
        
        AsCon.SyncAccounts();
        AsCon.clear();
        
        
        AsCon.AccIdsToSync.add(newAccount.Siebel_Row_Id__c);
        AsCon.AccIdsToSync.add(newAccount2.Siebel_Row_Id__c);
        
        insert new ServerUrl__c(Name='SyncSFDCAssets',ServerUrl__c='https://stage2-api.quest.com/api/sfdc/SyncAssets',APIKey__c='1F9D977C-A976-4423-A570-F107F327013D');
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        string res = AsCon.invokeSyncAssets();
		AsCon.cancel();

      //  AsCon.SyncAccounts();
        Test.StopTest();
    }
}