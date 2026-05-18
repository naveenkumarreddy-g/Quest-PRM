/**
 * Lightning Controller for CPQ Quote
 */
public class CPQQuoteController {

    public class Response {
        @AuraEnabled public Boolean success;
        @AuraEnabled public String message;

        public Response(Boolean Success, String Message) {
            this.success = Success;
            this.message = Message;
        }
    }

    @AuraEnabled
    public static List<QuoteDocLanguageMap__mdt> getLanguageMap(){
        List<QuoteDocLanguageMap__mdt> langMap = [SELECT LanguageDisplayValue__c, SFDCLanguageCode__c FROM QuoteDocLanguageMap__mdt];
        return langMap;
    }

    /**
     * Load button enabled settings from the quote process settings based on the current quote status
     */
    @AuraEnabled
    public static Map<String, Boolean> btnEnabledForStatus(List<String> buttons, String status) {

        Map<String, Boolean> result = new Map<String, Boolean>();

        String btns = String.join(buttons, ',');

        String query = 'SELECT '+btns+' FROM Quote_Process__mdt WHERE QuoteStatus__c = :status LIMIT 1';
        List<Quote_Process__mdt> qps = Database.query(query);
        if (qps.size() == 1) {
            Quote_Process__mdt qp = qps[0];

            for (String btn: buttons) {
                try {
                    if (qp.get(btn) != null) {
                        result.put(btn, (Boolean)qp.get(btn));
                    }
                } catch (Exception ex) {
                }
            }

            return result;
        }
        return null;
    } 
    
    
    /**
     * Get the cloud attachments url with generated token
     */
    @AuraEnabled
    public static String CloudAttachmentsUrl(Id quoteId) {
        
        List<ServerUrl__c> serverUrls = [SELECT ServerUrl__c FROM ServerUrl__c WHERE Name='AmazonCloudAttachmentIframe' LIMIT 1];
        if (serverUrls.size() == 1) {

            String url = serverUrls[0].ServerUrl__c;

            // Get the cloud url 
            String token = CPQ_CloudAttachment_RESTcall.getToken(quoteId);
            return url + '?token=' + token;
            
        }

        return '';
    }

    /**
     * Proxy to call the webservice
     */
    @AuraEnabled
    public static Boolean isIAMOrgOnQuoteWithSIMOrSTSProduct(Id qId, String quoteBillToLegalEntity) {
        return GlobalQ2CJSButtonUtility.isIAMOrgOnQuoteWithSIMOrSTSProduct(qId, quoteBillToLegalEntity);
    }


    /**
     * Proxt to call the get VAT webservice
     */
    @AuraEnabled
    public static  Response GetVAT(Id quoteId) {
        
        CPQQuoteService.Response vatResponse = CPQQuoteService.VATUpdate(quoteId);
        Response res = new Response(vatResponse.success, vatResponse.message);
        return res;
    }

    /**
     * Proxt to call the get TAX webservice
     */
    @AuraEnabled
    public static Response GetTAX(Id quoteId) {
        
        CPQQuoteService.Response taxResponse = CPQQuoteService.TaxUpdate(quoteId);
        Response res = new Response(taxResponse.success, taxResponse.message);

        return res;
    }


    /**
     * Get the cloud attachments url with generated token for project
     */
    @AuraEnabled
    public static String getProjectCloudAttachment(Id projectId) {
        //pse__Proj__c project = [SELECT ID, pse__Opportunity__c, pse__Opportunity__r.SBQQ__PrimaryQuote__c FROM pse__Proj__c WHERE Id = :projectid LIMIT 1];
        //String quoteId = project.pse__Opportunity__r.SBQQ__PrimaryQuote__c;
        List<ServerUrl__c> serverUrls = [SELECT ServerUrl__c FROM ServerUrl__c WHERE Name='AmazonCloudAttachmentIframe' LIMIT 1];
        
        if (serverUrls.size() == 1) {
            String url = serverUrls[0].ServerUrl__c;

            //String token = CPQ_CloudAttachment_RESTcall.getToken(quoteId);
            String token = CPQ_CloudAttachment_RESTcall.getToken(projectId);
            return url + '?token=' + token;
            
        }

        return '';
    }

    /**
     * Create Document generation batch
     */

    @AuraEnabled
    public static String generateDocument(Id quoteId, String selectedLanguage, String selectedLanguageText, String type) {

        SBQQ__Quote__c qte = [SELECT Id, Approved__c, Business_Unit__c,Language__c,Name FROM SBQQ__Quote__c WHERE Id =: quoteId];

        String templateName = 'Federal Quote';  
        Id templateId = BUbasedTemplateMap__c.getValues('Federal').Template_Id__c;
        String lang = 'en_US';

        if (selectedLanguage != 'Federal') {
            templateName = qte.Business_Unit__c;
            templateId = BUbasedTemplateMap__c.getValues(qte.Business_Unit__c).Template_Id__c;
            lang=selectedLanguage;
        }

        String qteName = qte.Name +'-'+ lang+'-'+DateTime.now();
        
        // update quote record
        qte.Language__c=selectedLanguageText;
        if(qte.Approved__c)
            qte.SBQQ__WatermarkShown__c = false;
        else
            qte.SBQQ__WatermarkShown__c = true;

        try {
            update qte;
            QuoteDocHelper.generateQuoteDocLineNumber(qte.Id);
        } catch (Exception ex) {
            System.debug('CPQQuoteController.generateDocument :: ex = ' + ex.getMessage());
        }

        try{
            // generate batch
            Id batchId;
            if (!Test.isRunningTest()) {
                if (type == 'esign') {
                    batchId = SBQQ.QuoteDocumentController.saveAndSendProposalForESignature(lang, quoteId, templateId, qteName, 'PDF', 'Default',  new List<Id>());
                } else {
                    batchId = SBQQ.QuoteDocumentController.saveProposal(lang, quoteId, templateId, qteName, 'PDF', 'Default', new List<Id>());
                }
            }

            return batchId;
        }
        catch(Exception e) {
            System.debug('CPQQuoteController.generateDocument :: ex = ' + e.getMessage());
            System.debug(e.getCause());
            System.debug(e.getLineNumber());
            System.debug(e.getStackTraceString());
            

            return null;
        }  
    }

    @AuraEnabled
    public static Map<String, String> checkGenerateStatus(Id batchId, Id quoteId) {

        BatchJob job = CPQQuoteController.getBatch(batchId);
        
        String batchStatus = job.Status;
        String docId ='';
        String message = '';
        String quoteDocId = '';
        String agreementId = '';

        if (batchStatus == 'Completed') {
            List<SBQQ__QuoteDocument__c> quoteDocs = [SELECT id, SBQQ__DocumentId__c, SBES__Agreement__c FROM SBQQ__QuoteDocument__c WHERE SBQQ__Quote__c =: quoteId  ORDER BY SBQQ__Version__c DESC LIMIT 1];
            if (quoteDocs.size() == 1) {
                SBQQ__QuoteDocument__c quoteDoc = quoteDocs[0];
                System.debug('quoteDoc = ' + quoteDoc);
                docId = quoteDoc.SBQQ__DocumentId__c;
                quoteDocId = quoteDoc.Id;
                if (quoteDoc.SBES__Agreement__c !=null) 
                    agreementId = quoteDoc.SBES__Agreement__c;
            }
        } else if (batchStatus == 'Failed') {
            message = 'Document generation failed due to: ' + job.ExtendedStatus;
        }

        Map<String, String> result = new Map<String, String>();
        result.put('batchStatus', batchStatus);
        result.put('docId', docId);
        result.put('quoteDocId', quoteDocId);
        result.put('agreementId', agreementId);
        result.put('message', message);

        return result;
    }
    
    public static BatchJob getBatch(Id batchId) {
        BatchJob job;
        if (Test.isRunningTest()) {
            job = new BatchJob('Completed', '');
        } else {
            AsyncApexJob j = [SELECT Id, Status,ExtendedStatus FROM AsyncApexJob WHERE Id =: batchId];
            job = new BatchJob(j.Status, j.ExtendedStatus);
        }
        return job;
    }
    
    public class BatchJob {
        String status;
        String extendedStatus;
        
        public BatchJob(String s, String e) {
            this.status = s;
            this.extendedStatus = e;
        }
    }
}