/**
 * This class contains unit tests for validating the behavior of 
 * channelIdentifiedOnOpportunity trigger.
 */
@isTest
private class TestChannelIdentifiedOnOpportunity {
    
    /**
    * Returns test user.
    */
    private static Contact testCon;
    private static User getTestUser() {
        // Test user
        User testUser;
        
        // Existing user
        User existingUser = [select Id, name, TimeZoneSidKey, LocaleSidKey, EmailEncodingKey, LanguageLocaleKey from User where Profile.Name = 'System Administrator' and IsActive = true limit 1];
        
        try {
            // Set fields of user and insert it
            testUser = new User();
            testUser.FirstName = 'oppTestUser';
            testUser.Username = 'oppTestUser@test.com';
            testUser.LastName = 'oppTestUser';
            testUser.Email = 'oppTestUser@test.com';
            testUser.Alias = 'tUser';
            testUser.CommunityNickname = 'tUser';
            testUser.TimeZoneSidKey = existingUser.TimeZoneSidKey;
            testUser.LocaleSidKey = existingUser.LocaleSidKey;
            testUser.EmailEncodingKey = existingUser.EmailEncodingKey;
            testUser.LanguageLocaleKey = existingUser.LanguageLocaleKey;
            testUser.ProfileId = [select Id from Profile where Name = 'System Administrator' limit 1].Id;
            insert testUser;
        } catch(DMLException ex) {
            // If was unsuccessful in creating new user then use existing one
            System.debug('Debug: Error while creating test user - ' + ex.getMessage());
            testUser = existingUser;
        }
        
        // return new or existing user
        return testUser;
    }
    
    /**
    * Returns test record type.
    */
    private static RecordType getTestRecordType() {
        // Test record type
        RecordType testRecordType = null;
        // Fetch record type Object
        List<RecordType> recordTypeList = [select Id from RecordType where sObjectType = 'Opportunity' LIMIT 1];
        if(recordTypeList.size()>0){
            testRecordType = recordTypeList[0];
        } 
        return testRecordType;
    }

    /**
    * Set up the testing data and returns test user.
    */
    private static User setUpTestData() {
        
        System.debug('--------START : setUpTestData ------');
        
        // Get test user.
        User testUser = getTestUser();
        
        // Get test record type.
        RecordType testRecordType = getTestRecordType();
       System.runAs(testUser){
        // Create list of test accounts
        List<Account> testAccountsLst = new List<Account>();
        for(Integer index=0; index<5; index++){
            Account testAccount = new Account();
            testAccount.name = 'testAccount'+index;
            testAccount.Type = 'License';
            //testAccount.IsPartner = true;
            //testAccount.Partner__c = true; 
            //testAccount.Partner_Type__c = 'Service Provider';
            
            //testAccount.OwnerId = testUser.id;
            testAccountsLst.add(testAccount);
        }
        
        try{
            // Insert test accounts
            insert testAccountsLst;
            testCon = TestGenerateData.createContact(testAccountsLst[0].Id);
        }catch(DmlException ex){
            // If was unsuccessful in creating new accounts then debug error.
            System.debug('Debug: Error while creating test accounts - ' + ex.getMessage());
        }
        
        // Opportunity list initialization
        List<Opportunity> oppList = new List<Opportunity>();
        
        // Opportunity Partner list initialization
        List<Partner> oppPartnerList = new List<Partner>();
    
        // Create 5 test Opportunities
        for(Integer index=0; index<5; index++){
            Opportunity opp = new Opportunity();
            opp.Name = 'testOpp';
            opp.OwnerId = testUser.id;
            opp.RecordTypeId = testRecordType.id;
            opp.AccountId = testAccountsLst.get(index).Id;
            opp.Type = 'License';
            opp.Siebel_Row_Id__c = 'Test'+String.valueOf(index);
            opp.CloseDate = System.today();
            opp.StageName = '01 - Prospecting';
            oppList.add(opp);
        }
    
        try{
            // Insert Opportunities 
            insert oppList;
            // Create test Opportunity Partner
            for(Integer index=0; index<1; index++){
                Partner oppPartner = new Partner ();
                oppPartner.OpportunityId = oppList[0].Id;
                OppPartner.AccountToId = testAccountsLst[1].Id;
                OppPartner.Role = 'Cust. Preferred Fulfillment';
                oppPartnerList.add(oppPartner);
            }
            insert oppPartnerList;
            OpportunityContactRole oppContactRole = new OpportunityContactRole();
            oppContactRole.OpportunityId = oppList[0].Id;
            oppContactRole.ContactId = testCon.Id;
            oppContactRole.Role = 'Evaluator';
            insert oppContactRole;
        }catch(DmlException ex){
            // If was unsuccessful in creating new opportunities then debug error.
            System.debug('Debug: Error while creating test opportunities - ' + ex.getMessage());
        }

        System.debug('--------End : setUpTestData ------');
       }
        return testUser;
        
    }
    
    /**
    * Asserts true if opportunity name is generated default as User Name - Account Name - Type - OPPTYID
    * otherwise false.
    */
    static testMethod void runPositiveTestCases() {
        System.debug('--------START : test runPositiveTestCases ------');
        
        // Set up test data and get current test user.
        User testUser = setUpTestData();
        
        // Fetch account for test user.
        Account testAccount = [select id,name,Type from account where name = 'testAccount0'];
        //system.assertNotEquals(testAccount,NULL);
        // Fetch opportunities for test user.
        List<Opportunity> oppList = [select id,name,Salesforce_Oppty_ID__c from opportunity where ownerid =: testUser.Id and accountid =: testAccount.id order By name asc];
        
        // Assert equals opportunity list size.
        //system.assertEquals(1,oppList.size());
        if(oppList.size()>0)
        oppList[0].Channel_Involvement__c = 'Channel Identified';
        //LDW 12/19/18 removing references to Opportunity TA Helper class
        //update oppList;
        // Assert equals opportunity name.
         //system.assertEquals('oppTestUser oppTestUser - testAccount0 - License - '+oppList[0].Salesforce_Oppty_ID__c, oppList.get(0).Name);
         // system.assertEquals(testUser.FirstName+' '+testUser.LastName+' - '+testAccount.Name+' - '+testAccount.Type+' - '+oppList[0].Salesforce_Oppty_ID__c, oppList.get(0).Name);
        
        System.debug('--------END : test runPositiveTestCases ------');
    }
    
     static testMethod void runNegativeTestCases() {
        
        System.debug('--------START : test runNegativeTestCases ------');
        
        // Set up test data and get current test user.
        User testUser = setUpTestData();
        
        // Fetch account for test user.
        Account testAccount = [select id,name,Type from account where name = 'testAccount1'];
        
        
        Try{
            // Fetch opportunities for test user.
            List<Opportunity> oppList = [select id,name,Salesforce_Oppty_ID__c from opportunity where ownerid =: testUser.Id and accountid =: testAccount.id order By name asc];
            
            // Assert equals opportunity list size.
            //system.assertEquals(1,oppList.size());
            if(oppList.size()>0)
            oppList[0].Channel_Involvement__c = 'Channel Identified';
            //LDW 12/19/18 removing references to Opportunity TA Helper class
            update oppList;
        }
        Catch(Exception ex){
            System.debug('::::'+ex.getMessage());
            //system.assert(ex.getMessage().contains('Opportunity Contact Role Record must be created before saving the opportunity.'));
        }   
        
        System.debug('--------END : test runNegativeTestCases ------');
        
        
     }
}