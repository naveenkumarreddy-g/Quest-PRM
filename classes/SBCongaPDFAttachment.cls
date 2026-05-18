public class SBCongaPDFAttachment {
    
    public static Map<String, String> mapConstants = SBSettingsHelper.fetchSBConstant('CONGA_INVOICE');
    
    public static Map<String, List<String>> generateAndEmailInvoices(List<String> invoiceIds){
        Map<String, List<String>> result = new Map<String, List<String>>();
        generateAndEmailInvoicesFuture(invoiceIds);
        result.put('processedRecords', invoiceIds);
        result.put('failedRecords', new List<String>());
        result.put('errorRecords', new List<String>());
        return result;
    }
    
    @future(callout=true)
    public static void generateAndEmailInvoicesFuture(List<String> invoiceIds){
        generateAndEmailInvoiceSync(invoiceIds, false);
    }
    
    public static void generateAndEmailInvoiceSync(List<String> invoiceIds, Boolean suppressInvoiceRegeneration){
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        List<EmailMessage> emailmessageList = new List<EmailMessage>();
        EmailTemplate tmp = [Select id,body,Subject,HtmlValue from EmailTemplate where developerName = 'Invoice_Email_Template'];
        Map<String, blng__Invoice__c> invoicesToBeUpdated = new Map<String, blng__Invoice__c>();
        for(String invoiceId: invoiceIds){
            blng__Invoice__c invoiceLocal = [Select Id, (Select Id From Attachments) From blng__Invoice__c where Id = :invoiceId limit 1]; 
                try{
                    Map<String, String> invoiceResp = new Map<String, String>();
                    if(invoiceLocal.Attachments != null && invoiceLocal.Attachments.size() > 0 && suppressInvoiceRegeneration){
                        //No need to regenerate
                        invoiceResp.put('invoiceAttachmentId', invoiceLocal.Attachments.get(0).Id);
                    }else{
                    //This'll generate and attach the invoice file to invoice object
                    	invoiceResp = callingCongaMethod(invoiceId);
                    }
    
                    //Once we get the attachment id we send it via email
                    if((invoiceResp.containsKey('invoiceAttachmentId') && String.isNotBlank(invoiceResp.get('invoiceAttachmentId'))) ||test.isRunningTest()){
                        try{
                            blng__Invoice__c invoice = [Select Id, SB_Order__r.Bill_To_Contact_Email__c, SB_Order__r.Business_Unit__c,
                                                        SB_Order__r.SBQQ__Quote__r.Name, SB_Order__r.OrderNumber, SB_Order__r.Opportunity.Owner.Email,
                                                        SB_Order__r.Opportunity.Owner_Name__c, SB_Order__r.Bill_To_Account__c,
                                                        SB_Order__r.Bill_To_Account__r.Name, SB_Order__r.Email_Invoice__c, (Select Id From Attachments) 
                                                        FROM blng__Invoice__c WHERE Id = :invoiceId limit 1];
                            List<blng__InvoiceLine__c> invoiceLines = [SELECT Id, blng__Product__r.Product_Group__c, blng__Product__r.Tenant_Product_Group__c,
                                                blng__Product__r.Product_Type2__c, blng__Product__r.Name FROM blng__InvoiceLine__c WHERE blng__Invoice__c = :invoiceId];
                            String attachmentId = invoice.Attachments.get(0).Id;
                            Attachment file = [SELECT Id, Name, Body, ContentType FROM Attachment WHERE Id =: attachmentId LIMIT 1];
                            if(String.isNotBlank(invoice.SB_Order__r.Bill_To_Contact_Email__c)){
                                blng__InvoiceLine__c invLine = invoiceLines.get(0);
                                Set<String> prodGroups = new Set<String>();
                                System.debug('ils: '+invoiceLines.size());
                                for(blng__InvoiceLine__c il: invoiceLines){
                                    if(String.isNotBlank(il.blng__Product__r.Product_Group__c)){
                                        prodGroups.add(il.blng__Product__r.Product_Group__c);
                                    }else if(String.isNotBlank(il.blng__Product__r.Tenant_Product_Group__c)){
                                        prodGroups.add(il.blng__Product__r.Tenant_Product_Group__c);
                                    }else{
                                        prodGroups.add(il.blng__Product__r.Name);
                                    }
                                }
                                
                                String quoteName = invoice.SB_Order__r.SBQQ__Quote__r.Name;
                                if(String.isBlank(quoteName)){
                                    quoteName = '';
                                }
                                String emailSubject = tmp.Subject.replaceAll('\\{\\{Quote\\}\\}', quoteName);
                                String emailBody = SBRenewalNotificationBatch.emailBodyBasedOnCompany(tmp.HtmlValue,invoice.SB_Order__r.Business_Unit__c);
                                emailBody = emailBody.replaceAll('\\{!ProductGroup\\}', String.join(new List<String>(prodGroups), ', '));
                                emailBody = emailBody.replaceAll('\\{!SBQQ__Quote__r.Name\\}', quoteName);
                                
                                String accountDetails = '';
                                if(String.isNotBlank(invoice.SB_Order__r.Bill_To_Account__c)){
                                    accountDetails = invoice.SB_Order__r.Bill_To_Account__r.Name;
                                }
                                emailBody = emailBody.replaceAll('\\{!BillToAccountName\\}', accountDetails);
                                
                                String oppOwnerEmail = '';
                                String oppOwnerName = '';
                                if(String.isNotBlank(invoice.SB_Order__r.Opportunity.Owner.Email)){
                                    oppOwnerEmail = invoice.SB_Order__r.Opportunity.Owner.Email;
                                }
                                if(String.isNotBlank(invoice.SB_Order__r.Opportunity.Owner_Name__c)){
                                    oppOwnerName = invoice.SB_Order__r.Opportunity.Owner_Name__c;
                                }
                                emailBody = emailBody.replaceAll('\\{!OpportunityOwnerName\\}', oppOwnerName);
                                emailBody = emailBody.replaceAll('\\{!OpportunityOwnerEmail\\}', '<a href="mailto:'+oppOwnerEmail+'" style="color: black;">'+oppOwnerEmail+'</a>');
                                
                                List<String> sendTo = new List<String>();
                                if(String.isNotBlank(invoice.SB_Order__r.Bill_To_Contact_Email__c) && invoice.SB_Order__r.Email_Invoice__c){
                                    sendTo.add(invoice.SB_Order__r.Bill_To_Contact_Email__c);
                                }
                                System.debug('sendTo: '+sendTo);
                                if(sendTo.size() > 0){
                                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                                    mail.setToAddresses(sendTo);
                                    mail.setSubject(emailSubject);
                                    mail.setHtmlBody(emailBody);
                                    SBEmailService.setNoReplyFromEmail(mail, invoice.SB_Order__r.Business_Unit__c);
                                    Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
                                    efa.setFileName(file.Name);
                                    efa.setBody(file.Body);
                                    efa.setContentType(file.ContentType);
                                    
                                    mail.setFileAttachments(new List<Messaging.EmailFileAttachment>{efa});
                                    mails.add(mail);
                                    EmailMessage eMessage = new EmailMessage();
                                    eMessage.ToAddress = String.join(sendTo,',');
                                    eMessage.RelatedToid = invoice.Id;
                                    eMessage.Status = '3';
                                    eMessage.HtmlBody = emailBody;
                                    eMessage.Subject = emailSubject;
                                    emailmessageList.add(eMessage);
                                    
                                    invoicesToBeUpdated.put(invoice.Id, new blng__Invoice__c(
                                        Id = invoice.Id,
                                        Invoice_PDF_Generated_And_Emailed__c = true,
                                        Invoice_Emailed_On__c = DateTime.now(),
                                        Invoice_Emailed_To__c = String.join(sendTo,',')
                                    ));
                                }else{
                                    invoicesToBeUpdated.put(invoice.Id, new blng__Invoice__c(
                                        Id = invoice.Id,
                                        Invoice_PDF_Generated_And_Emailed__c = true,
                                        Invoice_Emailed_On__c = DateTime.now()
                                    ));
                                }
                            }else{
                                SBException.storeExceptionLog('No Bill to contact', 'CONGA_INVOICE', 'CONGA_INV_GENERATE_API', invoiceId, 
                                                             'CONGA_INV_GENERATE_API', '');
                            }
                        }catch(Exception e){
                            SBException.Log(e, 'CONGA_INVOICE', 'CONGA_INV_GENERATE_API', invoiceId, 
                                                             'CONGA_INV_GENERATE_API', '');
                        }
                    }else{
                        SBException.storeExceptionLog('No Invoice Generated', 'CONGA_INVOICE', 'CONGA_INV_GENERATE_API', invoiceId, 
                                                             'CONGA_INV_GENERATE_API', '');
                    }
                }catch(Exception e){
                    SBException.Log(e, 'CONGA_INVOICE', 'CONGA_INV_GENERATE_API', invoiceId, 
                                                             'CONGA_INV_GENERATE_API', '');
                }
        }
        try{
            Messaging.sendEmail(mails);
            insert emailmessageList;
            if(invoicesToBeUpdated.values().size() > 0){
                update invoicesToBeUpdated.values();
            }
        }
        catch(Exception e)
        {
            System.debug('Invoice Email Send Exception'+ e);
        }
    }
    
    Public static String attachingPDFToInvoice(String invoiceId,String sbInvoiceTemplateId, String sbTemplateLogoId, String congaInvoiceTemplateId,String pdfname,String currencycode)
    {

        /*
        String sessId = UserInfo.getSessionId();
        String servUrl = Url.getSalesforceBaseUrl().toExternalForm() + '/services/Soap/u/48.0/' + UserInfo.getOrganizationId();
        system.debug('*** sessId ' + sessId);
        system.debug('*** servUrl ' + servUrl);
        System.debug('ssss..'+UserInfo.getOrganizationId()+''+UserInfo.getSessionId().SubString(15));
        String congaInvoiceGenerateUrl = '';
        if(mapConstants.containsKey('CONGA_INVOICE_GENERATE_URL1')){
            congaInvoiceGenerateUrl += mapConstants.get('CONGA_INVOICE_GENERATE_URL1');
        }
        if(mapConstants.containsKey('CONGA_INVOICE_GENERATE_URL2')){
            congaInvoiceGenerateUrl += mapConstants.get('CONGA_INVOICE_GENERATE_URL2');
        }
        if(mapConstants.containsKey('CONGA_INVOICE_GENERATE_URL3')){
            congaInvoiceGenerateUrl += mapConstants.get('CONGA_INVOICE_GENERATE_URL3');
        }
        if(mapConstants.containsKey('CONGA_INVOICE_GENERATE_URL4')){
            congaInvoiceGenerateUrl += mapConstants.get('CONGA_INVOICE_GENERATE_URL4');
        }
        congaInvoiceGenerateUrl = congaInvoiceGenerateUrl.replaceAll('\\{\\{sessionId\\}\\}', sessId);
        congaInvoiceGenerateUrl = congaInvoiceGenerateUrl.replaceAll('\\{\\{serverUrl\\}\\}', EncodingUtil.urlEncode(servUrl, 'UTF-8'));
        congaInvoiceGenerateUrl = congaInvoiceGenerateUrl.replaceAll('\\{\\{invoiceId\\}\\}', invoiceId);
        congaInvoiceGenerateUrl = congaInvoiceGenerateUrl.replaceAll('\\{\\{congaInvoiceTemplateId\\}\\}', congaInvoiceTemplateId);
        congaInvoiceGenerateUrl = congaInvoiceGenerateUrl.replaceAll('\\{\\{sbInvoiceTemplateId\\}\\}', sbInvoiceTemplateId);
        congaInvoiceGenerateUrl = congaInvoiceGenerateUrl.replaceAll('\\{\\{invoiceLogoId\\}\\}', sbTemplateLogoId);
        string filename = EncodingUtil.urlEncode(pdfname+'_'+invoiceId, 'UTF-8');
        system.debug('*** filename ' + filename);
        congaInvoiceGenerateUrl = congaInvoiceGenerateUrl.replaceAll('\\{\\{filename\\}\\}', filename);
        congaInvoiceGenerateUrl = congaInvoiceGenerateUrl.replaceAll('\\{\\{currencycode\\}\\}', currencycode);
        congaInvoiceGenerateUrl  = congaInvoiceGenerateUrl.replace('null','');
       
        System.debug('currencycode: '+currencycode);
        System.debug(congaInvoiceGenerateUrl);
        */
        
        string filename = EncodingUtil.urlEncode(pdfname+'_'+invoiceId, 'UTF-8');
        system.debug('*** filename ' + filename);

        blng__Invoice__c invoiceLocal = [Select Id, (Select Id, Name From Attachments) From blng__Invoice__c where Id = :invoiceId limit 1]; 
        System.debug('invoiceLocal.Attachments: '+invoiceLocal.Attachments.size());
        
        if(congaInvoiceTemplateId == 'VISUALFORCE'){

            PageReference pdfPage = Page.SBInvoicePage;
            pdfPage.getParameters().put('id', invoiceId);
            pdfPage.getParameters().put('sbTempId', sbInvoiceTemplateId);
            pdfPage.getParameters().put('sbInvLogoId', sbTemplateLogoId);
            pdfPage.getParameters().put('filename', filename);
            
            Blob pagePdf;
            try {
                if(Test.isRunningTest()){
                    pagePdf = Blob.valueOf('Test');
                }else{
                    pagePdf = pdfPage.getContentAsPDF();
                }
                Attachment attach = new Attachment();
                attach.Body = pagePdf;
                attach.Name = filename + '.pdf';
                attach.IsPrivate = false;
                // attach the pdf to the account
                attach.ParentId = invoiceId;
                insert attach;
            }
            catch (Exception e) {
                System.debug('SBCongaPDFAttachment:attachingPDFToInvoice:Error: '+e);
            }

        }else{

            /*
            Http http = new Http();
            HttpRequest req = new HttpRequest();
            req.setEndpoint(congaInvoiceGenerateUrl);
            req.setMethod('GET');
            req.setTimeout(60000);
            // Send the request, and return a response
            HttpResponse res = http.send(req);
            
            System.debug('*** $$$ ' + res);
            System.debug('*** $$$ getStatus ' + res.getStatus());
            System.debug('*** $$$ getBody ' + res.getBody());
            */
        }
        
        if(invoiceLocal.Attachments != null && invoiceLocal.Attachments.size() > 0){
            for(Attachment attachment: invoiceLocal.Attachments){
                System.debug('attachment.Name: '+attachment.Name);
                System.debug('attachment.Name: '+filename);
                if(attachment.Name.contains(filename)){
                    delete attachment;
                }
            }
        }
        
        invoiceLocal = [Select Id, (Select Id, Name From Attachments) From blng__Invoice__c where Id = :invoiceId limit 1];
        System.debug('Final Invoice Attachments: '+invoiceLocal.Attachments.size());
        if(invoiceLocal.Attachments != null && invoiceLocal.Attachments.size() > 0){
            return invoiceLocal.Attachments.get(0).Id;
        }
        return null;
    }
    Public static Map<String, String> callingCongaMethod(Id invoiceId)
    {
        Map<String, String> response = new Map<String, String>();
        blng__Invoice__c invoice = [Select Id  
                                        FROM blng__Invoice__c WHERE Id = :invoiceId];
        List<blng__InvoiceLine__c> invoiceLines = [SELECT Id, blng__OrderProduct__r.Order.CurrencyIsoCode, 
                                        blng__OrderProduct__r.Order.Bill_To_Location__r.Country__r.Name,
                                        blng__OrderProduct__r.Order.Business_Unit__c,blng__OrderProduct__r.Order.ShipToLegalEntity__c
                                                 FROM blng__InvoiceLine__c WHERE blng__Invoice__c = :invoiceId];
        String countryName = 'United States';
        String fileName = 'Invoice_';
        String currencyCode = 'USD';
        String company = 'Quest';
        String invoiceTemplateName = '';
        String congaInvoiceTemplateId = '';
        String sbInvoiceTemplateId = '';
        String sbLogoId = '';
        String ShipToLegalEntity ='';
        System.debug('initial countryName: '+countryName);
        System.debug('initial currencyCode: '+currencyCode);
        System.debug('initial company: '+company);
        
        if(invoiceLines.size() > 0){
            currencyCode = String.isNotBlank(invoiceLines.get(0).blng__OrderProduct__r.Order.CurrencyIsoCode) ? 
                invoiceLines.get(0).blng__OrderProduct__r.Order.CurrencyIsoCode : currencyCode;
            countryName = String.isNotBlank(invoiceLines.get(0).blng__OrderProduct__r.Order.Bill_To_Location__r.Country__r.Name) ? 
                invoiceLines.get(0).blng__OrderProduct__r.Order.Bill_To_Location__r.Country__r.Name : countryName;
            company = String.isNotBlank(invoiceLines.get(0).blng__OrderProduct__r.Order.Business_Unit__c) ? 
                invoiceLines.get(0).blng__OrderProduct__r.Order.Business_Unit__c : company;
            ShipToLegalEntity = String.isNotBlank(invoiceLines.get(0).blng__OrderProduct__r.Order.ShipToLegalEntity__c) ? 
                invoiceLines.get(0).blng__OrderProduct__r.Order.ShipToLegalEntity__c : ShipToLegalEntity;
            System.debug('invoice countryName: '+invoiceLines.get(0).blng__OrderProduct__r.Order.CurrencyIsoCode);
            System.debug('invoice currencyCode: '+invoiceLines.get(0).blng__OrderProduct__r.Order.CurrencyIsoCode);
            System.debug('invoice company: '+invoiceLines.get(0).blng__OrderProduct__r.Order.Business_Unit__c);
            System.debug('invoice shiptolegalentity: '+invoiceLines.get(0).blng__OrderProduct__r.Order.ShipToLegalEntity__c);
        }
        /* @Rishu fix for some order records have value incorrect */
        if(company == 'OneIdentity'){
            company = 'One Identity';
        }
        System.debug('invoice countryName : '+currencyCode);
        System.debug('invoice currencyCode : '+countryName);
        System.debug('invoice ShipToLegalEntity : '+ShipToLegalEntity);
        System.debug('invoice company : '+company);
        //Get the exact invoice template details for public sector if possible
        List<SB_Invoice_Template__c> invoiceTemplates = [SELECT Id, Name,Ship_To_Legal_Entity__c,Public_Sector__c FROM SB_Invoice_Template__c WHERE Company__c =: company 
                                                        AND CurrencyIsoCode =: currencyCode AND Country__c =: countryName AND Ship_To_Legal_Entity__c =: ShipToLegalEntity AND Public_Sector__c=true];
        if(invoiceTemplates.size() > 0 && invoiceTemplates.get(0).Public_Sector__c){
            invoiceTemplateName = invoiceTemplates.get(0).Name;
            sbInvoiceTemplateId = invoiceTemplates.get(0).Id;
            system.debug('invoice template for public sector: '+ invoiceTemplates);
        }
        //Get the exact invoice template details if possible
        if(String.isBlank(invoiceTemplateName)){
            invoiceTemplates = [SELECT Id, Name,Public_Sector__c FROM SB_Invoice_Template__c WHERE Company__c =: company 
                                                        AND CurrencyIsoCode =: currencyCode AND Country__c =: countryName AND Public_Sector__c=false];
            if(invoiceTemplates.size() > 0){
                invoiceTemplateName = invoiceTemplates.get(0).Name;
                sbInvoiceTemplateId = invoiceTemplates.get(0).Id;
                system.debug('invoice template for Non public sector: '+ invoiceTemplates);
            }
        }
        
        if(company == 'Quest'){
            List<SB_Invoice_Template__c> invTemp = [SELECT Id FROM SB_Invoice_Template__c WHERE Name = 'Quest Logo'];
            if(invTemp.size() > 0){
                sbLogoId = invTemp.get(0).Id;
            }
        }else{
            List<SB_Invoice_Template__c> invTemp = [SELECT Id FROM SB_Invoice_Template__c WHERE Name = 'OI Logo'];
            if(invTemp.size() > 0){
                sbLogoId = invTemp.get(0).Id;
            }
        }
        
        System.debug('invoiceTemplates: '+invoiceTemplates.size());
        //If no invoice template info found fall back to country template with default USD Currency
        if(String.isBlank(invoiceTemplateName)){
            invoiceTemplates = [SELECT Id, Name FROM SB_Invoice_Template__c WHERE Company__c =: company 
                                                        AND CurrencyIsoCode = 'USD' AND Country__c =: countryName AND (NOT Name LIKE '%Logo%')];
            if(invoiceTemplates.size() > 0){
                invoiceTemplateName = invoiceTemplates.get(0).Name;
                sbInvoiceTemplateId = invoiceTemplates.get(0).Id;
            }
            System.debug('invoiceTemplates USD For Country: '+invoiceTemplates.size());
        }
        //If no invoice template info found fall back to international template 
        if(String.isBlank(invoiceTemplateName)){
            invoiceTemplates = [SELECT Id, Name FROM SB_Invoice_Template__c WHERE Company__c =: company 
                                AND CurrencyIsoCode =: currencyCode AND (Country__c = null OR Country__c = '') 
                                AND (NOT Name LIKE '%Logo%')];
            if(invoiceTemplates.size() > 0){
                invoiceTemplateName = invoiceTemplates.get(0).Name;
                sbInvoiceTemplateId = invoiceTemplates.get(0).Id;
            }
            System.debug('invoiceTemplates INTL: '+invoiceTemplates.size());
        }
        //If no invoice template info found fall back to international template with USD currency
        if(String.isBlank(invoiceTemplateName)){
            invoiceTemplates = [SELECT Id, Name FROM SB_Invoice_Template__c WHERE Company__c =: company 
                                AND CurrencyIsoCode = 'USD' AND (Country__c = null OR Country__c = '') 
                                AND (NOT Name LIKE '%Logo%')];
            if(invoiceTemplates.size() > 0){
                invoiceTemplateName = invoiceTemplates.get(0).Name;
                sbInvoiceTemplateId = invoiceTemplates.get(0).Id;
            }
            System.debug('invoiceTemplates INTL and USD: '+invoiceTemplates.size());
        }
        
        System.debug('invoiceTemplateName: '+invoiceTemplateName);
        System.debug('sbInvoiceTemplateId: '+sbInvoiceTemplateId);
        if(String.isNotBlank(invoiceTemplateName)){
            
            /*
            List<csfb__Conga_Template__c> templateConga = [SELECT Id FROM csfb__Conga_Template__c WHERE csfb__Template_Group__c= :invoiceTemplateName]; 
            if(templateConga.size() > 0){
                congaInvoiceTemplateId = templateConga.get(0).Id;
            }
            */
            
        }
        congaInvoiceTemplateId  = 'VISUALFORCE';
        System.debug('congaInvoiceTemplateId: '+congaInvoiceTemplateId);
      
        if(String.isNotBlank(congaInvoiceTemplateId) && String.isNotBlank(sbInvoiceTemplateId))
        {
            response.put('invoiceAttachmentId', attachingPDFToInvoice(invoiceId,sbInvoiceTemplateId, sbLogoId,congaInvoiceTemplateId,fileName,currencyCode));
        }
        else if(String.isBlank(sbInvoiceTemplateId)){
            response.put('error', 'No Invoice Template Info Found For Country: '+countryName+
                                                       ' and Currency: '+currencyCode+' and Company: '+company);
        }else{
            response.put('error', 'No Conga Invoice Found For Template Name: '+invoiceTemplateName);
        }
        return response;
    }
}