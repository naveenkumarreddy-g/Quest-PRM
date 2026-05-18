/***
 * @author(s): Rick Baker, Treeh ouse Interactive.
 * Description:
 *
 * This class provides unit test code coverage for the RVSFObjectFieldPair class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVSFObjectFieldPairTest {

    @IsTest @TestVisible
    static void testGetMappingObjectType_1() {
        // Returns the textual representation of the sObject type indicated in the mapping,
        // for example, given a mapping of, "rvpe__RVAccount__c:rvpe__City__c" returns
        // "rvpe__RVAccount__c".
        RVTestEngine.initEnvironment();

        final String customSettingEntry_1 = 'rvpe__RVAccount__c:rvpe__City__c';
        final String customSettingEntry_2 = 'Account:BillingCity';

        Test.startTest();

        System.assertEquals('rvpe__RVAccount__c', RVSFObjectFieldPair.getMappingObjectType(customSettingEntry_1));
        System.assertEquals('Account', RVSFObjectFieldPair.getMappingObjectType(customSettingEntry_2));

        Test.stopTest();
    }

    @IsTest @TestVisible
    static void testGetMappingObjectType_2() {
        // Returns the textual representation of the sObject type indicated in the mapping,
        // for example, given a mapping of, "rvpe__RVAccount__c:rvpe__City__c" returns
        // "rvpe__RVAccount__c".
        //
        // This test verifies that when a mapping has an invalid format it returns null.
        // For example, "rvpe__RVAccount__c" (with no colon delimiter or field name
        RVTestEngine.initEnvironment();

        final String customSettingEntry_1 = 'rvpe__RVAccount__c';
        final String customSettingEntry_2 = 'Account:';

        Test.startTest();

        System.assertEquals(null, RVSFObjectFieldPair.getMappingObjectType(customSettingEntry_1));
        System.assertEquals(null, RVSFObjectFieldPair.getMappingObjectType(customSettingEntry_2));

        Test.stopTest();
    }
}