@IsTest
private class SBEmailModelTest {
    
    @isTest
    private static void testSBEmailModel() {
        SBEmailModel emailModel = new SBEmailModel();
        emailModel.objectId = '';
        emailModel.contactId = '';
        emailModel.toAddress = 'test@test.com';
        emailModel.ccAddress = 'test@test.com';
        emailModel.bccAddress = 'test@test.com';
        emailModel.subject = 'test subject';
        emailModel.emailBody = 'test body';
        emailModel.templateId = 'test templateid.';
        emailModel.whatId = '';
        emailModel.emailFileAttachment = null;
        
        System.assertEquals('test@test.com', emailModel.toAddress);
    }
}