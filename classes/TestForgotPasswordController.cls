@IsTest
public class TestForgotPasswordController{
    @IsTest
    public static void ForgotPasswordControllertest() {
        // Instantiate the controller
        ForgotPasswordController controller = new ForgotPasswordController();
        controller.username = 'test@salesforce.com';

        // Mock the Site.forgotPassword behavior
        Test.startTest();
        Boolean success = false;
        PageReference result;

        try {
            // Simulate successful forgot password behavior
            success = Site.forgotPassword(controller.username);
            result = controller.forgotPassword();
        } catch (Exception e) {
            System.assert(false, 'Exception occurred while testing forgotPassword: ' + e.getMessage());
        }
        Test.stopTest();

        // Assertions
        if (success) {
            System.assertNotEquals(result, null, 'Expected PageReference for successful forgot password.');
            System.assertEquals(result.getUrl(), Page.ForgotPasswordConfirm.getUrl(), 'Expected redirection to ForgotPasswordConfirm page.');
        } else {
            System.assertEquals(result, null, 'Expected null PageReference when forgot password fails.');
        }
    }
}