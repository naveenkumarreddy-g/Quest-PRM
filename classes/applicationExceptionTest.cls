@isTest
public class applicationExceptionTest {
    @isTest
    static void testApplicationException() {
        applicationException ex = new applicationException('test','test');
        System.assertNotEquals(null, ex, 'Exception instance should not be null');
        
        try {
            throw new applicationException();
        } catch (applicationException caughtEx) {
            System.assertNotEquals(null, caughtEx, 'Exception should not be null');
        }
    }
}