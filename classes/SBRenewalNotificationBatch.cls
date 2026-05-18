global class SBRenewalNotificationBatch implements Database.Batchable<sObject>, Database.Stateful {
    
    global static String QUEST_COMPANY = 'Quest';
    global static String OI_COMPANY = 'One Identity';
    global static String OI_COMPANY_NOSP = 'OneIdentity';
    
    global static Map<String, String> mapConstants = SBSettingsHelper.fetchSBConstant('AUTO_RENEWAL_NOTIFICATIONS');
    global Date endDateFrom;
    global Date endDateTo;
    global Date minLastRunDate;
    global Integer daysPriorToEnd;
    global List<String> sendEmailToEndUserForAccount;
    global Set<String> saasProductTypes = new Set<String>();
    global Set<String> maintenanceRenewalProductTypes = new Set<String>();
    global String ccEmails;
    public SBRenewalNotificationBatch(Date endDateFrom, Date endDateTo, Date minLastRunDate, 
                                      Integer daysPriorToEnd, List<String> sendEmailToEndUserForAccount) {
        this.endDateFrom = endDateFrom;
        this.endDateTo = endDateTo;
        this.minLastRunDate = minLastRunDate;
        this.daysPriorToEnd = daysPriorToEnd;
        this.sendEmailToEndUserForAccount = sendEmailToEndUserForAccount; 

        this.ccEmails = mapConstants.get('AUTO_RENEWAL_NOTI_CC_EMAILS');                                  
        if(mapConstants.containsKey('AUTO_RENEWAL_NOTI_SUBSC_PROD_TYPES')){
            try{
                List<String> saasProdTypes = mapConstants.get('AUTO_RENEWAL_NOTI_SUBSC_PROD_TYPES').split(',');

                for(String saasProdType : saasProdTypes){
                    this.saasProductTypes.add(saasProdType);
                }
            }catch(Exception e){}
        }

        if(mapConstants.containsKey('AUTO_RENEWAL_NOTI_SUBSC_PROD_TYPES2')){
            try{
                List<String> saasProdTypes = mapConstants.get('AUTO_RENEWAL_NOTI_SUBSC_PROD_TYPES2').split(',');

                for(String saasProdType : saasProdTypes){
                    this.saasProductTypes.add(saasProdType);
                }
            }catch(Exception e){}
        }       

        if(mapConstants.containsKey('AUTO_RENEWAL_NOTI_SW_MAINT_PROD_TYPES')){
            try{
                List<String> saasProdTypes = mapConstants.get('AUTO_RENEWAL_NOTI_SW_MAINT_PROD_TYPES').split(',');

                for(String saasProdType : saasProdTypes){
                    this.maintenanceRenewalProductTypes.add(saasProdType);
                }
            }catch(Exception e){}
        }

        if(mapConstants.containsKey('AUTO_RENEWAL_NOTI_SW_MAINT_PROD_TYPES2')){
            try{
                List<String> saasProdTypes = mapConstants.get('AUTO_RENEWAL_NOTI_SW_MAINT_PROD_TYPES2').split(',');

                for(String saasProdType : saasProdTypes){
                    this.maintenanceRenewalProductTypes.add(saasProdType);
                }
            }catch(Exception e){}
        }                                  
    }
    global Database.QueryLocator start(Database.BatchableContext BC){
        String queryString = 'SELECT Id, EndDate, SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__c, SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Contact__c, Non_Automatic_Renewal__c,'+
                                        'SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Contact__r.Email, SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Name,'+
                                        'SBQQ__RenewalOpportunity__r.Owner.Email, SBQQ__RenewalOpportunity__r.Owner_Name__c, '+
                                        'Product_Type__c, SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.SBQQ__Partner__c, SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.SBQQ__Partner__r.Name,'+
                                        'SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Account__c, SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Account__r.Name,'+
                                        'SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Account__r.Contract_Renewal_Notification_Emails__c, SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Renewal_Confirmation_Email__c,'+
                                        'SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.End_User_Contact_Email__c, Account.Global_Geographic_Region__c,'+
                                        'SB_Last_Renewal_Notification_Sent_On__c, SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Business_Unit__c, SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.End_User_Additional_Email__c, '+
                                        'SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Sales_Rep_Email__c, SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Sales_Rep_Name__c FROM Contract';
        String whereQuery = '';
        String notificationCriteria = mapConstants.get('AUTO_RENEWAL_NOTI_CRITERIA');
        String notificationCriteria1 = mapConstants.get('AUTO_RENEWAL_NOTI_ADDITIONAL_CRITERIA1');
        String notificationCriteria2 = mapConstants.get('AUTO_RENEWAL_NOTI_ADDITIONAL_CRITERIA2');

        if(String.isNotBlank(notificationCriteria)){
            whereQuery += notificationCriteria;
            if(String.isNotBlank(notificationCriteria1)){
                whereQuery += ' '+notificationCriteria1;
            }
            if(String.isNotBlank(notificationCriteria2)){
                whereQuery += ' '+notificationCriteria2;
            }
        }
        if(String.isBlank(whereQuery)){
            //To suppress get results in case no criteria found
            whereQuery = 'Id = null';
        }
        
        System.debug('SBRenewalNotification: endDateFrom: '+endDateFrom);
        System.debug('SBRenewalNotification: endDateTo: '+endDateTo);
        System.debug('SBRenewalNotification: minLastRunDate: '+minLastRunDate);
        System.debug('SBRenewalNotification: daysPriorToEnd: '+daysPriorToEnd);
        System.debug('SBRenewalNotification: daysPriorToEnd: '+queryString);
        return Database.getQueryLocator(queryString);
    }
    
    global void execute(Database.BatchableContext BC, List<Contract> contracts){
        List<Contract> toUpdateContracts = new List<Contract>();
        System.debug('SBRenewalNotification: Contracts: '+contracts.size());
        System.debug('SBRenewalNotification: Contracts: '+contracts);
        Set<String> contractIds = new Set<String>();
        Set<String> erroredContractIds = new Set<String>();
        System.debug('saasProductTypes: '+saasProductTypes);
        System.debug('maintenanceRenewalProductTypes: '+maintenanceRenewalProductTypes);
        for(Contract contract: contracts){
            String quoteId = contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__c;
            List<SBQQ__QuoteLine__c> qls = [SELECT Id, SBQQ__Product__r.Product_Group__c, SBQQ__Product__r.Tenant_Product_Group__c,
                                            SBQQ__Product__r.Product_Type2__c, SBQQ__Product__r.Name  
                                            FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c = :quoteId AND 
                                           (SBQQ__Product__r.Product_Type2__c IN :saasProductTypes OR 
                                           SBQQ__Product__r.Product_Type2__c IN :maintenanceRenewalProductTypes)];
            Set<String> saasProds = new Set<String>();
            Set<String> maintenanceProds = new Set<String>();
            System.debug('qls: '+qls.size());
            for(SBQQ__QuoteLine__c ql: qls){
                System.debug('ql.SBQQ__Product__r.Product_Type2__c: '+ql.SBQQ__Product__r.Product_Type2__c);
                if(saasProductTypes.contains(ql.SBQQ__Product__r.Product_Type2__c)){
                    if(String.isNotBlank(ql.SBQQ__Product__r.Product_Group__c)){
                        saasProds.add(ql.SBQQ__Product__r.Product_Group__c);
                    }else if(String.isNotBlank(ql.SBQQ__Product__r.Tenant_Product_Group__c)){
                        saasProds.add(ql.SBQQ__Product__r.Tenant_Product_Group__c);
                    }else{
                        saasProds.add(ql.SBQQ__Product__r.Name);
                    }
                }else if(maintenanceRenewalProductTypes.contains(ql.SBQQ__Product__r.Product_Type2__c)){
                    if(String.isNotBlank(ql.SBQQ__Product__r.Product_Group__c)){
                        maintenanceProds.add(ql.SBQQ__Product__r.Product_Group__c);
                    }else if(String.isNotBlank(ql.SBQQ__Product__r.Tenant_Product_Group__c)){
                        maintenanceProds.add(ql.SBQQ__Product__r.Tenant_Product_Group__c);
                    }else{
                        maintenanceProds.add(ql.SBQQ__Product__r.Name);
                    }
                }
            }
            
            Boolean shouldUpdateContract = false;

            String emailTemplateName = mapConstants.get('AUTO_RENEWAL_NOTI_EMAIL_TEMPLATE');
            if(contract.Non_Automatic_Renewal__c){
                emailTemplateName = mapConstants.get('AUTO_RENEWAL_NOTI_EMAIL_TEMPLATE_AUTO');
            }
            if(String.isNotBlank(emailTemplateName)){
                emailTemplateName = emailTemplateName.replaceAll('\\{days\\}', String.valueOf(daysPriorToEnd));
            }

            String emailSubject = mapConstants.get('AUTO_RENEWAL_NOTI_EMAIL_SUBJECT');

            if(String.isNotBlank(emailSubject)){
                emailSubject = emailSubject.replaceAll('\\{days\\}', String.valueOf(daysPriorToEnd));
            }
            System.debug('saasProds: '+ saasProds);
            System.debug('emailSubject: '+ emailSubject);
            System.debug('emailTemplateName: '+ emailTemplateName);
            if(saasProds.size() > 0 && 
               String.isNotBlank(emailSubject) && 
               String.isNotBlank(emailTemplateName)){
                try{
                    String localEmailTemplateName = emailTemplateName+'';
                    sendEmailNotification(contract, emailTemplateName.replaceAll('\\{type\\}', ' Subscription ').trim(), 
                                          emailSubject.replaceAll('\\{type\\}', 'Subscription ').trim(), 
                                          saasProds);
                    shouldUpdateContract = true;
                    contractIds.add(contract.Id);
                }catch(Exception e){
                    erroredContractIds.add(contract.Id);
                }
            }
            System.debug('maintenanceProds: '+ maintenanceProds);
            System.debug('emailSubject: '+ emailSubject);
            System.debug('emailTemplateName: '+ emailTemplateName);
            if(maintenanceProds.size() > 0 && 
               String.isNotBlank(emailSubject) && 
               String.isNotBlank(emailTemplateName)){
                try{
                    String localEmailTemplateName = emailTemplateName+'';
                    String localEmailSubject = emailSubject+'';
                    sendEmailNotification(contract, emailTemplateName.replaceAll('\\{type\\}', ' ').trim(), 
                                          emailSubject.replaceAll('\\{type\\}', '').trim(), 
                                          maintenanceProds);
                    shouldUpdateContract = true;
                    contractIds.add(contract.Id);
                }catch(Exception e){
                    erroredContractIds.add(contract.Id);
                }
            }
            if(shouldUpdateContract){
                contract.SB_Last_Renewal_Notification_Sent_On__c = Date.today();
                toUpdateContracts.add(contract);
            }
        }
        if(toUpdateContracts.size() > 0){
            update toUpdateContracts;
        }
        
        SBJobLogHelper.insertSBJobLog(
            daysPriorToEnd+' Day Notification: Success: '+String.join(new List<String>(contractIds), ',')+
            ' :: Errored: '+String.join(new List<String>(erroredContractIds), ','),
            SBJobLogHelper.JOB_TYPE_RENEWAL_NOTIFICATION);
    }
    
    global void finish(Database.BatchableContext BC){
    }
    
    global void sendEmailNotification(Contract contract, String emailTemplateName, String emailSubject, Set<String> productGroups){
        System.debug('emailTemplateName: '+emailTemplateName);
        List<EmailTemplate> emailTemplates = SBEmailService.getEmailTemplatesByName(emailTemplateName);
        System.debug('emailTemplates: '+emailTemplates);
        if (!emailTemplates.isEmpty()) {
            SBEmailModel emailModel = new SBEmailModel();
            emailModel.objectId = contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Contact__c;
            emailModel.whatId = contract.Id;
            emailModel.subject = emailSubject;
            String body = emailTemplates.get(0).HtmlValue;
            body = emailBodyBasedOnCompany(body, contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Business_Unit__c);
            
            String quoteName = '';
            if(String.isNotBlank(contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Name)){
                quoteName = contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Name;
            }
            body = body.replaceAll('\\{!SBQQ__Quote__r.Name\\}', quoteName);
            
            String productGroup = '';
            if(productGroups != null && productGroups.size() > 0){
                productGroup = String.join(new List<String>(productGroups), ', ');
            }
            body = body.replaceAll('\\{!ProductGroup\\}', productGroup);
            
            String accountDetails = '';
            if(String.isNotBlank(contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Account__c)){
                accountDetails = contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Account__r.Name;
            }
            
            body = body.replaceAll('\\{!BillToAccountName\\}', accountDetails);
            
            
            String oppOwnerEmail = '';
            String oppOwnerName = '';
            if(String.isNotBlank(contract.SBQQ__RenewalOpportunity__r.Owner.Email)){
                oppOwnerEmail = contract.SBQQ__RenewalOpportunity__r.Owner.Email;
                //oppOwnerEmail = contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Sales_Rep_Email__c;
            }
            if(String.isNotBlank(contract.SBQQ__RenewalOpportunity__r.Owner_Name__c)){
                oppOwnerName = contract.SBQQ__RenewalOpportunity__r.Owner_Name__c;
                //oppOwnerName = contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Sales_Rep_Name__c;
            }
            body = body.replaceAll('\\{!OpportunityOwnerName\\}', oppOwnerName);
            body = body.replaceAll('\\{!OpportunityOwnerEmail\\}', '<a href="mailto:'+oppOwnerEmail+'" style="color: black;">'+oppOwnerEmail+'</a>');

            
            body = body.replaceAll('\\{\\{copyrightYear\\}\\}', String.valueOf((Date.today()).year()));

            
            emailModel.fromAddress = '';
            emailModel.emailBody = body;
            System.debug('SBRenewalNotification: Email Template Id: ' + emailTemplates.get(0).Id);
            
            if(String.isNotBlank(contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Account__c) &&
               sendEmailToEndUserForAccount.indexOf(contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Account__c) >= 0){
                   emailModel.toAddress = contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.End_User_Contact_Email__c;
               }
            if(String.isBlank(emailModel.toAddress)){
                emailModel.toAddress = contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Contact__r.Email;
            }
            System.debug('emailModel.toAddress: '+emailModel.toAddress);
            
            String ccAddresses = oppOwnerEmail;
            if(String.isNotBlank(ccEmails)){
                if(String.isNotBlank(ccAddresses)){
                    ccAddresses += ';';
                }
                ccAddresses += ccEmails;
            }
            if(String.isNotBlank(contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Account__r.Contract_Renewal_Notification_Emails__c)){
                if(String.isNotBlank(ccAddresses) && !ccAddresses.trim().endsWith(';')){
                    ccAddresses += ';';
                }
                ccAddresses += contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Account__r.Contract_Renewal_Notification_Emails__c;
            }
            emailModel.ccAddress = ccAddresses;
            if(String.isBlank(emailModel.toAddress) && String.isNotBlank(emailModel.ccAddress)){
                emailModel.toAddress = emailModel.ccAddress+'';
                emailModel.ccAddress = '';
            }
            if(contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Business_Unit__c!=null && 
               contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Business_Unit__c.equalsIgnoreCase(OI_COMPANY)){
                emailModel.fromAddress = SBEmailService.OI_NO_REPLY_EMAIL;
            }else{
                emailModel.fromAddress = SBEmailService.QUEST_NO_REPLY_EMAIL;
            }
            if(String.isNotBlank(emailModel.toAddress)){
                SBEmailService.sendEmailWithBody(emailModel);
            }
        }
    }
    
    
    
    public static string emailBodyBasedOnCompany(String body,String companyName)
    {
         if(companyName!=null && (companyName.equalsIgnoreCase(OI_COMPANY) ||
                                 companyName.equalsIgnoreCase(OI_COMPANY_NOSP))) {
             body = body.replaceAll('\\{\\{CompanyName\\}\\}', OI_COMPANY);
             body = body.replaceAll('\\{\\{CompanyNameFooter\\}\\}', 'One Identity, a Quest Software business');
             body = body.replaceAll('\\{\\{CompanyNameFooter2\\}\\}', 'One Identity LLC');
             body = body.replaceAll('\\{\\{CompanyUrl\\}\\}', 'oneidentity.com');

             body = body.replaceAll('\\{\\{logoImageSrc\\}\\}', mapConstants.containsKey('AUTO_RENEWAL_NOTIFICATION_OI_LOGO') ? mapConstants.get('AUTO_RENEWAL_NOTIFICATION_OI_LOGO') : '');

             body = body.replaceAll('\\{\\{FBID\\}\\}', 'OneID');
             body = body.replaceAll('\\{\\{LinkedInId\\}\\}', 'one-identity');
             body = body.replaceAll('\\{\\{TwitterId\\}\\}', 'OneIdentity');
             body = body.replaceAll('\\{\\{InstagramId\\}\\}', 'oneidentityiam');
         }else{
             body = body.replaceAll('\\{\\{CompanyName\\}\\}', QUEST_COMPANY);
             body = body.replaceAll('\\{\\{CompanyNameFooter\\}\\}', 'a Quest Software business');
             body = body.replaceAll('\\{\\{CompanyNameFooter2\\}\\}', 'Quest Software Inc');
             body = body.replaceAll('\\{\\{CompanyUrl\\}\\}', 'quest.com');

             body = body.replaceAll('\\{\\{logoImageSrc\\}\\}', mapConstants.containsKey('AUTO_RENEWAL_NOTIFICATION_QUEST_LOGO') ? mapConstants.get('AUTO_RENEWAL_NOTIFICATION_QUEST_LOGO') : '');

             body = body.replaceAll('\\{\\{FBID\\}\\}', 'questsoftware');
             body = body.replaceAll('\\{\\{LinkedInId\\}\\}', 'quest-software');
             body = body.replaceAll('\\{\\{TwitterId\\}\\}', 'quest');
             body = body.replaceAll('\\{\\{InstagramId\\}\\}', 'lifeatquest');
         }
            
        return body;
    }
}