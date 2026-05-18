@isTest
public class SalesRepConfigController_Clone_Test
{
   
    @testSetup
    public static void creatingUsers()
    {
        Profile testProfile = [SELECT Id FROM Profile WHERE Name='Standard User'];
        List<User> testUsers = new List<User>();
        testUsers.add(new User(Alias = 'standt', Email='standarduser@testorg.com',EmailEncodingKey='UTF-8', LastName='Testing',LanguageLocaleKey='en_US', 
                               LocaleSidKey='en_US', ProfileId = testProfile.Id,TimeZoneSidKey='America/Los_Angeles',UserName='standarduser@testSalesClone.com'));
        testUsers.add(new User(Alias = 'Test2', Email='standarduser2@testorg.com',EmailEncodingKey='UTF-8', LastName='Testing2',LanguageLocaleKey='en_US', 
                               LocaleSidKey='en_US', ProfileId = testProfile.Id,TimeZoneSidKey='America/Los_Angeles',UserName='standarduser2@testSalesClone.com'));                    
        
        testUsers.add(new User(Alias = 'Test3', Email='standarduser2@testorg.com',EmailEncodingKey='UTF-8', LastName='Testing3',LanguageLocaleKey='en_US', 
                               LocaleSidKey='en_US', ProfileId = testProfile.Id,TimeZoneSidKey='America/Los_Angeles',UserName='standarduser3@testSalesClone.com'));
        insert testUsers;
        
        system.runas(testusers[0])
        {
            List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{  
                new Trigger_Switch__c (Name = 'Asset', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'OpportunityHandlerLineItem', Trigger_Function__c=false),
                new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Product Sales Credit', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'LeadTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'OpptyPartner', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Contact_Role_Validation', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'QuoteLineTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'CPQQuoteTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'TransferSRCResponseNamedAccountTrigger', Trigger_Function__c = false),
               new Trigger_Switch__c (Name = 'UserMappingLocationTrigger', Trigger_Function__c = false)
            };
            insert triggerSwitch;
        }        
    }
    
    public static testMethod void testingMethods()
    {
        //LDW 7/11/17 the test class without any changes failed on the user mapping location trigger line 2, referencing a null object.  
        //              The trigger itself is checking "UserMappingLocationTrigger" with no underscore, so I changed it here.
        Trigger_Switch__c settings = Trigger_Switch__c.getInstance('UserMappingLocationTrigger');   //UserMappingLocation_Trigger');
        
        if(settings == null) {
            settings = new Trigger_Switch__c();
            settings.Name = 'UserMappingLocationTrigger';   // 'UserMappingLocation_Trigger';
            settings.Trigger_Function__c = false;
            insert settings;
        }
        else if (!settings.Trigger_Function__c)
        {
            settings.Trigger_Function__c = false;
            update settings;
        }
        
        
        
        
        Trigger_Switch__c settings1 = Trigger_Switch__c.getInstance('TransferSRCResponseTrigger'); 
        
        if(settings1 == null) {
            settings1 = new Trigger_Switch__c();
            settings1.Name = 'TransferSRCResponseTrigger';   // 'TransferSRCResponseTrigger';
            settings1.Trigger_Function__c = false;
            insert settings1;
        }
        else if (!settings1.Trigger_Function__c)
        {
            settings1.Trigger_Function__c = false;
            update settings1;
        }
        
        User testUser = [Select id from User where UserName='standarduser@testSalesClone.com' limit 1]; 
        User testUser2 = [Select id from User where UserName='standarduser2@testSalesClone.com' limit 1];
        User testUser3 = [Select id from User where UserName='standarduser3@testSalesClone.com' limit 1];
        
        PageReference testSalesClonePage = Page.SalesRep_Clone;
        Test.setCurrentPage(testSalesClonePage);
        
        //The salesRep which is being cloned.
        Sales_Rep_Configuration__c testSalesRep = new Sales_Rep_Configuration__c(Sales_Rep_Name__c = testUser.id, Assignment_Object__c = 'Response;Renewal Oppty/Quote;');
        //system.debug('val--'+CustomSettings.TriggerSwitch('TransferSRCResponseTrigger').Trigger_Function__c);
       // CustomSettings.TriggerSwitch('TransferSRCResponseTrigger').Trigger_Function__c=false;
        insert testSalesRep;
        //Country record   
        Country__c testCountry = new Country__c(Name='United States',Country_Code__c='US',CurrencyIsoCode='USD');
        insert testCountry;                
        
        //Creating Product Group          
        Product_Group__c testProductGroup = new Product_Group__c(Name='Test Product Group');
        insert testProductGroup;
        //Creating Product mapping for SalesRep    
        User_Mapping_Product__c testUserProduct= new User_Mapping_Product__c(Product_Group__c = testProductGroup.id,User__c=testUser.id,Sales_Rep_Configuration__c=testSalesRep.id);                
        insert testUserProduct;
        
        ApexPages.Standardcontroller sc = new ApexPages.Standardcontroller(testSalesRep);
        ApexPages.currentPage().getParameters().put('Id',testSalesRep.id);
        
        SalesRepConfigController_Clone testController = new SalesRepConfigController_Clone(sc);
        
        testController.customCancel();
        //If the same user is cloned
        testController.submit();
        
        //If the user who dont have salesRep 
        testController.salesRepConfig.Sales_Rep_Name__c  = testUser2.id;
        testController.submit();
        
        
        //For the User who have already SalesRep     
        Sales_Rep_Configuration__c testSalesRep1 = new Sales_Rep_Configuration__c(Sales_Rep_Name__c = testUser3.id, Assignment_Object__c = 'Response;Renewal Oppty/Quote;');
        insert testSalesRep1;
        
        testController.salesRepConfig1 .Sales_Rep_Name__c  = testUser3.id;
        testController.submit();
        
        
    }
}