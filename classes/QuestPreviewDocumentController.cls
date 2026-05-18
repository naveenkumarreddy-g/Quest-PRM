public class QuestPreviewDocumentController {
  //Test Class: QuestGenerateDocumentTest
  //Temp Test class with Q2C2 changes: QuoteDocTest
    //Gokulnath K , 11-03-2019 , for Preview Document custom process
    public QuestPreviewDocumentController(ApexPages.StandardController controller) {
        batchStatusBool = false;
        pollerBool = false;
        previewStatus=false;
        genbtnShow = false;
        batchStatus='';
        quoteId  = ApexPages.CurrentPage().getparameters().get('id');
        shippingcountry  = ApexPages.CurrentPage().getparameters().get('shippingcountry');
        shippingregion  = ApexPages.CurrentPage().getparameters().get('shippingregion');
        templateName ='Click Generate...';
        system.debug('standard constructor is calling');
        setDefaultLanguage();
    }

    public String quoteId {get;set;}
    public id templateId;
    public string lang, shippingcountry,shippingregion;
    public string templateName  {get;set;}
    List<id> documentIds = new List<id>();
    string qteName;
   
    
    public Boolean batchStatusBool {get;set;}
    public Boolean previewStatus {get;set;}
    public String batchStatus {get;set;}
    public Boolean genbtnShow {get;set;}
    public Id batchId;
    public Boolean pollerBool {get;set;}
  
    public Id docId {get;set;} 
    public string url{get;set;}
    public string url2{get;set;}
    public id qteDocId;
    public string operation='';
    public string selectedLanguage {get;set;}
    public Map<String,string> languageMapping = new Map<string,string>(); 
    
    public void initialize() {
        System.debug('initialize is calling');

        if (quoteId!=null) {
            if (selectedLanguage != null && selectedLanguage != '') {

                SBQQ__Quote__c qte = [SELECT Id, Approved__c, Business_Unit__c,Language__c,Name FROM SBQQ__Quote__c WHERE Id =: quoteId];
                templateName = qte.Business_Unit__c;
				
                if (selectedLanguage != 'Federal') {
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
                if(qte.Approved__c)
                    qte.SBQQ__WatermarkShown__c = false;
                else
                    qte.SBQQ__WatermarkShown__c = true;
                try{                
                    update qte;
                    //Generate Quote Line number based on Show/Hide components
                    QuoteDocHelper.generateQuoteDocLineNumber(qte.Id);
                }
                catch(DmlException e) {
                    System.debug('The following exception has occurred: ' + e.getMessage());
                    ApexPages.addmessage(new ApexPages.message(ApexPages.severity.INFO,'Document Generation status is: '+e.getMessage()+'!'));
                }                    
            }else { 
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Language is required!'));
            }
        }
    }

    public List<SelectOption> getlangValues(){
		List<SelectOption> options = new List<SelectOption>();
        for(QuoteDocLanguageMap__mdt langMap : [Select LanguageDisplayValue__c,SFDCLanguageCode__c from QuoteDocLanguageMap__mdt]){
            options.add(new SelectOption(langMap.SFDCLanguageCode__c,langMap.LanguageDisplayValue__c));
            languageMapping.put(langMap.SFDCLanguageCode__c,langMap.LanguageDisplayValue__c);
            
            if(langMap.LanguageDisplayValue__c == 'English - United States' && (selectedLanguage == '' || selectedLanguage == null))
                selectedLanguage = langMap.SFDCLanguageCode__c;
        }        
		return options;        
    }

    public void genAndPreview() {
        operation='Preview';
        initialize();

        system.debug('genAndPreview  is calling');
        batchStatusBool = true;
        genbtnShow=true;
		if (!Test.isRunningTest())
        	batchId = SBQQ.QuoteDocumentController.saveProposal(lang, quoteId, templateId, qteName, 'PDF', 'Default', documentIds);
        System.debug('Generated Job ID 1: ' + batchId);
        System.debug('Generated Document ID:'+ documentIds);

        documentIds.add(quoteId);
        checkBatchStatus();
    }

    public void checkBatchStatus() {
        system.debug('check batch status is calling');
        AsyncApexJob job ;//= new AsyncApexJob();
        if(batchId != null)
        	 job = [SELECT Id, Status,ExtendedStatus FROM AsyncApexJob WHERE Id =: batchId];
        system.debug('Job details: '+job);
        if(job != null)
        	batchStatus = job.Status;
     //   if (!Test.isRunningTest())
        if(batchStatus == 'Completed') {
            
            SBQQ__QuoteDocument__c sQD = [select id,name,SBQQ__Version__c,SBQQ__AttachmentId__c,SBES__Agreement__c, SBQQ__DocumentId__c from SBQQ__QuoteDocument__c where SBQQ__Quote__c =: quoteId  order by SBQQ__Version__c desc limit 1];
            docId = sQD.SBQQ__DocumentId__c;
            System.debug('QuestPreviewDocumentController.checkBatchStatus :: QuoteId = ' + quoteId );
            System.debug('QuestPreviewDocumentController.checkBatchStatus :: sQD = ' + sQD );
            if (docId != null) {
                pollerBool = false; previewStatus = true;
                system.debug('document id is: '+ docId);    
                url = 'servlet/servlet.FileDownload?file='+docId;
                url2 = sQD.Id;
                System.debug('redirect url is:'+url);
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.INFO,'Document Generation Complete'));
            } else {
                pollerBool = true;
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.INFO,'Document Generation Complete: Loading preview'));
            }
        }
        else if(batchStatus == 'Failed'){
            system.debug('Generation failed');
            ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.FATAL,'Document Generation Failed due to '+job.ExtendedStatus));
            pollerBool = false;previewStatus = true;genbtnShow=false;
        }
        else {
            pollerBool = true;
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.INFO,'Document Generation is: '+batchStatus+'!'));
        }
    }
    
    public PageReference goBacktoQuote(){
        PageReference pageRef = new PageReference('/'+quoteId);
        pageRef.setRedirect(true);
            system.debug('pagereference: '+ pageRef);
        return pageRef;
    }
    public void setDefaultLanguage(){
        system.debug('setDefaultLanguage is called');
    /*   if (Test.isRunningTest()){
            shippingregion = 'NAM';
            shippingcountry = 'Canada';
        }
	*/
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
    public void HideAndClose(){      
   /*     try {        
            SBQQ__QuoteDocument__c qteDocumentDel = [SELECT Id, Name FROM 	SBQQ__QuoteDocument__c WHERE Id =: url2];
            Document documentDel = [SELECT Id, Name FROM 	Document WHERE Id =: docId];

            if(qteDocumentDel.Id != null)    {
                delete qteDocumentDel;
                system.debug('Delete Quote Document: '+url2);
            }
            if(documentDel.Id != null){
                delete documentDel;
                system.debug('Delete Document : '+docId);
            }

        } catch (DmlException e) {
            System.debug('exception is:'+e);
        }
*/
        
    }
}