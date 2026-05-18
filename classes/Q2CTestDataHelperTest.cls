@isTest(seeAllData=false)
public class Q2CTestDataHelperTest {

    @testSetup static void testDataSetup() {
        Q2CTestDataHelper.testSetup();
    }
    @isTest static void testController() {
        Test.startTest();
        Q2CTestDataHelper.loadData();
        SBQQ__Quote__c quote= Q2CTestDataHelper.q;
        Account account =Q2CTestDataHelper.a;
        Opportunity opportunity =Q2CTestDataHelper.opportunity;
        System.debug('\n opportunity=='+opportunity);

        User u = Q2CTestDataHelper.createTestUser('fName', 'lName', 'System Administrator', null);
        
        System.assert(quote != null && quote.Id != null,'A quote record is created');
        System.assert(account != null && account.Id != null,'An account record is created');
        System.assert(opportunity != null && opportunity.Id != null,'An opportunity record is created');

        Test.stopTest();

    }

}