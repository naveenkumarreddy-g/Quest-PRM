/**
 * Test Class: QuestGenerateDocumentTest
 * Temp Test class with Q2C2 changes: QuoteDocTest
 */
public class QuestSendeSignatureController {
  
    public QuestSendeSignatureController(ApexPages.StandardController controller) {
        batchStatusBool = false;
        pollerBool = false;
        previewStatus=false;
        genbtnShow = false;
        quoteId  = ApexPages.CurrentPage().getparameters().get('id');  
        shippingcountry  = ApexPages.CurrentPage().getparameters().get('shippingcountry');
        shippingregion  = ApexPages.CurrentPage().getparameters().get('shippingregion');        
        system.debug('constructor: '+ quoteId);
        templateName ='Click Send to eSignature to know..';
        system.debug('standard constructor is calling');  
        setDefaultLanguage();
    }

    public String quoteId {get;set;}
    id templateId;
    public string lang, shippingcountry,shippingregion;
    public string templateName  {get;set;}
    List<id> documentIds = new List<id>();
    string qteName;
   
    
    public Boolean batchStatusBool {get;set;}
    public Boolean previewStatus {get;set;}
    public String batchStatus {get;set;}
    public Boolean genbtnShow {get;set;}
    Id batchId;
    public Boolean pollerBool {get;set;}
  
    public Id docId {get;set;} 
    public string url{get;set;}
    public string url2{get;set;}
    public id qteDocId;
    public string operation='';
    public Id agreeId{get;set;}  
    public string selectedLanguage {get;set;}
    public Map<String,string> languageMapping = new Map<string,string>(); 
     
    public void initialize(){
        system.debug('initialize is calling');
        if(quoteId!=null && quoteId != '' ){
            if(selectedLanguage != null && selectedLanguage != ''){
                SBQQ__Quote__c qte = [SELECT Id, Approved__c, SBQQ__WatermarkShown__c, Business_Unit__c,Language__c,Name FROM SBQQ__Quote__c WHERE Id =: quoteId];
                templateName = qte.Business_Unit__c;

                if(selectedLanguage != 'Federal'){
                    
                    templateId = BUbasedTemplateMap__c.getValues(qte.Business_Unit__c).Template_Id__c;
                    lang=selectedLanguage;
                } else {
                    templateName = 'Federal Quote';
                    templateId = BUbasedTemplateMap__c.getValues('Federal').Template_Id__c;
                    
                    lang='en_US';
                }                
                qteName = qte.Name +'-'+ lang+'-'+DateTime.now();    
                qte.Language__c=languageMapping.get(lang);
                
                //ITQTC-4905 LDW 10/7/19 can't just look at approval status because we could have bypassed approvals.  Approved__c looks at both the bypass approvals flag and 
                //			approval status.  If either one of those is approved the quote is approved.
                if(qte.Approved__c && qte.SBQQ__WatermarkShown__c == true)
                    qte.SBQQ__WatermarkShown__c = false;
                
                try{
                    update qte;
                    //Generate Quote Line number based on Show/Hide components
                	QuoteDocHelper.generateQuoteDocLineNumber(qte.Id);
                }
                catch(DmlException e) {
                    System.debug('The following exception has occurred: ' + e.getMessage());
                    ApexPages.addmessage(new ApexPages.message(ApexPages.severity.INFO,'Document eSignature status is: '+e.getMessage()+'!'));
                }
            }
            else 
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Language is required!'));
        }
    }

    public List<SelectOption> getlangValues(){
        List<SelectOption> options = new List<SelectOption>();
        for (QuoteDocLanguageMap__mdt langMap : [Select LanguageDisplayValue__c,SFDCLanguageCode__c from QuoteDocLanguageMap__mdt]) {
            options.add(new SelectOption(langMap.SFDCLanguageCode__c,langMap.LanguageDisplayValue__c));
            languageMapping.put(langMap.SFDCLanguageCode__c,langMap.LanguageDisplayValue__c);
            if(langMap.LanguageDisplayValue__c == 'English - United States' && (selectedLanguage == '' || selectedLanguage == null))
                selectedLanguage = langMap.SFDCLanguageCode__c;
        }        
        return options;        
    }

    public void genAndSend() {
        operation='Send';
        initialize();
        system.debug('genand send is calling');
        batchStatusBool = true;
        genbtnShow=true;
        if (!Test.isRunningTest())
        	batchId = SBQQ.QuoteDocumentController.saveAndSendProposalForESignature(lang, quoteId, templateId, qteName, 'PDF', 'Default', documentIds);
        //batchId = SBQQ.QuoteDocumentController.saveProposal(lang, quoteId, templateId, qteName, 'PDF', 'Default', documentIds);
        
        System.debug('Generated Job ID 1: ' + batchId);
        System.debug('Generated Document ID:'+ documentIds);
        documentIds.add(quoteId);
        checkBatchStatus();
    }
  
    public void checkBatchStatus() {
        System.debug('check batch status is calling');
               AsyncApexJob job ;//= new AsyncApexJob();
        if(batchId != null)
            job = [SELECT Id, Status, ExtendedStatus FROM AsyncApexJob WHERE Id =: batchId];
        if(job != null)
        	batchStatus = job.Status;
        if(batchStatus == 'Completed') {
       
            SBQQ__QuoteDocument__c sQD = [select id,name,SBQQ__Version__c,SBQQ__AttachmentId__c,SBES__Agreement__c,SBQQ__DocumentId__c from    SBQQ__QuoteDocument__c where SBQQ__Quote__c =: quoteId  order by SBQQ__Version__c desc limit 1];
            docId = sQD.SBQQ__DocumentId__c;

            System.debug('QuestPreviewDocumentController.checkBatchStatus :: QuoteId = ' + quoteId );
            System.debug('QuestPreviewDocumentController.checkBatchStatus :: sQD = ' + sQD );

            if (docId != null) {
                pollerBool = false; previewStatus = true;
                system.debug('document id is: '+ docId);    
                url = 'servlet/servlet.FileDownload?file='+docId;
                url2 = sQD.Id;
                system.debug('redirect url is:'+url);
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.INFO,'Document eSignature status is completed!'));
                agreeId = sQD.SBES__Agreement__c;
            } else {
                pollerBool = true;
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.INFO,'Document Generation Complete: Loading preview'));
            }
       
        } else if(batchStatus == 'Failed'){
            system.debug('Generation failed');
            ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.FATAL,'Document eSignature status is Failed due to '+job.ExtendedStatus));
            pollerBool = false;previewStatus = true;genbtnShow=false;
        } else {
            pollerBool = true;
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.INFO,'Document eSignature status is: '+batchStatus+'!'));
        }
    }

    public void updateQuoteStatus(){
 /*       try {
            SBQQ__Quote__c qte = [SELECT Id, Business_Unit__c,Language__c,Name,SBQQ__Status__c FROM SBQQ__Quote__c WHERE Id =: quoteId];
            qte.SBQQ__Status__c='3 - Sent to Customer';
            update qte;
        } catch(DmlException e) {
            System.debug('The following exception has occurred: ' + e.getMessage());
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.INFO,'Document eSignature status is: '+e.getMessage()+'!'));
        }  
*/
    }
    public void setDefaultLanguage(){
        system.debug('setDefaultLanguage is called');
        if(shippingregion == 'APJ'){
            if(shippingcountry == 'China')
                selectedLanguage = 'zh_CN';
            else if(shippingcountry == 'Japan')
                selectedLanguage = 'ja';
            else
                selectedLanguage = 'en_MY';                
        }
        else if(shippingregion == 'EMEA'){
            if(shippingcountry == 'France')
                selectedLanguage = 'fr';
            else if(shippingcountry == 'Germany')
                selectedLanguage = 'de';
            else if(shippingcountry == 'Italy')
                selectedLanguage = 'it';
            else if(shippingcountry == 'Spain')
                selectedLanguage = 'es';
            else
                selectedLanguage = 'en_GB';                
        }
        else if(shippingregion == 'NAM'){
            if(shippingcountry == 'Canada')
                selectedLanguage = 'en_CA';
            else
                selectedLanguage = 'en_US';              
        }
        else if(shippingregion == 'LATAM'){
            if(shippingcountry == 'Brazil')
                selectedLanguage = 'pt_BR';
            else if(shippingcountry == 'Mexico')
                selectedLanguage = 'es_MX';     
            else
            	selectedLanguage = 'es_MX';
        }
        else {}     
        system.debug('selected language from default logic: '+ selectedLanguage);
    }

    public PageReference goBacktoAgreement(){
        PageReference pageRef = new PageReference('/'+agreeId);
        pageRef.setRedirect(true);
        system.debug('pagereference: '+ pageRef);
        return pageRef;
    }
    public PageReference goBacktoQuote(){
        PageReference pageRef = new PageReference('/'+quoteId);
        pageRef.setRedirect(true);
        system.debug('pagereference: '+ pageRef);
        return pageRef;
    }
      
}