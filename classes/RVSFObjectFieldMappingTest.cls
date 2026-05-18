/*
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description: Supports the Link-to-Standard-Objects option for Reseller View.
 *
 * This class provides unit testing of the RVSFObjectFieldMapping class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this class or related logic.
 */
@IsTest @TestVisible
private class RVSFObjectFieldMappingTest {

    // Ensures that an "RV Field Mapping" custom setting entry is syntactically correct and has valid
    // sObject and field names that are defined in the Schema.
    @IsTest @TestVisible
    private static void testValidateEntry() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        Boolean exceptionThrown = false;
        RVSFObjectFieldMapping anInstance = null;

        RVSFDCSyncFieldMapping__c validMapping = new RVSFDCSyncFieldMapping__c (
            Name = 'Account Phone',
            Active__c = TRUE,
            ObjectAField__c = 'rvpe__RVAccount__c:rvpe__Phone1__c',
            ObjectBField__c = 'Account:Phone'
        );

        RVSFDCSyncFieldMapping__c invalidMapping_1 = new RVSFDCSyncFieldMapping__c (
            Name = 'Account Phone',
            Active__c = TRUE,
            ObjectAField__c = 'rvpe__RVAccount__c|rvpe__Phone1__c', // Contains an invalid deliminter
            ObjectBField__c = 'Account:Phone'
        );

        RVSFDCSyncFieldMapping__c invalidMapping_2 = new RVSFDCSyncFieldMapping__c (
            Name = 'Account Phone',
            Active__c = TRUE,
            ObjectAField__c = 'rvpe__RVAccount__c rvpe__Phone1__c', // Contains an invalid deliminter
            ObjectBField__c = 'Account:Phone'
        );

        // Contains an invalid deliminter
        RVSFDCSyncFieldMapping__c invalidMapping_3 = new RVSFDCSyncFieldMapping__c (
            Name = 'Account Phone',
            Active__c = TRUE,
            ObjectAField__c = 'rvpe__RVAccount__c', // Does not have a field name
            ObjectBField__c = 'Account:Phone'
        );

        RVSFDCSyncFieldMapping__c invalidMapping_4 = new RVSFDCSyncFieldMapping__c (
            Name = 'Account Phone',
            Active__c = TRUE,
            ObjectAField__c = 'RVAccount:rvpe__Phone1__c', // Contains an invalid class name
            ObjectBField__c = 'Account:Phone'
        );

        RVSFDCSyncFieldMapping__c invalidMapping_5 = new RVSFDCSyncFieldMapping__c (
            Name = 'Account Phone',
            Active__c = TRUE,
            ObjectAField__c = 'rvpe__RVAccount__c:Phone1', // Contains an invalid field name
            ObjectBField__c = 'Account:Phone'
        );

        Account objectA = RVTestEngine.createAccount();
        RVTestEngine.insertAccount(objectA);

        rvpe__RVAccount__c objectB = RVTestEngine.createRVAccount();
        objectB.put(RVTestEngine.RVAccountExistingSFDCObjectIdFieldName, objectA.Id);
        RVTestEngine.insertRVAccount(objectB);

        // ----- Test Valid Mapping -------------------------------------------------------------------------

        try {
            exceptionThrown = false;
            anInstance = RVSFObjectFieldMapping.getInstance(objectA, objectB, validMapping);
        } catch (Exception ex) {
            exceptionThrown = true;
        }

        // We can expect that no excepton was thrown
        System.assertEquals(false, exceptionThrown);

        // ----- Test Invalid Mapping: Contains an invalid delimiter ----------------------------------------

        try {
            exceptionThrown = false;
            anInstance = RVSFObjectFieldMapping.getInstance(objectA, objectB, invalidMapping_1);
        } catch (Exception ex) {
            exceptionThrown = true;
        }

        // We can expect that an excepton was thrown
        System.assertEquals(true, exceptionThrown);

        // ----- Test Invalid Mapping: Contains an invalid delimiter ----------------------------------------

        try {
            exceptionThrown = false;
            anInstance = RVSFObjectFieldMapping.getInstance(objectA, objectB, invalidMapping_2);
        } catch (Exception ex) {
            exceptionThrown = true;
        }

        // We can expect that an excepton was thrown
        System.assertEquals(true, exceptionThrown);

        // ----- Test Invalid Mapping: Does not have a field name -------------------------------------------

        try {
            exceptionThrown = false;
            anInstance = RVSFObjectFieldMapping.getInstance(objectA, objectB, invalidMapping_3);
        } catch (Exception ex) {
            exceptionThrown = true;
        }

        // We can expect that an excepton was thrown
        System.assertEquals(true, exceptionThrown);

        // ----- Test Invalid Mapping: Contains an invalid class name ---------------------------------------

        try {
            exceptionThrown = false;
            anInstance = RVSFObjectFieldMapping.getInstance(objectA, objectB, invalidMapping_4);
        } catch (Exception ex) {
            exceptionThrown = true;
        }

        // We can expect that an excepton was thrown
        System.assertEquals(true, exceptionThrown);

        // ----- Test Invalid Mapping: Contains an invalid field name ---------------------------------------

        try {
            exceptionThrown = false;
            anInstance = RVSFObjectFieldMapping.getInstance(objectA, objectB, invalidMapping_5);
        } catch (Exception ex) {
            exceptionThrown = true;
        }

        // We can expect that an excepton was thrown
        System.assertEquals(true, exceptionThrown);
    }

    // Ensures that an "RV Field Mapping" custom setting entry specifies a valid sObject type that is
    // defined in the Schema.
    @IsTest @TestVisible
    private static void testTransferMappedFields() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        final String testField_1 = '111-111-1111';
        final String testField_2 = '222-222-2222';

        Account objectA = RVTestEngine.createAccount();
        RVTestEngine.insertAccount(objectA);

        rvpe__RVAccount__c objectB = RVTestEngine.createRVAccount();
        objectB.put(RVTestEngine.RVAccountExistingSFDCObjectIdFieldName, objectA.Id);
        RVTestEngine.insertRVAccount(objectB);

        // Test synchronize the Phone field from Account to RV Account
        objectA.Phone = testField_1;
        RVSFFieldMapping.transferMappedFields(objectA, objectB);
        System.assertEquals(testField_1, objectB.rvpe__Phone1__c);

        // Test synchronize the Fax field from RV Account to Account
        objectB.rvpe__Fax1__c = testField_2;
        RVSFFieldMapping.transferMappedFields(objectB, objectA);
        System.assertEquals(testField_2, objectA.Fax);
    }

    @IsTest @TestVisible
    static void testCreateObjectFieldMapping() {
        RVSFLinkAndSyncTestUtil.initEnvironment();
        new RVCustomSettingLoaderForFldMappings().LoadDefaultObjectFieldMappings();

        rvpe__RVAccount__c rvAccount = RVTestEngine.createRVAccount();
        Account sfAccount = RVTestEngine.createAccount();
        sfAccount.Name = 'My Test Account';

        final String TstValDataSetName = 'Account Website';

        RVSFDCSyncFieldMapping__c customSetting = [
            SELECT Name, ObjectAField__c, ObjectBField__c
            FROM RVSFDCSyncFieldMapping__c
            WHERE Name = :TstValDataSetName
        ];

        RVSFObjectFieldMapping mappingInstance = RVSFObjectFieldMapping.getInstance((sObject) rvAccount, (sObject) sfAccount, customSetting);

        String settingEntryObjectAType = customSetting.ObjectAField__c.split(RVDefines.ObjectFieldDelimiter)[0];
        String settingEntryObjectBType = customSetting.ObjectBField__c.split(RVDefines.ObjectFieldDelimiter)[0];

        String settingEntryObjectAFieldType = customSetting.ObjectAField__c.split(RVDefines.ObjectFieldDelimiter)[1];
        String settingEntryObjectBFieldType = customSetting.ObjectBField__c.split(RVDefines.ObjectFieldDelimiter)[1];

        System.assertEquals(settingEntryObjectAType, mappingInstance.ObjectA.getSObjectType().getDescribe().getName());
        System.assertEquals(settingEntryObjectAFieldType, mappingInstance.ObjectA.getSObjectType().getDescribe().fields.getMap().get(settingEntryObjectAFieldType).getDescribe().getName());

        System.assertEquals(settingEntryObjectBType, mappingInstance.ObjectB.getSObjectType().getDescribe().getName());
        System.assertEquals(settingEntryObjectBFieldType, mappingInstance.ObjectB.getSObjectType().getDescribe().fields.getMap().get(settingEntryObjectBFieldType).getDescribe().getName());
    }
}