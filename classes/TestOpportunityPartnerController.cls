@isTest(seealldata=false)
private class TestOpportunityPartnerController {
    
    @testSetup static void setup() {
        
        Trigger_Switch__c  bUtil1 = new Trigger_Switch__c (Name='OpportunityHandler ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil2 = new Trigger_Switch__c (Name='TaskBeforeSwitch ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil3 = new Trigger_Switch__c (Name='TaskAfterSwitch ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil4 = new Trigger_Switch__c (Name='Activity_Territory_Assignment ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil5 = new Trigger_Switch__c(Name='Product Sales Credit',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil6 = new Trigger_Switch__c(Name='LeadTrigger',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil7 = new Trigger_Switch__c (Name='OpptyPartner',Trigger_Function__c  = true);
        Trigger_Switch__c  bUtil8 = new Trigger_Switch__c (Name='Contact_Role_Validation',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil9 = new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil10 = new Trigger_Switch__c (Name='ComplianceTrigger', Trigger_Function__c = false);
        
        insert new List<Trigger_Switch__c>{bUtil1,bUtil2,bUtil3,bUtil4,bUtil5,bUtil6, bUtil7, bUtil8,bUtil9, bUtil10};
            
		Country__c c1 = new Country__c(Name='United States',Active__c=true);
        insert c1;
        
        State__c s1 = new state__c(Name = 'Oklahoma', country__c = c1.id);
        insert s1;
        
        RecordType rTypePartner = [Select id, Name from RecordType Where Name='Partner Account Record Type'];
        Account a = new Account(Name='Partner Account',City__c='Edmond',Phone='405-555-1212',recordtypeid = rtypepartner.id, billingcity = 'Edmond', BillingState = 'Oklahoma', BillingCountry = 'United States', BillingStreet = '123 main', billingpostalcode = '73034');
        insert a;
        a = new Account(Name='Partner Account 2',City__c='Edmond',Phone='405-555-1212',recordtypeid = rtypepartner.id, billingcity = 'Edmond', BillingState = 'Oklahoma', BillingCountry = 'United States', BillingStreet = '123 main', billingpostalcode = '73034');
        insert a;
        a = testgeneratedata.createaccount('Customer Account', 'Commercial');
        
        Contact con = new Contact(FirstName='test', LastName='test', AccountId = a.Id);
        insert con;  
        
        Opportunity opp=new Opportunity(Name='TestOpp',StageName='01 - Prospecting', ForecastCategoryName='Pipeline',AccountId=a.id, Siebel_Row_Id__c = 'TestOpp', CloseDate = system.today().addDays(14));
        insert opp;
        
    }
    
    private static testMethod void test_reseller() {
        RecordType rt = [Select Id,Name from RecordType Where SobjectType='Account' and Name='Partner Account Record Type' limit 1];
        Account p = [Select id from Account where RecordTypeId = :rt.Id limit 1];
        Opportunity opp = [select id from Opportunity where Siebel_Row_Id__c = 'TestOpp' limit 1];
        
        test.startTest();
        
        Opportunity_Partners__c testOP1 = new Opportunity_Partners__c(); 
        testOP1.Partners__c = p.id;
        testOP1.Opportunity__c = opp.id;
        testOP1.Partner_Role__c = 'Reseller';
        testOP1.Primary__c = false;
        
        ApexPages.Standardcontroller stdController1 = new ApexPages.Standardcontroller(testOP1);       
        OpportunityPartnerController opc1 = new OpportunityPartnerController(stdController1);        
        opc1.save();
        opc1.cancel();
        
        test.stopTest();
        
        opp = [select id, primary_partner__c, distributor__c, opportunity_rtm__c, 
               	(select id, primary__c, partners__c, partner_role__c from opportunity_partners__r) 
              from opportunity 
              where id = :opp.id];
        
        system.debug('*** ldw opp ' + opp);
        system.debug('*** ldw partner id ' + p.id);
        
        system.assert(opp != null && opp.primary_partner__c == p.id && opp.distributor__c == null && opp.opportunity_rtm__c != 'Direct',
                     	'Opportunity should have primary partner, no disti, not direct');
        system.assert(opp.opportunity_partners__r != null && opp.opportunity_partners__r.size() == 1 && opp.opportunity_partners__r[0].primary__c == true,
                     'Oppty should have one partner, marked as primary');
    }

    private static testMethod void test_errors() {
        RecordType rt = [Select Id,Name from RecordType Where SobjectType='Account' and Name='Partner Account Record Type' limit 1];
        Account p = [Select id from Account where RecordTypeId = :rt.Id limit 1];
        Opportunity opp = [select id from Opportunity where Siebel_Row_Id__c = 'TestOpp' limit 1];
        
        test.startTest();
        
        Opportunity_Partners__c testOP1 = new Opportunity_Partners__c(); 
        testOP1.Partners__c = null;
        testOP1.Opportunity__c = opp.id;
        testOP1.Partner_Role__c = 'Reseller';
        testOP1.Primary__c = false;
        
        ApexPages.Standardcontroller stdController1 = new ApexPages.Standardcontroller(testOP1);       
        OpportunityPartnerController opc1 = new OpportunityPartnerController(stdController1);        
        opc1.save();

        //Check for errors        
        List<Apexpages.Message> msgs = ApexPages.getMessages();
        system.debug('*** ldw page messages = ' + msgs);
        system.assert(msgs.size() > 0, 'Should have error message');
        
        testOP1 = new Opportunity_Partners__c(); 
        testOP1.Partners__c = p.id;
        testOP1.Opportunity__c = opp.id;
        testOP1.Partner_Role__c = null;
        testOP1.Primary__c = false;
        
        stdController1 = new ApexPages.Standardcontroller(testOP1);       
        opc1 = new OpportunityPartnerController(stdController1);        
        opc1.save();

        //Check for errors        
        msgs = ApexPages.getMessages();
        system.debug('*** ldw page messages = ' + msgs);
        system.assert(msgs.size() > 0, 'Should have error message');
        
        test.stopTest();
        
    }
    
    private static testMethod void test_duplicatepartner() {
        RecordType rt = [Select Id,Name from RecordType Where SobjectType='Account' and Name='Partner Account Record Type' limit 1];
        Account p = [Select id from Account where RecordTypeId = :rt.Id limit 1];
        Opportunity opp = [select id from Opportunity where Siebel_Row_Id__c = 'TestOpp' limit 1];
        
        test.startTest();
        
        Opportunity_Partners__c testOP1 = new Opportunity_Partners__c(); 
        testOP1.Partners__c = p.id;
        testOP1.Opportunity__c = opp.id;
        testOP1.Partner_Role__c = 'Reseller';
        testOP1.Primary__c = false;
        
        ApexPages.Standardcontroller stdController1 = new ApexPages.Standardcontroller(testOP1);       
        OpportunityPartnerController opc1 = new OpportunityPartnerController(stdController1);        
        opc1.save();

        testOP1 = new Opportunity_Partners__c(); 
        testOP1.Partners__c = p.id;
        testOP1.Opportunity__c = opp.id;
        testOP1.Partner_Role__c = 'Reseller';
        testOP1.Primary__c = false;
        
        stdController1 = new ApexPages.Standardcontroller(testOP1);       
        opc1 = new OpportunityPartnerController(stdController1);        
        opc1.save();

        //Check for errors        
        List<Apexpages.Message> msgs = ApexPages.getMessages();
        system.debug('*** ldw page messages = ' + msgs);
        system.assert(msgs.size() > 0, 'Should have error message');
        
        test.stopTest();
        
    }    
    
    private static testmethod void testpartnerRole()
    {
        OpportunityPartnerController.partnerCanBePrimary('Distributor');
        OpportunityPartnerController.partnerCanBePrimary('Something Fake');
        OpportunityPartnerController.nonPrimaryNonDistiRoles();
    }
}