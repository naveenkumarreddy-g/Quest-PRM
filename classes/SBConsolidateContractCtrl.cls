/**
* Created by hmudunuri on 12/1/20.
*/

public without sharing class SBConsolidateContractCtrl {
    
    @AuraEnabled
    public static SBContractRenewTreeCtrl.CurrentAccountWrapper getCurrentAccountWrapper(String currentAccId) {
        
        return SBContractRenewTreeCtrl.getCurrentAccountWrapper(currentAccId);
    }
    
    @AuraEnabled
    public static ContractCoTermWrapper getCoTermEndDate(String[] contractIds, String selectedContracts) {
        ContractCoTermWrapper coTermWrapper = new ContractCoTermWrapper();
        Date endDate;
        Contract contract;
        System.debug('SBConsolidateContractCtrl:getCoTermEndDate:contractIds' + contractIds);
        System.debug('SBConsolidateContractCtrl:getCoTermEndDate:selectedContracts' + selectedContracts);
        
        List<Contract> contracts = SBContractRenewSelector.queryContracts(contractIds);
        List<SBContractRenewTreeCtrl.ContractCoTermWrapper> contractCoTermWrappers = SBContractRenewTreeCtrl.getContractCoTermWrappers(selectedContracts);
        if (contracts.size() > 0) {
            endDate = contracts[0].EndDate;
            contract = contracts[0];
            System.debug('SBConsolidateContractCtrl:getCoTermEndDate:contract' + contract);
        }
        if (endDate != null && contract != null) {
            endDate = endDate.addDays(1);
            for (SBContractRenewTreeCtrl.ContractCoTermWrapper wrapper : contractCoTermWrappers) {
                if (wrapper.Id == contract.Id) {
                    coTermWrapper.id = wrapper.Id;
                    coTermWrapper.defaultValue = wrapper.defaultValue;
                    coTermWrapper.startDate = Datetime.now().format('yyyy-MM-dd');
                    coTermWrapper.endDate = String.valueof(endDate);
                }
            }
        }
        System.debug('SBConsolidateContractCtrl:getCoTermEndDate:endDate' + endDate);
        System.debug('SBConsolidateContractCtrl:getCoTermEndDate:coTermWrapper' + coTermWrapper);
        return coTermWrapper;
    }
    
    @AuraEnabled
    public static String consolidateMultipleContracts(String selectedRows, String selectedContracts, String masterContract,
                                                      String selectedMasterAccount, String selectedStartDate, String opportunityId) { //String yyyy-mm-dd
                                                          
                                                          return SBContractRenewTreeCtrl.renewMultipleContracts(selectedRows, selectedContracts, masterContract, selectedMasterAccount, selectedStartDate, opportunityId);
                                                      }
    
    @AuraEnabled
    public static String createConsolidatedQuote(String opportunityId, String startDate, String endDate) {
        SBQQ__Quote__c quote = new SBQQ__Quote__c();
        String quoteId;
        try {
            newQuote(opportunityId, quote, startDate, endDate);
            quoteId = quote.Id;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return quoteId;
    }
    
    @AuraEnabled
    public static String queueContractsToTerminate(String quoteId, List<String> contractIds, String startDate, String endDate) {
        ID jobID;
        try {
            if(!Test.isRunningTest())
                jobID  = System.enqueueJob(new SBConsolidateContractAsync(quoteId,contractIds,startDate,endDate));
            System.debug('SBConsolidateContractCtrl:queueContractsToTerminate:jobID '+jobID);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return jobID;
    }
    
    @AuraEnabled
    public static String buildExtensionQuote(String quoteId, String startDate, String endDate) {
        try {
            System.debug('SBConsolidateContractCtrl:buildExtensionQuote:Entered');
            List<SBQQ__QuoteLine__c> amendQuoteLines = queryQuoteLines(quoteId);
            Map<Id, SBQQ__QuoteLine__c> oldLineIdsByNewLinesMap = new Map<Id, SBQQ__QuoteLine__c>();
            if (amendQuoteLines.size() > 0) {
                for (SBQQ__QuoteLine__c line : amendQuoteLines) {
                    SBQQ__QuoteLine__c newLine = line.clone(false, true, false, false);
                    newLine.SBQQ__Quote__c = quoteId;
                    newLine.SBQQ__Quantity__c = line.SBQQ__PriorQuantity__c;
                    newLine.SBQQ__PriorQuantity__c = null;
                    newLine.SBQQ__UpgradedAsset__c = null;
                    newLine.SBQQ__UpgradedSubscription__c = null;
                    newLine.SBQQ__StartDate__c = Date.valueOf(startDate);
                    newLine.SBQQ__EndDate__c = amendQuoteLines[0].SBQQ__EndDate__c;
                    //carrying references to the original subscriptions and assets
                    if (line.SBQQ__UpgradedAsset__c != null) {
                        newLine.Merged_Asset__c = line.SBQQ__UpgradedAsset__c;
                        newLine.Merged_Entitlement__c = line.SBQQ__UpgradedAsset__r.Entitlement_ID__c;
                    } else if (line.SBQQ__UpgradedSubscription__c != null) {
                        newLine.Merged_Subscription__c = line.SBQQ__UpgradedSubscription__c;
                        newLine.Merged_Entitlement__c = line.SBQQ__UpgradedSubscription__r.Entitlement_ID__c;
                    }
                    oldLineIdsByNewLinesMap.put(line.Id, newLine);
                    System.debug('SBConsolidateContractCtrl:buildExtensionQuote:newLine' + newLine);
                }
                System.debug('SBConsolidateContractCtrl:buildExtensionQuote:oldLineIdsByNewLinesMap.keySet().size(): ' + oldLineIdsByNewLinesMap.keySet().size());
                if (oldLineIdsByNewLinesMap.keySet().size() > 0) {
                    //disabling calculation for one instance to avoid row lock errors on the update and processing time
                    SBQQ.TriggerControl.disable();
                    insert oldLineIdsByNewLinesMap.values();
                    SBQQ.TriggerControl.enable();
                    
                    for (SBQQ__QuoteLine__c line : oldLineIdsByNewLinesMap.values()) {
                        if (line.SBQQ__RequiredBy__c != null && oldLineIdsByNewLinesMap.containsKey(line.SBQQ__RequiredBy__c)) {
                            line.SBQQ__RequiredBy__c = oldLineIdsByNewLinesMap.get(line.SBQQ__RequiredBy__c).Id;
                        }
                    }
                    SBQQ.TriggerControl.disable();
                    update oldLineIdsByNewLinesMap.values();
                    SBQQ.TriggerControl.enable();

                    sendSuccessEmail(quoteId);
                }
            }
        } catch (Exception e) {
            System.debug('SBConsolidateContractCtrl:buildExtensionQuote:exception' + e.getMessage());
            // throw new AuraHandledException(e.getMessage());
        }
        return quoteId;
    }
    
    public static void sendSuccessEmail(String quoteId){
        System.debug('SBConsolidateContractCtrl:sendSuccessEmail:quoteId' + quoteId);
        String Email = '';
        if(quoteId != null && quoteId != '')
        {
            List<SBQQ__Quote__c> lstQuote = [Select Id,Createdby.name ,CreatedBy.Email,Name from SBQQ__Quote__c where Id =:quoteId];
            System.debug('SBConsolidateContractCtrl:sendSuccessEmail:lstQuote' + lstQuote);
            if(lstQuote.size() > 0)
            {
                Email = lstQuote[0].CreatedBy.Email;
                System.debug('SBConsolidateContractCtrl:sendSuccessEmail:Email' + Email);
                EmailTemplate tmp = [Select id,body,Subject,HtmlValue from EmailTemplate where developerName = 'Quote_Email_Template'];
                if(tmp != null)
                {
                    List<Messaging.SingleEmailMessage> mails =   new List<Messaging.SingleEmailMessage>();
                    Messaging.SingleEmailMessage       mail  =   new Messaging.SingleEmailMessage();
                    
                    List<String> sendTo = new List<String>();
                    sendTo.add(Email);
                    mail.setToAddresses(sendTo);
                    
                    mail.setSubject(tmp.Subject);
                    tmp.HtmlValue=tmp.HtmlValue.replace('[User]', lstQuote[0].CreatedBy.Name);
                    tmp.HtmlValue=tmp.HtmlValue.replace('[url]', system.URL.getSalesforceBaseUrl().toExternalForm()+'/'+lstQuote[0].id);
                    tmp.HtmlValue=tmp.HtmlValue.replace('[Quote Number]', lstQuote[0].Name);
                    mail.setHtmlBody(tmp.HtmlValue);
                    mails.add(mail);
                    Messaging.sendEmail(mails);
                }
            }
            
        }
    }
    public static List<SBQQ__QuoteLine__c> queryQuoteLines(Id quoteId) {
        List<SBQQ__QuoteLine__c> quoteLines = new List<SBQQ__QuoteLine__c >();
        String query = 'SELECT ' + String.join(new List<String>(Schema.getGlobalDescribe().get('SBQQ__QuoteLine__c').getDescribe().fields.getMap().keySet()), ',') +
            ' ,SBQQ__RenewedSubscription__r.Renewal_Base_Price__c,SBQQ__RenewedSubscription__r.CurrencyIsoCode,SBQQ__RenewedAsset__r.Renewal_Base_Price__c,SBQQ__RenewedAsset__r.CurrencyIsoCode, ' +
            'SBQQ__UpgradedAsset__r.Entitlement_ID__c,SBQQ__UpgradedSubscription__r.Entitlement_ID__c ' +
            ' FROM SBQQ__QuoteLine__c where SBQQ__Quote__r.Merged_Quote_Id__c = : quoteId ORDER BY SBQQ__Quote__c,SBQQ__EndDate__c DESC';
        System.debug('SBQuoteCloneService: queryQuoteLines: query: ' + query);
        quoteLines = Database.query(query);
        return quoteLines;
    }
    
    public static HttpRequest getHttpRequest(String contractId, String quoteId, String startDate) {
        SBContractAmendModel.SBContractAmendRequest requestBody = new SBContractAmendModel.SBContractAmendRequest();
        requestBody.contractId = contractId;
        requestBody.quoteId = quoteId;
        requestBody.startDate = startDate;
        String jsonBody = JSON.serialize(requestBody);
        HttpRequest req = new HttpRequest();
        req.setTimeout(120000);
        req.setEndpoint('callout:UI_API_Named_Credentials/services/apexrest/Contract/v1/services/amendAPI/*');
        req.setHeader('Accept', 'application/json');
        req.setHeader('Content-Type', 'application/json');
        req.setMethod('POST');
        req.setBody(jsonBody);
        return req;
    }
    
    public static Boolean newQuote(id oppId, SBQQ__Quote__c quote,String startDate, String endDate) {
        String quoteId = '';
        String errorMsg = '';
        String poNumber = '';
        Boolean EDIquote = false;
        
        System.debug('\n oppId==' + oppId);
        String quoteName;
        boolean isFirstQuote = false;
        
        if (oppId != null) {
            quote.Merged_Quote__c = true;
            List<SBQQ__Quote__c> existingQuotes = [select Id from SBQQ__Quote__c where SBQQ__Opportunity2__c = :oppId limit 1];
            if (existingQuotes == null || existingQuotes.size() == 0) {
                isFirstQuote = true;
            }
            
            string oppQuery = QueryUtility.getObjectFieldsQuery('Opportunity') + ' From Opportunity where Id=:oppId ' ;
            List<Opportunity> opportunities = (List<Opportunity>) Database.Query(oppQuery);
            Opportunity opportunity = opportunities != null && !opportunities.isEmpty() ? opportunities[0] : null;
            User salesRep = [select Id,CompanyName,Business_Unit__c from User where Id = :UserInfo.getUserId()];
            
            
            //Make sure opportunity meets the criteria for quote creation
            String oppCurrencyIsoCode = opportunity.CurrencyIsoCode;
            String businessUnit = salesRep.CompanyName != null ? salesRep.CompanyName : 'Quest' ;
            
            String quoteBusinessUnit = Q2CUtility.getQuoteBusinessUnit(businessUnit);
            String accountRegion = opportunity.Account.Global_Geographic_Region__c;
            
            
            //Get the pricebook.
            //Q2C2 for EDI quotes we already have the pricebook on the PO and Oppty, for other quotes use the same lookup query as before.
            id pricebookId = null;
            if (EDIQuote) {
                pricebookId = opportunity.Pricebook2Id;
            } else {
                
                Pricebook2 matchingPrcPricebook2 = Q2CUtility.getPriceBookNameByRegionCurrency(quoteBusinessUnit, accountRegion, oppCurrencyIsoCode);
                
                string priceBookQuery = '';
                if (quoteBusinessUnit == 'OneIdentity')
                    priceBookQuery = QueryUtility.getObjectFieldsQuery('Pricebook2') + ' From Pricebook2 where CurrencyIsoCode=:oppCurrencyIsoCode AND NAME LIKE \'OI%\' AND IsActive=true ' ; else
                        priceBookQuery = QueryUtility.getObjectFieldsQuery('Pricebook2') + ' From Pricebook2 where CurrencyIsoCode=:oppCurrencyIsoCode AND IsActive=true ' ;
                
                System.debug('GK: PriceBookQuery: ' + priceBookQuery);
                List<Pricebook2> pricebook2s = (List<Pricebook2>) Database.Query(priceBookQuery);
                system.debug('GK: Default Pricebook is: ' + pricebook2s);
                Pricebook2 pricebook2 = pricebook2s != null && !pricebook2s.isEmpty() ? pricebook2s[0] : null;
                System.debug('\n priceBookQuery==' + priceBookQuery);
                //System.debug('\n pricebook2=='+pricebook2.Id);
                
                if (quoteBusinessUnit != null && matchingPrcPricebook2 != null) {
                    pricebook2 = matchingPrcPricebook2;
                }
                
                
                pricebookId = pricebook2.id;
                System.debug('GK: selected pricebook is: ' + pricebook2);
            }
            
            system.debug('*** ldw pricebook id ' + pricebookid);
            
            
            //Old way of getting payment term. New way is to get it from bill to account
            //String paymentTerm = pricebook2 != null && pricebook2.Payment_Terms__c !=null ? pricebook2.Payment_Terms__c : null ;
            String paymentTerm;
            if (accountRegion == 'LATAM')
                paymentTerm = 'Net 60'; else
                    paymentTerm = opportunity.Account.Payment_Terms__c;
            
            paymentTerm = paymentTerm == null ? 'Net 30' : paymentTerm;
            
            System.debug('\n paymentTerm==' + paymentTerm);
            
            if (Q2CUtility.isOppStatusBookedClosedCancelled(opportunity)) {
                errorMsg = 'Quote creation not allowed for opportunity stage. Please contact your administrator.';
                return false;
            }
            
            if (opportunity != null && opportunity.Competitor_Status__c == null) {
                errorMsg = LABEL.Competitor_Status_Required;
                return false;
            }
            
            if (opportunity != null && opportunity.Competitor_Status__c == 'Competition Identified' && opportunity.Competitor_Count__c == 0) {
                errorMsg = 'Atleast one Competitor should be added if Competitor Status is Competition Identified';
                return false;
            }
            
            boolean validQuoteUserProfile = Q2CUtility.isValidCreateQuoteProfile(salesRep.Id);
            if (!validQuoteUserProfile) {
                errorMsg = 'Quote creation not allowed for your profile. Please contact your administrator.';
                return false;
            }
            
            
            if (pricebookid == null) {    //Q2C2 LDW id can come from EDI PO / Oppty or from query above
                
                errorMsg = 'No matching price book found for the opportunity. Please contact your administrator.';
                return false;
            }
            
            if (opportunity != null) {
                
                List<Opportunity_Partners__c> oppPartners = Q2CUtility.getOpportunityPartners(opportunity);
                System.debug('\n oppPartners==' + oppPartners);
                
                List<OpportunityContactRole> oppContactRoles = Q2CUtility.getOpportunityContactRoles(opportunity);
                System.debug('\n oppContactRoles==' + oppContactRoles);
                
                //LDW 11/17/19 cleanup - getting rid of unnecessary oppty queries.  Verify that oppty has contact role before allowing quote creation.
                if (oppContactRoles == null || oppContactRoles.size() == 0) {
                    errorMsg = 'Cannot create quote when there are no Contact Roles associated to the opportunity.';
                    return false;
                }
                
                OpportunityContactRole oppContactRole = Q2CUtility.getPrimaryContactRole(oppContactRoles);
                
                System.debug('\n oppContactRole==' + oppContactRole);
                
                Opportunity_Partners__c otherResellerPartner = Q2CUtility.getResellerPartner(oppPartners);
                System.debug('\n otherResellerPartner==' + otherResellerPartner);
                
                Opportunity_Partners__c resellerPartner = Q2CUtility.getPrimaryResellerPartner(oppPartners);
                System.debug('\n resellerPartner==' + resellerPartner);
                
                Opportunity_Partners__c otherPartner = Q2CUtility.getRemainderPartner(oppPartners);
                System.debug('\n otherPartner==' + otherPartner);
                
                resellerPartner = resellerPartner == null ? otherResellerPartner : resellerPartner;
                resellerPartner = resellerPartner == null ? otherPartner : resellerPartner;
                
                
                Opportunity_Partners__c distributorPartner = Q2CUtility.getDistributorPartner(oppPartners);
                System.debug('\n distributorPartner==' + distributorPartner);
                
                
                boolean directSales = Q2CUtility.isDirectSalesMotion(oppPartners);
                boolean tier2Sales = Q2CUtility.isTier2SalesMotion(oppPartners);
                boolean tier3Sales = Q2CUtility.isTier3SalesMotion(oppPartners);
                
                System.debug('\n directSales==' + directSales);
                System.debug('\n tier2Sales==' + tier2Sales);
                System.debug('\n tier3Sales==' + tier3Sales);
                //This is direct sales motion opportunity with no partner
                
                //TODO 3.3 (4.1.8) Business unit on quote will default based on  sales rep (quote owner's) business unit.
                quote.SBQQ__Opportunity2__c = opportunity.Id;
                quote.SBQQ__StartDate__c = Date.valueOf(startDate);
                quote.SBQQ__EndDate__c = Date.valueOf(endDate);

                //AM ITQTC-3536-Quote creation date + 30 days - Start of changes
                if (opportunity.Account_Country__c == 'China' || opportunity.Account_Country__c == 'Japan' || opportunity.Account_Country__c == 'Taiwan' || opportunity.Account_Country__c == 'Korea, Republic of')
                    quote.Effective_Through_End_Date__c = System.today().addDays(60); else
                        quote.Effective_Through_End_Date__c = System.today().addDays(30);
                //ITQTC-3536 End of changes
                quote.ownerId = Userinfo.getUserId();
                
                if (directSales) {
                    quote.Quote_Source__c = 'Direct';
                    quote.Document_Type__c = 'Standard';
                } else {
                    quote.Quote_Source__c = 'Channel';
                    quote.Document_Type__c = 'Channel';
                }
                
                quote.SBQQ__Status__c = 'Draft';
                quote.Status_Siebel__c = 'Draft';
                quote.CurrencyIsoCode = opportunity.CurrencyIsoCode;
                quote.Business_Unit__c = salesRep.CompanyName != null ? Q2CUtility.getQuoteBusinessUnit(salesRep.CompanyName) : 'Quest';
                
                quote.SBQQ__PriceBook__c = pricebookId;    //pricebook2.Id; Q2C2 LDW EDI PO
                
                quote.SBQQ__SalesRep__c = Userinfo.getUserId();
                quote.SBQQ__Type__c = 'Quote';
                
                if (opportunity.IsRebill__c)
                    quote.Lock_Maintenance_Start_End_Date__c = true;
                
                if (isFirstQuote) {
                    quote.SBQQ__Primary__c = true;
                    
                    //quote.SBPrimary__c =true;
                    
                }
                
                //TODO Validate logic for payment term mapping
                quote.SBQQ__PaymentTerms__c = paymentTerm;
                quote.Payment_Terms__c = paymentTerm;
                
                //LDW q2c2 Quote acount, location & contact defaults come from the oppty as is.  oppty would already reflect the partner / disti as the bill to
                // depending on the oppty partners.  So just take as is.  Additional logic in CPQQuoteTriggerHandler to also just take from the oppty on quote create.
                quote.End_User_Account__c = opportunity.accountid;
                quote.Bill_To_Account__c = opportunity.Bill_To_Account__c;
                quote.Ship_To_Account__c = opportunity.Ship_To_Account__c;
                quote.End_User_Location__c = opportunity.Account_Location__c;
                quote.Bill_To_Location__c = opportunity.Bill_To_Location__c;
                quote.ship_to_location__c = opportunity.Ship_To_Location__c;
                quote.end_user_contact__c = opportunity.End_User_Contact__c;
                quote.bill_to_contact__c = opportunity.Bill_to_Contact__c;
                quote.Ship_To_Contact__c = opportunity.ship_to_contact__c;
                
                quote.SBQQ__Account__c = opportunity.AccountId;
                Legal_Entity__mdt resellerPartnerlegalEntity = null;
                Legal_Entity__mdt distPartnerlegalEntity = null;
                
                System.debug('\n 22 tier2Sales==' + tier2Sales);
                System.debug('\n 22 tier3Sales==' + tier3Sales);
                boolean isDistributorPartner = false;
                //boolean isResellerPartner=false;
                Contact distributorResellerContact;
                
                if (tier2Sales) {
                    if (resellerPartner != null) {
                        System.debug(LoggingLevel.DEBUG, 'Reseller Bill To');
                        
                        //LDW - quote just takes the bill to account & location from the oppty, don't need to find corresponding commercial account
                        //Account billToPartnerAccount = Q2CUtility.getPartnerBillToAccount(resellerPartner);
                        //System.debug('\n 22 billToPartnerAccount=='+billToPartnerAccount);
                        
                        System.debug('\n 22 resellerPartner==' + resellerPartner);
                        
                        quote.SBQQ__Partner__c = resellerPartner != null ? resellerPartner.Partners__c : null;
                        
                        resellerPartnerlegalEntity = Q2CUtility.getLegalEntity(quoteBusinessUnit, quote.Bill_To_Account__r.User_Organization__c);
                        quote.BillToLegalEntity__c = resellerPartnerlegalEntity != null ? resellerPartnerlegalEntity.Label : '84 - United States';
                        
                    }
                    
                } else if (tier3Sales) {
                    
                    if (distributorPartner != null) {
                        System.debug(LoggingLevel.DEBUG, 'Distributor Bill To');
                        
                        //LDW - quote just takes the bill to account & location from the oppty, don't need to find corresponding commercial account
                        //Account billToPartnerAccount = Q2CUtility.getPartnerBillToAccount(distributorPartner);
                        
                        System.debug('\n 22 distributorPartner==' + distributorPartner);
                        
                        quote.SBQQ__distributor__c = distributorPartner.Partners__c;
                        quote.SBQQ__Partner__c = distributorPartner.Partners__c;
                        
                        resellerPartnerlegalEntity = Q2CUtility.getLegalEntity(quoteBusinessUnit, quote.Bill_To_Account__r.User_Organization__c);
                        quote.BillToLegalEntity__c = resellerPartnerlegalEntity != null ? resellerPartnerlegalEntity.Label : '84 - United States';
                    }
                    
                    if (resellerPartner != null) {
                        quote.SBQQ__Partner__c = resellerPartner.Partners__c;
                        quote.Buying_Party_Account__c = resellerPartner.Partners__c;
                    }
                }
                
                String defaultContractName = opportunity.Account.BillingCountry + ' Default SLA';
                Contract contract;
                
                for (Contract myContract : [SELECT Id,AccountId, Status, Name FROM Contract WHERE Name = :defaultContractName ORDER BY LastModifiedDate ASC]) {
                    contract = myContract;
                }
                
                //Use the contact from the primary contact on OpportunityContactRole object
                //LDW q2c2 eu/bt/st contacts come from the oppty, set above
                quote.SBQQ__PrimaryContact__c = oppContactRole.ContactId;
                
                
                // Price Book: default based on opportunity currency. If more than 1 found then we apply the first one. User can change
                // in the screen the correct price book info for the quote.
                //Set SBQQ__PricebookId__c field to defa
                //ult the pricebook popup from Quote creation screen.
                
                quote.SBQQ__PriceBook__c = pricebookId;        //pricebook2.Id; Q2C2 LDW EDI PO
                quote.SBQQ__PricebookId__c = pricebookId;    //pricebook2.Id;   Q2C2 LDW EDI PO
                
                
                quote.PSO_Agreement__c = contract != null ? contract.Id : null;
                quote.License_Agreement__c = contract != null ? contract.Id : null;
                quote.Q2C_Created__c = true;
                
                
                //LDW q2c2 need Po number passed from EDI purchase order record.  set in edihelper prior to calling new quote.
                quote.PO_Number__c = ponumber;
                
                
                system.debug('csethi: CreateQuoteController.Before Inserting: Quote Values:  ' + quote);
                try {
                    insert quote;
                } catch (Exception ex) {
                    System.debug('\n exception=' + ex);
                    errorMsg = ex.getMessage();
                    return false;
                }
            }
            
        }
        
        quoteId = quote.id;
        return true;
    }
    
    public class ContractCoTermWrapper {
        @AuraEnabled public String startDate { get; set; }
        @AuraEnabled public String endDate { get; set; }
        @AuraEnabled public String defaultValue { get; set; }
        @AuraEnabled public String id { get; set; }
    }
}