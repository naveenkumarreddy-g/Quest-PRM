@isTest
private class TestTrgOppPartner {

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
        Account aPartner = new Account(Name='Partner Account',City__c='Edmond',Phone='405-555-1212',recordtypeid = rtypepartner.id, billingcity = 'Edmond', BillingState = 'Oklahoma', BillingCountry = 'United States', BillingStreet = '123 main', billingpostalcode = '73034');
        insert aPartner;
        Account a = new Account(Name='Partner Account 2',City__c='Edmond',Phone='405-555-1212',recordtypeid = rtypepartner.id, billingcity = 'Edmond', BillingState = 'Oklahoma', BillingCountry = 'United States', BillingStreet = '123 main', billingpostalcode = '73034');
        insert a;
        a = new Account(Name='Partner Account 3',City__c='Edmond',Phone='405-555-1212',recordtypeid = rtypepartner.id, billingcity = 'Edmond', BillingState = 'Oklahoma', BillingCountry = 'United States', BillingStreet = '123 main', billingpostalcode = '73034');
        insert a;
        a = testgeneratedata.createaccount('Customer Account', 'Commercial');
        
        Contact con = new Contact(FirstName='test', LastName='test', AccountId = a.Id);
        insert con;  
        
        Opportunity opp=new Opportunity(Name='TestOpp',StageName='01 - Prospecting',CloseDate=system.today().addDays(14),AccountId=a.id, Siebel_Row_Id__c='TestOpp');
        insert opp;

        Opportunity opp2=new Opportunity(Name='TestOpp2',StageName='01 - Prospecting',CloseDate=system.today().addDays(14),AccountId=a.id, Siebel_Row_Id__c='TestOpp2');
        insert opp2;        
        
        Opportunity_Partners__c testOP1 = new Opportunity_Partners__c(); 
        testOP1.Partners__c = aPartner.id;
        testOP1.Opportunity__c = opp2.id;
        testOP1.Partner_Role__c = 'Influencer';
        testOP1.Primary__c = true;
		insert testOP1;        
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

    private static testMethod void test_secondreseller() {
        RecordType rt = [Select Id,Name from RecordType Where SobjectType='Account' and Name='Partner Account Record Type' limit 1];
        Account p = [Select id from Account where RecordTypeId = :rt.Id limit 1];
        Account p2 = [Select id from Account where RecordTypeId = :rt.Id and id != :p.id limit 1];
        Opportunity opp = [select id from Opportunity where Siebel_Row_Id__c = 'TestOpp' limit 1];
        
        test.startTest();
        
        Opportunity_Partners__c testOP1 = new Opportunity_Partners__c(); 
        testOP1.Partners__c = p.id;
        testOP1.Opportunity__c = opp.id;
        testOP1.Partner_Role__c = 'Reseller';
        testOP1.Primary__c = true;
		insert testOP1;
        
        testOP1 = new Opportunity_Partners__c(); 
        testOP1.Partners__c = p2.id;
        testOP1.Opportunity__c = opp.id;
        testOP1.Partner_Role__c = 'Reseller';
        testOP1.Primary__c = true;
        insert testOP1;
        
        test.stopTest();
        
        opp = [select id, primary_partner__c, distributor__c, opportunity_rtm__c, 
               	(select id, primary__c, partners__c, partner_role__c from opportunity_partners__r) 
              from opportunity 
              where id = :opp.id];
        
        system.debug('*** ldw opp ' + opp);
        system.debug('*** ldw partner id ' + p.id + ' ' + p2.id);
        
        system.assert(opp != null && opp.primary_partner__c == p2.id && opp.distributor__c == null && opp.opportunity_rtm__c != 'Direct',
                     	'Opportunity should have 2nd partner as primary, no disti, not direct');
        system.assert(opp.opportunity_partners__r != null && opp.opportunity_partners__r.size() == 2,
                     'Oppty should have two partners, marked as primary');
    }
    
    private static testMethod void test_resellerDisti() {
        RecordType rt = [Select Id,Name from RecordType Where SobjectType='Account' and Name='Partner Account Record Type' limit 1];
        Account p = [Select id from Account where RecordTypeId = :rt.Id limit 1];
        Account p2 = [Select id from Account where RecordTypeId = :rt.Id and id != :p.id limit 1];
        Opportunity opp = [select id from Opportunity where Siebel_Row_Id__c = 'TestOpp' limit 1];
        
        test.startTest();
        
        Opportunity_Partners__c testOP1 = new Opportunity_Partners__c(); 
        testOP1.Partners__c = p2.id;
        testOP1.Opportunity__c = opp.id;
        testOP1.Partner_Role__c = 'Distributor';
        testOP1.Primary__c = true;
        insert testOP1;
        
        testOP1 = new Opportunity_Partners__c();
        testOP1.Partners__c = p.id;
        testOP1.Opportunity__c = opp.id;
        testOP1.Partner_Role__c = 'Reseller';
        testOP1.Primary__c = false;
		insert testOP1;
        
        test.stopTest();
        
        opp = [select id, primary_partner__c, distributor__c, opportunity_rtm__c, 
               	(select id, primary__c, partners__c, partner_role__c from opportunity_partners__r) 
              from opportunity 
              where id = :opp.id];
        
        system.debug('*** ldw opp ' + opp);
        system.debug('*** ldw partner id ' + p.id + ' ' + p2.id);
        
        system.assert(opp != null && opp.primary_partner__c == p.id && opp.distributor__c == p2.id && opp.opportunity_rtm__c != 'Direct',
                     	'Opportunity should have reseller & disti, not direct');
        system.assert(opp.opportunity_partners__r != null && opp.opportunity_partners__r.size() == 2,
                     'Oppty should have two partners, marked as primary');
    }
    
    private static testMethod void test_referral() {
        RecordType rt = [Select Id,Name from RecordType Where SobjectType='Account' and Name='Partner Account Record Type' limit 1];
        Account p = [Select id from Account where RecordTypeId = :rt.Id limit 1];
        Opportunity opp = [select id from Opportunity where Siebel_Row_Id__c = 'TestOpp' limit 1];
        
        test.startTest();
        
        Opportunity_Partners__c testOP1 = new Opportunity_Partners__c(); 
        testOP1.Partners__c = p.id;
        testOP1.Opportunity__c = opp.id;
        testOP1.Partner_Role__c = 'Referral';
        testOP1.Primary__c = true;
		insert testOp1;
        
        test.stopTest();
        
        opp = [select id, primary_partner__c, distributor__c, opportunity_rtm__c, 
               	(select id, primary__c, partners__c, partner_role__c from opportunity_partners__r) 
              from opportunity 
              where id = :opp.id];
        
        system.debug('*** ldw opp ' + opp);
        system.debug('*** ldw partner id ' + p.id);
        
        system.assert(opp != null && opp.primary_partner__c == null && opp.distributor__c == null && opp.opportunity_rtm__c == 'Direct',
                     	'Opportunity should be direct direct');
        system.assert(opp.opportunity_partners__r != null && opp.opportunity_partners__r.size() == 1 && opp.opportunity_partners__r[0].primary__c == false,
                     'Oppty should have one partner, cannot be marked as primary');
    }    
    
    private static testMethod void test_Influencer() {
        RecordType rt = [Select Id,Name from RecordType Where SobjectType='Account' and Name='Partner Account Record Type' limit 1];
        Account p = [Select id from Account where RecordTypeId = :rt.Id limit 1];
        Opportunity opp = [select id from Opportunity where Siebel_Row_Id__c = 'TestOpp' limit 1];
        
        test.startTest();
        
        Opportunity_Partners__c testOP1 = new Opportunity_Partners__c(); 
        testOP1.Partners__c = p.id;
        testOP1.Opportunity__c = opp.id;
        testOP1.Partner_Role__c = 'Influencer';
        testOP1.Primary__c = true;
		insert testOp1;
        
        test.stopTest();
        
        opp = [select id, primary_partner__c, distributor__c, opportunity_rtm__c, 
               	(select id, primary__c, partners__c, partner_role__c from opportunity_partners__r) 
              from opportunity 
              where id = :opp.id];
        
        system.debug('*** ldw opp ' + opp);
        system.debug('*** ldw partner id ' + p.id);
        
        system.assert(opp != null && opp.primary_partner__c == null && opp.distributor__c == null && opp.opportunity_rtm__c == 'Direct',
                     	'Opportunity should be direct direct');
        system.assert(opp.opportunity_partners__r != null && opp.opportunity_partners__r.size() == 1 && opp.opportunity_partners__r[0].primary__c == false,
                     'Oppty should have one partner, cannot be marked as primary');
    }     
    
    private static testMethod void test_msp() {
        RecordType rt = [Select Id,Name from RecordType Where SobjectType='Account' and Name='Partner Account Record Type' limit 1];
        Account p = [Select id from Account where RecordTypeId = :rt.Id limit 1];
        Opportunity opp = [select id from Opportunity where Siebel_Row_Id__c = 'TestOpp' limit 1];
        
        test.startTest();
        
        Opportunity_Partners__c testOP1 = new Opportunity_Partners__c(); 
        testOP1.Partners__c = p.id;
        testOP1.Opportunity__c = opp.id;
        testOP1.Partner_Role__c = 'Managed Service Provider';
        testOP1.Primary__c = true;
		insert testOp1;
        
        test.stopTest();
        
        opp = [select id, primary_partner__c, distributor__c, opportunity_rtm__c, 
               	(select id, primary__c, partners__c, partner_role__c from opportunity_partners__r) 
              from opportunity 
              where id = :opp.id];
        
        system.debug('*** ldw opp ' + opp);
        system.debug('*** ldw partner id ' + p.id);
        
        system.assert(opp != null && opp.primary_partner__c == null && opp.distributor__c == null && opp.opportunity_rtm__c == 'Direct',
                     	'Opportunity should be direct direct');
        system.assert(opp.opportunity_partners__r != null && opp.opportunity_partners__r.size() == 1 && opp.opportunity_partners__r[0].primary__c == false,
                     'Oppty should have one partner, cannot be marked as primary');
    }     
    
    private static testMethod void test_deleteReseller() {
        RecordType rt = [Select Id,Name from RecordType Where SobjectType='Account' and Name='Partner Account Record Type' limit 1];
        Account p = [Select id from Account where RecordTypeId = :rt.Id limit 1];
        Account p2 = [Select id from Account where RecordTypeId = :rt.Id and id != :p.id limit 1];
        Account p3 = [Select id from Account where RecordTypeId = :rt.Id and id != :p.id and id != :p2.id limit 1];
        Opportunity opp = [select id from Opportunity where Siebel_Row_Id__c = 'TestOpp' limit 1];
        
        test.startTest();
        
        Opportunity_Partners__c testOP1 = new Opportunity_Partners__c(); 
        testOP1 = new Opportunity_Partners__c();
        testOP1.Partners__c = p.id;
        testOP1.Opportunity__c = opp.id;
        testOP1.Partner_Role__c = 'Influencer';
        testOP1.Primary__c = true;
		insert testOP1;

        Opportunity_Partners__c testOP2 = new Opportunity_Partners__c(); 
        testOP2.Partners__c = p2.id;
        testOP2.Opportunity__c = opp.id;
        testOP2.Partner_Role__c = 'Distributor';
        testOP2.Primary__c = true;
        insert testOP2;
        
        Opportunity_Partners__c testOP3 = new Opportunity_Partners__c(); 
        testOP3.Partners__c = p3.id;
        testOP3.Opportunity__c = opp.id;
        testOP3.Partner_Role__c = 'Reseller';
        testOP3.Primary__c = true;
        insert testOP3;
        
        opp = [select id, primary_partner__c, distributor__c, opportunity_rtm__c, 
               	(select id, primary__c, partners__c, partner_role__c from opportunity_partners__r) 
              from opportunity 
              where id = :opp.id];
        
        system.debug('*** ldw opp ' + opp);
        system.debug('*** ldw partner id ' + p.id + ' ' + p2.id);
        
        system.assert(opp != null && opp.primary_partner__c == p3.id && opp.distributor__c == p2.id && opp.opportunity_rtm__c != 'Direct',
                     	'Opportunity should have reseller & disti, not direct');

        Opportunity_partners__c reseller = [select id from opportunity_partners__c where opportunity__c = :opp.id and partner_role__c = 'Reseller' limit 1];
		delete reseller;
        
        test.stopTest();
        
        opp = [select id, primary_partner__c, distributor__c, opportunity_rtm__c, 
               	(select id, primary__c, partners__c, partner_role__c from opportunity_partners__r) 
              from opportunity 
              where id = :opp.id];
        
        system.debug('*** ldw opp ' + opp);
        system.debug('*** ldw partner id ' + p.id + ' ' + p2.id);
        
        system.assert(opp != null && opp.primary_partner__c == null && opp.distributor__c == p2.id && opp.opportunity_rtm__c != 'Direct',
                     	'Opportunity should have no reseller just disti, not direct');

        
    }
        
    private static testMethod void test_deleteResellerAndDisti() {
        RecordType rt = [Select Id,Name from RecordType Where SobjectType='Account' and Name='Partner Account Record Type' limit 1];
        Account p = [Select id from Account where RecordTypeId = :rt.Id limit 1];
        Account p2 = [Select id from Account where RecordTypeId = :rt.Id and id != :p.id limit 1];
        Account p3 = [Select id from Account where RecordTypeId = :rt.Id and id != :p.id and id != :p2.id limit 1];
        Opportunity opp = [select id from Opportunity where Siebel_Row_Id__c = 'TestOpp' limit 1];
        
        test.startTest();
        
        Opportunity_Partners__c testOP1 = new Opportunity_Partners__c(); 
        testOP1 = new Opportunity_Partners__c();
        testOP1.Partners__c = p.id;
        testOP1.Opportunity__c = opp.id;
        testOP1.Partner_Role__c = 'Influencer';
        testOP1.Primary__c = true;
		insert testOP1;

        Opportunity_Partners__c testOP2 = new Opportunity_Partners__c(); 
        testOP2.Partners__c = p2.id;
        testOP2.Opportunity__c = opp.id;
        testOP2.Partner_Role__c = 'Distributor';
        testOP2.Primary__c = true;
        insert testOP2;
        
        Opportunity_Partners__c testOP3 = new Opportunity_Partners__c(); 
        testOP3.Partners__c = p3.id;
        testOP3.Opportunity__c = opp.id;
        testOP3.Partner_Role__c = 'Reseller';
        testOP3.Primary__c = true;
        insert testOP3;
        
        opp = [select id, primary_partner__c, distributor__c, opportunity_rtm__c, 
               	(select id, primary__c, partners__c, partner_role__c from opportunity_partners__r) 
              from opportunity 
              where id = :opp.id];
        
        system.debug('*** ldw opp ' + opp);
        system.debug('*** ldw partner id ' + p.id + ' ' + p2.id);
        
        system.assert(opp != null && opp.primary_partner__c == p3.id && opp.distributor__c == p2.id && opp.opportunity_rtm__c != 'Direct',
                     	'Opportunity should have reseller & disti, not direct');

        Opportunity_partners__c reseller = [select id from opportunity_partners__c where opportunity__c = :opp.id and partner_role__c = 'Reseller' limit 1];
		delete reseller;

        Opportunity_partners__c disti = [select id from opportunity_partners__c where opportunity__c = :opp.id and partner_role__c = 'Distributor' limit 1];
		delete disti;
        
        test.stopTest();
        
        opp = [select id, primary_partner__c, distributor__c, opportunity_rtm__c, 
               	(select id, primary__c, partners__c, partner_role__c from opportunity_partners__r) 
              from opportunity 
              where id = :opp.id];
        
        system.debug('*** ldw opp ' + opp);
        system.debug('*** ldw partner id ' + p.id + ' ' + p2.id);
        
        system.assert(opp != null && opp.primary_partner__c == null && opp.distributor__c == null && opp.opportunity_rtm__c == 'Direct',
                     	'Opportunity should have no reseller or disti, back to direct');
        system.assert(opp.opportunity_partners__r != null && opp.opportunity_partners__r.size() == 1 && 
                      opp.opportunity_partners__r[0].primary__c == false && opp.opportunity_partners__r[0].Partner_Role__c == 'Influencer',
                     'Oppty should have one partner, cannot be marked as primary');
        
    }    
    
    private static testMethod void test_deleteReseller2() {
        RecordType rt = [Select Id,Name from RecordType Where SobjectType='Account' and Name='Partner Account Record Type' limit 1];
        Account p = [Select id from Account where RecordTypeId = :rt.Id limit 1];
        Account p2 = [Select id from Account where RecordTypeId = :rt.Id and id != :p.id limit 1];
        Account p3 = [Select id from Account where RecordTypeId = :rt.Id and id != :p.id and id != :p2.id limit 1];
        Opportunity opp = [select id from Opportunity where Siebel_Row_Id__c = 'TestOpp' limit 1];
        
        test.startTest();
        
        Opportunity_Partners__c testOP1 = new Opportunity_Partners__c(); 
        testOP1 = new Opportunity_Partners__c();
        testOP1.Partners__c = p.id;
        testOP1.Opportunity__c = opp.id;
        testOP1.Partner_Role__c = 'Reseller';
        testOP1.Primary__c = true;
		insert testOP1;

        Opportunity_Partners__c testOP2 = new Opportunity_Partners__c(); 
        testOP2.Partners__c = p2.id;
        testOP2.Opportunity__c = opp.id;
        testOP2.Partner_Role__c = 'Distributor';
        testOP2.Primary__c = true;
        insert testOP2;
        
        Opportunity_Partners__c testOP3 = new Opportunity_Partners__c(); 
        testOP3.Partners__c = p3.id;
        testOP3.Opportunity__c = opp.id;
        testOP3.Partner_Role__c = 'Reseller';
        testOP3.Primary__c = true;
        insert testOP3;
        
        opp = [select id, primary_partner__c, distributor__c, opportunity_rtm__c, 
               	(select id, primary__c, partners__c, partner_role__c from opportunity_partners__r) 
              from opportunity 
              where id = :opp.id];
        
        system.debug('*** ldw opp ' + opp);
        system.debug('*** ldw partner id ' + p.id + ' ' + p2.id);
        
        system.assert(opp != null && opp.primary_partner__c == p3.id && opp.distributor__c == p2.id && opp.opportunity_rtm__c != 'Direct',
                     	'Opportunity should have reseller & disti, not direct');

        Opportunity_partners__c reseller = [select id from opportunity_partners__c where opportunity__c = :opp.id and partners__c = :p3.id limit 1];
		delete reseller;
        
        test.stopTest();
        
        opp = [select id, primary_partner__c, distributor__c, opportunity_rtm__c, 
               	(select id, primary__c, partners__c, partner_role__c from opportunity_partners__r) 
              from opportunity 
              where id = :opp.id];
        
        system.debug('*** ldw opp ' + opp);
        system.debug('*** ldw opp partners ' + opp.opportunity_partners__r);
        system.debug('*** ldw partner id ' + p.id + ' ' + p2.id + ' ' + p3.id);
        
        system.assert(opp != null && opp.primary_partner__c == p.id && opp.distributor__c == p2.id && opp.opportunity_rtm__c != 'Direct',
                     	'Opportunity should have p1 reseller & disti, not direct');

        
    }    
    
    private static testMethod void test_deletedisti() {
        RecordType rt = [Select Id,Name from RecordType Where SobjectType='Account' and Name='Partner Account Record Type' limit 1];
        Account p = [Select id from Account where RecordTypeId = :rt.Id limit 1];
        Account p2 = [Select id from Account where RecordTypeId = :rt.Id and id != :p.id limit 1];
        Account p3 = [Select id from Account where RecordTypeId = :rt.Id and id != :p.id and id != :p2.id limit 1];
        Opportunity opp = [select id from Opportunity where Siebel_Row_Id__c = 'TestOpp' limit 1];
        
        test.startTest();
        
        Opportunity_Partners__c testOP1 = new Opportunity_Partners__c(); 
        testOP1 = new Opportunity_Partners__c();
        testOP1.Partners__c = p.id;
        testOP1.Opportunity__c = opp.id;
        testOP1.Partner_Role__c = 'Distributor';
        testOP1.Primary__c = true;
		insert testOP1;

        Opportunity_Partners__c testOP2 = new Opportunity_Partners__c(); 
        testOP2.Partners__c = p2.id;
        testOP2.Opportunity__c = opp.id;
        testOP2.Partner_Role__c = 'Reseller';
        testOP2.Primary__c = true;
        insert testOP2;
        
        Opportunity_Partners__c testOP3 = new Opportunity_Partners__c(); 
        testOP3.Partners__c = p3.id;
        testOP3.Opportunity__c = opp.id;
        testOP3.Partner_Role__c = 'Reseller';
        testOP3.Primary__c = true;
        insert testOP3;
        
        opp = [select id, primary_partner__c, distributor__c, opportunity_rtm__c, 
               	(select id, primary__c, partners__c, partner_role__c from opportunity_partners__r) 
              from opportunity 
              where id = :opp.id];
        
        system.debug('*** ldw opp ' + opp);
        system.debug('*** ldw partner id ' + p.id + ' ' + p2.id);
        
        system.assert(opp != null && opp.primary_partner__c == p3.id && opp.distributor__c == p.id && opp.opportunity_rtm__c != 'Direct',
                     	'Opportunity should have reseller & disti, not direct');

        Opportunity_partners__c disti = [select id from opportunity_partners__c where opportunity__c = :opp.id and partners__c = :p.id limit 1];
		delete disti;
        
        test.stopTest();
        
        opp = [select id, primary_partner__c, distributor__c, opportunity_rtm__c, 
               	(select id, primary__c, partners__c, partner_role__c from opportunity_partners__r) 
              from opportunity 
              where id = :opp.id];
        
        system.debug('*** ldw opp ' + opp);
        system.debug('*** ldw opp partners ' + opp.opportunity_partners__r);
        system.debug('*** ldw partner id ' + p.id + ' ' + p2.id + ' ' + p3.id);
        
        system.assert(opp != null && opp.primary_partner__c == p3.id && opp.distributor__c == null && opp.opportunity_rtm__c != 'Direct',
                     	'Opportunity should have p1 reseller & no disti, not direct');

        
    }        
    
    private static testMethod void test_deletedisti2() {
        RecordType rt = [Select Id,Name from RecordType Where SobjectType='Account' and Name='Partner Account Record Type' limit 1];
        Account p = [Select id from Account where RecordTypeId = :rt.Id limit 1];
        Account p2 = [Select id from Account where RecordTypeId = :rt.Id and id != :p.id limit 1];
        Account p3 = [Select id from Account where RecordTypeId = :rt.Id and id != :p.id and id != :p2.id limit 1];
        Opportunity opp = [select id from Opportunity where Siebel_Row_Id__c = 'TestOpp' limit 1];
        
        test.startTest();
        
        Opportunity_Partners__c testOP1 = new Opportunity_Partners__c(); 
        testOP1 = new Opportunity_Partners__c();
        testOP1.Partners__c = p.id;
        testOP1.Opportunity__c = opp.id;
        testOP1.Partner_Role__c = 'Distributor';
        testOP1.Primary__c = true;
		insert testOP1;

        Opportunity_Partners__c testOP2 = new Opportunity_Partners__c(); 
        testOP2.Partners__c = p2.id;
        testOP2.Opportunity__c = opp.id;
        testOP2.Partner_Role__c = 'Distributor';
        testOP2.Primary__c = true;
        insert testOP2;
        
        Opportunity_Partners__c testOP3 = new Opportunity_Partners__c(); 
        testOP3.Partners__c = p3.id;
        testOP3.Opportunity__c = opp.id;
        testOP3.Partner_Role__c = 'Reseller';
        testOP3.Primary__c = true;
        insert testOP3;
        
        opp = [select id, primary_partner__c, distributor__c, opportunity_rtm__c, 
               	(select id, primary__c, partners__c, partner_role__c from opportunity_partners__r) 
              from opportunity 
              where id = :opp.id];
        
        system.debug('*** ldw opp ' + opp);
        system.debug('*** ldw partner id ' + p.id + ' ' + p2.id);
        
        system.assert(opp != null && opp.primary_partner__c == p3.id && opp.distributor__c == p2.id && opp.opportunity_rtm__c != 'Direct',
                     	'Opportunity should have reseller & disti, not direct');

        Opportunity_partners__c disti = [select id from opportunity_partners__c where opportunity__c = :opp.id and partners__c = :p2.id limit 1];
		delete disti;
        
        test.stopTest();
        
        opp = [select id, primary_partner__c, distributor__c, opportunity_rtm__c, 
               	(select id, primary__c, partners__c, partner_role__c from opportunity_partners__r) 
              from opportunity 
              where id = :opp.id];
        
        system.debug('*** ldw opp ' + opp);
        system.debug('*** ldw opp partners ' + opp.opportunity_partners__r);
        system.debug('*** ldw partner id ' + p.id + ' ' + p2.id + ' ' + p3.id);
        
        system.assert(opp != null && opp.primary_partner__c == p3.id && opp.distributor__c == p.id && opp.opportunity_rtm__c != 'Direct',
                     	'Opportunity should have p1 reseller & new disti, not direct');
    }            
    
    /*
    private static testMethod void test_updateInfluencerToReseller() {
        RecordType rt = [Select Id,Name from RecordType Where SobjectType='Account' and Name='Partner Account Record Type' limit 1];
        Account p = [Select id from Account where RecordTypeId = :rt.Id limit 1];
        Opportunity opp = [select id from Opportunity where name = 'TestOpp2' limit 1];
        
        test.startTest();
        
        opp = [select id, primary_partner__c, distributor__c, opportunity_rtm__c, 
               (select id, primary__c, partners__c, partner_role__c from opportunity_partners__r) 
               from opportunity 
               where id = :opp.id];
        
        system.debug('*** ldw opp ' + opp);
        system.debug('*** ldw partner id ' + p.id);
        
        system.assert(opp != null && opp.primary_partner__c == null && opp.distributor__c == null && opp.opportunity_rtm__c == 'Direct',
                      'Opportunity should have no partner, no disti, is direct');
        system.assert(opp.opportunity_partners__r != null && opp.opportunity_partners__r.size() == 1 && opp.opportunity_partners__r[0].primary__c == false,
                      'Oppty should have one partner, not marked as primary');
        
        //Change influencer to reseller
        Opportunity_Partners__c testOP1 = opp.opportunity_partners__r[0];
        testOP1.partner_role__c = 'Reseller';
        update testOP1;
        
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
	*/
    
}