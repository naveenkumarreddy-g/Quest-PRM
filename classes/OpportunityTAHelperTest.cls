@isTest
public class OpportunityTAHelperTest {
 
    @isTest static void testFirstRunDefaultValue() {
        // Verify that the static variable 'firstRun' is initially false
        System.assertEquals(false, OpportunityTAHelper.firstRun, 'The initial value of firstRun should be false.');
    }
 
    @isTest static void testFirstRunModification() {
        // Modify the static variable 'firstRun'
        OpportunityTAHelper.firstRun = true;
 
        // Verify that the static variable 'firstRun' is set to true
        System.assertEquals(true, OpportunityTAHelper.firstRun, 'The value of firstRun should be true after modification.');
        // Optionally, reset the value to false to ensure it's reset properly for subsequent tests
        OpportunityTAHelper.firstRun = false;
    }
}