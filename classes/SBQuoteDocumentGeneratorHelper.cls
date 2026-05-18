global class SBQuoteDocumentGeneratorHelper {
    
    global static String JOB_STATUS_DRAFT = 'DRAFT';
    global static String JOB_STATUS_INPROGRESS = 'IN PROGRESS';
    global static String JOB_STATUS_SUCCESS = 'SUCCESS';
    global static String JOB_STATUS_ERROR = 'ERROR';
    global static String JOB_STATUS_IGNORED = 'IGNORED';
    global static Map<String, String> countryNameToLang = new Map<String, String>{
        'Canada' => 'English - Canadian',
        'Germany' => 'German - Germany',
        'Austria' => 'German - Germany',
        'France' => 'French - France',
        'Italy' => 'Italian - Italy',
        'Spain' => 'Spanish - Spain',
        'Federal' => 'English - Federal Quote',
        'United States' => 'English - United States'
    };
    global static String DEFAULT_LANGUAGE = 'English - EMEA';
    global static Map<String, String> mapConstants = SBSettingsHelper.fetchSBConstant('QUOTE_DOCUMENT');
        
    global static void runGenerateBatch(){
        SBQuoteDocumentGeneratorBatch batch = new SBQuoteDocumentGeneratorBatch();
        Database.executeBatch(batch, 3);
    }
    
    global static void updateSBQuoteDocGenReqWithData(List<SB_Quote_Doc_Generate_Req__c> reqs){
        Map<String,string> languageMapping = new Map<string,string>(); 
        Map<String,string> languageMappingReverse = new Map<string,string>(); 
        for(QuoteDocLanguageMap__mdt langMap : [Select LanguageDisplayValue__c,SFDCLanguageCode__c from QuoteDocLanguageMap__mdt]){
            languageMapping.put(langMap.SFDCLanguageCode__c,langMap.LanguageDisplayValue__c);
            languageMappingReverse.put(langMap.LanguageDisplayValue__c, langMap.SFDCLanguageCode__c);
        }      
        List<String> quoteNumbers = new List<String>();
        List<String> quoteIds = new List<String>();
        for(SB_Quote_Doc_Generate_Req__c req: reqs){
            if(String.isBlank(req.Quote__c) && String.isNotBlank(req.Quote_Number__c)){
                quoteNumbers.add(req.Quote_Number__c);
            }
            if(String.isNotBlank(req.Quote__c)){
                quoteIds.add(req.Quote__c);
            }
        }
        Map<String, SBQQ__Quote__c> quoteNumberToId = new Map<String, SBQQ__Quote__c>();
        Map<String, SBQQ__Quote__c> quoteIdToQuote = new Map<String, SBQQ__Quote__c>();
        if(quoteNumbers.size() > 0){
            List<SBQQ__Quote__c> quotes = [SELECT Id, Name, Bill_To_Location__r.Country__r.Name, BillToLegalEntity__c  FROM SBQQ__Quote__c WHERE Name IN :quoteNumbers];
            for(SBQQ__Quote__c qt: quotes){
                quoteNumberToId.put(qt.Name, qt);
            }
        }
        if(quoteIds.size() > 0){
            List<SBQQ__Quote__c> quotes = [SELECT Id, Name, Bill_To_Location__r.Country__r.Name, BillToLegalEntity__c  FROM SBQQ__Quote__c WHERE Id IN :quoteIds];
            for(SBQQ__Quote__c qt: quotes){
                quoteIdToQuote.put(qt.Id, qt);
            }
        }
        for(SB_Quote_Doc_Generate_Req__c req: reqs){
            if(String.isBlank(req.Quote__c) && String.isNotBlank(req.Quote_Number__c) &&
              quoteNumberToId.containsKey(req.Quote_Number__c)){
                  req.Quote__c = quoteNumberToId.get(req.Quote_Number__c).Id;
            }
            String countryName = '';
            if(quoteNumberToId.containsKey(req.Quote_Number__c)){
                SBQQ__Quote__c qtLocal = quoteNumberToId.get(req.Quote_Number__c);
                countryName = qtLocal.Bill_To_Location__r.Country__r.Name;
                if(String.isNotBlank(qtLocal.BillToLegalEntity__c) && qtLocal.BillToLegalEntity__c.contains('Public Sector')){
                    countryName = 'Federal';
                }
            }else if(String.isNotBlank(req.Quote__c) && quoteIdToQuote.containsKey(req.Quote__c)){
                SBQQ__Quote__c qtLocal = quoteIdToQuote.get(req.Quote__c);
                countryName = qtLocal.Bill_To_Location__r.Country__r.Name;
                if(String.isNotBlank(qtLocal.BillToLegalEntity__c) && qtLocal.BillToLegalEntity__c.contains('Public Sector')){
                    countryName = 'Federal';
                }
            }
            if(String.isNotBlank(countryName) && countryNameToLang.containsKey(countryName)){
                req.Language__c = countryNameToLang.get(countryName);
            }else{
                req.Language__c = DEFAULT_LANGUAGE;
            }
            if(String.isNotBlank(req.Language__c)){
                String languageCode = languageMappingReverse.get(req.Language__c);
                if(String.isBlank(req.SFDC_Language_Code__c) || req.SFDC_Language_Code__c != languageCode){
                    req.SFDC_Language_Code__c = languageCode;
                }
            }
        }
    }
    
    /*
    global static void scheduleDocGenertorReqCheck(){
        List<CronTrigger> cronTriggers = [SELECT Id, NextFireTime FROM CronTrigger WHERE CronJobDetail.Name = 'SBQuoteDocGenerateReqStatusCheck'];
        Boolean shouldSchedule = true;
        if(cronTriggers.size() > 0){
            for(CronTrigger crontrigger: cronTriggers){
                if(cronTrigger.NextFireTime > DateTime.now() && shouldSchedule){
                    shouldSchedule = false;
                }else{
                    System.abortJob(crontrigger.Id);
                }
            }
        }
        if(shouldSchedule){
            Datetime sysTime = System.now();
            sysTime = sysTime.addMinutes(5);
            String chron_exp = '' + sysTime.second() + ' ' + sysTime.minute() + ' ' + sysTime.hour() + ' ' + sysTime.day() + ' ' + sysTime.month() + ' ? ' + sysTime.year();
            System.schedule('SBQuoteDocGenerateReqStatusCheck',chron_exp, new SBQuoteDocGenerateReqStatusCheck());
        }
    }
    */
    
    global static Set<String> updateTaxAndVat(List<SB_Quote_Doc_Generate_Req__c> reqs){
        
        String qiUserId = '';
        List<User> qiUser = [SELECT Id FROM User WHERE Full_Name__c = 'Quest Integration'];
        if(qiUser.size() > 0){
            qiUserId = qiUser.get(0).Id;
        }
        Map<String, String> reqIdToError = new Map<String, String>();
        
        List<String> ownerNamesToBeSkipped = new List<String>();
        if(mapConstants.containsKey('QD_QUEST_SKIP_QUOTE_OWNERS')){
            try{
                String namesLocal = mapConstants.get('QD_QUEST_SKIP_QUOTE_OWNERS');
                if(String.isNotBlank(namesLocal)){
                    ownerNamesToBeSkipped = namesLocal.split(',');
                }
            }catch(Exception e){}
        }
        
        //Get all Vat Responses
        Map<String, VatApi.Response> quoteIdToVatResponse = new Map<String, VatApi.Response>();
        for(SB_Quote_Doc_Generate_Req__c req: reqs){
            if(String.isNotBlank(req.Quote__c) && 
               (req.Quote__r.SBQQ__Status__c == 'Draft' || (String.isNotBlank(qiUserId) && req.Quote__r.Bypass_Approval_User__c == qiUserId))
              ){
                  try{
                      VatApi vatapi = new VatApi();
                        VatApi.Response res = vatapi.getVatByQuoteId(req.Quote__c);
                        quoteIdToVatResponse.put(req.Quote__c, res);
                  }catch(Exception e){
                      reqIdToError.put(req.Id, 'Unable to get VAT: '+e.getMessage()+' - '+e.getLineNumber());
                  }
            }
        }
        System.debug('quoteIdToVatResponse: '+quoteIdToVatResponse);
        
        //Get all Tax Responses
        Map<String, TaxApi.Response> quoteIdToTaxResponse = new Map<String, TaxApi.Response>();
        for(SB_Quote_Doc_Generate_Req__c req: reqs){
            if(String.isNotBlank(req.Quote__c) && 
               (req.Quote__r.SBQQ__Status__c == 'Draft' || (String.isNotBlank(qiUserId) && req.Quote__r.Bypass_Approval_User__c == qiUserId))
              ){
                  try{
                    TaxApi taxapi = new TaxApi();
                    TaxApi.Response res = taxapi.getTaxByQuoteId(req.Quote__c);
                    quoteIdToTaxResponse.put(req.Quote__c, res);
                  }catch(Exception e){
                      reqIdToError.put(req.Id, 'Unable to get VAT: '+e.getMessage()+' - '+e.getLineNumber());
                  }
            }
        }
        System.debug('quoteIdToTaxResponse: '+quoteIdToTaxResponse);
        
        List<SB_Quote_Doc_Generate_Req__c> reqsToBeUpDated = new List<SB_Quote_Doc_Generate_Req__c>();
        Map<String, SBQQ__Quote__c> quotesToBeUpdated = new Map<String, SBQQ__Quote__c>();
        Map<String, SBQQ__QuoteLine__c> quoteLinesToBeUpdated = new Map<String, SBQQ__QuoteLine__c>();
        Set<String> successReqIds = new Set<String>();
        //For each request, update Vat n Tax info on Quotes n QuotesLines
        for(SB_Quote_Doc_Generate_Req__c req: reqs){
            String errorMessage = reqIdToError.containsKey(req.Id) ? reqIdToError.get(req.Id) : '';
            Boolean shouldIgnore = false;
            //Skip quotes with end date prior to feb 1
            Date skipDatePrior = Date.newInstance(2021, 2, 1);
            if((String.isNotBlank(req.Quote__r.Owner_Name__c) && ownerNamesToBeSkipped.contains(req.Quote__r.Owner_Name__c)) || 
              (String.isNotBlank(req.Quote__r.Owner.Name) &&  ownerNamesToBeSkipped.contains(req.Quote__r.Owner.Name))){
                errorMessage = 'Quest Integration Owned Quote';
                shouldIgnore = true;
            }else if(req.Quote__r.Effective_Through_End_Date__c != null && req.Quote__r.Effective_Through_End_Date__c < skipDatePrior){
                errorMessage = 'Effective Through End Date Prior to Feb 1';
                shouldIgnore = true;
            }
            
            if(String.isNotBlank(req.Quote__c) &&
               (req.Quote__r.SBQQ__Status__c == 'Draft' || (String.isNotBlank(qiUserId) && req.Quote__r.Bypass_Approval_User__c == qiUserId))
               && String.isBlank(errorMessage)){
                if((quoteIdToVatResponse.containsKey(req.Quote__c) || req.Ignore_VAT_Errors__c) && 
                  (quoteIdToTaxResponse.containsKey(req.Quote__c) || req.Ignore_TAX_Errors__c)){
                    VatApi.Response vatRes = quoteIdToVatResponse.get(req.Quote__c);
                    if ((vatRes != null && vatRes.success == true) || req.Ignore_VAT_Errors__c) {
                        if ((vatRes != null && vatRes.data != null && vatRes.data.VAT != null && vatRes.data.VAT.size() != 0) || 
                           req.Ignore_VAT_Errors__c) {
                            String vat = (vatRes != null && vatRes.data != null && vatRes.data.VAT != null && vatRes.data.VAT.size() != 0) ? vatRes.data.VAT[0] : null;
                            SBQQ__Quote__c q = null;
                            TaxApi.Response taxRes = quoteIdToTaxResponse.get(req.Quote__c);
                            if (taxRes != null && taxRes.quote != null) {
                                q = taxRes.quote;
                            }
                            if(q != null){
                                if (taxRes.quoteLines != null && taxRes.quoteLines.size() > 0) {
                                    for(SBQQ__QuoteLine__c ql: taxRes.quoteLines){
                                        quoteLinesToBeUpdated.put(ql.Id, ql);
                                    }
                                }
                                if(String.isBlank(q.VAT_Registration_Number__c) && vat != null){
                                    q.VAT_Registration_Number__c = vat;
                                }
                                if(String.isBlank(q.VAT_Registration__c) && vat != null){
                                    q.VAT_Registration__c = vat;
                                }
                                q.Language__c = req.Language__c;
                                q.SBQQ__WatermarkShown__c = false;
                                q.SBQQ__Status__c = GlobalConstant.QUOTE_STATUS_APPROVED_BY_MNGMT;
                                q.ApprovalStatus__c = 'Approved';
                                q.Language__c = req.Language__c;
                                if(String.isNotBlank(qiUserId)){
                                    q.Bypass_Approval_User__c = qiUserId;
                                }
                                quotesToBeUpdated.put(q.Id, q);
                                successReqIds.add(req.Id);
                            }else if(req.Ignore_TAX_Errors__c){
                                successReqIds.add(req.Id);
                            }else{
                                errorMessage = 'Tax information could not be saved.';
                            }
                            
                        } else {
                            errorMessage = 'A VAT registration number could not be found.';
                        }
                    } else {
                        errorMessage = vatRes.error != null ? vatRes.error : 'A VAT registration number could not be found.';
                    }   
                      
                }else if(!quoteIdToVatResponse.containsKey(req.Quote__c)){
                    errorMessage = 'Unable to update TAX';
                }else{
                    errorMessage = 'Unable to update VAT';
                }
            }else if(req.Quote__r.SBQQ__Status__c != 'Draft' && String.isBlank(errorMessage)){
                shouldIgnore = true;
                errorMessage = 'Quote is not in Draft Status';
            }else if(String.isBlank(errorMessage)){
                errorMessage = 'No Quote Found';
            }
            System.debug('errorMessage: '+errorMessage);
            if(String.isNotBlank(errorMessage)){
                reqsToBeUpDated.add(new SB_Quote_Doc_Generate_Req__c(
                    Id = req.Id,
                    Doc_Generator_Job_Status__c = shouldIgnore ? JOB_STATUS_IGNORED : JOB_STATUS_ERROR,
                    Doc_Generator_Job_Message__c = errorMessage,
                    Process_Date__c = DateTime.now()
                ));
            }
        }
        SBQQ.TriggerControl.disable();
        executionflowutility.doNotFireQuoteTrigger = true;
        if(quotesToBeUpdated.values().size() > 0){
            update quotesToBeUpdated.values();
        }
        if(quoteLinesToBeUpdated.values().size() > 0){
            update quoteLinesToBeUpdated.values();
        }
        if(reqsToBeUpDated.size() > 0){
            update reqsToBeUpDated;
        }
        executionflowutility.doNotFireQuoteTrigger = false;
        SBQQ.TriggerControl.enable();
        return successReqIds;
    }
    
    global static void generateQuoteDocumentForReqs(List<String> reqIds){
        List<SB_Quote_Doc_Generate_Req__c> reqs = [SELECT Id, Quote__c, SFDC_Language_Code__c, Language__c FROM SB_Quote_Doc_Generate_Req__c 
                                                  WHERE Id IN :reqIds];
        for(SB_Quote_Doc_Generate_Req__c req: reqs){
            generateQuoteDocumentForQuote(req.Id, req.Quote__c, req.SFDC_Language_Code__c);
        }
    }
    
    global static void generateQuoteDocumentForQuote(String quoteDocGenerateReqId, String quoteId, String language){
        List<SBQQ__Quote__c> quotes = [SELECT Id, SBQQ__Status__c, Name, Business_Unit__c FROM SBQQ__Quote__c WHERE Id = :quoteId];
        SB_Quote_Doc_Generate_Req__c req = null;
        if(String.isNotBlank(quoteDocGenerateReqId)){
            req = [SELECT Id, Doc_Generator_Job_Status__c, Doc_Generator_Job_Message__c, Doc_Generator_Job_Id__c 
                   FROM SB_Quote_Doc_Generate_Req__c WHERE Id = :quoteDocGenerateReqId LIMIT 1];
        }
        if(quotes.size() > 0){
            SBQQ__Quote__c quote = quotes.get(0);
            String templateId = '';
            if (language != 'Federal') {
                templateId = BUbasedTemplateMap__c.getValues(quote.Business_Unit__c).Template_Id__c;
            } else {
                templateId = BUbasedTemplateMap__c.getValues('Federal').Template_Id__c;
            }
            String qteName = quote.Name +'-'+ language +'-'+DateTime.now();  
            String jobId = generateQuoteProposal(quote.Id, templateId, qteName, language);
            if(req != null){
                req.Doc_Generator_Job_Status__c = JOB_STATUS_INPROGRESS;
                req.Doc_Generator_Job_Id__c = jobId;
            }
        }else if(req != null){
            req.Doc_Generator_Job_Status__c = JOB_STATUS_ERROR;
            req.Doc_Generator_Job_Message__c = 'No valid quotes found';
        }
        if(req != null){
            update req;
        }
    }
    
    global static String generateQuoteProposal(String quoteId, String templateId, String qteName, String lang){
        List<Id> documentIds = new List<Id>();
        String jobId;
        if(!Test.isRunningTest()){
            jobId = SBQQ.QuoteDocumentController.saveProposal(lang, quoteId, templateId, qteName, 'PDF', 'Default', documentIds);
        }else{
           List<AsyncApexJob> jobs  =  [SELECT Id, Status,ExtendedStatus FROM AsyncApexJob ORDER BY CREATEDDATE DESC LIMIT 1];
            jobId  = '';
            if(!jobs.isEmpty()){
                 jobId = jobs[0].Id;
            }
           
        }
        System.debug('Generated Job ID 1: ' + jobId);
        System.debug('Generated Document ID:'+ documentIds);
        documentIds.add(quoteId);
        return jobId;
    }
    
}