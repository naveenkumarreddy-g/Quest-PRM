/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class provide unit test code coverage for the RVDescribeUtil class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
public with sharing class RVDescribeUtilTest {
    @IsTest @TestVisible
    private static void testGetSObjectTypeByName() {
        RVTestEngine.initEnvironment();

        Test.startTest();

        Schema.SObjectType ssot = RVDescribeUtil.getSObjectTypeByName('Account');

        Test.stopTest();

        System.assertEquals(ssot, Account.getSObjectType());
    }

    @IsTest @TestVisible
    private static void testGetField() {
        RVTestEngine.initEnvironment();

        Schema.SObjectType ssot = RVDescribeUtil.getSObjectTypeByName('Account');
        System.assertEquals(ssot, Account.getSObjectType());

        Test.startTest();

        String fieldName = RVDescribeUtil.getField(ssot, 'Name').getDescribe().getName();

        Test.stopTest();

        System.assertEquals('Name', fieldName);
    }

    @IsTest @TestVisible
    private static void testGetFieldDescribe() {
        RVTestEngine.initEnvironment();

        Schema.SObjectType ssot = RVDescribeUtil.getSObjectTypeByName('Account');
        System.assertEquals(ssot, Account.getSObjectType());

        Test.startTest();

        String fieldName = RVDescribeUtil.getFieldDescribe(ssot, 'Name').getName();

        Test.stopTest();

        System.assertEquals('Name', fieldName);
    }

    @IsTest @TestVisible
    private static void testGetFieldType() {
        RVTestEngine.initEnvironment();

        Schema.SObjectType ssot = RVDescribeUtil.getSObjectTypeByName('Account');
        System.assertEquals(ssot, Account.getSObjectType());

        Schema.DisplayType sdt = RVDescribeUtil.getFieldType(ssot, 'Name');
        System.assertEquals('STRING', String.valueOf(sdt));
    }

    @IsTest @TestVisible
    private static void testGetFieldMappingFor() {
        RVTestEngine.initEnvironment();

        Schema.SObjectType ssot = RVDescribeUtil.getSObjectTypeByName('Account');
        System.assertEquals(ssot, Account.getSObjectType());

        Test.startTest();

        Map<String, Schema.SObjectField> lookupFieldMap = RVDescribeUtil.getFieldMappingFor(ssot);

        Test.stopTest();

        System.assertNotEquals(null, lookupFieldMap);
        System.assertNotEquals(null, lookupFieldMap.get('Name'));
        System.assertNotEquals(null, lookupFieldMap.get('BillingCity'));
        System.assertNotEquals(null, lookupFieldMap.get('BillingPostalCode'));
        System.assertNotEquals(null, lookupFieldMap.get('BillingState'));
        System.assertNotEquals(null, lookupFieldMap.get('BillingStreet'));
        System.assertNotEquals(null, lookupFieldMap.get('BillingCity'));
        System.assertNotEquals(null, lookupFieldMap.get('Fax'));
        System.assertNotEquals(null, lookupFieldMap.get('OwnerId'));
        System.assertNotEquals(null, lookupFieldMap.get('Phone'));
        System.assertNotEquals(null, lookupFieldMap.get('Website'));
    }

    @IsTest @TestVisible
    private static void testLookupObjectField() {
        RVTestEngine.initEnvironment();

        Schema.SObjectType ssot = RVDescribeUtil.getSObjectTypeByName('Account');
        System.assertEquals(ssot, Account.getSObjectType());

        Test.startTest();

        String fieldName = RVDescribeUtil.lookupObjectField(ssot, 'Name').getDescribe().getName();

        Test.stopTest();

        System.assertEquals('Name', fieldName);
    }

    @IsTest @TestVisible
    private static void testIsRVObject() {
        RVTestEngine.initEnvironment();

        List<Account> sfAccounts = RVTestEngine.createAccounts();
        List<rvpe__RVAccount__c> rvAccounts = RVTestEngine.createRVAccounts();

        Test.startTest();

        System.assertEquals(false, RVDescribeUtil.isRVObject(sfAccounts[0]));
        System.assertEquals(false, RVDescribeUtil.isRVObject(sfAccounts));

        System.assertEquals(true, RVDescribeUtil.isRVObject(rvAccounts[0]));
        System.assertEquals(true, RVDescribeUtil.isRVObject(rvAccounts));

        Test.stopTest();
    }

    @IsTest @TestVisible
    private static void testIsFieldPresent() {
        RVTestEngine.initEnvironment();

        Contact sfContact = RVTestEngine.createContact(false);
        RVTestEngine.insertContact(sfContact);

        System.assertEquals(true, RVDescribeUtil.isFieldPresent(sfContact, 'MailingStreet'));
    }
}