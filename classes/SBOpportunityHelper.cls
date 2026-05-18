global without sharing class SBOpportunityHelper {
    global static Opportunity createDummyOpportunityWithAccount(String accountId, String contactId){
        return createDummyOpportunityWithAccount(accountId, contactId, null);
    }
    global static Opportunity createDummyOpportunityWithAccount(String accountId, String contactId, String priceBookId){
        Contact cont = [SELECT Id, CurrencyIsoCode FROM Contact WHERE Id = :contactId];
        Opportunity opp = new Opportunity(
            Name = 'SS Opportunity - '+System.now().getTime(),
            StageName = '01 - Prospect',
            CloseDate = date.today(),
            ForecastCategoryName = 'Pipeline',
            AccountId = accountId,
            Competitor_Status__c='No Competition',
            ContactId = contactId,
            Bill_to_Contact__c = contactId,
            Ship_to_Contact__c = contactId,
            End_User_Contact__c = contactId,
            Bill_To_Account__c = accountId,
            Ship_To_Account__c = accountId,
			CurrencyIsoCode =  cont.CurrencyIsoCode         
        );
        if(priceBookId != null){
            opp.Pricebook2Id = priceBookId;
        }
        insert opp;
        return opp;
    }
}