/**
* Created by Quest
*/

/****************************************************************************************************
*                            M O D I F I C A T I O N   L O G                                        *
*****************************************************************************************************
*   Date        Developer   Description                                                             *
*   ----------  ----------- ------------------------------------------------------------------------*
*   2018-11-28  Quest  		Initial Creation                                                        *
*                                                                                                   *
*****************************************************************************************************
*/
/**
* @description Test class for CreateQuoteController apex class
* @author Quest
* @date 2018-10-28
*/

@isTest class CreateQuoteController_Test {
    @testSetup  static void testController() {
        Q2CTestDataHelper.testSetup();
    }
    
    public static testmethod void testQuoteController() {

        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account =Q2CTestDataHelper.a;
        Opportunity opportunity =Q2CTestDataHelper.opportunity;
        Contact c = Q2CTestDataHelper.con;
        
        OpportunityContactRole oppContactRole = new OpportunityContactRole();
        oppContactRole.OpportunityId = opportunity.Id;
        oppContactRole.ContactId = c.Id;
        insert oppContactRole;
        
        SBQQ__Quote__c quote= Q2CTestDataHelper.q;

        system.debug('testQuoteController opp id ' + opportunity.id);
        
        Test.setCurrentPageReference(new PageReference('Page.CreateQuote'));
        ApexPages.currentPage().getParameters().put('id', opportunity.id);
        ApexPages.StandardController sc = new ApexPages.StandardController(opportunity);
        CreateQuoteController extensionController = new CreateQuoteController(sc);
        extensioncontroller.generateQuote();

        System.assert(quote != null && quote.Id != null,'A quote record is created');
        System.assert(account != null && account.Id != null,'An account record is created');
        System.assert(opportunity != null && opportunity.Id != null,'An opportunity record is created');
        extensioncontroller.goBack();

        test.stopTest();

    }
    
    public static testmethod void testNoContactRole() {
        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account =Q2CTestDataHelper.a;
        Opportunity opportunity =Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote= Q2CTestDataHelper.q;
        
        Account resellerPartner = Q2CTestDataHelper.resellerPartner;

        Opportunity_Partners__c oppParterReseller = new Opportunity_Partners__c(Opportunity__c=opportunity.Id,Partners__c=resellerPartner.Id,Partner_Role__c='Reseller',Primary__c=true);
        insert new List<Opportunity_Partners__c>{oppParterReseller};

        List<Opportunity_Partners__c> opportunityPartners = Q2CUtility.getOpportunityPartners(opportunity);
        System.assert(opportunityPartners != null && opportunityPartners.size() > 0,'Opportunity partners are found.');
        System.assertEquals(opportunityPartners.size(), 1,'One partner available');

        Test.setCurrentPageReference(new PageReference('Page.CreateQuote'));
        ApexPages.currentPage().getParameters().put('id', opportunity.id);
        ApexPages.StandardController sc = new ApexPages.StandardController(opportunity);
        CreateQuoteController extensionController = new CreateQuoteController(sc);
        extensioncontroller.generateQuote();

        System.assert(quote != null && quote.Id != null,'A quote record is not created');
        boolean bFound = false;
        For (ApexPages.Message m : ApexPages.getmessages())
        {
            if (m.getDetail().contains('Contact Roles')) bFound = true;
        }
        system.assert(bFound, 'Should have errored on no contact roles.');
        
        test.stopTest();
    }    
    
     public static testmethod void testRenewal() {

        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account =Q2CTestDataHelper.a;
        Opportunity opportunity =Q2CTestDataHelper.opportunity;
        Contact c = Q2CTestDataHelper.con;
        
         opportunity.SBQQ__Renewal__c = true;
         update opportunity;
         
        OpportunityContactRole oppContactRole = new OpportunityContactRole();
        oppContactRole.OpportunityId = opportunity.Id;
        oppContactRole.ContactId = c.Id;
        insert oppContactRole;
        
        SBQQ__Quote__c quote= Q2CTestDataHelper.q;

        system.debug('testQuoteController opp id ' + opportunity.id);
        
        Test.setCurrentPageReference(new PageReference('Page.CreateQuote'));
        ApexPages.currentPage().getParameters().put('id', opportunity.id);
        ApexPages.StandardController sc = new ApexPages.StandardController(opportunity);
        CreateQuoteController extensionController = new CreateQuoteController(sc);
        extensioncontroller.generateQuote();

        System.assert(quote != null && quote.Id != null,'A quote record is created');
        System.assert(account != null && account.Id != null,'An account record is created');
        System.assert(opportunity != null && opportunity.Id != null,'An opportunity record is created');
        extensioncontroller.goBack();

        test.stopTest();



    }
    
    public static testmethod void getFormattedStartDateTest() {
        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account =Q2CTestDataHelper.a;
        Opportunity opportunity =Q2CTestDataHelper.opportunity;
        Test.setCurrentPageReference(new PageReference('Page.CreateQuote'));
        ApexPages.currentPage().getParameters().put('id', opportunity.id);
        ApexPages.StandardController sc = new ApexPages.StandardController(opportunity);
        CreateQuoteController quoteCtrl = new CreateQuoteController(sc);
        quoteCtrl.getFormattedEndDate();
        quoteCtrl.getFormattedDealTerm();
        quoteCtrl.endDate = Date.today();
        quoteCtrl.getFormattedStartDate();
        quoteCtrl.getFormattedEndDate();
        Test.stopTest();
    }
   
}