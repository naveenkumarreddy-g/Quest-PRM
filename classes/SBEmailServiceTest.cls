@IsTest
global class SBEmailServiceTest {
    
    global static String TEST_EMAIL_TEMPLATE = 'Test_Email_Template_AXYRZS';
    global static String TEST_EMAIL = 'test@gmail.com';
    
    @testSetup
    static void setup(){
        EmailTemplate validEmailTemplate = new EmailTemplate();
        validEmailTemplate.isActive = true;
        validEmailTemplate.Name = TEST_EMAIL_TEMPLATE;
        validEmailTemplate.DeveloperName = TEST_EMAIL_TEMPLATE;
        validEmailTemplate.TemplateType = 'text';
        validEmailTemplate.FolderId = UserInfo.getUserId();
        insert validEmailTemplate;
    }
    
    @IsTest
    static void testGetEmailTemplatesByName() {
        Test.startTest();
        List<EmailTemplate> emailTemplates = SBEmailService.getEmailTemplatesByName('Mktp Eval Tenant Confirmation');
        Test.stopTest();
    }
    
    static Contact createDummyContact(){
        Contact contact = new Contact(
                FirstName = 'First Name',
                LastName = 'Last Name',
                Local_First_Name__c = 'First Name',
                Local_Last_Name__c = 'Last Name',
                Phone = '+19999999999',
                Email_Opt_in__c = true,
                Job_Title__c  = 'Test',
            	Email = TEST_EMAIL
            );
        insert contact;
        return contact;
    } 
    
    @IsTest
    static void testSendEmail() {
        Test.startTest();
        
        Contact contact = createDummyContact();
        SBEmailModel emailModel = new SBEmailModel();
        emailModel.objectId = contact.Id;
        emailModel.contactId = contact.Id;
        emailModel.subject = 'test Subject';
        emailModel.toAddress = 'test@questinvalid.com;test1@questinvalid.com';
        emailModel.bccAddress = emailModel.toAddress;
        emailModel.ccAddress = emailModel.toAddress;
        
        List<EmailTemplate> emailTemplates = SBEmailService.getEmailTemplatesByName(TEST_EMAIL_TEMPLATE);
        
        emailModel.templateId = emailTemplates.get(0).Id;
        boolean status =  false;
        try {
            status = SBEmailService.sendEmail(emailModel);
        } catch(Exception ex){}
        
        try {
            boolean cathCodeCover = SBEmailService.sendEmail(null);        
        } catch(Exception ex){}

        try {
        	status = SBEmailService.sendEmailWithTemplate(emailModel);
        } catch(Exception ex){}
        
        try {
            emailModel.templateId = '';
            boolean exceptionStatus = SBEmailService.sendEmailWithTemplate(emailModel);
        } catch(exception ex){}
        
        Test.stopTest();
    }
    
    @IsTest
    static void testSendEmailWithBody() {
        Test.startTest();
        
        Contact contact = createDummyContact();
        SBEmailModel emailModel = new SBEmailModel();
        emailModel.objectId = contact.Id;
        emailModel.contactId = contact.Id;
        emailModel.subject = 'test Subject';
        emailModel.toAddress = 'test@questinvalid.com;test1@questinvalid.com';
        emailModel.bccAddress = emailModel.toAddress;
        emailModel.ccAddress = emailModel.toAddress;
        
        emailModel.emailBody = 'test body';
        try {
            boolean status = SBEmailService.sendEmailWithBody(emailModel);
            System.assert(status);
        } catch(Exception ex){}
        try {   
            emailModel.emailBody = '';
            boolean ExceptionStatus = SBEmailService.sendEmailWithBody(emailModel);
        } catch(Exception ex){}
        Test.stopTest();
    }
    
    
    @IsTest
    static void testSendEmailWithAttachment() {
        Test.startTest();
        
        Contact contact = createDummyContact();
        SBEmailModel emailModel = new SBEmailModel();
        emailModel.objectId = contact.Id;
        emailModel.contactId = contact.Id;
        emailModel.subject = 'test Subject';
        emailModel.toAddress = 'test@questinvalid.com;test1@questinvalid.com';
        emailModel.bccAddress = emailModel.toAddress;
        emailModel.ccAddress = emailModel.toAddress;
        
        emailModel.emailBody = 'test body';
        try {
            boolean status = SBEmailService.sendEmailWithAttachment(emailModel);
        } catch(Exception ex){}
        
        SBSettingsHelper.sbConstantMap = new Map<String, List<SB_Constant__mdt>>{
            'NO_REPLY_EMAILS' => new List<SB_Constant__mdt>{
                new SB_Constant__mdt(
                    MasterLabel = 'NO_REPLY_EMAIL_OI',
                    Value__c = 'no-reply@oneidentity.com'
                ),
                    new SB_Constant__mdt(
                        MasterLabel = 'NO_REPLY_EMAIL_QUEST',
                        Value__c = 'no-reply@quest.com'
                    )
            }
        };
        SBEmailService.setNoReplyFromEmail(new Messaging.SingleEmailMessage(), 'One Identity');   
        SBEmailService.setNoReplyFromEmail(new Messaging.SingleEmailMessage(), 'Quest');       
                
        Test.stopTest();
    }
}