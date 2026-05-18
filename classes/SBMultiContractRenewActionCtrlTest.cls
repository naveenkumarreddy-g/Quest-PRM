/**
* @author     Rajesh Mudunuri
* @date       June-23-2020
* @decription Test Class for SBMultiContractRenewActionCtrl
* */
@isTest
private with sharing class SBMultiContractRenewActionCtrlTest {

    @testSetup
    private static void testController() {
        Q2CTestDataHelper.testSetup();
    }

    @isTest
    private static void getTreeGridDataTest(){
        Test.startTest();
        SBMultiContractRenewActionCtrl.getMultiContractRenewalAccess();
        Test.stopTest();
    }

    @isTest
    private static void unCheckExistingPrimaryQuotes() {
        Test.startTest();
        Opportunity opp = [Select id From Opportunity limit 1];
        SBMultiContractRenewActionCtrl.getAccessWrapper(opp.Id);
        Test.stopTest();
    }
}