/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 *  This class provides unit test code coverage for an Apex customization class that implements the
 *  RVSFSyncCustomizationInf interface. This unit test will run inside of the managed package.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVSFSyncCustomizationTest {
    @IsTest @TestVisible
    static void testBehavior() {
        RVTestEngine.initEnvironment();

        // This renames the RV static setting customization class for SF-to-SFDC field synchronization to the "dummy"
        // customization class to which to send customization events for this test inside of the managed package (the
        // "dummy" customization class is inside of the managed package).
        RVCustomSettingUtil.setRVStaticSettingValue(
            RVSFLinkAndSyncDefines.SETTING_CustomClassNameRVSFSync,
            RVSFLinkAndSyncDefines.CLASSNAME_RVSFSyncCustomizationClassNameDummy);

        RVUserData userData = RVSFSyncCustomization.UserData;

        Account sfAccount = RVTestEngine.createAccount(false);
        RVTestEngine.insertAccount(sfAccount);

        rvpe__RVAccount__c rvAccount = RVTestEngine.createRVAccount(false);
        rvAccount.rvpe__SFAccount__c = sfAccount.Id;
        rvAccount.rvpe__Address1__c = RVSFSyncCustomizationDummy.TstStringWhoHasTheBall;
        RVTestEngine.insertRVAccount(rvAccount);

        //---- Test 1 ----------------------------------------------------------------------------
        // Called before a Reseller View to standard SFDC object field synchronization
        // Test: transfer a field from rvAccount to sfAccount (remove from rvAccount)
        System.assertEquals(RVSFSyncCustomizationDummy.TstStringWhoHasTheBall, rvAccount.rvpe__Address1__c);
        System.assertEquals(null, sfAccount.BillingStreet);

        RVSFSyncCustomization.onEventBeforeRVSFFieldSync((sObject)rvAccount, (sObject)sfAccount);

        System.assertEquals(RVSFSyncCustomizationDummy.TstString_1,
            ((RVSFSyncCustomizationDummy.CustomizationClass)userData.Data).Message);
        System.assertEquals(null, rvAccount.rvpe__Address1__c);
        System.assertEquals(RVSFSyncCustomizationDummy.TstStringWhoHasTheBall, sfAccount.BillingStreet);

        //---- Test 2 ----------------------------------------------------------------------------
        // Called after a Reseller View to standard SFDC object field synchronization
        // Test: transfer a field from sfAccount to rvAccount (remove from sfAccount)
        System.assertEquals(null, rvAccount.rvpe__Address2__c);
        System.assertEquals(RVSFSyncCustomizationDummy.TstStringWhoHasTheBall, sfAccount.BillingStreet);

        RVSFSyncCustomization.onEventAfterRVSFFieldSync((sObject)rvAccount, (sObject)sfAccount);

        System.assertEquals(RVSFSyncCustomizationDummy.TstString_2,
            ((RVSFSyncCustomizationDummy.CustomizationClass)userData.Data).Message);
        System.assertEquals(RVSFSyncCustomizationDummy.TstStringWhoHasTheBall, rvAccount.rvpe__Address2__c);
        System.assertEquals(null, sfAccount.BillingStreet);
    }
}