@Istest
public class SingleExecutionTest {

        @isTest
    static void testHasAlreadyDoneInitiallyFalse() {
        // Verify that hasAlreadyDone() returns false initially
        System.assertEquals(false, SingleExecution.hasAlreadyDone(), 'Initially, hasAlreadyDone() should return false.');
    }

    @isTest
    static void testSetAlreadyDone() {
        // Set the flag to true
        SingleExecution.setAlreadyDone();

        // Verify that hasAlreadyDone() returns true after setting it
        System.assertEquals(true, SingleExecution.hasAlreadyDone(), 'After calling setAlreadyDone(), hasAlreadyDone() should return true.');
    }

    @isTest
    static void testForceResetAlreadyDone() {
        // Set the flag to true
        SingleExecution.setAlreadyDone();

        // Verify that the flag is true
        System.assertEquals(true, SingleExecution.hasAlreadyDone(), 'After calling setAlreadyDone(), hasAlreadyDone() should return true.');

        // Reset the flag to false
        SingleExecution.forceResetAlreadyDone();

        // Verify that the flag is false after resetting
        System.assertEquals(false, SingleExecution.hasAlreadyDone(), 'After calling forceResetAlreadyDone(), hasAlreadyDone() should return false.');
    }

}