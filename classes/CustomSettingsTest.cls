@isTest
public class CustomSettingsTest {
    @isTest
    static void testCustomSettings() {
        // Step 1: Create Test Data for Custom Settings
        Trigger_Switch__c testTriggerSwitch = new Trigger_Switch__c(
            Name = 'TestInstance',
            Trigger_Function__c = true
        );
        insert testTriggerSwitch;

        NumberSetting__c testNumberSetting = new NumberSetting__c(
            Name = 'TestInstance',
            ConfigNumber__c = 800
        );
        insert testNumberSetting;

        // Step 2: Test TriggerSwitch Method
        Test.startTest();
        Trigger_Switch__c retrievedTriggerSwitch = CustomSettings.TriggerSwitch('TestInstance');
        
        System.assert(retrievedTriggerSwitch != null, 'TriggerSwitch should return a valid instance.');
        System.assertEquals(true, retrievedTriggerSwitch.Trigger_Function__c, 'The Trigger_Function__c field should be true.');

        // Step 3: Test NumberSetting Method
        
        NumberSetting__c retrievedNumberSetting = CustomSettings.NumberSetting('TestInstance');
        Test.stopTest();
        System.assert(retrievedNumberSetting != null, 'NumberSetting should return a valid instance.');
        System.assertEquals(800, retrievedNumberSetting.ConfigNumber__c, 'The ConfigNumber__c field should be 800.');

        // Step 4: Test exists Method
        Boolean doesExist = CustomSettings.exists('TestInstance');
        System.assert(doesExist, 'The exists method should return true for an existing instance.');

        Boolean doesNotExist = CustomSettings.exists('NonExistentInstance');
        System.assert(!doesNotExist, 'The exists method should return false for a non-existent instance.');
    }
}