global class SBAutoRenewalChannelToDirectBatch implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful {
    
    //fetch all the Quotes to be Ordered
	global Database.QueryLocator start(Database.BatchableContext BC) {

        
      	String selectClause = 'Id, Name, SBQQ__Opportunity2__c, SBQQ__Opportunity2__r.Name, Owner.Name,Owner.FirstName,Owner.LastName,SBQQ__SalesRep__r.Business_Unit__c,Bill_To_Account__r.Name,Bill_To_Account__r.SiebelAccountId__c';
       	selectClause += ',Bill_To_Account__r.User_Organization__c,Bill_To_Account__r.Payment_Terms__c,Bill_To_Account__r.Account_Segment__c,Bill_To_Account__r.Global_Geographic_Region__c';
        selectClause += ',Bill_To_Account__r.Geographic_Global_Sub_Region__c,Bill_To_Account__r.Status__c,Ship_To_Account__r.Name,Ship_To_Account__r.Status__c';
        selectClause += ',Ship_To_Account__r.SiebelAccountId__c,Ship_To_Account__r.User_Organization__c,End_User_Account__r.Name,End_User_Account__r.Status__c';
        selectClause += ',End_User_Account__r.User_Organization__c,SBQQ__Account__r.Name,SBQQ__PrimaryContact__r.Name,Bill_To_Contact__r.Name,Bill_To_Contact__r.FirstName';
        selectClause += ',Bill_To_Contact__r.LastName,Bill_To_Contact__r.Email,End_User_Contact__r.Name,Ship_To_Contact__r.Name';
        selectClause += ',Ship_To_Account__c, Ship_To_Contact__c, Ship_to_County__c,Ship_To_Legal_Entity__c, Ship_To_Legal_Entity_Address__c, Ship_To_Location__c';
        selectClause += ',Ship_To_Oracle_Customer__c, Ship_To_Org__c, ShipToLegalEntity__c, SBQQ__Source__c ';

        
        String qSql = 'SELECT ' + selectClause + ' FROM SBQQ__Quote__c WHERE ';
        String defaultCrieria = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.CHANNEL_TO_DIRECT_CRITERIA_DEFAULT);
        String dateRange = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.CHANNEL_TO_DIRECT_CRITERIA_DATE_RANGE );
        String quoteStatus = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.CHANNEL_TO_DIRECT_CRITERIA_QUOTE_STATUS );
        String optionalCriteria = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.CHANNEL_TO_DIRECT_CRITERIA_OPTIONAL);
        String limitRows = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.CHANNEL_TO_DIRECT_LIMIT_RECORDS );
        
        qSql += defaultCrieria;
        if (!String.isBlank(dateRange))
            qSql += ' AND ' + dateRange;
        if (!String.isBlank(quoteStatus))
            qSql += ' AND ' + quoteStatus;
        if (!String.isBlank(optionalCriteria))
            qSql += ' AND ' + optionalCriteria;
        
        qSql += ' ORDER BY SBQQ__Account__c ';
        if (!String.isBlank(limitRows))
            qSql += limitRows;
        
		System.debug('SBAutoRenewalChannelToDirectBatch: start: query to fetch records ' + qSql);
        return Database.getQueryLocator(qSql); 
	}

    //for each Batch Size (typically 500), a separate transactional context is created
    //within each transactional context, fire up 10 Queueuable Jobs or the Available Jobs
    //if < 10 are available based on current flex queue size
    //divide up the per batch quotes to be processed for each Queueable Job and execute them 
    //in parallel
	global void execute(Database.BatchableContext BC, List<SBQQ__Quote__c> quotesToConvertList) {
		System.debug('SBAutoRenewalChannelToDirectBatch: execute: batch size ' + quotesToConvertList.size());

        List<SBQQ__Quote__c> newQuotes = new List<SBQQ__Quote__c>();
        Map<Id, SBQQ__Quote__c> quoteIdMap = new Map<Id, SBQQ__Quote__c>();
        
        try {
            String errorMessage = '';
            String body = '';   
            Map<Id, SBQQ__Quote__c> oppIdQuoteMap = new Map<Id, SBQQ__Quote__c>();
            for (SBQQ__Quote__c qt : quotesToConvertList) {
                oppIdQuoteMap.put(qt.SBQQ__Opportunity2__c, qt);
            }
            System.debug('SBAutoRenewalChannelToDirectBatch: execute: oppIdQuoteMap ' + oppIdQuoteMap);
            List<SBQQ__Quote__c> erroredQuotes = new List<SBQQ__Quote__c>();
            
            //what is this for
            List<Opportunity_Forecast_Group__c> forecastGroups = [SELECT Id, Opportunity__c FROM Opportunity_Forecast_Group__c WHERE Opportunity__c = :oppIdQuoteMap.keySet()];
            Set<SBQQ__Quote__c> finalQuotes = new Set<SBQQ__Quote__c>();
            for (Opportunity_Forecast_Group__c ofg : forecastGroups) {
                if (null != oppIdQuoteMap.get(ofg.Opportunity__c)) {
                    finalQuotes.add(oppIdQuoteMap.get(ofg.Opportunity__c));
                }
            }
            System.debug('SBAutoRenewalChannelToDirectBatch: execute: finalQuotes ' + finalQuotes);
            
            for (SBQQ__Quote__c qt : quotesToConvertList) {
                if (!finalQuotes.contains(qt)) {
                    erroredQuotes.add(qt);
                } else {
                    SBQQ__Quote__c targetQuote = setCloneQuoteValues(qt);
                    newQuotes.add(targetQuote);
                }
                quoteIdMap.put(qt.Id, qt);
            }
            System.debug('SBAutoRenewalChannelToDirectBatch: execute: newQuotes' + newQuotes.size());
            Database.SaveResult[] saveResult = null;
            
            List<String> directQuoteList = new List<String>();
            if (newQuotes.size() > 0) {
                saveResult = Database.insert(newQuotes, false);
                
                for (Integer i = 0; i < saveResult.size(); i++) {
                    if (!saveResult[i].isSuccess()) {
                        erroredQuotes.add(newQuotes[i]);
                        for (Database.Error err : saveResult[i].getErrors()) {
                            errorMessage = err.getMessage();
                        }
                    }
                    else 
                        directQuoteList.add(newQuotes[i].Id);
                }
            }
            
            if (!erroredQuotes.isEmpty()) {
                for (SBQQ__Quote__c q : erroredQuotes) {
                    String key = q.SBQQ__Source__c;
                    if (String.isBlank(key)) {
                        key = q.Id;
                    }
                    body += '<a style="color: #016A9C;text-decoration: none" href="' + SSUtil.getSObjectUrl(quoteIdMap.get(key).Id) + '" target="_blank">' +  quoteIdMap.get(key).Name + '</a>  <a style="color: #016A9C;text-decoration: none" href="' + SSUtil.getSObjectUrl (quoteIdMap.get(key).SBQQ__Opportunity2__c) + '" target="_blank">' +  quoteIdMap.get(key).SBQQ__Opportunity2__r.Name + '</a> <br>';
                }
                setEmailOnException(errorMessage, body);
            }           
            System.debug('SBAutoRenewalChannelToDirectBatch: execute: newQuotes ' + newQuotes);
            System.debug('SBAutoRenewalChannelToDirectBatch: execute: directQuoteList size ' + directQuoteList.size());
            
          //  if (directQuoteList.size() > 0) 
           //     updateListPriceOnQuotes(directQuoteList);
           // System.debug('SBAutoRenewalChannelToDirectBatch: execute: price updatted on direct quotes ' + directQuoteList.size());
            
        } catch (Exception ex) {
            // Send an email to the Apex job's submitter notifying of job completion.
            String body = '';
            for (SBQQ__Quote__c q : quotesToConvertList) {
                body += '<a style="color: #016A9C;text-decoration: none" href="' + SSUtil.getSObjectUrl(q.Id) + '" target="_blank">' + q.Name + '</a>  '+
                    '<a style="color: #016A9C;text-decoration: none" href="' + SSUtil.getSObjectUrl(q.SBQQ__Opportunity2__c) + '" target="_blank">' + q.SBQQ__Opportunity2__r.Name + '</a> <br>';
            }
            body += 'The Renewal Batch Job failed: error ' + ex.getMessage();
            setEmailOnException(ex.getStackTraceString(), body);
        }
    }
    
    public static SBQQ__Quote__c setCloneQuoteValues(SBQQ__Quote__c qt){
       	System.debug('SBAutoRenewalChannelToDirectBatch: setCloneQuoteValues: qt ' + qt);
        SBQQ__Quote__c targetQuote = qt.clone(false, true, false, false);
        targetQuote.PO_Number__c = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.CHANNEL_TO_DIRECT_QUOTE_PO_NUMBER);// constantMap.get('DIRECT_QUOTE_CONVERSION_PO_NUMBER');
        targetQuote.SBQQ__Status__c = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.CHANNEL_TO_DIRECT_QUOTE_STATUS);//constantMap.get('DIRECT_QUOTE_CONVERSION_STATUS');
        targetQuote.ApprovalStatus__c ='Approved';
        targetQuote.SBQQ__Ordered__c = false;
        targetQuote.Siebel_Row_Id__c = '';
        targetQuote.SBQQ__Distributor__c = null;
        targetQuote.SBQQ__Partner__c = null;
        targetQuote.Quote_Source__c = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.CHANNEL_TO_DIRECT_QUOTE_SOURCE);//CHANNEL_TO_DIRECT_QUOTE_SOURCE constantMap.get('DIRECT_QUOTE_CONVERSION_SOURCE');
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
        targetQuote.SBQQ__Type__c = 'Renewal';
        targetQuote.Quote_Comments__c = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.CHANNEL_TO_DIRECT_QUOTE_COMMENTS);
        return targetQuote;
    }
    
    /*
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
    */
    public static void setEmailOnException(String exceptionMessage, String emailBody) {
        String toAddress = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.CHANNEL_TO_DIRECT_QUOTE_EMAIL_RECEPIENTS);//constantMap.get('DIRECT_QUOTE_CONVERSION_EMAIL_RECEPIENTS');
        String body = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.CHANNEL_TO_DIRECT_QUOTE_EMAIL_BODY) + emailBody;
        
        SBEmailModel emailModel = new SBEmailModel();
        emailModel.toAddress = toAddress;
        emailModel.subject = 'Channel to Direct Quote Conversion Batch Job failed';
        emailModel.emailBody = body + ' <br/> The Channel to Direct Quote Conversion Batch Job failed: error  ' + exceptionMessage;
        SBEmailService.sendEmailWithBody(emailModel);
    }
    
   /* public static void updateListPriceOnQuotes(List<String> directQuoteList) {
        LIST<SBQQ__QuoteLine__c> qlList = [	 
            SELECT ID, SBQQ__Quote__c, Name, 
            SBQQ__PricebookEntryId__c,
            SBQQ__CustomerPrice__c,
            SBQQ__SpecialPrice__c,
            SBQQ__PartnerPrice__c,
            SBQQ__ListPrice__c,
            SBQQ__RegularPrice__c,
            SBQQ__NetPrice__c,
            SBQQ__ProratedListPrice__c,
            SBQQ__ProratedPrice__c,
            Renewal_Base_Price__c, 
            Special_Price__c, SBQQ__ProrateMultiplier__c, Comments__c   
            FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__C in: directQuoteList  
            order by CREATEDDATE asc ];
        
        for (SBQQ__QuoteLine__c ql : qlList) {
            String pbeId = ql.SBQQ__PricebookEntryId__c;
            if (!String.isBlank(pbeId)) {
                PriceBookEntry pbe = [SELECT ID, UnitPrice FROM PriceBookEntry WHERE ID =: pbeId LIMIT 1];
                if (pbe != null) {
                    ql.SBQQ__CustomerPrice__c = null;
                    ql.SBQQ__SpecialPrice__c = null;
                    ql.SBQQ__PartnerPrice__c = null;
                    ql.SBQQ__ListPrice__c = pbe.UnitPrice;
                    ql.SBQQ__RegularPrice__c = pbe.UnitPrice;
                    ql.SBQQ__NetPrice__c = pbe.UnitPrice;
                    ql.SBQQ__ProratedListPrice__c = pbe.UnitPrice * ql.SBQQ__ProrateMultiplier__c;   
                    ql.Renewal_Base_Price__c = pbe.UnitPrice; 
                    ql.Special_Price__c = null;
                    ql.Comments__c = 'Direct Quote conversion successful';
                }        
            }
        }
        
        Update qlList;        
    }*/
    
	global void finish(Database.BatchableContext BC) {
    	//AsyncApexJob a = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email FROM AsyncApexJob WHERE Id = :BC.getJobId()]; 
        //System.debug('Auto Renewal Order creation Batch:: The batch Apex job processed  @ '+ system.now()  +', Total: ' + a.TotalJobItems +); 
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
                String pbeId = quoteLine.SBQQ__PricebookEntryId__c;
                System.debug('SBDirectRenewalBatch:execute:pbeId' + pbeId);
                if (!String.isBlank(pbeId)) {
                    PriceBookEntry pbe = [SELECT ID, UnitPrice FROM PriceBookEntry WHERE ID =: pbeId LIMIT 1];
                    if (pbe != null) {
                        quoteLine.SBQQ__ListPrice__c = pbe.UnitPrice;
                        quoteLine.SBQQ__RegularPrice__c = pbe.UnitPrice;
                        quoteLine.SBQQ__NetPrice__c = pbe.UnitPrice;
                        quoteLine.SBQQ__ProratedListPrice__c = pbe.UnitPrice * quoteLine.SBQQ__ProrateMultiplier__c;   
                        quoteLine.Renewal_Base_Price__c = pbe.UnitPrice;                        
                    }        
                }
                if (quoteLine.SBQQ__RequiredBy__c != null) {
                    quoteLine.SBQQ__RequiredBy__c = oldLineToNewLineMap.get(quoteLine.SBQQ__RequiredBy__c).Id;
                }                
                quoteLine.SBQQ__CustomerPrice__c = null;
                quoteLine.SBQQ__SpecialPrice__c = null;
                quoteLine.SBQQ__PartnerPrice__c = null;
                quoteLine.Special_Price__c = null;
                quoteLine.Comments__c = 'Direct Quote conversion successful';
                updatedLines.add(quoteLine);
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

}