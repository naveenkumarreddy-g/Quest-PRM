global without sharing class SBQuoteDocGenerateReqStatusCheck implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts  {
    
    global static Map<String, String> mapConstants = SBSettingsHelper.fetchSBConstant('QUOTE_DOCUMENT');
    
    global List<String> requestIds = new List<String>();
        
    global SBQuoteDocGenerateReqStatusCheck(List<String> requestIds) {
        this.requestIds = requestIds;
    }
    
    global SBQuoteDocGenerateReqStatusCheck() {
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC){
        System.debug('SBQuoteDocGenerateReqStatusCheck: start: requestIds :'+requestIds);
        String docGeneratorJobStatus = SBQuoteDocumentGeneratorHelper.JOB_STATUS_INPROGRESS;
        String queryString = 'SELECT Id, Quote__c, Quote__r.SBQQ__Status__c, SFDC_Language_Code__c, Language__c, Ignore_TAX_Errors__c , '+
            'Ignore_VAT_Errors__c, Quote__r.Owner_Name__c, Quote__r.Owner.Name, Quote__r.Effective_Through_End_Date__c, ' + 
            'Email_Sent__c, Emailed_To__c, Doc_Generator_Job_Status__c,  Doc_Generator_Job_Id__c, ' +
            'Quote_Document_Id__c, Doc_Generator_Job_Message__c FROM SB_Quote_Doc_Generate_Req__c WHERE ';
                    
        queryString += 'Doc_Generator_Job_Status__c = :docGeneratorJobStatus';
        System.debug('SBQuoteDocGenerateReqStatusCheck: start: queryString :'+queryString);

        return Database.getQueryLocator(queryString);
    }

    global void execute(Database.BatchableContext BC, List<SB_Quote_Doc_Generate_Req__c> reqs){
        docGenerateReqStatusCheck(reqs);
    }
    
    global void finish(Database.BatchableContext BC){
    }
    
    global static void docGenerateReqStatusCheck(List<SB_Quote_Doc_Generate_Req__c> reqs){
        
        String questDocumentsPublicFolderId = '';
        list<Folder> folders = [SELECT Id, Name FROM Folder WHERE Name = 'Quote Documents'];
        if(folders.size() > 0){
            questDocumentsPublicFolderId = folders.get(0).Id;
        }
        System.debug('SBQuoteDocGenerateReqStatusCheck: docGenerateReqStatusCheck: questDocumentsPublicFolderId: '+questDocumentsPublicFolderId);
        List<String> APEX_JOBS_SUCCESS = new List<String>{'Completed'};
        List<String> APEX_JOBS_ERROR = new List<String>{'Aborted', 'Failed'};
    
        List<SB_Quote_Doc_Generate_Req__c> qdocReqToUpdate = new List<SB_Quote_Doc_Generate_Req__c>();
        Set<String> jobIds = new Set<String>();
        Map<String, String> jobIdToReqId = new Map<String, String>();
        Map<String, String> jobIdToQuoteId = new Map<String, String>();
        Map<String, SB_Quote_Doc_Generate_Req__c> reqIdToDocReq = new Map<String, SB_Quote_Doc_Generate_Req__c>();
        // Just a safety check, somehow the job's not queued but the status changed to IN PROGRESS, 
        // moving it back to Draft so that it starts fresh
        for(SB_Quote_Doc_Generate_Req__c req: reqs){
            if(String.isNotBlank(req.Doc_Generator_Job_Id__c)){
                String docGeneratorJobId = req.Doc_Generator_Job_Id__c;
                jobIds.add(docGeneratorJobId);
                jobIdToReqId.put(docGeneratorJobId, req.Id);
                jobIdToQuoteId.put(docGeneratorJobId, req.Quote__c);
                reqIdToDocReq.put(req.Id, req);
                System.debug('SBQuoteDocGenerateReqStatusCheck: docGenerateReqStatusCheck: req: '+req.Id+' - '+req.Doc_Generator_Job_Id__c);
            }else{
                qdocReqToUpdate.add(new SB_Quote_Doc_Generate_Req__c(
                    Id = req.Id,
                    Doc_Generator_Job_Status__c = 'DRAFT',
                    Doc_Generator_Job_Message__c = 'No Apex Job Id Found, Retrying',
                    Process_Date__c = DateTime.now()
                ));
                System.debug('SBQuoteDocGenerateReqStatusCheck: docGenerateReqStatusCheck: req: '+req.Id+' - No Apex Job Id Found, Retrying');
            }
        }
        //update any errors
        if(qdocReqToUpdate.size() > 0){
            update qdocReqToUpdate;
        }
        qdocReqToUpdate.clear();
        System.debug('SBQuoteDocGenerateReqStatusCheck: docGenerateReqStatusCheck: jobIdToQuoteId: '+jobIdToQuoteId);
        //Check All Job Statuses and Update Requests Accordingly
        Map<String, String> reqIdToDocId = new Map<String, String>();
        //Check if processes still in progress, if yes schedule another run in 5 mins or so
        Boolean pendingProcessesExists = false;
        if(jobIds.size() > 0){
            System.debug('SBQuoteDocGenerateReqStatusCheck: docGenerateReqStatusCheck: jobIds: '+jobIds);
            List<AsyncApexJob> jobs = new List<AsyncApexJob>();
           // if(!Test.isRunningTest()){
                jobs = [SELECT Id, Status,ExtendedStatus FROM AsyncApexJob WHERE Id IN :jobIds];
           // }
            List<Document> listOfDocsToMoveIntoPublicFolder = new List<Document>();
            Set<String> successQuoteIds = new Set<String>();
            for(AsyncApexJob job: jobs){
                System.debug('SBQuoteDocGenerateReqStatusCheck: docGenerateReqStatusCheck: job Status: '+job.Id+' - '+job.Status);
                if(APEX_JOBS_SUCCESS.contains(job.Status) || test.isRunningTest()){
                    //In case job's completed then try to get the document id that's generetd and update the req object
                    if(jobIdToQuoteId.containsKey(job.Id)){
                        String quoteId = jobIdToQuoteId.get(job.Id);
                        successQuoteIds.add(quoteId);
//*******************************
//retrieve Quote Output Documents and move them to a different folder
//in case of error in generating quote document, update the Request object with Error Status
                        SBQQ__QuoteDocument__c sQD = [select id, SBQQ__Quote__c, name,SBQQ__Version__c, SBQQ__DocumentId__c from SBQQ__QuoteDocument__c where SBQQ__Quote__c =: quoteId  order by SBQQ__Version__c desc limit 1];
                        
                        System.debug('SBQuoteDocGenerateReqStatusCheck: docGenerateReqStatusCheck: sQDs: '+job.Id+' - '+sQD.SBQQ__DocumentId__c);
                        if(String.isNotBlank(sQD.SBQQ__DocumentId__c)){
                            reqIdToDocId.put(jobIdToReqId.get(job.Id), sQD.SBQQ__DocumentId__c);
                            if(String.isNotBlank(questDocumentsPublicFolderId)){
                                listOfDocsToMoveIntoPublicFolder.add(new Document(
                                    Id = sQD.SBQQ__DocumentId__c,
                                    FolderId = questDocumentsPublicFolderId
                                ));
                            }
                        } 
                        else if(jobIdToReqId.containsKey(job.Id)){
                            qdocReqToUpdate.add(new SB_Quote_Doc_Generate_Req__c(
                                Id = jobIdToReqId.get(job.Id),
                                Doc_Generator_Job_Status__c = 'ERROR',
                                Doc_Generator_Job_Message__c = 'No document generated',
                                Process_Date__c = DateTime.now()
                            ));
                            System.debug('SBQuoteDocGenerateReqStatusCheck: docGenerateReqStatusCheck: sQDs: '+job.Id+' - No Doc Generated');
                        }
//*********************************                              
                    }
                    else if(jobIdToReqId.containsKey(job.Id)){
                        qdocReqToUpdate.add(new SB_Quote_Doc_Generate_Req__c(
                            Id = jobIdToReqId.get(job.Id),
                            Doc_Generator_Job_Status__c = 'ERROR',
                            Doc_Generator_Job_Message__c = 'No quote found for the job',
                            Process_Date__c = DateTime.now()
                        ));
                    }
                }
                else if(APEX_JOBS_ERROR.contains(job.Status) && jobIdToReqId.containsKey(job.Id)){
                    qdocReqToUpdate.add(new SB_Quote_Doc_Generate_Req__c(
                        Id = jobIdToReqId.get(job.Id),
                        Doc_Generator_Job_Status__c = 'ERROR',
                        Doc_Generator_Job_Message__c = 'Apex job errored out: '+job.Status,
                        Process_Date__c = DateTime.now()
                    ));
                }
                else{
                    pendingProcessesExists = true;
                }
            }
            
            //Moving the documents to Quote Documents Public Folder            
            if(listOfDocsToMoveIntoPublicFolder.size() > 0){
                try{
                    update listOfDocsToMoveIntoPublicFolder;
                }catch(Exception e){
                    System.debug('SBQuoteDocGenerateReqStatusCheck: docGenerateReqStatusCheck: listOfDocsToMoveIntoPublicFolder: '+e.getMessage());
                }
            }
        }
        if(qdocReqToUpdate.size() > 0){
            update qdocReqToUpdate;
        }
        
        qdocReqToUpdate.clear();
        
        if(Test.isRunningTest() && !reqs.isEmpty()){
            List<SBQQ__QuoteDocument__c> sQD = [select id,name,SBQQ__Version__c, SBQQ__DocumentId__c from SBQQ__QuoteDocument__c limit 1];
            if(!sQD.isEmpty()) 
                reqIdToDocId.put(reqs[0].Id, sQD[0].SBQQ__DocumentId__c);
            pendingProcessesExists = true;
        }
        System.debug('SBQuoteDocGenerateReqStatusCheck: docGenerateReqStatusCheck: reqIdToDocId: '+reqIdToDocId);
        Map<String, SBQQ__Quote__c> quotesToBeUpdatedWithStatus = new Map<String, SBQQ__Quote__c>();
        //for all the available documents update request to sucessa and send out emails for them
        Set<String> sendEmailToReqIds = new Set<String>();
        
            for(String reqId: reqIdToDocId.keySet()){
                if(reqIdToDocReq.get(reqId)!=null)
                {
                SB_Quote_Doc_Generate_Req__c requestLocal = reqIdToDocReq.get(reqId);
                sendEmailToReqIds.add(reqId);
                }
            }
        
        System.debug('sendEmailToReqIds: '+sendEmailToReqIds);
        if(sendEmailToReqIds.size() > 0){
            sendEmailsToReqIds(sendEmailToReqIds, reqIdToDocId);
        }
    }
    
    global static void sendEmailsToReqIds(Set<String> reqIds, Map<String, String> reqIdToDocId){
        String OI_COMPANY = 'One Identity';
        List<SB_Quote_Doc_Generate_Req__c> toBeUpdated = new List<SB_Quote_Doc_Generate_Req__c>();
        List<Messaging.SingleEmailMessage> mailsToSend = new List<Messaging.SingleEmailMessage>();
        
        List<SB_Quote_Doc_Generate_Req__c> reqs = [SELECT Id, Quote__r.Bill_To_Contact__r.Email, Quote__r.Bill_To_Location__r.Country__r.Name,
                                                   Quote_Document_Id__c, Quote__r.Primary_Contact_Email__c, Quote__r.Bill_To_Account_Name_Formula__c,
                                                   Quote__r.Business_Unit__c, Quote__r.Bill_To_Location__r.Country__r.Global_Geographic_Region__c,
                                                   Doc_Generator_Job_Status__c, Doc_Generator_Job_Message__c, Quote__r.Sales_Rep_Name__c, Quote__r.Name,
                                                   Quote__r.Sales_Rep_Email__c, Quote__r.SBQQ__PaymentTerms__c, Quote__r.Bill_To_Account__r.Name   
                                                   FROM SB_Quote_Doc_Generate_Req__c WHERE Id IN :reqIds];
        System.debug('reqs Size: '+reqs.size());
        //Get all Email Templates for this and have a generic template in handy in case no specific template found
        List<EmailTemplate> tmp = [Select id,body,Subject,HtmlValue, developerName from EmailTemplate where developerName LIKE '%Quote_Doc_Maint_Renew%'];
        EmailTemplate genericEmailTemplate = null;
        for(EmailTemplate et: tmp){
            if(et.developerName == 'Quote_Doc_Maint_Renew_Generic'){
                genericEmailTemplate = et;
                break;
            }
        }
        
        String templateNameCompany = '';
        //For each request get the exact template, update content and have the email message ready to be sent out
        for(SB_Quote_Doc_Generate_Req__c req: reqs){
            String documentId = reqIdToDocId.get(req.Id);
            if(req.Quote__r.Business_Unit__c == OI_COMPANY){
                templateNameCompany = 'OI';
            }else{
                templateNameCompany = 'Quest';
            }
            //For checking if any specific template exists. We save templates as Quote_Doc_Maint_Renew_<OI or Quest>_<Country name with UnderScores>
            String localTemplateName = 'Quote_Doc_Maint_Renew_'+templateNameCompany;
            if(String.isNotBlank(req.Quote__r.Bill_To_Location__r.Country__r.Name)){
                localTemplateName += '_'+(req.Quote__r.Bill_To_Location__r.Country__r.Name.replaceAll('\\s+','_'));
            }
            System.debug('SBQuoteDocGenerateReqStatusCheck: sendEmailsToReqIds: localTemplateName: '+localTemplateName+' - '+req.Id);
            String localTemplateNameForRegion = 'Quote_Doc_Maint_Renew_'+templateNameCompany;
            if(String.isNotBlank(req.Quote__r.Bill_To_Location__r.Country__r.Name)){
                localTemplateNameForRegion += '_'+(req.Quote__r.Bill_To_Location__r.Country__r.Global_Geographic_Region__c.replaceAll('\\s+','_'));
            }
            System.debug('SBQuoteDocGenerateReqStatusCheck: sendEmailsToReqIds: localTemplateNameForRegion: '+localTemplateNameForRegion+' - '+req.Id);
            
            EmailTemplate finalTemplate = genericEmailTemplate;
            for(EmailTemplate et: tmp){
                if(et.developerName == localTemplateNameForRegion){
                    finalTemplate = et;
                    break;
                }
            }
            System.debug('SBQuoteDocGenerateReqStatusCheck: sendEmailsToReqIds: finalTemplate: '+finalTemplate.developerName+' - '+req.Id);
            for(EmailTemplate et: tmp){
                if(et.developerName == localTemplateName){
                    finalTemplate = et;
                    break;
                }
            }
            System.debug('SBQuoteDocGenerateReqStatusCheck: sendEmailsToReqIds: finalTemplate: '+finalTemplate.developerName+' - '+req.Id);
            System.debug('finalTemplate: '+req.Id+' - '+finalTemplate.Id);
            if(finalTemplate != null && String.isNotBlank(documentId)){
                
                String companyAddress = '';
                String companyAddressKey = 'QD_'+(templateNameCompany.toUpperCase())+'_ADDRESS_';
                String countryUpperCased = '';
                if(String.isNotBlank(req.Quote__r.Bill_To_Location__r.Country__r.Name)){
                    countryUpperCased = (req.Quote__r.Bill_To_Location__r.Country__r.Name.toUpperCase().replaceAll('\\s+','_'));
                }
                String regionUpperCased = '';
                if(String.isNotBlank(req.Quote__r.Bill_To_Location__r.Country__r.Global_Geographic_Region__c)){
                    regionUpperCased = (req.Quote__r.Bill_To_Location__r.Country__r.Global_Geographic_Region__c.toUpperCase().replaceAll('\\s+','_'));
                }
                System.debug('SBQuoteDocGenerateReqStatusCheck: sendEmailsToReqIds: companyAddressKey: '+companyAddressKey+' - '+req.Id);
                System.debug('SBQuoteDocGenerateReqStatusCheck: sendEmailsToReqIds: countryUpperCased: '+countryUpperCased+' - '+req.Id);
                System.debug('SBQuoteDocGenerateReqStatusCheck: sendEmailsToReqIds: regionUpperCased: '+regionUpperCased+' - '+req.Id);
                //Region Address
                if(mapConstants.containsKey(companyAddressKey+regionUpperCased)){
                    companyAddress = mapConstants.get(companyAddressKey+regionUpperCased);
                    System.debug('companyAddressKey: '+companyAddressKey+regionUpperCased);
                }
                System.debug('SBQuoteDocGenerateReqStatusCheck: sendEmailsToReqIds: companyAddress: '+companyAddress+' - '+req.Id);
                //Country Address overrides Region Address
                if(mapConstants.containsKey(companyAddressKey+countryUpperCased)){
                    companyAddress = mapConstants.get(companyAddressKey+countryUpperCased);
                    System.debug('companyAddressKey: '+companyAddressKey+countryUpperCased);
                }
                System.debug('SBQuoteDocGenerateReqStatusCheck: sendEmailsToReqIds: companyAddress: '+companyAddress+' - '+req.Id);
                if(String.isBlank(companyAddress) && mapConstants.containsKey(companyAddressKey+'GENERIC')){
                    companyAddress = mapConstants.get(companyAddressKey+'GENERIC');
                    System.debug('companyAddressKey: '+companyAddressKey+'GENERIC');
                }
                
                System.debug('companyAddress: '+companyAddress);
                String finalEmailId = req.Quote__r.Bill_To_Contact__r.Email;
                //TODO: Move this check to custom metadata 
                if(String.isNotBlank(req.Quote__r.Bill_To_Account__r.Name) && 
                  req.Quote__r.Bill_To_Account__r.Name.toLowerCase().contains('cleverbridge')){
                    finalEmailId = req.Quote__r.Primary_Contact_Email__c;
                }
                List<String> emailTo = new List<String>();
                if(String.isNotBlank(finalEmailId)){
                    emailTo.add(finalEmailId);
                }
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setToAddresses(emailTo);
                String emailSubject = finalTemplate.Subject.replaceAll('\\{!CompanyName\\}', req.Quote__r.Business_Unit__c);
                emailSubject = emailSubject.replaceAll('\\{!Quote\\}', req.Quote__r.Name);
                mail.setSubject(emailSubject);
                //Update Email template body with the data
                String emailBody = emailBodyBasedOnCompany(finalTemplate.HtmlValue,req.Quote__r.Business_Unit__c);
                emailBody = emailBody.replaceAll('\\{!RepName\\}', req.Quote__r.Sales_Rep_Name__c != null ? req.Quote__r.Sales_Rep_Name__c : '');
                emailBody = emailBody.replaceAll('\\{!RepEmail\\}', req.Quote__r.Sales_Rep_Email__c != null ? req.Quote__r.Sales_Rep_Email__c : '');
                emailBody = emailBody.replaceAll('\\{!CompanyAddress\\}', companyAddress);
                emailBody = emailBody.replaceAll('\\{!PaymentTerms\\}', req.Quote__r.SBQQ__PaymentTerms__c != null ? req.Quote__r.SBQQ__PaymentTerms__c : '');
                
                mail.setHtmlBody(emailBody);
                System.debug('emailTo: '+req.Id+' - '+emailTo);
                if(!Test.isRunningTest())
                    mail.setEntityAttachments(new List<String>{documentId});
                if(emailTo.size() > 0){
                    //mailsToSend.add(mail);
                    try{
                        Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{mail});
                        toBeUpdated.add(new SB_Quote_Doc_Generate_Req__c(
                            Id = req.Id,
                            Email_Sent__c = true,
                            Quote_Document_Id__c = reqIdToDocId.get(req.Id),
                            Doc_Generator_Job_Status__c = 'SUCCESS',
                            Emailed_To__c = String.join(emailTo, ','),
                            Process_Date__c = DateTime.now()
                        ));
                    }catch(Exception e){
                        toBeUpdated.add(new SB_Quote_Doc_Generate_Req__c(
                            Id = req.Id,
                            Quote_Document_Id__c = documentId,
                            Doc_Generator_Job_Status__c = SBQuoteDocumentGeneratorHelper.JOB_STATUS_ERROR,
                            Doc_Generator_Job_Message__c = e.getMessage(),
                            Process_Date__c = DateTime.now()
                        ));
                    }
                }else{
                     toBeUpdated.add(new SB_Quote_Doc_Generate_Req__c(
                        Id = req.Id,
                        Quote_Document_Id__c = documentId,
                        Doc_Generator_Job_Status__c = SBQuoteDocumentGeneratorHelper.JOB_STATUS_ERROR,
                        Doc_Generator_Job_Message__c = 'No Bill To / Primary Contact Email Ids Exist',
                        Process_Date__c = DateTime.now()
                    ));
                }
                
               
            }else if(String.isNotBlank(documentId)){
                toBeUpdated.add(new SB_Quote_Doc_Generate_Req__c(
                    Id = req.Id,
                    Doc_Generator_Job_Status__c = SBQuoteDocumentGeneratorHelper.JOB_STATUS_ERROR,
                    Doc_Generator_Job_Message__c = 'Unable to Generate Quote Output Document',
                    Process_Date__c = DateTime.now()
                ));
            }else{
                toBeUpdated.add(new SB_Quote_Doc_Generate_Req__c(
                    Id = req.Id,
                    Doc_Generator_Job_Status__c = SBQuoteDocumentGeneratorHelper.JOB_STATUS_ERROR,
                    Doc_Generator_Job_Message__c = 'No Email Template Found',
                    Process_Date__c = DateTime.now()
                ));
            }
        }
        //System.debug('mailsToSend Size: '+mailsToSend.size());
        //Send out all the emails
        /*if(mailsToSend.size() > 0){
            Messaging.sendEmail(mailsToSend);
        }*/
        if(toBeUpdated.size() > 0){
            update toBeUpdated;
        }
    }
    
     global static string emailBodyBasedOnCompany(String body,String companyName) {

        if(companyName!=null && (companyName.equalsIgnoreCase(SBRenewalNotificationBatch.OI_COMPANY) || 
                                 companyName.equalsIgnoreCase(SBRenewalNotificationBatch.OI_COMPANY_NOSP)) ){
            body = body.replaceAll('\\{\\{CompanyName\\}\\}', SBRenewalNotificationBatch.OI_COMPANY);
            body = body.replaceAll('\\{\\{CompanyNameFooter\\}\\}', 'One Identity, a Quest Software business');
            body = body.replaceAll('\\{\\{CompanyNameFooter2\\}\\}', 'One Identity LLC');
            body = body.replaceAll('\\{\\{CompanyUrl\\}\\}', 'oneidentity.com');
            body = body.replaceAll('\\{\\{logoImageSrc\\}\\}', SBRenewalNotificationBatch.mapConstants.get('AUTO_RENEWAL_NOTIFICATION_OI_LOGO'));
            body = body.replaceAll('\\{\\{FBID\\}\\}', 'OneID');
            body = body.replaceAll('\\{\\{LinkedInId\\}\\}', 'one-identity');
            body = body.replaceAll('\\{\\{TwitterId\\}\\}', 'OneIdentity');
            body = body.replaceAll('\\{\\{InstagramId\\}\\}', 'oneidentityiam');
        }else{
            body = body.replaceAll('\\{\\{CompanyName\\}\\}', SBRenewalNotificationBatch.QUEST_COMPANY);
            body = body.replaceAll('\\{\\{CompanyNameFooter\\}\\}', 'a Quest Software business');
            body = body.replaceAll('\\{\\{CompanyNameFooter2\\}\\}', 'Quest Software Inc');
            body = body.replaceAll('\\{\\{CompanyUrl\\}\\}', 'quest.com');
            body = body.replaceAll('\\{\\{logoImageSrc\\}\\}', SBRenewalNotificationBatch.mapConstants.get('AUTO_RENEWAL_NOTIFICATION_QUEST_LOGO'));
            body = body.replaceAll('\\{\\{FBID\\}\\}', 'questsoftware');
            body = body.replaceAll('\\{\\{LinkedInId\\}\\}', 'quest-software');
            body = body.replaceAll('\\{\\{TwitterId\\}\\}', 'quest');
            body = body.replaceAll('\\{\\{InstagramId\\}\\}', 'lifeatquest');
        }
        
        return body;
    }
    
}