@IsTest
private class TestSiteLoginController {
    @IsTest
    static void testLogin() {
        // Instantiate a new controller with all parameters in the page
        SiteLoginController controller = new SiteLoginController();
        controller.username = 'test@salesforce.com';
        controller.password = '123456'; 
        
        // Test the login method
        System.assertEquals(controller.login(), null, 'Expected the login method to return null.');
    }
}