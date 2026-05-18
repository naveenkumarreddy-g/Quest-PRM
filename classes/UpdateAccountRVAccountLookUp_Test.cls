/***************************************************************************************************************
Name : UpdateAccountRVAccountLookUp_Test
Created By : CSETHI
Created Date : 4th January, 2018
Description : Test class for Apex class UpdateAccountRVAccountLookUp. 
Coverage: 90%
***************************************************************************************************************/

    @isTest
    private class UpdateAccountRVAccountLookUp_Test {
    @isTest Static void UpadteRVId(){
    Account Acc=createPartnerAccount();
    rvpe__RVAccount__c RVAcc= new rvpe__RVAccount__c(Name='TestAccount', rvpe__ExtAccountId__c=decimal.valueOf('12345678923456'), rvpe__SFAccount__c= Acc.Id);
    insert(RVAcc);
    List<Id> AccId= New List<Id>{Acc.Id};
	UpdateAccountRVAccountLookUp.UpdateLookupForRV(AccId);
    Id sAcctId= Acc.Id;
    Account RVAccId= [SELECT rvpe__RVAccount__c from Account where Id=:sAcctId];
    system.assertEquals(RVAccId.rvpe__RVAccount__c, RVAcc.Id);
    }
    @isTest
    private static Account createPartnerAccount(){
    RecordType rTypePartner = [Select id, Name from RecordType Where Name='Partner Account Record Type'];
    //Country__c sCountry = [Select id, Name From Country__c Where Name = 'India' Limit 1];
    Account ac = new Account();
    ac.Name = 'Test Account For RV';
    ac.Phone = '5555555555';
    ac.CurrencyIsoCode = 'USD';
    ac.Street__c = '56 Sai Arcade';
    ac.City__c = 'Bangalore';
    ac.Country__c = 'a0k30000001Ga9M';//sCountry.Id;
    ac.Zip_Postal_Code__c = '560103';
    ac.RecordTypeId = rTypePartner.Id;
    insert ac;
    return ac;
    }
}