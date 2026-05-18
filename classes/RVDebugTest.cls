/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class provides unit test code coverage for the RVDebug package debug logging class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVDebugTest {
    @IsTest @TestVisible
    private static void testSubstringSearch() {
        populateDatabase();

        Test.startTest();

        List<String> entries = RVDebug.findSubString('quick brown fox');

        Test.stopTest();

        System.assertNotEquals(null, entries);
        System.assertEquals(1, entries.size());

        RVLog.debug('RVDebugTest.testSubstringSearch', 'entries: [' + entries + ']');
    }

    private static void populateDatabase() {
        insert
            new List<RVDebug__c>{
                new RVDebug__c(DebugInfo__c = 'The quick brown fox jumps over the lazy dog', LogType__c = RVDebug.LogTypeContent),
                new RVDebug__c(DebugInfo__c = 'There was never a time when I did not exist, nor you', LogType__c = RVDebug.LogTypeContent),
                new RVDebug__c(DebugInfo__c = 'Nor will there ever be a future in which we shall cease to be', LogType__c = RVDebug.LogTypeContent),
                new RVDebug__c(DebugInfo__c = 'We hold these truths to be self-evident', LogType__c = RVDebug.LogTypeContent),
                new RVDebug__c(DebugInfo__c = 'that all men are created equal', LogType__c = RVDebug.LogTypeContent)
            };
    }
}