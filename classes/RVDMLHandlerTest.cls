/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description: Supports the Link-to-Standard-Objects option for Reseller View.
 *
 *  This class provids unit test coverage for the RVDMLHandler class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this class or related logic.
 ***/
@IsTest @TestVisible
private class RVDMLHandlerTest {
    @IsTest @TestVisible
    static void testInsertRecord () {
        RVTestEngine.initEnvironment();

        rvpe__RVMember__c rvMember = RVTestEngine.createRVMember();

        Test.startTest();

        RVDMLHandler.insertRecord(rvMember);

        Test.stopTest();

        rvMember = [SELECT Name FROM rvpe__RVMember__c WHERE Id = :rvMember.Id LIMIT 1];
        System.assertNotEquals(null, rvMember);

        // Insert the same record to test exception handling
        RVDMLHandler.insertRecord(rvMember);
    }

    @IsTest @TestVisible
    static void testInsertRecords () {
        RVTestEngine.initEnvironment();

        List<rvpe__RVMember__c> rvMembers = RVTestEngine.createRVMembers();

        Test.startTest();

        RVDMLHandler.insertRecords(rvMembers);

        Test.stopTest();

        rvMembers = [SELECT Name FROM rvpe__RVMember__c WHERE Id IN :rvMembers];
        System.assertNotEquals(null, rvMembers);

        // Insert the same records to test exception handling
        RVDMLHandler.insertRecords(rvMembers);
    }

    @IsTest @TestVisible
    static void testUpdateRecord () {
        RVTestEngine.initEnvironment();

        final String newTitle = 'This is my title, get over it!';

        rvpe__RVMember__c rvMember = RVTestEngine.createRVMember();
        RVDMLHandler.insertRecord(rvMember);

        Test.startTest();

        rvMember = [SELECT Name FROM rvpe__RVMember__c WHERE Id = :rvMember.Id LIMIT 1];
        System.assertNotEquals(null, rvMember);

        // Update a field and save
        rvMember.rvpe__Title__c = newTitle;
        RVDMLHandler.updateRecord(rvMember);

        // Verify that the change is found in the refreshed record
        rvMember = [SELECT rvpe__Title__c FROM rvpe__RVMember__c WHERE Id = :rvMember.Id LIMIT 1];
        System.assertNotEquals(null, rvMember);
        System.assertEquals(newTitle, rvMember.rvpe__Title__c);

        Test.stopTest();

        // Attempt to update record without Ids to test exception handling
        rvMember.Id = null;
        RVDMLHandler.updateRecord(rvMember);
    }

    @IsTest @TestVisible
    static void testUpdateRecords () {
        RVTestEngine.initEnvironment();

        final String newTitle = 'This is my title, get over it!';

        List<rvpe__RVMember__c> rvMembers = RVTestEngine.createRVMembers();
        RVDMLHandler.insertRecords(rvMembers);

        Test.startTest();

        rvMembers = [SELECT Name FROM rvpe__RVMember__c WHERE Id = :rvMembers];
        System.assertEquals(3, rvMembers.size());

        // Update a field and save
        for (rvpe__RVMember__c rvMember : rvMembers) {
            rvMember.rvpe__Title__c = newTitle;
        }
        RVDMLHandler.updateRecords(rvMembers);

        // Verify that the change is found in the refreshed record
        rvMembers = rvMembers = [SELECT rvpe__Title__c FROM rvpe__RVMember__c WHERE Id = :rvMembers];
        System.assertEquals(3, rvMembers.size());

        for (rvpe__RVMember__c rvMember : rvMembers) {
            System.assertEquals(newTitle, rvMember.rvpe__Title__c);
        }

        Test.stopTest();

        // Attempt to update records without Ids to test exception handling
        for (rvpe__RVMember__c rvMember : rvMembers) {
            rvMember.Id = null;
        }
        RVDMLHandler.updateRecords(rvMembers);
    }
}