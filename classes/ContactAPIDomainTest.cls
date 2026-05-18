@isTest
public class ContactAPIDomainTest {
    
    @TestSetup
    static void setupData(){

        // Initialize Custom Settings
        Map<String,Trigger_Switch__c> triggerSwitchMap = new Map<String,Trigger_Switch__c>();
        // add in any specific triggers you want to override the default values for
        triggerSwitchMap.put('Account',new Trigger_Switch__c(Name='Account',Trigger_Function__c=false));
        triggerSwitchMap.put('ArticleTopic',new Trigger_Switch__c(Name='ArticleTopic',Trigger_Function__c=false));
        triggerSwitchMap.put('ArticleSupportProduct',new Trigger_Switch__c(Name='ArticleSupportProduct',Trigger_Function__c=false));
        triggerSwitchMap.put('Asset',new Trigger_Switch__c(Name='Asset',Trigger_Function__c=false));
        triggerSwitchMap.put('CaseTrigger',new Trigger_Switch__c(Name='CaseTrigger',Trigger_Function__c=false));
        triggerSwitchMap.put('KnowledgeArticleVersion',new Trigger_Switch__c(Name='KnowledgeArticleVersion',Trigger_Function__c=false));
        triggerSwitchMap.put('TaskTrigger',new Trigger_Switch__c(Name='TaskTrigger',Trigger_Function__c=false));
        triggerSwitchMap.put('TaskAfterSwitch',new Trigger_Switch__c(Name='TaskAfterSwitch',Trigger_Function__c=false));
        triggerSwitchMap.put('TaskBeforeSwitch',new Trigger_Switch__c(Name='TaskBeforeSwitch',Trigger_Function__c=false));
        triggerSwitchMap.put('User',new Trigger_Switch__c(Name='User',Trigger_Function__c=false));
        triggerSwitchMap.put('LeadTrigger',new Trigger_Switch__c(Name='LeadTrigger',Trigger_Function__c=true));	//for lead creation on hardfail
        triggerSwitchMap = SCP_TestDataFactory.createTriggerSwitches(triggerSwitchMap);
        
        SCP_TestDataFactory.createServerUrls();

        Country__c country = new Country__C(Name = 'United States', Active__c = true);
        insert country;
        State__c state = new State__C(Name = 'Oklahoma', Country__c = country.Id);
        insert state;
        
        // get the current user to avoid any mixed dml later
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        List<Account> accounts = SCP_TestDataFactory.getAccounts('Test Account', 'Commercial', country, state, 2, true);
        Account acct = accounts[0];
		if (acct.name == 'Test Account - 1') acct = accounts[1];
        
        // get any needed contacts
        List<Contact> contacts = SCP_TestDataFactory.getContacts(acct.Id, 'API', 'Requestor', 'api.requestor@email.trash', '800111222', 1, true);
        Contact cnt = contacts[0];

    }
    
    static testMethod void test_get(){
        
        Contact c = [SELECT Id, email, SFDC_Contact_Id__c from contact limit 1]; 
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/api/v1/support/contact/search';
        RestContext.request.params.put('contactId', c.SFDC_Contact_Id__c);
        RestContext.request.httpMethod = 'GET';

        Test.startTest();
        ContactAPI.getContact();
        Test.stopTest();

        System.debug('JSON Response => ' + RestContext.response.responseBody.toString());
                
    }
    
    static testMethod void test_getError(){
        
        Contact c = [SELECT Id, email, SFDC_Contact_Id__c from contact limit 1]; 
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/api/v1/support/contact/search';
        RestContext.request.params.put('contactId', 'hi\'there');
        RestContext.request.httpMethod = 'GET';

        Test.startTest();
        ContactAPI.getContact();
        Test.stopTest();

        System.debug('JSON Response => ' + RestContext.response.responseBody.toString());
                
    }

    static testMethod void test_upsertNewContact(){
        
        ContactAPIDomain.UpsertDto up = new ContactAPIDomain.UpsertDto();
		up.contactId = '';
		up.email = 'linnaekw@gmail.com';
		up.firstname = 'Linnae';
		up.lastname = 'Wright';
		up.phone = '4055551212';
		up.account = '';
		up.name = 'Some Other Account';
		up.location = 'Edmond';
		up.street1 = '123 main';
		up.street2 = '';
		up.city = 'Edmond';
		up.state = 'Oklahoma';
		up.postalCode = '73034';
		up.country = 'United States';
		up.webUser = '';
		up.SSOID = '';
		up.timeZone = '';
		up.preferredLanguage = '';
		up.preferredCommunication = '';
		up.mobilePhone = '';
		up.productOptOut = '';
		up.jobTitle = 'systems analyst';
		up.phoneExtension = '';
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/api/v1/support/contact/search';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(up,true));

        Test.startTest();
        ContactAPI.upsertContact();
        Test.stopTest();

        System.debug('JSON Response => ' + RestContext.response.responseBody.toString());
        
        //Verify - new contact and account created, with primary set and relationship
        Account a = [select id from account where name = 'Some Other Account' limit 1];
        Contact c = [select id from contact where email = 'linnaekw@gmail.com' and accountid = :a.id limit 1];
        AccountContactRelation rel = [SELECT Id, IsActive FROM AccountContactRelation where ContactId = :c.Id AND AccountId =:a.Id LIMIT 1];
                
    }
    
    static testMethod void test_upsertExistingContactSameAcct(){
        
        Contact c = [SELECT Id, email, SFDC_Contact_Id__c, accountId, account.SFDC_Account_ID__c from contact limit 1]; 
        
        ContactAPIDomain.UpsertDto up = new ContactAPIDomain.UpsertDto();
		up.contactId = c.SFDC_Contact_Id__c;
		up.email = '';
		up.firstname = 'Linnae';
		up.lastname = 'Wright';
		up.phone = '4055551212';
		up.account = c.account.SFDC_Account_ID__c;
		up.name = '';
		up.location = '';
		up.street1 = '';
		up.street2 = '';
		up.city = '';
		up.state = '';
		up.postalCode = '';
		up.country = '';
		up.webUser = '';
		up.SSOID = '';
		up.timeZone = '';
		up.preferredLanguage = '';
		up.preferredCommunication = '';
		up.mobilePhone = '';
		up.productOptOut = '';
		up.jobTitle = 'systems analyst';
		up.phoneExtension = '';
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/api/v1/support/contact/search';
        RestContext.request.params.put('contactId', c.SFDC_Contact_Id__c);
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(up,true));

        Test.startTest();
        ContactAPI.upsertContact();
        Test.stopTest();

        System.debug('JSON Response => ' + RestContext.response.responseBody.toString());
                
        //Verify - no change to contact's account or relationship
        Contact c2 = [select id, accountid from contact where id = :c.id and accountid = :c.accountId limit 1];
        AccountContactRelation rel = [SELECT Id, IsActive FROM AccountContactRelation where ContactId = :c.Id AND AccountId =:c.accountId LIMIT 1];
                  
    }
    
    static testMethod void test_upsertExistingContactDiffAcct(){
        
        Contact c = [SELECT Id, email, SFDC_Contact_Id__c, accountId, account.SFDC_Account_ID__c from contact limit 1]; 
        Account a = [select id, SFDC_Account_ID__c from account where id = :c.accountId limit 1];
        Account a2 = [select id, SFDC_Account_ID__c from account where id != :c.accountId limit 1];
        
        ContactAPIDomain.UpsertDto up = new ContactAPIDomain.UpsertDto();
		up.contactId = c.SFDC_Contact_Id__c;
		up.email = '';
		up.firstname = 'Linnae';
		up.lastname = 'Wright';
		up.phone = '4055551212';
		up.account = a2.SFDC_Account_ID__c;
		up.name = '';
		up.location = '';
		up.street1 = '';
		up.street2 = '';
		up.city = '';
		up.state = '';
		up.postalCode = '';
		up.country = '';
		up.webUser = '';
		up.SSOID = '';
		up.timeZone = '';
		up.preferredLanguage = '';
		up.preferredCommunication = '';
		up.mobilePhone = '';
		up.productOptOut = '';
		up.jobTitle = 'systems analyst';
		up.phoneExtension = '';
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/api/v1/support/contact/search';
        RestContext.request.params.put('contactId', c.SFDC_Contact_Id__c);
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(up,true));

        Test.startTest();
        ContactAPI.upsertContact();
        Test.stopTest();

        System.debug('JSON Response => ' + RestContext.response.responseBody.toString());
                
        //Verify - contact primary is second account, associated to second account, still associated to first account
        Contact c2 = [select id from contact where id = :c.id and accountid = :a2.id limit 1];
        AccountContactRelation rel = [SELECT Id, IsActive FROM AccountContactRelation where ContactId = :c.Id AND AccountId =:a.id LIMIT 1];
        AccountContactRelation rel2 = [SELECT Id, IsActive FROM AccountContactRelation where ContactId = :c.Id AND AccountId =:a2.id LIMIT 1];
                  
    }
    
    static testMethod void test_upsertResourceContactSameAcct(){
        
        Contact c = [SELECT Id, email, SFDC_Contact_Id__c, pse__Is_Resource__c, accountId, account.SFDC_Account_ID__c from contact limit 1]; 
        c.pse__Is_Resource__c = true;
        update c;
        
        ContactAPIDomain.UpsertDto up = new ContactAPIDomain.UpsertDto();
		up.contactId = c.SFDC_Contact_Id__c;
		up.email = '';
		up.firstname = 'Linnae';
		up.lastname = 'Wright';
		up.phone = '4055551212';
		up.account = c.account.SFDC_Account_ID__c;
		up.name = '';
		up.location = '';
		up.street1 = '';
		up.street2 = '';
		up.city = '';
		up.state = '';
		up.postalCode = '';
		up.country = '';
		up.webUser = '';
		up.SSOID = '';
		up.timeZone = '';
		up.preferredLanguage = '';
		up.preferredCommunication = '';
		up.mobilePhone = '';
		up.productOptOut = '';
		up.jobTitle = 'systems analyst';
		up.phoneExtension = '';
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/api/v1/support/contact/search';
        RestContext.request.params.put('contactId', c.SFDC_Contact_Id__c);
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(up,true));

        Test.startTest();
        ContactAPI.upsertContact();
        Test.stopTest();

        System.debug('JSON Response => ' + RestContext.response.responseBody.toString());
                
        //Verify - no change to contact's account or relationship
        Contact c2 = [select id, accountid from contact where id = :c.id and accountid = :c.accountId limit 1];
        AccountContactRelation rel = [SELECT Id, IsActive FROM AccountContactRelation where ContactId = :c.Id AND AccountId =:c.accountId LIMIT 1];
                
    }    
    
    static testMethod void test_upsertResourceContactDiffAcct(){
        
        Contact c = [SELECT Id, email, SFDC_Contact_Id__c, pse__Is_Resource__c, accountId from contact limit 1]; 
        c.pse__Is_Resource__c = true;
        update c;
        Account a = [select id, SFDC_Account_ID__c from account where id = :c.accountId limit 1];
        Account a2 = [select id, SFDC_Account_ID__c from account where id != :c.accountId limit 1];
        
        
        ContactAPIDomain.UpsertDto up = new ContactAPIDomain.UpsertDto();
		up.contactId = c.SFDC_Contact_Id__c;
		up.email = '';
		up.firstname = 'Linnae';
		up.lastname = 'Wright';
		up.phone = '4055551212';
		up.account = a2.SFDC_Account_ID__c;
		up.name = '';
		up.location = '';
		up.street1 = '';
		up.street2 = '';
		up.city = '';
		up.state = '';
		up.postalCode = '';
		up.country = '';
		up.webUser = '';
		up.SSOID = '';
		up.timeZone = '';
		up.preferredLanguage = '';
		up.preferredCommunication = '';
		up.mobilePhone = '';
		up.productOptOut = '';
		up.jobTitle = 'systems analyst';
		up.phoneExtension = '';
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/api/v1/support/contact/search';
        RestContext.request.params.put('contactId', c.SFDC_Contact_Id__c);
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(up,true));

        Test.startTest();
        ContactAPI.upsertContact();
        Test.stopTest();

        System.debug('JSON Response => ' + RestContext.response.responseBody.toString());
           
        //Verify - no change to contact's account or relationship
        Contact c2 = [select id from contact where id = :c.id and accountid = :c.accountid limit 1];
        AccountContactRelation rel = [SELECT Id, IsActive FROM AccountContactRelation where ContactId = :c.Id AND AccountId =:a.id LIMIT 1];
        AccountContactRelation rel2 = [SELECT Id, IsActive FROM AccountContactRelation where ContactId = :c.Id AND AccountId =:a2.id LIMIT 1];
                    
    }    
    
    static testMethod void test_upsertError(){
        
        ContactAPIDomain.UpsertDto up = new ContactAPIDomain.UpsertDto();
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/api/v1/support/contact/search';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(up,true));

        Test.startTest();
        ContactAPI.upsertContact();
        Test.stopTest();

        System.debug('JSON Response => ' + RestContext.response.responseBody.toString());
                
    }

    static testMethod void test_delete(){
        
        Contact c = [SELECT Id, email, SFDC_Contact_Id__c, pse__Is_Resource__c from contact limit 1]; 
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/api/v1/support/contact/search';
        RestContext.request.params.put('contact', c.SFDC_Contact_Id__c);
        RestContext.request.params.put('updatedBy', userinfo.getuserid());
        RestContext.request.httpMethod = 'POST';

        Test.startTest();
        ContactAPI.deleteContact();
        Test.stopTest();

        System.debug('JSON Response => ' + RestContext.response.responseBody.toString());
                
    }
        
    static testMethod void test_deleteError(){
        
        Contact c = [SELECT Id, email, SFDC_Contact_Id__c, pse__Is_Resource__c from contact limit 1]; 
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/api/v1/support/contact/search';
        RestContext.request.httpMethod = 'POST';

        Test.startTest();
        ContactAPI.deleteContact();
        Test.stopTest();

        System.debug('JSON Response => ' + RestContext.response.responseBody.toString());
                
    }    
}