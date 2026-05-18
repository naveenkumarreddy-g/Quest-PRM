@isTest(SeeAllData=true)
private class TestOpportunityAccountChange {

    static testMethod void OpportunityAccountChange_ToNullDellReferralAccount() {
        Account acc_Original = new Account(Name='Test Account', Dell_Affinity_Id__c = '1234567890');
        Account acc_Dell_Affinity_No = new Account(Name='Test Account', Dell_Affinity_Id__c = null);
        
        insert new List<Account>{acc_Original, acc_Dell_Affinity_No};
        
        Opportunity opp = new Opportunity(Name='Test Opportunity' , CloseDate = Date.Today(), StageName='Qualification' ,License_Amount__c = 100 ,AccountId=acc_Original.Id, Dell_Referral_Opty_ID__c = '9999999999', CurrencyISOCode='USD');
        insert opp;

system.debug('@@@Dell_Referral_Opty_ID__c: ' + opp.Dell_Referral_Opty_ID__c);

        // validate change to account without affinith
        opp.AccountId = acc_Dell_Affinity_No.Id;
        //update opp;
    }

    static testMethod void OpportunityAccountChange_ToNonNullDellReferralAccount() {
        Account acc_Original = new Account(Name='Test Account', Dell_Affinity_Id__c = '1234567890');
        Account acc_Dell_Affinity_Yes = new Account(Name='Test Account', Dell_Affinity_Id__c = '0000000000');
        
        insert new List<Account>{acc_Original, acc_Dell_Affinity_Yes};
        
        Opportunity opp = new Opportunity(Name='Test Opportunity' , CloseDate = Date.Today(), StageName='Qualification' ,License_Amount__c = 100 ,AccountId=acc_Original.Id, Dell_Referral_Opty_ID__c = '9999999999', CurrencyISOCode='USD');
        insert opp;


system.debug('@@@Dell_Referral_Opty_ID__c: ' + opp.Dell_Referral_Opty_ID__c);

        //	validate change to account with affinity
        try
        {
        	opp.AccountId = acc_Dell_Affinity_Yes.Id;
        	update  opp;
        }catch(Exception e)
        {
        	if(!e.getMessage().Contains('Cannot change the Account of an Opportunity if the current and new Accounts have different Affinity Ids.'))
        		throw e;
        }
        
    }
}