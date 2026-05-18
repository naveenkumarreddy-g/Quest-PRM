/***
 * @author(s): Rick Baker, Treeh ouse Interactive.
 * Description:
 *
 * This class provides unit test of the RVSFSyncSoqlReqFields class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@isTest @TestVisible
private class RVSFSyncSoqlReqFieldsTest {
    @isTest @TestVisible
    private static void testLookupRequiredFields () {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        System.assertNotEquals(null, RVSFSyncSoqlReqFields.getRequiredFieldSetFor('Account'));
        System.assertNotEquals(null, RVSFSyncSoqlReqFields.getRequiredFieldSetFor('Contact'));
        System.assertNotEquals(null, RVSFSyncSoqlReqFields.getRequiredFieldSetFor('rvpe__RVAccount__c'));
        System.assertNotEquals(null, RVSFSyncSoqlReqFields.getRequiredFieldSetFor('rvpe__RVMember__c'));
    }

    @isTest @TestVisible
    private static void testEnforceConditionalFieldValues () {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        rvpe__RVAccount__c rvAccount = RVTestEngine.createRVAccount();
        Account sfAccount = RVTestEngine.createAccount ();
        sfAccount.Name = 'My Test Account';

        rvAccount.rvpe__PartnerLevel__c = 'Distributor';

        System.assertEquals(null, sfAccount.Industry);

        Test.startTest();

        RVSFSyncSoqlReqFields.enforceConditionalRequiredFieldValues (rvAccount, sfAccount);

        Test.stopTest();

        System.assertEquals('Shipping', sfAccount.Industry);
    }
}