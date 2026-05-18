global class SBEmailService {
    
    global static String NO_REPLY_EMAIL_MODULE_NAME = 'NO_REPLY_EMAILS';
    global static String OI_NO_REPLY_EMAIL = SBSettingsHelper.fetchSBConstantValue(NO_REPLY_EMAIL_MODULE_NAME, 'NO_REPLY_EMAIL_OI');
    global static String QUEST_NO_REPLY_EMAIL =  SBSettingsHelper.fetchSBConstantValue(NO_REPLY_EMAIL_MODULE_NAME, 'NO_REPLY_EMAIL_QUEST');

    global static String applicationName = 'SB Application';
    global static String moduleName = 'Email';
    global static String className = 'SBEmailService';
    
    global static void setNoReplyFromEmail(Messaging.SingleEmailMessage mail, String companyName){
        if(mail != null){
            String fromAddress = '';
            if(String.isNotBlank(companyName) && 
               (companyName.equalsIgnoreCase(SBRenewalNotificationBatch.OI_COMPANY) || companyName.equalsIgnoreCase('OneIdentity'))){
            	fromAddress = SBEmailService.OI_NO_REPLY_EMAIL;
            }else{
                fromAddress = SBEmailService.QUEST_NO_REPLY_EMAIL;
            }
            List<OrgWideEmailAddress> orgWideEmails = [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress WHERE Address = :fromAddress];
            if(orgWideEmails.size() > 0){
                mail.setOrgWideEmailAddressId(orgWideEmails.get(0).Id);
            }
        }
    }

    global static List<EmailTemplate> getEmailTemplatesByName(String emailTemplateName) {
        return [SELECT Id,Name, HtmlValue, Markup FROM EmailTemplate WHERE Name = :emailTemplateName];
    }
    
    /**
     *
     *
     * @param emailModel
     *
     * @return
     */
    global static boolean sendEmail(SBEmailModel emailModel) {
        boolean isEmailSent = false;
        List<String> supportData = new List<String>();
        try {
            
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            
            boolean hasAnyEmailAddress = false;
            
            if (String.isNotBlank(emailModel.toAddress)) {
                mail.setToAddresses(emailModel.toAddress.split(';'));
                hasAnyEmailAddress = true;
            }
            if (String.isNotBlank(emailModel.ccAddress)) {
                mail.setCcAddresses(emailModel.ccAddress.split(';'));
                hasAnyEmailAddress = true;
            }
            if (String.isNotBlank(emailModel.bccAddress)) {
                mail.setBccAddresses(emailModel.bccAddress.split(';'));
                hasAnyEmailAddress = true;
            }

            if (!hasAnyEmailAddress) {
                throw new SBException('Email Address cannot be null!');
            }

            if(String.isNotBlank(emailModel.fromAddress)){
                List<OrgWideEmailAddress> orgWideEmails = [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress WHERE Address = :emailModel.fromAddress];
                if(orgWideEmails.size() > 0){
                	mail.setOrgWideEmailAddressId(orgWideEmails.get(0).Id);
                }
            }
            if (String.isNotBlank(emailModel.subject)) {
                mail.setSubject(emailModel.subject);
            }
            if (String.isNotBlank(emailModel.emailBody)) {
                mail.setHtmlBody(emailModel.emailBody);
            }
            if (String.isNotBlank(emailModel.templateId)) {
                mail.setTemplateId(emailModel.templateId);
                mail.setTargetObjectId(emailModel.objectId);
                if (String.isNotBlank(emailModel.whatId)) {
                    mail.setWhatId(emailModel.whatId);
                    mail.setSaveAsActivity(false);
                }
            }
           
            if (null != emailModel.emailFileAttachment) {
                mail.setFileAttachments(new Messaging.EmailFileAttachment[] {emailModel.emailFileAttachment});
            }
            
            if (null != emailModel.emailFileAttachments) {
                mail.setFileAttachments(emailModel.emailFileAttachments);
            }
            

            Messaging.SendEmailResult [] results = Messaging.sendEmail(new Messaging.SingleEmailMessage[]{mail});
            if (null != results && results[0].success) {
                isEmailSent = true;
            }
        } catch (Exception ex) {
            System.debug('SBEmailService:sendEmail' + ex.getMessage());
            //throw ex;
        }

        return isEmailSent;
    }

    global static boolean sendEmailWithTemplate(SBEmailModel emailModel) {
        if (null != emailModel) {
            if (String.isBlank(emailModel.templateId)) {
                throw new SBException('Template Id cannot be null!');
            }
            return sendEmail(emailModel);
        }
        return false;
    }


    global static boolean sendEmailWithBody(SBEmailModel emailModel) {
        if (null != emailModel) {
            if (String.isBlank(emailModel.emailBody)) {
                throw new SBException('Email Body cannot be null!');
            }
            return sendEmail(emailModel);
        }
        return false;
    }
    
    global static boolean sendEmailWithAttachment(SBEmailModel emailModel) {
        if (null != emailModel) {
            if (null == emailModel.emailFileAttachment) {
                throw new SBException('Attachment is missing!');
            }
            return sendEmail(emailModel);
        }
        return false;
    }
}