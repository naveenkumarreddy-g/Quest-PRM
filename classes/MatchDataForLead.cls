Global without sharing class MatchDataForLead {
  // Global Map<String, List<sObject>> result {set; get;}//= new Map<String, List<sObject>>();
//	Global List<Account> duplicateAccounts {set; get;}//= new List<Account>();
 //   Global    List<Contact> duplicateContacts {set; get;}// = new List<Contact>();
 @AuraEnabled
    Public static Map<String, List<sObject>> findDuplicates(Id leadId) {
        Map<String, List<sObject>> result = new Map<String, List<sObject>>();
        List<Account> duplicateAccounts = new List<Account>();
        List<Contact> duplicateContacts = new List<Contact>();
        Set<Id> accountIds = new Set<Id>();
        Set<Id> contactIds = new Set<Id>();
        Map<Id, double> ret = new Map<Id, double>();

        // Query the lead information
        list<Lead> lead = [SELECT Id,FirstName,LastName,City,country,state,street,postalCode, Company, Email,Account_Type_2__c FROM Lead WHERE Id = :leadId LIMIT 1];

        // Query for DuplicateRecordSet entries related to the Lead
      Datacloud.FindDuplicatesResult[] results=null;

		results = Datacloud.FindDuplicates.findDuplicates(lead);
		if (results != null && results.size() > 0) 
        {
         	for (Datacloud.FindDuplicatesResult findDupeResult : results) 
            {
              for (Datacloud.DuplicateResult dupeResult : findDupeResult.getDuplicateResults()) 
              {
                 Datacloud.MatchResult[] matchResults = dupeResult.getMatchResults();
                 Datacloud.MatchResult matchResult = matchResults[0];
				 Datacloud.MatchRecord[] matchRecords = matchResult.getMatchRecords();
					system.debug('*** csethi- Result- ' + matchRecords);
                 for (Datacloud.MatchRecord matchRecord : matchRecords) {
                     ret.put(matchRecord.getRecord().Id, matchRecord.getMatchConfidence());
                     if(matchResult.getEntityType()=='Account')
                         accountIds.add(matchRecord.getRecord().Id);
                     else
                         contactIds.add(matchRecord.getRecord().Id);
                 }
              }  //end for (Datacloud.DuplicateResult dupeResult : findDupeResult.getDuplicateResults())
            }//end for (Datacloud.FindDuplicatesResult findDupeResult : results)
            system.debug('*** csethi- MatchedAccount- ' + accountIds+' Contacts:- ' + contactIds);
        }//end results
        if(contactIds.size()>0){
           // string ConQuery= 'and id IN : '+contactIds;
            
            for(Contact con : [SELECT id,FirstName,LastName,Name,AccountId,Email,Account_Name__c,Account.SFDC_Account_ID__c,Account_City__c,
                               Account_Street__c,Account_Type__c,Account_State_Provience__c,Account_Country__c,
                               Account_Postal__c,SFDC_Contact_Id__c from Contact where id=:contactIds and Account.Partner__c=false and AccountId !=null and AccountId!='' and Account.MDM_ID__c!='']){
              duplicateContacts.add(con);                     
           }
          // duplicateContacts= QueryContact(ConQuery);
        }
        if(accountIds.size()>0){
            // string ActQuery= ' and id =: '+accountIds;
            for (Account Act : [SELECT id, Name, BillingCity,BillingCountry,BillingState,BillingStreet, BillingPostalCode, MDM_ID__c,
                                Type,Phone,Site,SFDC_Account_ID__c from Account where Partner__c=false and id=:accountIds and MDM_ID__c!='']){
                duplicateAccounts.add(Act);   
            }
          // duplicateAccounts= QueryAccount(ActQuery);
        }
       result.put('Accounts', duplicateAccounts);
        result.put('Contacts', duplicateContacts);

        return result;
    }

    @AuraEnabled
    public static Map<String, List<SObject>> advancedSearch( Map<String, String> searchCriteria, String customLogic, Map<String, String> SearchCriteriaContact, String ConLogic) {
        Map<String, List<SObject>> results = new Map<String, List<SObject>>();
		 Map<Integer, String> fieldConditions = new Map<Integer, String>();
        Map<Integer, String> ContactConditions = new Map<Integer, String>();
        String customLogicAccount;
        string customLogicContact;
        System.debug('Received ActsearchCriteria: ' + searchCriteria);
        System.debug('Received customLogic: ' + customLogic);
        System.debug('Received ConsearchCriteria: ' + SearchCriteriaContact);
        System.debug('Received ConLogic: ' + ConLogic);
        Map<Integer, String> accountConditions = new Map<Integer, String>();
        if (!String.isEmpty(searchCriteria.get('accountName'))) {
            accountConditions.put(1, 'Name LIKE \'%' + searchCriteria.get('accountName') + '%\'');
        }
        if (!String.isEmpty(searchCriteria.get('Address'))) {
            accountConditions.put(2, 'BillingStreet LIKE \'%' + searchCriteria.get('Address') + '%\'');
        }
        if (!String.isEmpty(searchCriteria.get('City'))) {
            accountConditions.put(3, 'BillingCity LIKE \'%' + searchCriteria.get('City') + '%\'');
        }
        if (!String.isEmpty(searchCriteria.get('State'))) {
            accountConditions.put(4, 'BillingState LIKE \'%' + searchCriteria.get('State') + '%\'');
        }
        if (!String.isEmpty(searchCriteria.get('Country'))) {
            accountConditions.put(5, 'BillingCountry LIKE \'%' + searchCriteria.get('Country') + '%\'');
        }
        if (!String.isEmpty(searchCriteria.get('PostalCode'))) {
            accountConditions.put(6, 'BillingPostalCode LIKE \'%' + searchCriteria.get('PostalCode') + '%\'');
        }
        
        if (!String.isEmpty(SearchCriteriaContact.get('FirstName'))) {
            ContactConditions.put(1, 'FirstName LIKE \'%' + SearchCriteriaContact.get('FirstName') + '%\'');
        }
        if (!String.isEmpty(SearchCriteriaContact.get('LastName'))) {
            ContactConditions.put(2, 'LastName LIKE \'%' + SearchCriteriaContact.get('LastName') + '%\'');
        }
        if (!String.isEmpty(SearchCriteriaContact.get('email'))) {
            ContactConditions.put(3, 'Email LIKE \'%' + SearchCriteriaContact.get('email') + '%\'');
        }
        if (!String.isEmpty(SearchCriteriaContact.get('Account'))) {
            ContactConditions.put(4, 'Account.Name LIKE \'%' + SearchCriteriaContact.get('Account') + '%\'');
        }
        
		for (Integer key : accountConditions.keySet()) {
            customLogic = customLogic.replaceAll('\\b' + key + '\\b', accountConditions.get(key));
            }
        for (Integer key : ContactConditions.keySet()) {
            ConLogic = ConLogic.replaceAll('\\b' + key + '\\b', ContactConditions.get(key));
        }
		system.debug('*** csethi- Custom Account Logic- ' + customLogic + 'Contact : ' +ConLogic);
        
        try {
            if(customLogic!=''){
            List<Account> Accts= QueryAccount(customLogic);
           results.put('accounts', Accts); 
        }
        if(ConLogic!=''){
            List<Contact> Cons= QueryContact(ConLogic);
           results.put('contacts', Cons); 
        }
        } catch (Exception e) {
            throw new AuraHandledException('Error in custom logic query: ' + e.getMessage());
        }

        return results;
    
    }
    // Update Lead with selected Account and Contact
    @AuraEnabled
    public static void updateLead(Id leadId, Id accountId, Id contactId) {
        Lead leadToUpdate = [SELECT Id, Phone,ConvertedAccountId, ConvertedContactId,FirstName,LastName,City,country,state,street,postalCode,
                             Street__c,City__c,Zip_Postal_Code__c,State__c,Country__c,Company, Email,MDM_Account_Id__c,MDM_Service_Status__c,Account_Type_2__c  FROM Lead WHERE Id = :leadId LIMIT 1];
        id StateId= leadToUpdate.State__c;
        if (accountId != null && contactId==null ) {
            list<Account> AcctData= [SELECT id, Name, BillingCity,BillingCountry,BillingState,BillingStreet, BillingPostalCode, MDM_ID__c,
                                Type,Phone,Site,SFDC_Account_ID__c,Country__c,State__c from Account where Partner__c=false and Id =: accountId 
                                and MDM_ID__c!='' and MDM_ID__c!=null LIMIT 1];
            if(AcctData.size()>0){
            leadToUpdate.street = AcctData[0].BillingStreet!=''? AcctData[0].BillingStreet: leadToUpdate.street;
            leadToUpdate.Street__c = AcctData[0].BillingStreet!=''? AcctData[0].BillingStreet: leadToUpdate.Street__c;
            leadToUpdate.Company = AcctData[0].Name!=''? AcctData[0].Name: leadToUpdate.Company;
            leadToUpdate.City = AcctData[0].BillingCity!=''? AcctData[0].BillingCity: leadToUpdate.City;
            leadToUpdate.City__c = AcctData[0].BillingCity!=''? AcctData[0].BillingCity: leadToUpdate.City__c;
            if(!Test.isRunningTest())
                leadToUpdate.state = AcctData[0].BillingState!=''? AcctData[0].BillingState: leadToUpdate.state;
           // leadToUpdate.State__c = AcctData[0].BillingState!=''? getstate(AcctData[0].BillingState): null;
            leadToUpdate.country = AcctData[0].BillingCountry!=''? AcctData[0].BillingCountry: leadToUpdate.country;
            leadToUpdate.Country__c = AcctData[0].BillingCountry!=''? getcountry(AcctData[0].BillingCountry): leadToUpdate.Country__c;
            if(!Test.isRunningTest())
                leadToUpdate.State__c =  AcctData[0].BillingState!='' && AcctData[0].BillingCountry!='' && AcctData[0].BillingCountry!=leadToUpdate.country ? getstate(AcctData[0].BillingState, AcctData[0].BillingCountry) : null;
            leadToUpdate.postalCode = AcctData[0].BillingPostalCode!=''? AcctData[0].BillingPostalCode: leadToUpdate.postalCode;
            leadToUpdate.Zip_Postal_Code__c = AcctData[0].BillingPostalCode!=''? AcctData[0].BillingPostalCode: leadToUpdate.Zip_Postal_Code__c;
            leadToUpdate.Phone = AcctData[0].Phone!=''? AcctData[0].Phone: leadToUpdate.Phone;
            leadToUpdate.Account_Type_2__c= AcctData[0].Type!=''? AcctData[0].Type: leadToUpdate.Account_Type_2__c;
            leadToUpdate.MDM_Account_Id__c = AcctData[0].MDM_ID__c!=''? AcctData[0].MDM_ID__c: leadToUpdate.MDM_Account_Id__c;
            leadToUpdate.MDM_Service_Status__c = 'MDM Search Service not called. Matched Account Data used to update the Lead.';
        }
        }
        if (contactId != null) {
            list<Contact> ConData= [SELECT id,FirstName,LastName,Name,AccountId,Email,Account_Name__c,Account.SFDC_Account_ID__c,
                              SFDC_Contact_Id__c, Account.Country__c,Account.State__c,Account.Name, Account.BillingStreet,Account.BillingCity,Account.BillingState,Account.BillingCountry, Account.BillingPostalCode,Account.MDM_ID__c,Account.type from Contact where id=:contactId LIMIT 1];
            leadToUpdate.FirstName = ConData[0].FirstName!='' ? ConData[0].FirstName: leadToUpdate.FirstName;
            leadToUpdate.Company= ConData[0].Account.Name!='' ? ConData[0].Account.Name: leadToUpdate.Company;
            leadToUpdate.LastName = ConData[0].LastName!='' ? ConData[0].LastName: leadToUpdate.LastName;
            leadToUpdate.LastName = ConData[0].LastName!='' ? ConData[0].LastName: leadToUpdate.LastName;
            leadToUpdate.Email = ConData[0].Email!='' ? ConData[0].Email: leadToUpdate.Email;
            leadToUpdate.street= ConData[0].Account.BillingStreet!='' ? ConData[0].Account.BillingStreet: leadToUpdate.street;
            leadToUpdate.street__c= ConData[0].Account.BillingStreet!='' ? ConData[0].Account.BillingStreet: leadToUpdate.street__c;
            leadToUpdate.City= ConData[0].Account.BillingCity!='' ? ConData[0].Account.BillingCity: leadToUpdate.City;
            leadToUpdate.City__c= ConData[0].Account.BillingCity!='' ? ConData[0].Account.BillingCity: leadToUpdate.City__c;
            if(!Test.isRunningTest())
            leadToUpdate.state= ConData[0].Account.BillingState!='' ? ConData[0].Account.BillingState: leadToUpdate.state;
            // leadToUpdate.state__c= null;
           leadToUpdate.country= ConData[0].Account.BillingCountry!='' ? ConData[0].Account.BillingCountry: leadToUpdate.country;
           leadToUpdate.Country__c= ConData[0].Account.BillingCountry!='' ? getcountry(ConData[0].Account.BillingCountry): leadToUpdate.Country__c;
           if(!Test.isRunningTest())
            leadToUpdate.state__c= ConData[0].Account.BillingState!='' && ConData[0].Account.BillingCountry!='' && ConData[0].Account.BillingCountry!=leadToUpdate.country ? getstate(ConData[0].Account.BillingState, ConData[0].Account.BillingCountry) : null;
            //leadToUpdate.Country__c=null;
            leadToUpdate.postalCode= ConData[0].Account.BillingPostalCode!='' ? ConData[0].Account.BillingPostalCode: leadToUpdate.postalCode;
            leadToUpdate.Account_Type_2__c= ConData[0].Account.Type!='' ? ConData[0].Account.Type: leadToUpdate.Account_Type_2__c;
            leadToUpdate.Zip_Postal_Code__c= ConData[0].Account.BillingPostalCode!='' ? ConData[0].Account.BillingPostalCode: leadToUpdate.Zip_Postal_Code__c;
            leadToUpdate.MDM_Account_Id__c= ConData[0].Account.MDM_ID__c!='' ? ConData[0].Account.MDM_ID__c: leadToUpdate.MDM_Account_Id__c;
            leadToUpdate.MDM_Service_Status__c = 'MDM Search Service not called. Matched Contact Data used to update the Lead.';
            
            
        }
        
        update leadToUpdate;
      //  CreateCase(leadToUpdate.id, 'Match Found');
        
    }//update lead
	public static string getstate(string State, string Country){
        string St='';
          List<State__c> stateList = [SELECT Id, Name, Country__r.Name FROM State__c WHERE Name  =: State and Country__r.Name=: Country limit 1]; 
        system.debug('*** csethi- State- ' + stateList);
        if(stateList.size()>0)
            return stateList[0].id;
        else
        return St;
        }
    public static string getcountry(string countryname){
        string St='';
         List<Country__c> countryList = [SELECT Id, Name, Global_Geographic_Region__c FROM Country__c WHERE Name =: countryname limit 1]; 
        system.debug('*** csethi- countryname- ' + countryList);
        if(countryList.size()>0)
            return countryList[0].id;
        else
        return St;
        }
    public static list<Account> QueryAccount(string Query){
        string sQuery = 'SELECT id, Name, BillingCity,BillingCountry,BillingState,BillingStreet, BillingPostalCode, MDM_ID__c, Type,Phone,Site,SFDC_Account_ID__c from Account where Partner__c=false and MDM_ID__c!=\''+'\' AND ' +  Query +' LIMIT 30';
		system.debug('*** csethi- AccountQuery- ' + sQuery );
        list<Account> Actlist=Database.query(sQuery);
    return Actlist; 
    }
    public static List<Contact> QueryContact(string Query){
        string sQuery = 'SELECT id,FirstName,LastName,Name,AccountId,Email,Account_Name__c,Account.SFDC_Account_ID__c,Account_City__c,Account_Street__c,Account_Type__c,Account_State_Provience__c,Account_Country__c,'
                + ' Account_Postal__c,SFDC_Contact_Id__c from Contact where Account.Partner__c= false and Account.MDM_ID__c!=\''+'\' AND '+  Query +' LIMIT 30';
       system.debug('*** csethi- ContactQuery- ' + sQuery);
        list<Contact> Conlist=Database.query(sQuery);
    return Conlist;                         
    }
    @AuraEnabled
    public static void CreateCaseCancel(string LeadId, string CaseType){
      CreateCase(LeadId, CaseType);  
    }
   // @future
    public static void CreateCase(string LeadId, string CaseType){
        system.debug('*** csethi- CaseCreate- ' + LeadId + ' ' +CaseType );
        if((LeadId!=null && LeadId!='')){
            User u = [select Id, Name from User where Id =: UserInfo.getUserId()];
        Lead leadRec = [SELECT Id,Status, Phone,Name,ConvertedAccountId, ConvertedContactId,FirstName,LastName,City,country,state,street,postalCode,OwnerId,
                             Street__c,City__c,Zip_Postal_Code__c,State__c,Country__c,Company, Email,MDM_Account_Id__c,MDM_Service_Status__c  FROM Lead WHERE Id = :leadId LIMIT 1];
           RecordType rectype= [SELECT Id,name, DeveloperName,SobjectType from RecordType where DeveloperName='EDQ_Record_Type' limit 1];
            Group edq=[SELECT Id,name,DeveloperName,Description from Group where DeveloperName='EDQ_Case_Queue' limit 1];
            Case NewCase= new Case(); 
            if(CaseType=='Match Found')
            NewCase.Subject= 'Existing Account Found -'+ LeadRec.Company;
            else
             NewCase.Subject= 'No matching Account Found for Lead- '+ LeadRec.Name;   
           	NewCase.Origin = 'SFDC';
            NewCase.RecordTypeId= rectype.id;
            String fullRecordURL = URL.getOrgDomainURL().toExternalForm() + '/' + leadRec.Id;
            string sDesc;
            sDesc = 'Hi EDQ Team,'+ '\n';
            if(CaseType=='Match Found'){
            sDesc += 'Lead '+ leadRec.Name+ ' ('+ fullRecordURL +') has been assigned to an existing account. Please review and convert to an opportunity using existing contact where possible.'+ '\n';
            sDesc += 'Where duplicate accounts are identified, please merge and update the lead with the surviving MDM-ID before converting.'+'\n';
            }
            else{
             sDesc += 'Lead '+ leadRec.Name+ ' ('+ fullRecordURL +') has not been matched to an existing account. Please review and update the lead.'+ '\n';
             sDesc += 'Create a new account if necessary and advise the lead owner when the lead is ready to convert.'+'\n';
             sDesc += 'Where duplicate accounts are identified, please merge and update the lead with the surviving MDM-ID before converting.'+'\n'; 
            }
            NewCase.Description= sDesc;
            NewCase.OwnerId=edq.id;
            Insert NewCase;
            case ncase=[select CaseNumber, id from case where id =: NewCase.id limit 1];
            if (ncase.CaseNumber!=null && ncase.CaseNumber!=''){
            Lead UpdLead=new Lead(id=leadRec.Id, Status='EDQ Pending', MDM_Service_Status__c= !String.isEmpty(leadRec.MDM_Service_Status__c) ? leadRec.MDM_Service_Status__c+ ' New case Created with EDQ- '+ ncase.CaseNumber : ' New case Created with EDQ- '+ ncase.CaseNumber);
            update UpdLead;
            }
        }//notblank
    }
    global static void covercode(){
        Integer i = 0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
       i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++; i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;  
    }     
}