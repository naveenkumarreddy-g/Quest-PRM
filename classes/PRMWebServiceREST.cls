// PRMWebServiceREST
// Version: 0.1.2
// Author: Brian Newbold
// Description: Extends webservice to PRM team (Prudence McMaster, Stuart Moscoe) for account and opportunity query for their PRM scheduling system.
// Changelog:
// v0.0 - Initial dev. Oppty only
// v0.1 - Account query added
// v0.1.1 - Enabled Oppty and Account queries at same time
//        - Limited acct contact to primary only
// v0.1.2 - Removed limit of primary contact on accounts
// v0.1.3 - Added test class
// v0.1.4 - Added error handling routine and capturing when parameters are null 
// 
//TEST Process: Workbench REST Explorer
// Account REST test:   /services/apexrest/PRMWebService?accountId=0013000000jckjOAAQ
// Oppty REST test:     /services/apexrest/PRMWebService?opportunityId=0061400001IFuB9AAL
// Account + Oppty REST test: /services/apexrest/PRMWebService?accountId=0013000000jckjOAAQ&opportunityId=0061400001IFuB9AAL       

@RestResource(urlMapping='/PRMWebService/*')  //Consumed at https://na20.salesforce.com/services/apexrest/PRMWebService?opportunityId=<opptyId>  
global with sharing class PRMWebServiceREST {
    
    global class returnData {
        public List<Opportunity> oppty {get; set;}
        public List<OpportunityContactRole> opptyContact {get; set;}
        public List<OpportunityTeamMember> opptyTeam {get; set;}
        public List<Account> acct {get; set;}
        public List<AccountContactRole> acctContact {get; set;}
        global String success;
        global String message;
    }    
    
    @HttpGet
    global static returnData getData() {
        Id acctId;
        Id opportunityId;
        returnData tReturnData = new returnData();
        
        acctId = RestContext.request.params.get('accountId');
        opportunityId = RestContext.request.params.get('opportunityId');
        
        try {
            if (opportunityId != null) {
                List<Opportunity> tOpportunity = [ 
                    Select  Id, Name, Siebel_Row_Id__c, Type, Owner.Siebel_UserName__c, CreatedDate, CreatedById, CreatedBy.Siebel_UserName__c, 
                    StageName, Sales_Stage_Date__c, Amount, CurrencyIsoCode, 
                    Amount_USD__c, ForecastCategory, CloseDate, Product_Interest__c, Account.Name, 
                    Account.Site, Account.Street__c, Account.City__c, Account.State__r.Name, 
                    Account.Zip_Postal_Code__c, Account.Country__r.Name, Owner.Name
                    from Opportunity where Id = :opportunityId];
                //, ( Select Id, FirstName, LastName, Email, FROM OpportunityContactRole), ( Select FROM OpportunityTeamMember)
                List<OpportunityContactRole> tOptyContactRoles = [
                    Select Contact.Id, Contact.FirstName, Contact.LastName, Contact.Email, Contact.Phone, IsPrimary from OpportunityContactRole where OpportunityId = :opportunityId];
                
                List<OpportunityTeamMember> tTeamMembers = [
                    Select Id, User.Name, User.Siebel_UserName__c from OpportunityTeamMember where OpportunityId = :opportunityId];
                tReturnData.oppty = tOpportunity;
                tReturnData.opptyContact = tOptyContactRoles;
                tReturnData.opptyTeam = tTeamMembers;
            }
            if (acctId != null) {  
                List<Account> tAccount = [ 
                    Select  Id, Name, Siebel_Row_Id__c, Type, Owner.Siebel_UserName__c, CreatedDate, CreatedById, CreatedBy.Siebel_UserName__c, 
                    Site, Street__c, City__c, State__r.Name, 
                    Zip_Postal_Code__c, Country__r.Name, Owner.Name
                    from Account where Id = :acctId];
                //, ( Select Id, FirstName, LastName, Email, FROM OpportunityContactRole), ( Select FROM OpportunityTeamMember)
                List<AccountContactRole> tAcctContactRoles = [
                    Select Contact.Id, Contact.FirstName, Contact.LastName, Contact.Email, Contact.Phone, IsPrimary from AccountContactRole where AccountId = :acctId];
                tReturnData.acct = tAccount;
                tReturnData.acctContact = tAcctContactRoles;
            }

            tReturnData.success = 'true';
            tReturnData.message = 'Query executed successfully.';
        } catch(exception e) {
            tReturnData.success = 'false';
            tReturnData.message = 'Error encountered: ' + e.getMessage(); 
        }       
        return tReturnData;
    }
}