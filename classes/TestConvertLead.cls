@isTest
private class TestConvertLead {
    /*private static testMethod void OptIN(){
        
        //	Initialize Test Objects and Set Test Page Reference
        Trigger_Switch__c leadTriggerSetting = new Trigger_Switch__c(
            Name = 'LeadTrigger',
            Trigger_Function__c = true // Set the custom setting to true for the test
        );
        insert leadTriggerSetting;
        
        User user = TestGenerateData.createUser();																	//	User
        String OwnerId = user.Id;
        //        Account account = TestGenerateData.createAccount();															//	Account 		
        //       Contact contact = TestGenerateData.createContact(account.Id);
        Account account = new Account(Name = 'Test Company', Site = 'Test Site');
        insert account;
        
        Contact contact = new Contact(FirstName = 'Test', LastName = 'Lead', AccountId = account.Id);
        insert contact;	
        Lead lead = new Lead(FirstName = 'Test', LastName = 'Lead', Company = 'Test Company', Status = 'New', OwnerId = user.Id );
        insert lead;
        

        ApexPages.PageReference pageRef = Page.LeadConvert;
        Test.setCurrentPageReference(pageRef);
        
        Apexpages.currentPage().getParameters().put('ID', lead.Id);
        Apexpages.currentPage().getParameters().put('AccountID',account.Id);
        Apexpages.currentPage().getParameters().put('ContactID',contact.Id);
        Apexpages.currentPage().getParameters().put('LeadOwnerid',lead.OwnerId);
        Apexpages.currentPage().getParameters().put('opt','1'); 
        
        //	Call Individual Interfaces on ConvertLead
        ConvertLead cl = new ConvertLead();
        
        Account cl_account = cl.getAccount();
        Contact cl_contact = cl.getContact();
        String cl_dynamictext = cl.getDynamicText();
        Lead cl_lead = cl.getLead();
        String cl_convstat = cl.getConvStat();
        
        Pagereference cl_getopp2 = cl.getopp2();
        Pagereference cl_getopp3 = cl.getopp3();
        ConvertLead.LeadAccountContact lc = new Convertlead.LeadAccountContact();
        
        
        Pagereference cl_oppOper = cl.oppOPER();
        // Apexpages.currentPage().getParameters().put('opt','1');
        cl_oppOper = cl.oppOPER();	//	test without opt value
        // Pagereference cl_oppOper1 = cl.oppOPER1();
        Pagereference cl_oppOper2 = cl.oppOPER2();
        //ConvertLead.updateLead(account.Id, contact.Id, lead.Id, lead.OwnerId);
        // ConvertLead.updateLead1(account.Id, contact.Id, lead.Id);
        
        System.assertNotEquals(null, cl_account, 'Account should not be null.');
        System.assertEquals(account.Id, cl_account.Id, 'Account IDs should match.');
        System.assertNotEquals(null, cl_contact, 'Contact should not be null.');
        System.assertEquals(contact.Id, cl_contact.Id, 'Contact IDs should match.');
        System.assertNotEquals(null, cl_getopp2, 'getopp2() should return a PageReference.');
        System.assertNotEquals(null, cl_getopp3, 'getopp3() should return a PageReference.');
        
    } */
    private static testMethod void testGetDynamicText() {
        
        
        // Insert unique Trigger_Switch__c to avoid duplicates
        Trigger_Switch__c leadTriggerSetting = new Trigger_Switch__c(
            Name = 'LeadTrigger_' + System.currentTimeMillis(),
            Trigger_Function__c = true
        );
        insert leadTriggerSetting;
        
        // Retrieve test data
        // Lead testLead = [SELECT Id, Name FROM Lead WHERE IsConverted = false LIMIT 1];
        
        // Set page reference with the appropriate lead parameters
        ApexPages.PageReference pageRef = Page.LeadConvert;
        Test.setCurrentPageReference(pageRef);
        ApexPages.currentPage().getParameters().put('constat', 'OpptyCreated');
        
        // Initialize the controller
        ConvertLead convertLeadController = new ConvertLead();
        
        // Call getDynamicText to retrieve the dynamic value
        String dynamicText = convertLeadController.getDynamicText();
        
        // Assert the result
        System.assertEquals('with Opportunity.', dynamicText, 
                            'Dynamic text should indicate conversion with opportunity.');
    }
    /*private static testMethod void testGetConvStat() {
        
        // Create the page reference for the VF page
        ApexPages.PageReference pageRef = Page.LeadConvert; // Assuming the VF page name is ConvertLead
        Test.setCurrentPageReference(pageRef);
        
        // Set required parameters for the test
        ApexPages.currentPage().getParameters().put('constat', 'OpptyCreated'); // Simulates the "Converted Status"
        
        // Create and initialize the controller
        ConvertLead convertLeadController = new ConvertLead();
        
        // Call the method to get the converted status
        String result = convertLeadController.getConvStat();
        
        // Assert the result matches the expected converted status
        System.assertEquals('Oppty Created', result, 'The status should be "Oppty Created".');
    }*/
    private static testMethod void updateLeadTest() {
        // Initialize Test Objects and Set Test Page Reference
        // Setting for the trigger that is checked in the class
        Trigger_Switch__c leadTriggerSetting = new Trigger_Switch__c(
            Name = 'LeadTrigger',
            Trigger_Function__c = true // Set the custom setting to true for the test
        );
        insert leadTriggerSetting;
        
        // Create test User
        User user = TestGenerateData.createUser(); // Assuming a method to create a user
        String OwnerId = user.Id;
        
        // Create Account, Contact, and Lead for testing
        Account account = new Account(Name = 'Test Company', Site = 'Test Site');
        insert account;
        
        Contact contact = new Contact(FirstName = 'Test', LastName = 'Lead', AccountId = account.Id);
        insert contact;	
        
        Lead lead = new Lead(FirstName = 'Test', LastName = 'Lead', Company = 'Test Company', Status = 'New', OwnerId = user.Id, Opportunity_Close_Date__c = System.today().addDays(30)  );
        insert lead;        
        // Set up the Visualforce Page Reference and Parameters
        ApexPages.PageReference pageRef = Page.LeadConvert;  // Reference to your Visualforce page
        Test.setCurrentPageReference(pageRef);
        
        // Set parameters to simulate URL parameters in the Visualforce page
        ApexPages.currentPage().getParameters().put('ID', lead.Id);
        ApexPages.currentPage().getParameters().put('AccountID', account.Id);
        ApexPages.currentPage().getParameters().put('ContactID', contact.Id);
        ApexPages.currentPage().getParameters().put('LeadOwnerid', lead.OwnerId);
        Apexpages.currentPage().getParameters().put('opt','1');
        
        // Create an instance of the ConvertLead controller
        ConvertLead cl = new ConvertLead();
        
        Account cl_account = cl.getAccount();
        Contact cl_contact = cl.getContact();
        String cl_dynamictext = cl.getDynamicText();
        Lead cl_lead = cl.getLead();
        String cl_convstat = cl.getConvStat();
        
        // Call the oppOPER method
        Pagereference cl_oppOper = cl.oppOPER();
        Pagereference cl_getopp2 = cl.getopp2();
        Pagereference cl_getopp3 = cl.getopp3();
        
        ConvertLead.LeadAccountContact lc = new Convertlead.LeadAccountContact();
        
        // Call updateLead methods (to test logic outside the exception block)
        //ConvertLead.updateLead(account.Id, contact.Id, lead.Id, lead.OwnerId);
        
        // Retrieve the updated Lead record to verify it was converted
        Lead updatedLead = [SELECT IsConverted FROM Lead WHERE Id = :lead.Id];
        
        // Assert that the Lead was converted successfully
        System.assert(updatedLead.IsConverted, 'Lead should be converted after updateLead1().');
    }
    private static testMethod void updateLeadTestOpt0() {
        // Initialize Test Objects and Set Test Page Reference
        // Setting for the trigger that is checked in the class
        Trigger_Switch__c leadTriggerSetting = new Trigger_Switch__c(
            Name = 'LeadTrigger',
            Trigger_Function__c = true // Set the custom setting to true for the test
        );
        insert leadTriggerSetting;
        
        // Create test User
        User user = TestGenerateData.createUser(); // Assuming a method to create a user
        String OwnerId = user.Id;
        
        // Create Account, Contact, and Lead for testing
        Account account = new Account(Name = 'Test Company', Site = 'Test Site');
        insert account;
        
        Contact contact = new Contact(FirstName = 'Test', LastName = 'Lead', AccountId = account.Id);
        insert contact;	
        
        Lead lead = new Lead(FirstName = 'Test', LastName = 'Lead', Company = 'Test Company', Status = 'New', OwnerId = user.Id, Opportunity_Close_Date__c = System.today().addDays(30)  );
        insert lead;        
        // Set up the Visualforce Page Reference and Parameters
        ApexPages.PageReference pageRef = Page.LeadConvert;  // Reference to your Visualforce page
        Test.setCurrentPageReference(pageRef);
        
        // Set parameters to simulate URL parameters in the Visualforce page
        ApexPages.currentPage().getParameters().put('ID', lead.Id);
        ApexPages.currentPage().getParameters().put('AccountID', account.Id);
        ApexPages.currentPage().getParameters().put('ContactID', contact.Id);
        ApexPages.currentPage().getParameters().put('LeadOwnerid', lead.OwnerId);
        
        // Create an instance of the ConvertLead controller
        ConvertLead cl = new ConvertLead();
        
        Account cl_account = cl.getAccount();
        Contact cl_contact = cl.getContact();
        String cl_dynamictext = cl.getDynamicText();
        Lead cl_lead = cl.getLead();
        String cl_convstat = cl.getConvStat();
        
        // Call the oppOPER method
        Pagereference cl_oppOper = cl.oppOPER();
        
        Pagereference cl_getopp2 = cl.getopp2();
        Pagereference cl_getopp3 = cl.getopp3();
        
        ConvertLead.LeadAccountContact lc = new Convertlead.LeadAccountContact();
        
        // Call updateLead methods (to test logic outside the exception block)
        //ConvertLead.updateLead1(account.Id, contact.Id, lead.Id);
        
        // Retrieve the updated Lead record to verify it was converted
        Lead updatedLead = [SELECT IsConverted FROM Lead WHERE Id = :lead.Id];
        
        // Assert that the Lead was converted successfully
        System.assert(updatedLead.IsConverted, 'Lead should be converted after updateLead1().');
    }
    private static testMethod void CatchException() {
        // Initialize Test Objects and Set Test Page Reference
        // Setting for the trigger that is checked in the class
        Trigger_Switch__c leadTriggerSetting = new Trigger_Switch__c(
            Name = 'LeadTrigger',
            Trigger_Function__c = true // Set the custom setting to true for the test
        );
        insert leadTriggerSetting;
        
        // Create test User
        User user = TestGenerateData.createUser(); // Assuming a method to create a user
        String OwnerId = user.Id;
        
        // Create Account, Contact, and Lead for testing
        Account account = new Account(Name = 'Test Company', Site = 'Test Site');
        insert account;
        
        Contact contact = new Contact(FirstName = 'Test', LastName = 'Lead', AccountId = account.Id);
        insert contact;	
        
        Lead lead = new Lead(FirstName = 'Test', LastName = 'Lead', Company = 'Test Company', Status = 'DupNew', OwnerId = user.Id);
        insert lead;        
        // Set up the Visualforce Page Reference and Parameters
        ApexPages.PageReference pageRef = Page.LeadConvert;  // Reference to your Visualforce page
        Test.setCurrentPageReference(pageRef);
        
        // Set parameters to simulate URL parameters in the Visualforce page
        ApexPages.currentPage().getParameters().put('ID', lead.Id);
        ApexPages.currentPage().getParameters().put('AccountID', account.Id);
        ApexPages.currentPage().getParameters().put('ContactID', Contact.ID);
        ApexPages.currentPage().getParameters().put('LeadOwnerid', lead.OwnerId);
        Apexpages.currentPage().getParameters().put('opt','1');
        
        // Create an instance of the ConvertLead controller
        ConvertLead cl = new ConvertLead();
        
        Account cl_account = cl.getAccount();
        Contact cl_contact = cl.getContact();
        String cl_dynamictext = cl.getDynamicText();
        Lead cl_lead = cl.getLead();
        String cl_convstat = cl.getConvStat();
        
        // Call the oppOPER method
        Pagereference cl_oppOper = cl.oppOPER();
        Pagereference cl_getopp2 = cl.getopp2();
        Pagereference cl_getopp3 = cl.getopp3();
        
        ConvertLead.LeadAccountContact lc = new Convertlead.LeadAccountContact();
        
        // Call updateLead methods (to test logic outside the exception block)
        //ConvertLead.updateLead(account.Id, contact.Id, lead.Id, lead.OwnerId);
        
        // Retrieve the updated Lead record to verify it was converted
        Lead updatedLead = [SELECT IsConverted FROM Lead WHERE Id = :lead.Id];
        
        // Assert that the Lead was converted successfully
       // System.assert(updatedLead.IsConverted, 'Lead should be converted after updateLead1().');
    }

    
}