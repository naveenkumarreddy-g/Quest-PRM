global class SBInvoicePDFGenerationBatch implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful {
    
    global static String MODULE_NAME = 'INVOICE_PDF_GENERATION';
    
	global Database.QueryLocator start(Database.BatchableContext BC) {
        String extraQueryString = '';
        String extraQ1 = SBSettingsHelper.fetchSBConstantValue(MODULE_NAME, 'INVOICE_PDF_GENERATION_EXTRA_CRITERA_1');
        String extraQ2 = SBSettingsHelper.fetchSBConstantValue(MODULE_NAME, 'INVOICE_PDF_GENERATION_EXTRA_CRITERA_2');
        if(String.isNotBlank(extraQ1)){
            extraQueryString += ' '+extraQ1;
        }
        if(String.isNotBlank(extraQ2)){
            extraQueryString += ' '+extraQ2;
        }
        if(String.isNotBlank(extraQueryString)){
            extraQueryString = ' AND ('+extraQueryString+')';
        }
        List<Attachment> invPdfList = [SELECT ParentID From Attachment WHERE parent.type = 'blng__Invoice__c'];
        List<Id> invList = new List<Id>();
        for (Attachment invPdf: invPdfList) {
        	invList.add(invPdf.ParentId);
        }
        String qSql = 'SELECT Id FROM blng__Invoice__c WHERE blng__InvoiceStatus__c =\'Posted\' and ID NOT IN :invList '+extraQueryString;
        System.debug('SBInvoicePDFGenerationBatch: qSql: '+qSql);
        return Database.getQueryLocator(qSql); 
    }
    global void execute(Database.BatchableContext BC, List<blng__Invoice__c> invoices) {
        for(blng__Invoice__c invoice: invoices){
            SBCongaPDFAttachment.generateAndEmailInvoiceSync(new List<String>{invoice.Id}, true);
        }
    }
    global void finish(Database.BatchableContext BC) {
        
    }
}