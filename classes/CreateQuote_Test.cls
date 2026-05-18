@isTest (seealldata=false)
public class CreateQuote_Test {
    
    @testSetup  static void testController() {
        Q2CTestDataHelper.testSetup();
    }
    
    @isTest static void testQuoteController() {

        Q2CTestDataHelper.loadData();

        Account account =Q2CTestDataHelper.a;
        Opportunity opportunity =Q2CTestDataHelper.opportunity;
        Contact c = Q2CTestDataHelper.con;
        
        test.startTest();

        OpportunityContactRole oppContactRole = new OpportunityContactRole();
        oppContactRole.OpportunityId = opportunity.Id;
        oppContactRole.ContactId = c.Id;
        insert oppContactRole;
        
        createQuote.newQuote(opportunity.id);

        System.assert(createQuote.quoteId != null,'A quote record is created');
        System.assert(account != null && account.Id != null,'An account record is created');
        System.assert(opportunity != null && opportunity.Id != null,'An opportunity record is created');

        test.stopTest();
    }
    
    @isTest static void testQuoteControllerWithPartners() {
        Q2CTestDataHelper.loadData();

        Account account =Q2CTestDataHelper.a;
        Opportunity opportunity =Q2CTestDataHelper.opportunity;
        
        Contact c = Q2CTestDataHelper.con;        
        OpportunityContactRole oppContactRole = new OpportunityContactRole();
        oppContactRole.OpportunityId = opportunity.Id;
        oppContactRole.ContactId = c.Id;
        insert oppContactRole;
        
        Account resellerPartner = Q2CTestDataHelper.resellerPartner;

        Opportunity_Partners__c oppParterReseller = new Opportunity_Partners__c(Opportunity__c=opportunity.Id,Partners__c=resellerPartner.Id,Partner_Role__c='Reseller',Primary__c=true);
        insert new List<Opportunity_Partners__c>{oppParterReseller};

        List<Opportunity_Partners__c> opportunityPartners = Q2CUtility.getOpportunityPartners(opportunity);
        System.assert(opportunityPartners != null && opportunityPartners.size() > 0,'Opportunity partners are found.');
        System.assertEquals(opportunityPartners.size(), 1,'One partner available');

        test.startTest();

        createQuote.newQuote(opportunity.id);

        System.assert(createQuote.quoteId != null,'A quote record is created');
        System.assert(account != null && account.Id != null,'An account record is created');
        System.assert(opportunity != null && opportunity.Id != null,'An opportunity record is created');

        test.stopTest();
    }
    
    @isTest static void testNoContactRole() {
        Q2CTestDataHelper.loadData();

        Account account =Q2CTestDataHelper.a;
        Opportunity opportunity =Q2CTestDataHelper.opportunity;
        
        Account resellerPartner = Q2CTestDataHelper.resellerPartner;

        Opportunity_Partners__c oppParterReseller = new Opportunity_Partners__c(Opportunity__c=opportunity.Id,Partners__c=resellerPartner.Id,Partner_Role__c='Reseller',Primary__c=true);
        insert new List<Opportunity_Partners__c>{oppParterReseller};

        List<Opportunity_Partners__c> opportunityPartners = Q2CUtility.getOpportunityPartners(opportunity);
        System.assert(opportunityPartners != null && opportunityPartners.size() > 0,'Opportunity partners are found.');
        System.assertEquals(opportunityPartners.size(), 1,'One partner available');

        test.startTest();

        createQuote.newQuote(opportunity.id);

        system.debug('*** ldw testNoContactRole quote id ' + createQuote.quoteId);
        
        System.assert(createQuote.quoteId == null,'A quote record is not created');
        system.assert(createQuote.errorMsg != null && createQuote.errorMsg.contains('Contact Roles'), 'Should have errored on no contact roles.');
        
        test.stopTest();
    }    
    
    @isTest static void testTier3() {
        Q2CTestDataHelper.loadData();

        Account account =Q2CTestDataHelper.a;
        Opportunity opportunity =Q2CTestDataHelper.opportunity;
        
        Contact c = Q2CTestDataHelper.con;        
        OpportunityContactRole oppContactRole = new OpportunityContactRole();
        oppContactRole.OpportunityId = opportunity.Id;
        oppContactRole.ContactId = c.Id;
        insert oppContactRole;
        
        Account resellerPartner = Q2CTestDataHelper.resellerPartner;

        Opportunity_Partners__c oppParterReseller = new Opportunity_Partners__c(Opportunity__c=opportunity.Id,Partners__c=resellerPartner.Id,Partner_Role__c='Reseller',Primary__c=true);
        Opportunity_Partners__c oppParterDisti = new Opportunity_Partners__c(Opportunity__c=opportunity.Id,Partners__c=resellerPartner.Id,Partner_Role__c='Distributor',Primary__c=true);
        List<Opportunity_Partners__c> toins = new List<Opportunity_Partners__c>() ;
        toIns.add(oppParterReseller);
        toIns.add(oppParterDisti);
        insert toIns;

        List<Opportunity_Partners__c> opportunityPartners = Q2CUtility.getOpportunityPartners(opportunity);
        System.assert(opportunityPartners != null && opportunityPartners.size() > 0,'Opportunity partners are found.');
        System.assertEquals(opportunityPartners.size(), 2,'Two partner available');

        test.startTest();

        createQuote.newQuote(opportunity.id);

        System.assert(createQuote.quoteId != null,'A quote record is created');
        System.assert(account != null && account.Id != null,'An account record is created');
        System.assert(opportunity != null && opportunity.Id != null,'An opportunity record is created');

        test.stopTest();
    }
    

    @isTest static void testEDI() {

        Q2CTestDataHelper.loadData();

        Account account =Q2CTestDataHelper.a;
        Opportunity opportunity =Q2CTestDataHelper.opportunity;
        Contact c = Q2CTestDataHelper.con;
        
        test.startTest();

        OpportunityContactRole oppContactRole = new OpportunityContactRole();
        oppContactRole.OpportunityId = opportunity.Id;
        oppContactRole.ContactId = c.Id;
        insert oppContactRole;
        
        createQuote.poNumber = '12345test';
        createQuote.EDIquote = true;
        createQuote.newQuote(opportunity.id);
        test.stopTest();
    }    

}