global without sharing class SBRegenerateAndEmailInvoiceController {
	@Auraenabled
    global static String getBillToEmail(String objectId){
        blng__Invoice__c inv = [SELECT Id, SB_Order__r.Bill_To_Contact_Email__c FROM blng__Invoice__c WHERE Id = :objectId];
        return inv.SB_Order__r.Bill_To_Contact_Email__c;
    }
    
    @Auraenabled
    global static String regenerateAndEmailInvoice(String objectId){
        SBCongaPDFAttachment.generateAndEmailInvoiceSync(new List<String>{objectId}, false);
        return 'SUCCESS';
    }
    
    @Auraenabled
    global static String emailInvoice(String objectId){
        SBCongaPDFAttachment.generateAndEmailInvoiceSync(new List<String>{objectId}, true);
        return 'SUCCESS';
    }
}