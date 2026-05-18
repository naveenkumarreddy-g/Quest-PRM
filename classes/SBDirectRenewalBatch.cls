global without sharing class SBDirectRenewalBatch implements Queueable, Database.AllowsCallouts {
    
    global static final List<String> OPP_STATUS = new List<String>{'07 - Won & Submitted', '08 - Closed-Won', 'Closed Lost'};
    global static final String QUOTE_TYPE_RENEWAL = 'Renewal';
    global static final String QUOTE_STATUS = '3 - Sent to Customer';
    global static final String MODULE_NAME = 'SB_DIRECT_RENEWAL';
    global List<SBQQ__Quote__c> quoteLst;
    Date endDate = System.today();
    global static SB_Quote_Conversion_Job__c jobConversionObj = new SB_Quote_Conversion_Job__c();
    
    public SBDirectRenewalBatch() {
        if (String.isNotBlank(constantMap.get('DIRECT_QUOTE_CONVERSION_LEAD_TIME'))) {
            endDate = endDate.addDays(Integer.valueOf(constantMap.get('DIRECT_QUOTE_CONVERSION_LEAD_TIME')));
        }
        String quoteQuery = QueryUtility.getObjectFieldsQuery('SBQQ__Quote__c') + ',SBQQ__Opportunity2__r.Name FROM SBQQ__Quote__c where SBQQ__Type__c =:QUOTE_TYPE_RENEWAL AND Auto_Renewal__c = true AND SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.EndDate =:endDate AND ' +
            'SBQQ__Opportunity2__r.StageName NOT IN: OPP_STATUS AND SBQQ__Partner__c != NULL AND SBQQ__Primary__c = true AND SBQQ__Status__c != :QUOTE_STATUS' ;
        
        /*   if (String.isNotBlank(constantMap.get('NO_OF_DAYS'))) {
                Integer noOfDays = Integer.valueOf(constantMap.get('NO_OF_DAYS'));
                Datetime currentTime = Datetime.now().addDays(-noOfDays);
                System.debug('currentTime ' + currentTime);
                quoteQuery += ' AND CreatedDate <=:currentTime';
            }
        */
        if (String.isNotBlank(constantMap.get('DIRECT_QUOTE_CONVERSION_BATCH_COUNT'))) {
            Integer queryLimit = Integer.valueOf(constantMap.get('DIRECT_QUOTE_CONVERSION_BATCH_COUNT'));
            quoteQuery += ' LIMIT :queryLimit';
        }
        System.debug('SBDirectRenewalBatch:execute:quoteQuery' + quoteQuery);
        this.quoteLst = (List<SBQQ__Quote__c>) Database.query(quoteQuery);
        System.debug('SBDirectRenewalBatch:start:quoteLst' + this.quoteLst);
    }
    
    public void execute(QueueableContext context) {
        cloneQuote(quoteLst);
    }
    
    global static void cloneQuote(List<SBQQ__Quote__c> quoteLst) {
        List<SBQQ__Quote__c> newQuotes = new List<SBQQ__Quote__c>();
        Map<Id, SBQQ__Quote__c> quoteIdMap = new Map<Id, SBQQ__Quote__c>();
        List<SB_Quote_Conversion_Log__c> newSBQuoteConversionLogObjList = new List<SB_Quote_Conversion_Log__c>();
        try {
            String errorMessage = '';
            String body = '';   
            Map<Id, SBQQ__Quote__c> oppIdQuoteMap = new Map<Id, SBQQ__Quote__c>();
            for (SBQQ__Quote__c qt : quoteLst) {
                oppIdQuoteMap.put(qt.SBQQ__Opportunity2__c, qt);
            }
            System.debug('SBDirectRenewalBatch.cloneQuote oppIdQuoteMap ' + oppIdQuoteMap);
            List<SBQQ__Quote__c> erroredQuotes = new List<SBQQ__Quote__c>();
            List<Opportunity_Forecast_Group__c> forecastGroups = [SELECT Id, Opportunity__c FROM Opportunity_Forecast_Group__c WHERE Opportunity__c = :oppIdQuoteMap.keySet()];
            Set<SBQQ__Quote__c> finalQuotes = new Set<SBQQ__Quote__c>();
            for (Opportunity_Forecast_Group__c ofg : forecastGroups) {
                if (null != oppIdQuoteMap.get(ofg.Opportunity__c)) {
                    finalQuotes.add(oppIdQuoteMap.get(ofg.Opportunity__c));
                }
            }
            System.debug('finalQuotes ' + finalQuotes);
            
            for (SBQQ__Quote__c qt : quoteLst) {
                if (!finalQuotes.contains(qt)) {
                    erroredQuotes.add(qt);
                } else {
                    SBQQ__Quote__c targetQuote = setCloneQuoteValues(qt);
                    newQuotes.add(targetQuote);
                }
                quoteIdMap.put(qt.Id, qt);

                
            }
            System.debug('SBDirectRenewalBatch:execute:newQuotes' + newQuotes.size());
            Database.SaveResult[] saveResult = null;
            if (newQuotes.size() > 0) {
                saveResult = Database.insert(newQuotes, false);
                
                for (Integer i = 0; i < saveResult.size(); i++) {
                    SB_Quote_Conversion_Log__c newSBQuoteConversionLogObj = new SB_Quote_Conversion_Log__c();                                  
                    newSBQuoteConversionLogObj.SB_Quote_Conversion_Job__c = jobConversionObj.Id;
                    newSBQuoteConversionLogObj.Job_Step__c = SBQuoteConversionController.Step_1;
                    newSBQuoteConversionLogObj.Status__c = SBQuoteConversionController.JOB_STATUS_IN_PROGRESS;
                    newSBQuoteConversionLogObjList.add(newSBQuoteConversionLogObj);
                    if (!saveResult[i].isSuccess()) {
                        newSBQuoteConversionLogObj.Quote__c = newQuotes[i].SBQQ__Source__c;
                        erroredQuotes.add(newQuotes[i]);
                        for (Database.Error err : saveResult[i].getErrors()) {
                        	errorMessage = err.getMessage();
						}
                    }else{
                        newSBQuoteConversionLogObj.Quote__c = saveResult[i].getId();
                    }
                }
            }
            
            if (!erroredQuotes.isEmpty()) {
                
                for (SBQQ__Quote__c q : erroredQuotes) {
                    String key = q.SBQQ__Source__c;
                    if (String.isBlank(key)) {
                        key = q.Id;
                    }
                    body += '<a style="color: #016A9C;text-decoration: none" href="' + SSUtil.getSObjectUrl(quoteIdMap.get(key).Id) + '" target="_blank">' +  quoteIdMap.get(key).Name + '</a>  <a style="color: #016A9C;text-decoration: none" href="' + SSUtil.getSObjectUrl (quoteIdMap.get(key).SBQQ__Opportunity2__c) + '" target="_blank">' +  quoteIdMap.get(key).SBQQ__Opportunity2__r.Name + '</a> <br>';
                    
                    // Log Job
                    for(SB_Quote_Conversion_Log__c newSBQuoteConversionLogObj : newSBQuoteConversionLogObjList){
                        if(newSBQuoteConversionLogObj.Quote__c == quoteIdMap.get(key).Id){
                            newSBQuoteConversionLogObj.Error_Info__c = errorMessage;
                            newSBQuoteConversionLogObj.Status__c = SBQuoteConversionController.JOB_STATUS_ERROR;
                        }
                    }
                }
                //setEmailOnException(errorMessage, body);
            }           
            System.debug('SBDirectRenewalBatch:execute:newQuotes ' + newQuotes);
        } catch (Exception ex) {
            // Send an email to the Apex job's submitter notifying of job completion.
            String body = '';
            for (SBQQ__Quote__c q : quoteLst) {
                body += '<a style="color: #016A9C;text-decoration: none" href="' + SSUtil.getSObjectUrl(q.Id) + '" target="_blank">' + q.Name + '</a>  '+
                    '<a style="color: #016A9C;text-decoration: none" href="' + SSUtil.getSObjectUrl(q.SBQQ__Opportunity2__c) + '" target="_blank">' + q.SBQQ__Opportunity2__r.Name + '</a> <br>';
                
                    for(SB_Quote_Conversion_Log__c newSBQuoteConversionLogObj : newSBQuoteConversionLogObjList){
                        if(newSBQuoteConversionLogObj.Quote__c == q.Id){
                            newSBQuoteConversionLogObj.Error_Info__c = ex.getStackTraceString();
                            newSBQuoteConversionLogObj.Status__c = SBQuoteConversionController.JOB_STATUS_ERROR;
                        }
                    }
                }
            body += 'The Renewal Batch Job failed: error ' + ex.getMessage();
            //setEmailOnException(ex.getStackTraceString(), body);
        }
        try{
            if(!newSBQuoteConversionLogObjList.isEmpty()){
                insert newSBQuoteConversionLogObjList;
            }
        }catch(Exception e){
            System.debug('SBDirectRenewalBatch:cloneQuote:Log Exception:'+ e.getStackTraceString());
        }
    }
    
    public static SBQQ__Quote__c setCloneQuoteValues(SBQQ__Quote__c qt){
        SBQQ__Quote__c targetQuote = qt.clone(false, true, false, false);
        targetQuote.PO_Number__c = constantMap.get('DIRECT_QUOTE_CONVERSION_PO_NUMBER');
        targetQuote.SBQQ__Status__c = constantMap.get('DIRECT_QUOTE_CONVERSION_STATUS');
        targetQuote.ApprovalStatus__c ='Approved';
        targetQuote.SBQQ__Ordered__c = false;
        targetQuote.Siebel_Row_Id__c = '';
        targetQuote.SBQQ__Distributor__c = null;
        targetQuote.SBQQ__Partner__c = null;
        targetQuote.Quote_Source__c = constantMap.get('DIRECT_QUOTE_CONVERSION_SOURCE');
        targetQuote.SBQQ__Source__c = qt.Id;
        targetQuote.SBQQ__Primary__c = true;
        targetQuote.Renewal_Quote_Status__c = 'InProgress';    
        targetQuote.Renewal_Sub_Status__c = null;//'Needs Price Review';
        targetQuote.Quote_Sub_Status__c = null;
        targetQuote.Bill_To_Account__c = qt.Ship_To_Account__c;
        targetQuote.Bill_To_Contact__c = qt.Ship_To_Contact__c;
        targetQuote.Bill_to_County__c = qt.Ship_to_County__c;
        targetQuote.Bill_To_Legal_Entity__c = qt.Ship_To_Legal_Entity__c;
        targetQuote.Bill_To_Legal_Entity_Address__c = qt.Ship_To_Legal_Entity_Address__c;
        targetQuote.Bill_To_Location__c = qT.Ship_To_Location__c;
        targetQuote.Bill_To_Oracle_Customer__c =qt.Ship_To_Oracle_Customer__c;
        targetQuote.Bill_To_Org__c = targetQuote.Ship_To_Org__c;
        targetQuote.Bill_To_VAT_Status__c = null;
        targetQuote.BillToLegalEntity__c = targetQuote.ShipToLegalEntity__c;   
        targetQuote.Document_Type__c = 'Standard';
        return targetQuote;
    }
    
    @InvocableMethod
    public static void insertQuoteLines(List<Id> quoteIds) {
        Map<Id, Id> oldQuoteToNewQuoteMap = new Map<Id, Id>();
        List<SBQQ__Quote__c>qtLst = [SELECT Id,SBQQ__Source__c FROM SBQQ__Quote__c WHERE Id IN:quoteIds];
        for (SBQQ__Quote__c q : qtLst) {
            oldQuoteToNewQuoteMap.put(q.SBQQ__Source__c, q.Id);
        }
        if (oldQuoteToNewQuoteMap.size() > 0) {
            insertUpdateQuoteLines(oldQuoteToNewQuoteMap);
        }
    }
    
    public static void insertUpdateQuoteLines(Map<Id, Id> oldQuoteToNewQuoteMap) {
        List<SBQQ__QuoteLine__c> newLines = new List<SBQQ__QuoteLine__c>();
        Map<Id, SBQQ__QuoteLine__c> oldLineToNewLineMap = new Map<Id, SBQQ__QuoteLine__c>();
        Set<Id> oppIds = new Set<Id>();
        String body = '';            
        Set<Id> quoteIds = oldQuoteToNewQuoteMap.keySet();
        String quoteLineQuery = QueryUtility.getObjectFieldsQuery('SBQQ__QuoteLine__c') + ' FROM SBQQ__QuoteLine__c where SBQQ__Quote__c IN: quoteIds' ;
        System.debug('SBDirectRenewalBatch:execute:quoteLineQuery' + quoteLineQuery);
        List<SBQQ__QuoteLine__c> existingQuoteLines = (List<SBQQ__QuoteLine__c>) Database.query(quoteLineQuery);
        System.debug('SBDirectRenewalBatch:execute:existingQuoteLines' + existingQuoteLines);
        try {
            for (Id qt : quoteIds) {
                List<SBQQ__QuoteLine__c> toCloneQL = new List<SBQQ__QuoteLine__c>();
                for (SBQQ__QuoteLine__c qline : existingQuoteLines) {
                    oppIds.add(qline.SBQQ__Quote__r.SBQQ__Opportunity2__c);
                    if (qline.SBQQ__Quote__c == qt) {
                        toCloneQL.add(qline);
                    }
                }
                for (SBQQ__QuoteLine__c quoteLine : toCloneQL) {
                    SBQQ__QuoteLine__c targetQuoteLine = quoteLine.clone(false, true, false, false);
                    System.debug('SBDirectRenewalBatch:execute:quoteId' + oldQuoteToNewQuoteMap.get(qt));
                    targetQuoteLine.SBQQ__Quote__c = oldQuoteToNewQuoteMap.get(qt); //targetQuote.Id;
                    newLines.add(targetQuoteLine);
                    oldLineToNewLineMap.put(quoteLine.Id, targetQuoteLine);
                }
            }
            System.debug('SBDirectRenewalBatch:execute:newLines' + newLines.size());
            if (!newLines.isEmpty()) {
                insert newLines;
            }
            List<SBQQ__QuoteLine__c> updatedLines = new List<SBQQ__QuoteLine__c>();
            for (SBQQ__QuoteLine__c quoteLine : newLines) {
                if (quoteLine.SBQQ__RequiredBy__c != null) {
                    quoteLine.SBQQ__RequiredBy__c = oldLineToNewLineMap.get(quoteLine.SBQQ__RequiredBy__c).Id;
                    updatedLines.add(quoteLine);
                }
            }
            update updatedLines;
              
            //Delete Opppotunity Partners
           deleteOpportunityPartners (oppIds);
            
        } catch (Exception ex) {
            // Send an email to the Apex job's submitter notifying of job completion.
            for (SBQQ__QuoteLine__c q : existingQuoteLines) {
                body += '<a style="color: #016A9C;text-decoration: none" href="' + SSUtil.getSObjectUrl(q.SBQQ__Quote__c) + '" target="_blank">' + q.SBQQ__Quote__r.Name + '</a> <br>';
            }
            setEmailOnException(ex.getStackTraceString(), body);
        }
    }
   

    public static void deleteOpportunityPartners(Set<Id> oppIds) {
        List<Opportunity_Partners__c> oppPartners = [SELECT Id,Partner_Role__c,Partners__c,Opportunity__c,Partner_Tier__c,Primary__c,PSO_Partner_Amount_Under_Purchased__c,PSO_Partner_Model__c
                FROM Opportunity_Partners__c
                WHERE Opportunity__c IN:oppIds AND Partners__c != NULL];
        if (oppPartners.size() > 0) {
            delete oppPartners;
        }
    }

    
    public static Map<String, String> constantMap {
        get {
            if (constantMap == null) {
                constantMap = SBSettingsHelper.fetchSBConstant(MODULE_NAME);
            }
            return constantMap;
        }
        set;
    }
    
    public static void setEmailOnException(String exceptionMessage, String emailBody) {
        String toAddress = constantMap.get('DIRECT_QUOTE_CONVERSION_EMAIL_RECEPIENTS');
        String body = constantMap.get('DIRECT_QUOTE_CONVERSION_EMAIL_BODY') + emailBody;
        
        SBEmailModel emailModel = new SBEmailModel();
        emailModel.toAddress = toAddress;
        emailModel.subject = 'Auto Renewal job Completed';
        //emailModel.emailBody = body + ' <br/> The Renewal Batch Job failed: error  ' + exceptionMessage;
        emailModel.emailBody = body;
        SBEmailService.sendEmailWithBody(emailModel);
    }
   
}