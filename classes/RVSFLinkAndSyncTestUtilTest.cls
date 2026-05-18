/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This subclass provides unit test of the RVSFLinkAndSyncTestUtil class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVSFLinkAndSyncTestUtilTest {

    @isTest @TestVisible
    private static void testGetIdSetByFieldName() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        List<Contact> sfContacts = RVTestEngine.createContacts();
        RVTestEngine.insertContacts(sfContacts);

        sfContacts = [SELECT Name FROM Contact];
        System.assertEquals(3, sfContacts.size());

        // Create some RV Accounts
        List<rvpe__RVMember__c> rvMembers = RVTestEngine.createRVMembers();
        rvMembers[0].rvpe__SFContact__c = sfContacts[0].Id;
        rvMembers[1].rvpe__SFContact__c = sfContacts[1].Id;
        rvMembers[2].rvpe__SFContact__c = sfContacts[2].Id;
        RVTestEngine.insertRVMembers(rvMembers);

        rvMembers = [SELECT Name, rvpe__SFContact__c FROM rvpe__RVMember__c];
        System.assertEquals(3, rvMembers.size());

        // This method returns a set of Id values extracted from the 'RV_Account__c' field
        Set<Id> setOfIds = RVUtil.getIdSetByFieldName(rvMembers, 'rvpe__SFContact__c');
        System.assertEquals(3, setOfIds.size());

        Test.startTest();

        // The RV Contact
        System.assertEquals(true, setOfIds.contains(rvMembers[0].rvpe__SFContact__c));
        System.assertEquals(true, setOfIds.contains(rvMembers[1].rvpe__SFContact__c));
        System.assertEquals(true, setOfIds.contains(rvMembers[2].rvpe__SFContact__c));

        Test.stopTest();
    }

    @isTest @TestVisible
    private static void testInitializeCustomSettings () {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        //System.assertNotEquals(null, );
        System.assertNotEquals(null, RVSFLinkAndSyncCustomSettingUtil.getCustomClassNameForRVSFLink());
        System.assertNotEquals(null, RVSFLinkAndSyncCustomSettingUtil.getCustomClassNameForRVSFSync());
    }

    @IsTest @TestVisible
    private static void testDisableLinkAndSync () {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        RVTestEngine.enableStandardObjectIntegration();

        // Verify that custom setting is set to true
        System.assertEquals(true, RVSFLinkAndSyncCustomSettingUtil.getUseStandardObjectIntegration());

        Test.startTest();

        RVTestEngine.disableStandardObjectIntegration();

        Test.stopTest();

        // Verify that custom setting is set to false
        System.assertEquals(false, RVSFLinkAndSyncCustomSettingUtil.getUseStandardObjectIntegration());
    }
}