@IsTest
public class TestChangePasswordController{
    @IsTest
    public static void ChangePasswordControllertest() {
        // Instantiate the controller
        ChangePasswordController controller = new ChangePasswordController();
        controller.oldPassword = 'Test@123';
        controller.newPassword = 'NewTest@123';
        controller.verifyNewPassword = 'NewTest@123';

        // Mock the Site.changePassword behavior
        Test.startTest();
        PageReference result;
        try {
            result = controller.changePassword();
        } catch (Exception e) {
            System.assertEquals(
                e.getMessage(),
                'Password change failed due to incorrect old password or mismatch.',
                'Expected error message for invalid operation.'
            );
            return; // Stop further assertions if an exception occurs
        }
        Test.stopTest();

        // Validate the result (null is expected as a successful response)
        System.assertEquals(result, null, 'Expected null PageReference if the password change is successful.');
    }
}