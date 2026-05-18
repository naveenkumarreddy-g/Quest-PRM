/*
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description: Supports the Link-to-Standard-Objects option for Reseller View.
 *
 * This class provides unit test coverage for the RVRequiredFieldMappings class.
 *
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this class or related logic.
 */
@IsTest @TestVisible
private class RVSFRequiredFieldMappingTest {
    @IsTest @TestVisible
    static void testCreateMappingInstance () {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        rvpe__RVAccount__c rvAccount = RVTestEngine.createRVAccount();
        Account sfAccount = RVTestEngine.createAccount();
        sfAccount.Name = 'My Test Account';

        final String TstValDataSetName = 'RV Account Partner Level 1';

        RVSFDCSyncConditionalRequiredFields__c customSetting = [
            SELECT Name, ObjectAField__c, ObjectAFieldValue__c, ObjectBField__c, ObjectBFieldValue__c
            FROM RVSFDCSyncConditionalRequiredFields__c
            WHERE Name = :TstValDataSetName
        ];

        Test.startTest();

        RVSFRequiredFieldMapping mappingInstance = RVSFRequiredFieldMapping.getInstance((sObject)rvAccount, (sObject)sfAccount, customSetting);

        Test.stopTest();

        String settingEntryObjectAType = customSetting.ObjectAField__c.split(RVDefines.ObjectFieldDelimiter)[0];
        String settingEntryObjectBType = customSetting.ObjectBField__c.split(RVDefines.ObjectFieldDelimiter)[0];

        String settingEntryObjectAFieldType = customSetting.ObjectAField__c.split(RVDefines.ObjectFieldDelimiter)[1];
        String settingEntryObjectBFieldType = customSetting.ObjectBField__c.split(RVDefines.ObjectFieldDelimiter)[1];

        String settingEntryObjectAFieldValue = customSetting.ObjectAFieldValue__c;
        String settingEntryObjectBFieldValue = customSetting.ObjectBFieldValue__c;

        System.assertEquals(settingEntryObjectAType, mappingInstance.ObjectA.getSObjectType().getDescribe().getName());
        System.assertEquals(settingEntryObjectAFieldType, mappingInstance.ObjectA.getSObjectType().getDescribe().fields.getMap().get(settingEntryObjectAFieldType).getDescribe().getName());
        System.assertEquals(settingEntryObjectAFieldValue, mappingInstance.ObjectAFieldValue);

        System.assertEquals(settingEntryObjectBType, mappingInstance.ObjectB.getSObjectType().getDescribe().getName());
        System.assertEquals(settingEntryObjectBFieldType, mappingInstance.ObjectB.getSObjectType().getDescribe().fields.getMap().get(settingEntryObjectBFieldType).getDescribe().getName());
        System.assertEquals(settingEntryObjectBFieldValue, mappingInstance.ObjectBFieldValue);
    }
}