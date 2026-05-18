/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class provides unit test code coverage for the RVEmailExcept class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVEmailExceptTest {
    
    @IsTest @TestVisible
    private static void testBehavior() {
        
        RVEmailExcept emailExcept = new RVEmailExcept();
        
        System.assertNotEquals(NULL, emailExcept.getSubject());
        
        System.assertNotEquals(NULL, emailExcept.getRecipients());
        
        RVEmailExcept.send('Some Org Name', 'Mickey Mouse');
    }
}