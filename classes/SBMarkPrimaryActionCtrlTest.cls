/**
 * Created by hmudunuri on 8/11/20.
 */
@isTest
Private class SBMarkPrimaryActionCtrlTest {
    @testSetup
    private static void testController() {
        Q2CTestDataHelper.testSetup();
    }

    @isTest
    private static void markQuoteAsPrimaryTest() {
        SBQQ__Quote__c quote= Q2CTestDataHelper.getTestQuotes()[0];
        Test.startTest();
        SBMarkPrimaryActionCtrl.markQuoteAsPrimary(quote.Id);
        Test.stopTest();
    }
    
    @isTest
    private static void unCheckExistingPrimaryQuotes() {
        SBQQ__Quote__c quote= Q2CTestDataHelper.getTestQuotes()[0];
        Account testAcc = Q2CTestDataHelper.getTestAccount();
        Test.startTest();
        Opportunity opp = [Select id From Opportunity limit 1];
        SBMarkPrimaryActionCtrl.updateOpportunityFromQuote(quote.Id);
        SBMarkPrimaryActionCtrl.deleteOLI(opp.Id);
        SBMarkPrimaryActionCtrl.unCheckExistingPrimaryQuotes(quote.Id);
        
        
        Test.stopTest();
    }
    @isTest
    private static void unCheckExistingPrimaryQuotesv1() {
        SBQQ__Quote__c quote=  [select id,OwnerId,
                RecordTypeId,
                RecordType.Name,
                Name,
                SBQQ__Opportunity2__c,
                SBQQ__Type__c,
                SBQQ__Status__c,
                ApprovalStatus__c,
                CurrencyIsoCode,
                PSO_Waived__c,
                PSO_Email__c,
                Bill_To_Account__c,
                Ship_To_Account__c,
              sbqq__account__c,
                Business_Unit__c,SBQQ__Partner__c,SBQQ__Distributor__c,
              Approved__c, bypass_approval__c, bypass_approval_user__c, bypass_approval_date__c
                from SBQQ__Quote__c];
        Account testAcc = Q2CTestDataHelper.getTestAccount();
        Test.startTest();
        Opportunity opp = [Select id From Opportunity limit 1];
        quote.SBQQ__Partner__c = testAcc.Id;
        update quote;
        SBMarkPrimaryActionCtrl.updateOpportunityFromQuote(quote.Id);
       
        quote.SBQQ__Distributor__c = testAcc.Id;
        update quote;
        SBMarkPrimaryActionCtrl.updateOpportunityFromQuote(quote.Id);
        
        Quote_Partner__c child = new Quote_Partner__c();
          child.Quote__c = quote.Id;
        child.Partner__c = testAcc.Id;
        //insert child;
        SBMarkPrimaryActionCtrl.getOpportunityPartnersFromQuotePartner(child, opp.Id);
             
        Test.stopTest();
    }
    
    
}