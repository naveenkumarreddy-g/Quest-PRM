/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class provides unit test code coverage of the RVSoqlUtil class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVSoqlUtilTest {

    private static final String sObjectName = 'rvpe__RVAccount__c';

    @IsTest @TestVisible
    private static void testGetSOQLFieldListStringBySObject_1() {
        RVTestEngine.initEnvironment();

        Test.startTest();

        // This call returns a SOQL field list string that contains every field except for non-updateable fields
        final String soqlFieldListString = RVSoqlUtil.getSOQLFieldListStringBySObject(sObjectName);

        Test.stopTest();

        System.assertNotEquals(null, soqlFieldListString);
        System.assert(!soqlFieldListString.contains('CreatedDate'));
        System.assert(soqlFieldListString.contains('rvpe__SFAccount__c'));
    }

    @IsTest @TestVisible
    private static void testGetSOQLFieldListStringBySObject_2() {
        RVTestEngine.initEnvironment();

        Test.startTest();

        // This call returns a SOQL field list string that contains every field
        final String soqlFieldListString = RVSoqlUtil.getSOQLFieldListStringBySObject(sObjectName, false);

        Test.stopTest();

        System.assertNotEquals(null, soqlFieldListString);
        System.assert(soqlFieldListString.contains('CreatedDate'));
        System.assert(soqlFieldListString.contains('rvpe__SFAccount__c'));
    }

    @IsTest @TestVisible
    private static void testGetSOQLFieldListStringBySObject_3() {
        RVTestEngine.initEnvironment();

        rvpe__RVAccount__c rvAccount = RVTestEngine.createRVAccount();
        RVTestEngine.insertRVAccount(rvAccount);

        Test.startTest();

        // This call returns a SOQL field list string that contains every field except for non-updateable fields
        final String soqlFieldListString = RVSoqlUtil.getSOQLFieldListStringBySObject(rvAccount.getSObjectType());

        Test.stopTest();

        System.assertNotEquals(null, soqlFieldListString);
        System.assert(!soqlFieldListString.contains('CreatedDate'));
        System.assert(soqlFieldListString.contains('rvpe__SFAccount__c'));
    }

    @IsTest @TestVisible
    private static void testGetSOQLFieldListStringBySObject_4() {
        RVTestEngine.initEnvironment();

        rvpe__RVAccount__c rvAccount = RVTestEngine.createRVAccount();
        RVTestEngine.insertRVAccount(rvAccount);

        Test.startTest();

        // This call returns a SOQL field list string that contains every field except for non-updateable fields
        final String soqlFieldListString = RVSoqlUtil.getSOQLFieldListStringBySObject(rvAccount.getSObjectType(), false);

        Test.stopTest();

        System.assertNotEquals(null, soqlFieldListString);
        System.assert(soqlFieldListString.contains('CreatedDate'));
        System.assert(soqlFieldListString.contains('rvpe__SFAccount__c'));
    }

}