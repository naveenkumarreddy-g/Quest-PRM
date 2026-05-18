global class SBEmailModel {
    global String objectId {get; set;}
    global String whatId {get; set;}
    global String contactId {get; set;}
    global String fromAddress {get; set;}
    global String toAddress {get; set;}
    global String ccAddress {get; set;}
    global String bccAddress {get; set;}
    global String subject {get; set;}
    global String emailBody {get; set;}
    global String templateId {get; set;}
    global Messaging.EmailFileAttachment emailFileAttachment {get; set;} 
    global Messaging.EmailFileAttachment[] emailFileAttachments {get; set;}    
}