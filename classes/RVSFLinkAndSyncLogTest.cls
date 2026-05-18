/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * Provides unit test code coverage for the RVSFLinkAndSyncLog class.
 */
@IsTest @TestVisible
private class RVSFLinkAndSyncLogTest {
    @IsTest @TestVisible
    private static void testEnumerateForwardReverseMappingsTable() {
        RVTestEngine.initEnvironment();

        // The default "SOI Auto Refresh Field Mappings" static setting is false. Set this value to true so we will
        // automatically load any missing default object field mappings that are not present.
        RVCustomSettingUtil.setRVStaticSettingValue(RVSFLinkAndSyncDefines.SETTING_AutoRefreshFieldMappings, 'true');

        // Create some RV Accounts
        List<rvpe__RVAccount__c> rvAccounts = RVTestEngine.createRVAccounts();
        RVTestEngine.insertRVAccounts(rvAccounts);

        rvAccounts = [SELECT Name, rvpe__SFAccount__c, rvpe__ExtAccountId__c FROM rvpe__RVAccount__c];
        List<Account> sfAccounts = [SELECT Name FROM Account];

        // We cannot verify the contents of a log file so just make a call and hit code points.
        RVSFLinkAndSyncLog.enumerateForwardReverseMappingsTable('MyFilterTag.01');
    }

    @IsTest @TestVisible
    private static void testEnumerateForwardOnlyMappingsTable() {
        RVTestEngine.initEnvironment();

        // The default "SOI Auto Refresh Field Mappings" static setting is false. Set this value to true so we will
        // automatically load any missing default object field mappings that are not present.
        RVCustomSettingUtil.setRVStaticSettingValue(RVSFLinkAndSyncDefines.SETTING_AutoRefreshFieldMappings, 'true');

        // Create some RV Accounts
        List<rvpe__RVAccount__c> rvAccounts = RVTestEngine.createRVAccounts();
        RVTestEngine.insertRVAccounts(rvAccounts);

        rvAccounts = [SELECT Name, rvpe__SFAccount__c, rvpe__ExtAccountId__c FROM rvpe__RVAccount__c];
        List<Account> sfAccounts = [SELECT Name FROM Account];

        // We cannot verify the contents of a log file so just make a call and hit code points.
        RVSFLinkAndSyncLog.enumerateForwardOnlyMappingsTable('MyFilterTag.01');
    }

    @IsTest
    private static void testEnumerateFieldSyncMappingSettings() {
        RVTestEngine.initEnvironment();

        // The default "SOI Auto Refresh Field Mappings" static setting is false. Set this value to true so we will
        // automatically load any missing default object field mappings that are not present.
        RVCustomSettingUtil.setRVStaticSettingValue(RVSFLinkAndSyncDefines.SETTING_AutoRefreshFieldMappings, 'true');

        // Create some RV Accounts
        List<rvpe__RVAccount__c> rvAccounts = RVTestEngine.createRVAccounts();
        RVTestEngine.insertRVAccounts(rvAccounts);

        rvAccounts = [SELECT Name, rvpe__SFAccount__c, rvpe__ExtAccountId__c FROM rvpe__RVAccount__c];
        List<Account> sfAccounts = [SELECT Name FROM Account];

        // We cannot verify the contents of a log file so just make a call and hit code points.
        RVSFLinkAndSyncLog.enumerateFieldSyncMappingSettings('MyFilterTag.01');
    }
}