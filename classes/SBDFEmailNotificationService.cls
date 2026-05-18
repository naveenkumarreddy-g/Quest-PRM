global class SBDFEmailNotificationService {
    
    public final static String SBDF_EMAIL_TEMPLATE = 'SBDF Email Notification';
    public final static String SBDF_NOTIFICATION_CLASSES = 'SBDF_NOTIFICATION_CLASSES';
    
    //method to retrieve the problematic data set
    
    global static void sendEmail() {
        String sbdfClasses = SBSettingsHelper.fetchSBConstant(SBDFutil.SBDF_MODULE).get(SBDF_NOTIFICATION_CLASSES);
        List<Messaging.EmailFileAttachment> emailAttachments = new List<Messaging.EmailFileAttachment>();
        for (String service : sbdfClasses.split(',')) {
            
            //retrieve the Service name and instantiate the Service class containing 
            //the business logic to identify and fix data issues
            Type dataService = Type.forName(service);
            ISBDFEmailNotificationService sbNotificationService = null;
            try {
                sbNotificationService = (ISBDFEmailNotificationService)dataService.newInstance();
                Object data = sbNotificationService.prepareData();
                if (null != data) {
                    emailAttachments.add((Messaging.EmailFileAttachment)data);
                }
            }   
            catch (Exception ex) {
                SBException.Log(ex, 'SBDFEmailNotificationService', 'sendEmail', '', '',  '');
            }
        }
        
        List<EmailTemplate> emailTemplates = [SELECT Id, HtmlValue, Subject FROM  EmailTemplate WHERE Name =: SBDF_EMAIL_TEMPLATE];
        
        if (!emailTemplates.isEmpty()) {
            String toAddress = SBSettingsHelper.fetchSBConstant(SBDFutil.SBDF_MODULE).get(SBDFutil.SBDF_EMAIL_RECIPIENT_LIST);
            String subject ='Missing Data on Order(s)';
            String body = emailTemplates.get(0).HtmlValue;
            SBEmailModel emailModel = new SBEmailModel();
            emailModel.emailBody = body;
            emailModel.subject = subject;
            
            if (!emailAttachments.isEmpty()) {
                emailModel.emailFileAttachments = emailAttachments;
            }
            
            
            String currentUserEmail = UserInfo.getUserEmail();
            if (String.isNotBlank(toAddress)) {
                if (toAddress.contains(currentUserEmail)) {
                    emailModel.toAddress = toAddress; 
                } else {
                    emailModel.toAddress = toAddress + ';' + currentUserEmail; 
                }
            } else {
                emailModel.toAddress = currentUserEmail; 
            }
            
            try {
                SBEmailService.sendEmailWithBody(emailModel);
            } catch(Exception e) {
                System.debug('SBDFEmailNotificationService:Exception '+ e);
                SBException.Log(e, 'SBDFEmailNotificationService', 'sendEmail', '', '',  '');
            }
        }
    }
    

    //method to retrieve the problematic data set
    /*
    global static void sendEmail() {
       
        List<Messaging.EmailFileAttachment> emailAttachments = new List<Messaging.EmailFileAttachment>();           
        PageReference SBDFExcelImport_Page = new PageReference('/apex/SBDFExcelImport');
        Blob fileBody = SBDFExcelImport_Page.getContent();
        String fileName = 'Missing Data.xls';
        Messaging.EmailFileAttachment csvAttachment = new Messaging.EmailFileAttachment();
        csvAttachment.setFileName(fileName);
        csvAttachment.setBody(fileBody);
        emailAttachments.add(csvAttachment);

        List<EmailTemplate> emailTemplates = [SELECT Id, HtmlValue, Subject FROM  EmailTemplate WHERE Name =: SBDF_EMAIL_TEMPLATE];
        
        if (!emailTemplates.isEmpty()) {
            String toAddress = SBSettingsHelper.fetchSBConstant(SBDFutil.SBDF_MODULE).get(SBDFutil.SBDF_EMAIL_RECIPIENT_LIST);
            String subject ='Missing Data on Order(s)';
            String body = emailTemplates.get(0).HtmlValue;
            SBEmailModel emailModel = new SBEmailModel();
            emailModel.emailBody = body;
            emailModel.subject = subject;
            
            if (!emailAttachments.isEmpty()) {
                emailModel.emailFileAttachments = emailAttachments;
            } 
            
            String currentUserEmail = UserInfo.getUserEmail();
            if (String.isNotBlank(toAddress)) {
                if (toAddress.contains(currentUserEmail)) {
                    emailModel.toAddress = toAddress; 
                } else {
                    emailModel.toAddress = toAddress + ';' + currentUserEmail; 
                }
            } else {
                emailModel.toAddress = currentUserEmail; 
            }
            
            try {
                SBEmailService.sendEmailWithBody(emailModel);
            } catch(Exception e) {
                System.debug('SBDFEmailNotificationService:Exception '+ e);
            }
        }
    }
    */
    
}