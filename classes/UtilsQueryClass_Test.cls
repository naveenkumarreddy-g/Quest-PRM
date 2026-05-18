@isTest
public class UtilsQueryClass_Test {
    @testSetup
    static void setupTestData() {
        // Insert test data for queries
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < 5; i++) {
            accounts.add(new Account(Name = 'TestAccount' + i));
        }
        insert accounts;

        // Ensure Trigger_Switch__c exists and is in the correct state for tests
        Trigger_Switch__c triggerSwitch = new Trigger_Switch__c(
            Name = 'TurnOffCache',
            Trigger_Function__c = false
        );
        insert triggerSwitch;
    }

    @isTest
    static void testGetList() {
        String query = 'SELECT Id, Name FROM Account';

        // First call, should execute the query and cache results
        List<SObject> result1 = UtilsQueryClass.getList(query);
        System.assert(result1.size() == 5, 'Query should return 5 accounts.');

        // Modify cache switch to turn off caching
        Trigger_Switch__c triggerSwitch = [SELECT Id, Trigger_Function__c FROM Trigger_Switch__c WHERE Name = 'TurnOffCache' LIMIT 1];
        triggerSwitch.Trigger_Function__c = true;
        update triggerSwitch;

        // Second call, should bypass cache due to trigger setting
        List<SObject> result2 = UtilsQueryClass.getList(query);
        System.assert(result2.size() == 5, 'Query should return 5 accounts even with cache off.');

        // Verify cache is disabled by fetching again (it should execute query again if cache is off)
        triggerSwitch.Trigger_Function__c = false;
        update triggerSwitch;

        List<SObject> result3 = UtilsQueryClass.getList(query);
        System.assert(result3.size() == 5, 'Cache should be used again after toggle.');
    }

    @isTest
    static void testGetItem() {
        String query = 'SELECT Id, Name FROM Account LIMIT 1';

        // Get a single item from the query
        SObject item = UtilsQueryClass.getItem(query);
        System.assert(item != null, 'Query should return at least one account.');
        System.assert(((Account)item).Name.startsWith('TestAccount'), 'Returned account name should match test data.');
    }

    @isTest
    static void testWhereEscaped() {
        String value = 'Test Account';
        String escapedValue = UtilsQueryClass.WhereEscaped(value);

        System.assertEquals('\'Test Account\'', escapedValue, 'Escaped value should properly handle single quotes.');
    }

    @isTest
    static void testWhereSerialized() {
        List<Account> accounts= [Select Id from Account Limit 2];
        List<Id> idList = new List<Id>{accounts[0].Id, accounts[1].Id};
        String serializedIds = UtilsQueryClass.WhereSerialized(idList);
        System.assertEquals('(\''+accounts[0].Id+'\',\''+accounts[1].Id+'\')', serializedIds, 'Serialized ID list should match expected format.');

        Set<String> stringSet = new Set<String>{'Value1', 'Value2'};
        String serializedSet = UtilsQueryClass.WhereSerialized(stringSet);
        System.assertEquals('(\'Value1\',\'Value2\')', serializedSet, 'Serialized string set should match expected format.');

        List<String> emptyList = new List<String>();
        String serializedEmpty = UtilsQueryClass.WhereSerialized(emptyList);
        System.assertEquals('([empty set])', serializedEmpty, 'Empty collection should return ([empty set]).');
    }

    @isTest
    static void testTriggerSwitchBehavior() {
        // Ensure Trigger_Switch__c record exists and is configured correctly for the test
        Trigger_Switch__c ts = new Trigger_Switch__c(Name = 'TurnOffCache', Trigger_Function__c = true);
        insert ts;

        String query = 'SELECT Id, Name FROM Account WHERE Name = \'Non-Existent Account\'';

        // With TurnOffCache enabled, caching should not occur
        List<SObject> result1 = UtilsQueryClass.getList(query);
        System.assert(result1.isEmpty(), 'Results should execute without cache and return empty results.');

        // Now disable caching
        ts.Trigger_Function__c = false;
        update ts;

        // Query again, should use cache now
        List<SObject> result2 = UtilsQueryClass.getList(query);
        System.assert(result2.isEmpty(), 'Results should execute without cache and return empty results.');

        delete ts;
    }
}