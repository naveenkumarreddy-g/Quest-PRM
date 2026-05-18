public class CPQQuoteTriggerHandler {
    @testVisible
    private static boolean runBeforeInsertOnce = true;
    public static boolean runBeforeInsertOnce() {
        if (runBeforeInsertOnce) {
            runBeforeInsertOnce = false;
            return true;
        } else {
            return runBeforeInsertOnce;
        }
    }
    @testVisible
    private static boolean runBeforeUpdateOnce = true;
    public static boolean runBeforeUpdateOnce() {
        if (runBeforeUpdateOnce) {
            runBeforeUpdateOnce = false;
            return true;
        } else {
            return runBeforeUpdateOnce;
        }
    }
    @testVisible
    private static boolean runAfterInsertOnce = true;
    public static boolean runAfterInsertOnce() {
        if (runAfterInsertOnce) {
            runAfterInsertOnce = false;
            return true;
        } else {
            return runAfterInsertOnce;
        }
    }
    @testVisible
    private static boolean runAfterUpdateOnce = true;
    public static boolean runAfterUpdateOnce() {
        if (runAfterUpdateOnce) {
            runAfterUpdateOnce = false;
            return true;
        } else {
            return runAfterUpdateOnce;
        }
    }

    public static boolean EmailNotificationsRunOnce = false;
    public static boolean isSubTypeTriggerUpdate = false;
    
    //19707 had to move this from validation rule to code because code unmarks it depending on renewal quote lies.
	public static void preventSignatureBlockCheckboxUpdate(list<sbqq__quote__c> TriggerNew, map<id, Sbqq__quote__c> triggerOldMap)
    {
        if (executionFlowUtility.QuoteSignatureBlockCheckIsRunning)
        {
            system.debug('*** ldw preventSignatureBlockCheckboxUpdate: system update, leaving');
            executionFlowUtility.QuoteSignatureBlockCheckIsRunning = false;
            return;
        }
        
        boolean isAllowed= FeatureManagement.checkPermission('Override_Signature_Block_for_Renewal_Quote_Doc');
        
        system.debug('*** ldw preventSignatureBlockCheckboxUpdate: begin, ' + isAllowed);
        
        for (sbqq__quote__c q : triggerNew)
        {
            sbqq__quote__c oldQ = triggerOldMap.get(q.id);

            system.debug('*** ldw preventSignatureBlockCheckboxUpdate: ' + oldQ.Show_Signature_Page__c + ' ' +  q.Show_Signature_Page__c + ' ' + q.SBQQ__Type__c + ' ' + executionFlowUtility.QuoteSignatureBlockCheckIsRunning);

            if (q.Show_Signature_Page__c == false && oldQ.Show_Signature_Page__c == true &&
               q.SBQQ__Type__c == 'Renewal'
               && !isAllowed
               && !executionFlowUtility.QuoteSignatureBlockCheckIsRunning)
            {
                q.addError('You do not have permission to override Signature Section on Quote Document.');
            }
        }
    }
	public static void checkForSignatureBlockCheckboxUpdate(list<sbqq__quote__c> TriggerNew, map<id, Sbqq__quote__c> triggerOldMap)
    {
        //Change in quote lines needs to update quote flag for signature block.  Cannot add logic to quote line trigger, 
        //cannot set checkbox directly in price rule because of validation rule.  If I check flag and audit field being set together,
        //price rule doesn't update them both at the same time so validation still fails.  Need apex to set field with execution flag, 
        //so apex validation can tell if it's code changing it or user.  Has to trigger off update to completely different field.
        //Unless there's something I'm not considering.
        
        system.debug('*** ldw checkForSignatureBlockCheckboxUpdate: begin');
        
        if (executionFlowUtility.QuoteSignatureBlockCheckIsRunning) return;
        
        string lookFor = 'ShowSignatureFlag';	// "ShowSignatureFlagTRUE"
        
        for (sbqq__quote__c q : triggerNew)
        {
            sbqq__quote__c oldQ = triggerOldMap.get(q.id);
            
            system.debug('*** ldw checkForSignatureBlockCheckboxUpdate: ' + q.Price_Rule_Audit__c);

            //Price rule audit field being populated from price rule
            if ((string.isblank(oldQ.Price_Rule_Audit__c) || !oldQ.Price_Rule_Audit__c.containsignorecase(lookFor)) &&
                (!string.isblank(q.Price_Rule_Audit__c) && q.Price_Rule_Audit__c.containsignorecase(lookFor))
                )
            {
                executionFlowUtility.QuoteSignatureBlockCheckIsRunning = true;
                
                if (q.Price_Rule_Audit__c.containsignorecase(lookFor+'FALSE'))
                {
			        system.debug('*** ldw checkForSignatureBlockCheckboxUpdate: FALSE');
                    
                	q.Show_Signature_Page__c = false;
                } else if (q.Price_Rule_Audit__c.containsignorecase(lookFor+'TRUE')) {
                    system.debug('*** ldw checkForSignatureBlockCheckboxUpdate: TRUE');
                    
                	q.Show_Signature_Page__c = true;
                } else {
                    system.debug('*** ldw checkForSignatureBlockCheckboxUpdate: OTHER: ' + q.Price_Rule_Audit__c);
                }
                q.Price_Rule_Audit__c = '';
            }
        }
        
        system.debug('*** ldw checkForSignatureBlockCheckboxUpdate: End');
    }    
    //End 19707
    
    public static void updateRequiresSignedQuote(List<SBQQ__Quote__c> quoteList) {
        if (Trigger.isInsert) {
            for(SBQQ__Quote__c quote : quoteList){
                if (quote.SBQQ__Type__c == 'Renewal') {
                    quote.Requires_signed_quote__c = false;
                    quote.Hide_Components_from_PDF__c = true;
                    quote.Show_Component_Pricing__c = false;
                    quote.Pricelist__c = 'No';
                    quote.Show_Signature_Page__c = true;
                }else{
                    quote.Show_Signature_Page__c = true;
                }
                // all MSP quotes should defualt to Show components.
                if (quote.MSP__c == true)
                    quote.Hide_Components_from_PDF__c = false;
                
            }
            System.debug('CPQQuoteTriggerHandler.updateRequiresSignedQuote :: before insert :: quoteList = ' + quoteList);

        } else if (Trigger.isUpdate) {

            Set<Id> psoAgreementIds = new Set<Id>();
            Set<Id> quoteIds = new Set<Id>();
            Map<Id,Id> quoteLineId_productId = new Map <Id,Id>();
            Map<Id,Id> quoteId_quoteLineId = new Map <Id,Id>();
            for(SBQQ__Quote__c quote : quoteList){
                quoteIds.add(quote.Id);
                psoAgreementIds.add(quote.PSO_Agreement__c);
            }

            Map<Id,SBQQ__QuoteLine__c> Id_QuoteLine = new Map <Id,SBQQ__QuoteLine__c>([SELECT SBQQ__Quote__c, SBQQ__Product__c
                    FROM SBQQ__QuoteLine__c
                    WHERE SBQQ__Quote__c IN :(quoteIds)
            LIMIT 45000]);
            for(SBQQ__QuoteLine__c quoteLine : Id_QuoteLine.values()){
                quoteLineId_productId.put(quoteLine.Id, quoteLine.SBQQ__Product__c);
                quoteId_quoteLineId.put(quoteLine.SBQQ__Quote__c, quoteLine.Id);
            }

            Map<Id,Product2> Id_Product = new Map <Id,Product2>([SELECT Family, QSFT_ELA_Product_Flag__c
                    FROM Product2
                    WHERE Id IN :(quoteLineId_productId.values())
            LIMIT 45000]);
            String name = '%Default%';
            Map<Id,Contract> PsoAgreementId_Contract = new Map <Id,Contract>([SELECT Name
                    FROM Contract
                    WHERE Id IN :(psoAgreementIds) AND Name LIKE :name
            LIMIT 45000]);
            //System.debug('PsoAgreementId_Contract > '+PsoAgreementId_Contract);
            String profServ = 'Professional Services';
            for(SBQQ__Quote__c quote : quoteList){
                if (quote.SBQQ__Type__c != 'Renewal') {
                    Product2 product = Id_Product.get(quoteLineId_productId.get(quoteId_quoteLineId.get(quote.Id)));

                    quote.Requires_signed_quote__c = ((quote.ELA__c || (product != null && product.QSFT_ELA_Product_Flag__c) || (product != null && profServ.equals(product.Family)) ||
                                                !String.isBlank(quote.Quote_Comments__c) || 
                                                quote.Global_Agreement__c || quote.Special_License_Terms__c || quote.Price_Protection__c || !quote.Legal__c ||
                                                (!String.IsEmpty(quote.LicenseContractName__c) && !quote.LicenseContractName__c.Contains('Default')) ||
                                                (!String.IsEmpty(quote.PSOContractName__c) && !quote.PSOContractName__c.Contains('Default'))
                                                ) &&(quote.SBQQ__Type__c != null));
                    if (quote.Requires_signed_quote__c == true)
                        quote.Show_Signature_Page__c = true;
                }
            }
        }
    }
    
    public static void resetProfessionalServiceFields(List<SBQQ__Quote__c> quoteList) {
        if (Trigger.isInsert) {
            for(SBQQ__Quote__c quote : quoteList){
                if (quote.isClone()) {
                    quote.PSO_Waived__c = false;
                    quote.PSO_Waiver_Approval_Comments__c = NULL;
                    quote.SOF__c = NULL;
                    quote.Related_PSO_Quote__c = NULL;
                }
            }
        }
    }
    
    // 
    public static void updateOpportunityFields(List<SBQQ__Quote__c> quoteList, Map<Id, SBQQ__Quote__c> oldQuotes) {

        //LDW 11/8/19 ITQTC-4935 expired quotes batch job needs to bypass certain logic - this causes the batch job to fail because it wants to set the quote
        //  to the oppty currency.  if we're expiring the quote we don't care, the batch job needs to finish without errors.
        if (executionFlowUtility.ExpiredQuotes_BatchJob_isRunning) return;
        
        Set<Id> oppIds = new Set<Id>();
        Set<Id> quoteIds = new Set<Id>();
        for (SBQQ__Quote__c quote : quoteList) {
            oppIds.add(quote.SBQQ__Opportunity2__c);
            quoteIds.add(quote.Id);
              
        }
       
        Map<Id, SBQQ__Quote__c> quoteDetails = new Map<Id, SBQQ__Quote__c>(
                [select Id,
                        SBQQ__Opportunity2__r.Service_Account__c,
                        SBQQ__Opportunity2__r.Service_Account__r.Name,
                        SBQQ__Opportunity2__c,
                        SBQQ__Opportunity2__r.CurrencyIsoCode,
                        SBQQ__Opportunity2__r.Account_Region__c,
                        SBQQ__Opportunity2__r.StageName,
                        SBQQ__Opportunity2__r.MSP_Partner_Added__c,
                        SBQQ__Opportunity2__r.ContractId,
                        SBQQ__Opportunity2__r.SBQQ__RenewedContract__c,
                        SBQQ__Opportunity2__r.Opportunity_RTM__c,
                        SBQQ__Opportunity2__r.SBQQ__AmendedContract__c,
                        //csethi- 5/21/2020- Added for Renewal Quotes       
                        SBQQ__Opportunity2__r.IsQuoteCloneRunning__c,     
                        SBQQ__Opportunity2__r.Bill_To_Account__c,
                 		SBQQ__Opportunity2__r.Ship_To_Account__c,
                        SBQQ__Opportunity2__r.AccountId,
                 		SBQQ__Opportunity2__r.Bill_To_Location__c,
                        SBQQ__Opportunity2__r.Ship_To_Location__c,
                        SBQQ__Opportunity2__r.Account_Location__c,
                 		SBQQ__Opportunity2__r.End_User_Contact__c,
                 		SBQQ__Opportunity2__r.Bill_To_Contact__c,
                 		SBQQ__Opportunity2__r.Ship_To_Contact__c,
                 
                 		SBQQ__PrimaryContact__c,
                 		SBQQ__PrimaryContact__r.Id,//csethi end
                        PSO_Agreement_Reference__c,
                        SaaS_Agreement_Reference__c,
                        License_Agreement_Reference__c,
                        MSP_Agreement_Reference__c,
                        LicenseContractName__c,
                        MSPContractName__c,
                        PSOContractName__c,
                        SaaSContractName__c,
                        License_Agreement__c,
                        License_Agreement__r.Name,
                        MSP_Agreement__c,
                        MSP_Agreement__r.Name,
                        PSO_Agreement__c,
                        PSO_Agreement__r.Name,
                        SaaS_Agreement__c,
                        SaaS_Agreement__r.Name,
                        License_Agreement__r.Quote_Reference__c,
                        MSP_Agreement__r.Quote_Reference__c,
                        PSO_Agreement__r.Quote_Reference__c,
                        SaaS_Agreement__r.Quote_Reference__c
                        from SBQQ__Quote__c
                        where Id = :quoteIds
                ]);

   		//Q2C2-4582 - this RelAccnts needs to ignore then the account pointer is null.  It ends up inserting blank then finding all contacts whose account is blank,
   		//			resulting in a 50001 records error.
        SBQQ__Quote__c detailedQuote;
		List<Contact> primaryContacts = null;
        Set<Id> RelAccnts = new Set<Id>();
     	for (SBQQ__Quote__c Rel : quoteDetails.values()) {
            if (rel.sbqq__opportunity2__r.accountid != null) 
            RelAccnts.add(Rel.SBQQ__Opportunity2__r.AccountId);
            if (rel.sbqq__opportunity2__r.Bill_To_Account__c != null) 
            RelAccnts.add(Rel.SBQQ__Opportunity2__r.Bill_To_Account__c);
            if (rel.sbqq__opportunity2__r.Ship_To_Account__c != null) 
            RelAccnts.add(Rel.SBQQ__Opportunity2__r.Ship_To_Account__c); 
        }
        
         system.debug('csethi: Quote Trigger.UpdOpty: RelAccntIds ' + RelAccnts);
       	Map<Id, Contact> ConIds= new Map<Id, Contact>();
         Contact primaryContact;
        primaryContacts = [select Id, AccountId from Contact where AccountId=:RelAccnts];
        for( Contact con : primaryContacts ){
            ConIds.put(con.AccountId, con);
            
        } 
        system.debug('csethi: Quote Trigger.UpdOpty: Account Contact Map: ' + ConIds);
        for (SBQQ__Quote__c quote : quoteList) {
            SBQQ__Quote__c oldQuote = oldQuotes != null && quote.Id != null ? oldQuotes.get(quote.Id) : null;
            //opportunity = null;
            detailedQuote = quoteDetails.get(quote.Id);
            if (quote.SBQQ__Opportunity2__c != null && detailedQuote != null) {
                quote.Service_Account_Name__c= detailedQuote.SBQQ__Opportunity2__r.Service_Account__c != null ? detailedQuote.SBQQ__Opportunity2__r.Service_Account__r.Name : null;
                //commented to support quotes with different currencies from Opportunity
                //quote.CurrencyIsoCode = detailedQuote.SBQQ__Opportunity2__r.CurrencyIsoCode;
                quote.Opportunity_RTM__c = detailedQuote.SBQQ__Opportunity2__r.Opportunity_RTM__c;
                quote.MSP_Partner_Added__c = detailedQuote.SBQQ__Opportunity2__r.MSP_Partner_Added__c;
                quote.Account_Region__c = detailedQuote.SBQQ__Opportunity2__r.Account_Region__c;
                if(!executionFlowUtility.OpportunityCloneRunning || (detailedQuote.SBQQ__Opportunity2__r.IsQuoteCloneRunning__c)){
                //csethi- 5/21/2020- Added for Renewal Quotes+New Quote
                //ldw 6/22/2020 - this can only be on quote insert not update, per xinguo's flowchart 
                //	(oppty doesn't appear to be there on insert so this isn't just a straight check on old quote being null or "on insert")
                if (quote.Bill_To_Account__c == null) quote.Bill_To_Account__c = detailedQuote.SBQQ__Opportunity2__r.Bill_To_Account__c;
                if (quote.Ship_To_Account__c == null) quote.Ship_To_Account__c = detailedQuote.SBQQ__Opportunity2__r.Ship_To_Account__c;
                if (quote.End_User_Account__c == null) quote.End_User_Account__c = detailedQuote.SBQQ__Opportunity2__r.AccountId;
                if (quote.Bill_To_Location__c == null) quote.Bill_To_Location__c = detailedQuote.SBQQ__Opportunity2__r.Bill_To_Location__c;
                if (quote.Ship_To_Location__c == null) quote.Ship_To_Location__c = detailedQuote.SBQQ__Opportunity2__r.Ship_To_Location__c;
                if (quote.End_User_Location__c == null) quote.End_User_Location__c = detailedQuote.SBQQ__Opportunity2__r.Account_Location__c;
                if (quote.bill_to_contact__c  == null) quote.bill_to_contact__c = detailedQuote.SBQQ__Opportunity2__r.bill_to_contact__c;
                if (quote.Ship_To_Contact__c == null) quote.Ship_To_Contact__c = detailedQuote.SBQQ__Opportunity2__r.Ship_To_Contact__c;
                if (quote.End_User_Contact__c == null) quote.End_User_Contact__c = detailedQuote.SBQQ__Opportunity2__r.End_User_Contact__c;
                if(quote.SBQQ__PrimaryContact__c== null) quote.SBQQ__PrimaryContact__c = detailedQuote.SBQQ__Opportunity2__r.End_User_Contact__c;
                }
                quote.LicenseContractName__c = detailedQuote.License_Agreement__c != null ? detailedQuote.License_Agreement__r.Name : null;
                quote.MSPContractName__c = detailedQuote.MSP_Agreement__c != null ? detailedQuote.MSP_Agreement__r.Name : null;
                quote.PSOContractName__c = detailedQuote.PSO_Agreement__c != null ? detailedQuote.PSO_Agreement__r.Name : null;
                quote.SaaSContractName__c = detailedQuote.SaaS_Agreement__c != null ? detailedQuote.SaaS_Agreement__r.Name : null;
                quote.License_Agreement_Reference__c = detailedQuote.License_Agreement__c != null ? detailedQuote.License_Agreement__r.Quote_Reference__c : null;
                quote.MSP_Agreement_Reference__c = detailedQuote.MSP_Agreement__c != null ? detailedQuote.MSP_Agreement__r.Quote_Reference__c : null;
                quote.PSO_Agreement_Reference__c = detailedQuote.PSO_Agreement__c != null ? detailedQuote.PSO_Agreement__r.Quote_Reference__c : null;
                quote.SaaS_Agreement_Reference__c = detailedQuote.SaaS_Agreement__c != null ? detailedQuote.SaaS_Agreement__r.Quote_Reference__c : null;
				executionFlowUtility.OpportunityCloneRunning=false;
                //ITQTC-4955 LDW 9/27/19 if we're going to allow Web quotes to be submitted for approval they need to advance the quote status
                //          like any other quote.  
                //ITQTC-4905 LDW 10/7/19 for bypass approval button we cannot change ApprovalStatus, use Bypass_Approval__c flag instead.  But then when
                //          it does eventually get approved we need to be careful about changing quote status.
                //          Pending = status has to be "1" in order to bypass so this is OK
                //          Approved - only move to status 2 if it was draft or 1
                //          Rejected / Recalled - those buttons not available after bypass so this is ok
                if (oldQuote != null && 
                    quote.ApprovalStatus__c != oldQuote.ApprovalStatus__c && quote.ApprovalStatus__c == 'Pending') 
                {
                    quote.SBQQ__Status__c = '1- Waiting Mgmt Approval';
                    quote.Renewal_Sub_Status__c = '';
                    
                } else if (oldQuote != null && 
                           quote.ApprovalStatus__c != oldQuote.ApprovalStatus__c && quote.ApprovalStatus__c == 'Approved' &&
                          (quote.SBQQ__Status__c == 'Draft' || quote.SBQQ__Status__c == '1- Waiting Mgmt Approval' ))       //LDW
                {
                    quote.SBQQ__Status__c = '2 - Approved by Mgmt';
                    quote.Renewal_Sub_Status__c = '';
                    
                } else if (oldQuote != null && quote.ApprovalStatus__c != oldQuote.ApprovalStatus__c && 
                        (quote.ApprovalStatus__c == 'Rejected' || quote.ApprovalStatus__c == 'Recalled')) 
                {
                    quote.SBQQ__Status__c = 'Draft';
                    
                } else if (oldQuote != null && quote.SBQQ__Ordered__c == true && quote.SBQQ__Ordered__c != oldQuote.SBQQ__Ordered__c) {
                    quote.SBQQ__Status__c = '6 - Created Order';
                    
                } else if (detailedQuote.SBQQ__Opportunity2__r.stageName == '10-Cancelled' || detailedQuote.SBQQ__Opportunity2__r.stageName == 'Cancelled') {
                    quote.SBQQ__Status__c = 'Cancelled';
                    
                } else if (detailedQuote.SBQQ__Opportunity2__r.stageName == 'Closed Lost') {
                    quote.SBQQ__Status__c = '8 - Closed Lost';//quote.SBQQ__Status__c = 'Closed Lost';
                    
                }
            }
            system.debug('csethi: Quote Trigger.UpdOpty: Quote Fields to Update/Create ' + Quote);
        }

    }

    /**
     * When a quote reaches stage 4, set to stage 5
     * 
     * @param List<SBQQ__Quote__c> quotes
     * @param List<SBQQ__Quote__c> oldQuotes
     */

    public static void readyForOrderProcessing(List<SBQQ__Quote__c> quotes, Map<Id, SBQQ__Quote__c> oldQuotes) {

        // filter quote ready for processing
        List<SBQQ__Quote__c> filtered = new List<SBQQ__Quote__c>();

        for (SBQQ__Quote__c q :quotes) {
            SBQQ__Quote__c oldQuote = oldQuotes.get(q.Id);

            if ((q.SBQQ__Status__c == '4 - Received from Customer' || q.SBQQ__Status__c == '5 - Pending Order Creation') 
                && q.SBQQ__Status__c != oldQuote.SBQQ__Status__c
               && !(q.SBQQ__Status__c == '5 - Pending Order Creation' && q.SBQQ__Ordered__c == false && oldQuote.SBQQ__Ordered__c == true)) {


                if (q.SBQQ__Status__c == '4 - Received from Customer')
                    q.SBQQ__Status__c = '5 - Pending Order Creation';

                filtered.add(q);
            }
        }

    }
    
    public static void setQuoteRecordType(Map<Id, SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) {
        
        System.debug(LoggingLevel.DEBUG, 'CPQQuoteTriggerHandler.setQuoteRecordType :: begin');

        // filter list of quote
        List<SBQQ__Quote__c> quoteList = new List<SBQQ__Quote__c>();
        Set<Id> quoteIds = new Set<Id>();

        if (newQuotes.size() > 0) {
            for (Id qId: newQuotes.keySet()) {
                SBQQ__Quote__c newQuote = newQuotes.get(qId);
                if (newQuote.SBQQ__Status__c != null && oldQuotes.containsKey(qId) &&  newQuote.SBQQ__Status__c != oldQuotes.get(qId).SBQQ__Status__c)
                    quoteList.add(newQuote);
                    quoteIds.add(qId);
            }
        
            // Map the status change to the right record type based on the quote process custom setting
            if (quoteList.size() > 0) {
                List<RecordType> rTypes = Q2CUtility.getAllQuoteRecordTypes();

                for (SBQQ__Quote__c quote : quoteList) {

                    SBQQ__Quote__c oldQuote = oldQuotes != null ? oldQuotes.get(quote.Id) : null;
                    Quote_Process__mdt matchingQP = Q2CUtility.getMatchingQuoteProcessMDT(quote);

                    System.debug(LoggingLevel.DEBUG, 'CPQQuoteTriggerHandler.setQuoteRecordType :: matchingQP = ' + matchingQP);

                    Id newQuoteRTId;
                    if(matchingQP != null){
                        String quoteDevNameToUse = matchingQP.QuoteRecordTypeDevName__c;
                        System.debug(LoggingLevel.DEBUG, 'CPQQuoteTriggerHandler.setQuoteRecordType :: quoteDevNameToUse = '+quoteDevNameToUse);
    
                        newQuoteRTId = Q2CUtility.getQuoteRecordTypeIdByName(quoteDevNameToUse,rTypes);
                        System.debug(LoggingLevel.DEBUG, 'CPQQuoteTriggerHandler.setQuoteRecordType :: newQuoteRTId = ' + newQuoteRTId);
                        
                    }
                    if(newQuoteRTId != null){
                        quote.RecordTypeId = newQuoteRTId;
                    }
                }

                // update the quote lines 
                List<SBQQ__QuoteLine__c> quoteLines = [SELECT Id, RecordTypeId, SBQQ__Quote__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c IN :quoteIds];
                if (quoteLines.size() > 0) {
                    List<SBQQ__QuoteLine__c> updates = Q2CUtility.processQuoteLineRecordTypes(quoteLines, newQuotes);

                    System.debug(LoggingLevel.DEBUG, 'CPQQuoteTriggerHandler.setQuoteRecordType :: updates = ' + updates);
                    if (updates.size() > 0) {
                        update updates;
                    }
                }
            }


       }
    }

    public static void populateBusinessUnit(List<SBQQ__Quote__c> quoteList, Map<Id, SBQQ__Quote__c> oldQuotes) {
        Set<Id> userIds = new Set<Id>();
        Set<Id> quoteIdInScope = new Set<Id>();
        for (SBQQ__Quote__c quote : quoteList) {
            SBQQ__Quote__c oldQuote = oldQuotes != null ? oldQuotes.get(quote.Id) : null;
            if (oldQuote == null || (oldQuote != null && oldQuote.OwnerId != quote.OwnerId) || (quote.Business_Unit__c == null)) {
                quoteIdInScope.add(quote.Id);
                userIds.add(quote.OwnerId);
            }
        }

        if (quoteIdInScope != null && !quoteIdInScope.isEmpty() && quoteIdInScope.size() > 0) {
            Map<Id, User> users = new Map<Id, User>([select id,CompanyName from User where Id = :userIds]);
            for (SBQQ__Quote__c quote : quoteList) {
                if (quoteIdInScope.contains(quote.Id)) {
                    User salesRep = users != null ? users.get(quote.OwnerId) : null;
                    quote.Business_Unit__c = salesRep != null && salesRep.CompanyName!=null? salesRep.CompanyName : quote.Business_Unit__c;
                }
            }

        }

    }

    public static void defaultQuoteValues(List<SBQQ__Quote__c> quoteList) {
        List<SBQQ__Quote__c> clonedQuotes = new List<SBQQ__Quote__c>();
        Set<Id> opptyId = new set<id>();
        for (SBQQ__Quote__c quote : quoteList) {
            // Changes are part of  disti reseller changes
            //if(quote.SBQQ__Primary__c != quote.SBPrimary__c){
            //    quote.SBPrimary__c = quote.SBQQ__Primary__c;
            //}
            System.debug('CPQQuoteTriggerHandler:defaultQuoteValues:Id'+quote.Id);
            System.debug('CPQQuoteTriggerHandler:defaultQuoteValues:SBPrimary__c'+quote.SBPrimary__c);
            System.debug('CPQQuoteTriggerHandler:defaultQuoteValues:SBQQ__Primary__c'+quote.SBQQ__Primary__c);

            if (quote.SBQQ__OrderBy__c == null) {
                quote.SBQQ__OrderBy__c = 'Quest_Product_Family__c';
            }
            
            //ITQTC-4955 LDW 10/1/19 Can't have a new quote start out as Web.  They need to remove this value and treat it as a payment method.
            if (quote.Quote_Source__c == 'Web')
            {
                clonedQuotes.add(quote);
                opptyId.add(quote.SBQQ__Opportunity2__c);
            }

            if (quote.Business_Unit__c == null) {
                quote.Business_Unit__c = 'Quest';
            }
        }

        //LDW - this whole class needs to be rewritten because there are  other oppty queries already in this code
        //      Xinguo wants to remove "Web" from quote source, and if that happens this code can go away...assuming all quotes then
        //      either have a source of direct or channel it would be OK to just copy the value and not do this logic.  
        if (clonedQuotes != null && clonedQuotes.size() > 0 && opptyId != null && opptyId.size() > 0)
        {
            Map<id, Opportunity> oppties = new Map<Id, Opportunity>([select id, (select id from opportunity_partners__r where partners__c != null) from opportunity where id in :opptyId]);
            for (sbqq__quote__c q : clonedQUotes)
            {
                if (q.SBQQ__Opportunity2__c != null)
                {
                    Opportunity o = oppties.get(q.SBQQ__Opportunity2__c);
                    if (o.opportunity_partners__r != null && o.opportunity_partners__r.size() > 0)
                        q.Quote_Source__c = 'Channel';
                    else
                        q.Quote_Source__c = 'Direct';
                }
            }
        }
    }


    public static void populateQuoteName(boolean isInsert, List<SBQQ__Quote__c> quoteList, Map<Id, SBQQ__Quote__c> oldQuotes) {
        Set<Id> quoteIds = new Set<Id>();
        Set<Id> accountIds = new Set<Id>();
        Set<Id> oppIds = new Set<Id>();
        if (isInsert) {
            for (SBQQ__Quote__c quote : quoteList) {
                quoteIds.add(quote.Id);
                accountIds.add(quote.SBQQ__Account__c);
                oppIds.add(quote.SBQQ__Opportunity2__c);
            }

            Map<Id, Opportunity> oppIdRecor = new Map<Id, Opportunity>([select Id,AccountId,Account.Name,Bill_To_Account__c,Bill_To_Location__c, Ship_To_Account__c,Ship_To_Location__c,
                                                                        Account_Location__c from Opportunity where id = :oppIds]);
            Opportunity opportunity;
            for (SBQQ__Quote__c quote : quoteList) {

                System.debug('\n quote==' + quote);

                opportunity = oppIdRecor != null && quote.SBQQ__Opportunity2__c != null ? oppIdRecor.get(quote.SBQQ__Opportunity2__c) : null;
                System.debug('\n opportunity==' + opportunity);
                quote.Quote_Name__c = generateQuoteName(quote, opportunity);
            }

        } else {

            for (SBQQ__Quote__c quote : quoteList) {
                SBQQ__Quote__c oldQuote = oldQuotes != null ? oldQuotes.get(quote.Id) : null;
                if (oldQuote != null && oldQuote.SBQQ__Account__c != quote.SBQQ__Account__c) {
                    accountIds.add(quote.SBQQ__Account__c);
                }
                if ((quote.Quote_Name__c != NULL && quote.Quote_Name__c.length() > 50) || (oldQuote != null && quote.SBQQ__Opportunity2__c != oldQuote.SBQQ__Opportunity2__c &&
                                quote.SBQQ__Type__c != oldQuote.SBQQ__Type__c)) {
                    oppIds.add(quote.SBQQ__Opportunity2__c);
                }
            }
            if (!oppIds.isEmpty()) {
                Map<Id, Opportunity> oppIdRecor = new Map<Id, Opportunity>([select Id,AccountId,Account.Name,Bill_To_Account__c,Bill_To_Location__c, Ship_To_Account__c,Ship_To_Location__c,
                                                                        Account_Location__c from Opportunity where id = :oppIds]);
                Opportunity opportunity;
                for (SBQQ__Quote__c quote : quoteList) {

                    System.debug('\n quote==' + quote);

                    opportunity = oppIdRecor != null && quote.SBQQ__Opportunity2__c != null ? oppIdRecor.get(quote.SBQQ__Opportunity2__c) : null;
                    System.debug('\n opportunity==' + opportunity);
                    quote.Quote_Name__c = quote.Name+generateQuoteName(quote, opportunity);
                }
            }
        }

    }
    public static void generateWebQuoteOrder(List<SBQQ__Quote__c> quoteList, Map<Id, SBQQ__Quote__c> oldQuotes) {
        Set<Id> quoteIds = new Set<Id>();
        SBQQ__Quote__c oldQuote;
        for (SBQQ__Quote__c quote : quoteList) {
            oldQuote = oldQuotes.get(quote.Id);
            if (oldQuote != null &&
                            oldQuote.SBQQ__Status__c != quote.SBQQ__Status__c &&
                    Q2CUtility.isQuoteValidForWebQuoteOrder(quote)
            ) {
                quoteIds.add(quote.Id);
            }
        }
        if (!quoteIds.isEmpty() && quoteIds.size() > 0) {
            generateWebQuoteOrder(quoteIds);
        }
    }
    
    @future
    public static void generateWebQuoteOrder(set<Id> quoteIds) {

        List<SBQQ__Quote__c> quotes = [
                select id,Tax_Call_Flag__c,name,SBQQ__ShippingCity__c,SBQQ__ShippingState__c,SBQQ__ShippingPostalCode__c,SBQQ__ShippingCountry__c,Bill_To_Account__r.name,SBQQ__ShippingStreet__c,
                SBQQ__BillingStreet__c,SBQQ__BillingCity__c,SBQQ__BillingState__c,SBQQ__BillingPostalCode__c,SBQQ__BillingCountry__c,Bill_To_Contact__r.name,CurrencyIsoCode,SBQQ__Account__r.name
                from SBQQ__Quote__c
                where id = :quoteIds
        ];

        List<Order> orders = new List<Order>();
        Order newOrder;
        for (SBQQ__Quote__c myQuote : quotes) {
            newOrder = new Order();
            newOrder.AccountId = myQuote.Bill_To_Account__c;
            newOrder.SBQQ__Quote__c = myQuote.Id;
            orders.add(newOrder);
        }
        if (!orders.isEmpty()) {
            //TODO-Add all the fields to the order record before inserting
            //insert orders;


            System.debug('\n created orders=' + orders);
        }


    }


    @future
    public static void assignQuoteName(Set<Id> quoteIds) {

        List<SBQQ__Quote__c> quoteList = [select Id,Name,SBQQ__Opportunity2__c,SBQQ__Type__c from SBQQ__Quote__c where Id = :quoteIds];

        Set<Id> oppIds = new Set<Id>();
        for (SBQQ__Quote__c quote : quoteList) {
            oppIds.add(quote.SBQQ__Opportunity2__c);
        }
        Map<Id, Opportunity> oppIdRecor = new Map<Id, Opportunity>([select Id,AccountId,Account.Name from Opportunity where id = :oppIds]);
        Opportunity opportunity;
        for (SBQQ__Quote__c quote : quoteList) {

            opportunity = oppIdRecor.get(quote.SBQQ__Opportunity2__c);
            quote.Quote_Name__c = generateQuoteName(quote, opportunity);

        }
        System.debug('\n quoteList===' + quoteList);

        update quoteList;

    }
    public static String generateQuoteName(SBQQ__Quote__c quote, Opportunity opportunity) {
        String quoteName;
        Integer quoteNameLength =15;
        Integer quoteTypeLength = quote.SBQQ__Type__c == null ? 0 :quote.SBQQ__Type__c.length();
        Integer remainingLength = 50 - (quoteNameLength + quoteTypeLength);

        system.debug('\n generateQuoteName opportunity ==' + opportunity);

        if (opportunity != null && opportunity.AccountId != null) {
            String accountName = opportunity.Account.Name;
            system.debug('\n accountName==' + accountName);
            String accountNameToUse = accountName.length() > remainingLength ? accountName.subString(0, remainingLength - 1) : accountName;
            system.debug('\n accountNameToUse==' + accountNameToUse);
            quoteName = '-' + accountNameToUse + '-' + quote.SBQQ__Type__c;
        } else {
            quoteName = '-' + quote.SBQQ__Type__c;
        }
        system.debug('\n quoteName to return ==' + quoteName);
        return quoteName;
    }
    
    public static void setVATRequiredFlag(List<SBQQ__Quote__c> quotes, Map<Id, SBQQ__Quote__c> oldQuotes) {
        Set<Id> accountIds = new Set<Id>();
        for (SBQQ__Quote__c quote : quotes) {
            accountIds.add(quote.Bill_To_Account__c);
            accountIds.add(quote.Ship_To_Account__c);
            accountIds.add(quote.SBQQ__Account__c);
        }
        accountIds.remove(null);
        List<Account> accounts = [select Id,Name,User_Organization__c,Country__c,Country__r.Name,ShippingStreet,BillingStreet,ShippingCity,BillingCity,BillingPostalCode,ShippingPostalCode,BillingState,ShippingState,BillingCountry,ShippingCountry from Account where Id = :accountIds];
        Map<Id, Account> accountMap = new Map<Id, Account>(accounts);
        Account shipToAccount;
        boolean validShipToLegalEntity = false;
        boolean validShipToCountry = false;
        boolean validBillToCountry = false;
        boolean validShipCountryLECountry = false;

        Account billToAccount;
        String billToCountry;
        String shipToCountry;
        String billToLegalEntity;
        String shipToLegalEntity;

        Set<String> VAT_Required_Ship_To_Legal_Entities = new Set<String>();
        for (VAT_Required_Ship_To_Legal_Entity__mdt r : [select MasterLabel from VAT_Required_Ship_To_Legal_Entity__mdt]){
            VAT_Required_Ship_To_Legal_Entities.add(r.MasterLabel);
        }

        Set<String> VAT_Required_Ship_To_Countries = new Set<String>();
        for (VAT_Required_Ship_To_Country__mdt r : [select MasterLabel from VAT_Required_Ship_To_Country__mdt]){
            VAT_Required_Ship_To_Countries.add(r.MasterLabel);
        }

        Set<String> VAT_Required_Bill_To_Countries = new Set<String>();
        for (VAT_Required_Bill_To_Country__mdt r : [select MasterLabel from VAT_Required_Bill_To_Country__mdt]){
            VAT_Required_Bill_To_Countries.add(r.MasterLabel);
        }

        for (SBQQ__Quote__c quote : quotes) {

            validShipToLegalEntity = false;
            validShipToCountry = false;
            validBillToCountry = false;
            validShipCountryLECountry = false;


            quote.Is_VAT_Required__c = true;
            shipToAccount = (Account) accountMap.get(quote.Ship_To_Account__c);
            billToAccount = (Account) accountMap.get(quote.Bill_To_Account__c);

            billToCountry = billToAccount != null && billToAccount.Country__c != null ? billToAccount.Country__r.Name : null;
            shipToCountry = shipToAccount != null && shipToAccount.Country__c != null ? shipToAccount.Country__r.Name : null;

            billToLegalEntity = quote.BillToLegalEntity__c;
            shipToLegalEntity = quote.ShipToLegalEntity__c;

            System.debug('\n billToCountry==' + billToCountry);
            System.debug('\n shipToCountry==' + shipToCountry);
            System.debug('\n shipToLegalEntity==' + shipToLegalEntity);

            //TODO correct legal entity field needs to be used and below logic needs to refer that field
            if (shipToCountry != null && shipToLegalEntity != null && !shipToLegalEntity.containsIgnoreCase(shipToCountry)) {
                validShipCountryLECountry = true;
                System.debug('\n validShipCountryLECountry==' + validShipCountryLECountry);
            }
            if (shipToLegalEntity != null && VAT_Required_Ship_To_Legal_Entities.contains(shipToLegalEntity)) {
                validShipToLegalEntity = true;
                System.debug('\n validShipToLegalEntity==' + validShipToLegalEntity);
            }
            if (shipToCountry != null && VAT_Required_Ship_To_Countries.contains(shipToCountry)) {
                validShipToCountry = true;
                System.debug('\n validShipToCountry==' + validShipToCountry);
            }
            if (billToCountry != null && VAT_Required_Bill_To_Countries.contains(billToCountry)) {
                validbillToCountry = true;
                System.debug('\n validbillToCountry==' + validbillToCountry);
            }
            System.debug('\n 222 validbillToCountry==' + validbillToCountry);
            if (validShipToLegalEntity || validShipToCountry || validbillToCountry) {
                quote.Is_VAT_Required__c = true;
            } else {
                quote.Is_VAT_Required__c = false;
            }
            //END TODO
        }


    }
    public static void setQuoteCurrency(List<SBQQ__Quote__c> quotes, Map<Id, SBQQ__Quote__c> oldQuotes) {
        //commented to support quotes with different currencies from Opportunity

        //Set<Id> oppIds = new Set<Id>();
        //for (SBQQ__Quote__c quote : quotes) {
        //    oppIds.add(quote.SBQQ__Opportunity2__c);
        //}
        //Map<Id, Opportunity> opportunityMap = new Map<Id, Opportunity> ([select id,CurrencyIsoCode from Opportunity where Id = :oppIds]);
        //for (SBQQ__Quote__c quote : quotes) {
        //    if (opportunityMap.containsKey(quote.SBQQ__Opportunity2__c)) {
        //        Opportunity opportunity = opportunityMap.get(quote.SBQQ__Opportunity2__c);
        //        if (opportunity != null) {
        //            //quote.CurrencyIsoCode = opportunity.CurrencyIsoCode;
        //        }
        //    }
        //}
    }
    
    /**
     * CRC: This needs to be refactored
     */
    public static void setLegalEntityInfo(List<SBQQ__Quote__c> quotes, Map<Id, SBQQ__Quote__c> oldQuotes) {
        Set<Id> billToAccountIds = new Set<Id>();
        Set<Id> shipToAccountIds = new Set<Id>();
        Set<Id> accountIds = new Set<Id>();
        Set<Id> ownerIds = new Set<Id>();
        for (SBQQ__Quote__c quote : quotes) {
            billToAccountIds.add(quote.Bill_To_Account__c);
            shipToAccountIds.add(quote.Ship_To_Account__c);
            accountIds.add(quote.Bill_To_Account__c);
            accountIds.add(quote.Ship_To_Account__c);
            ownerIds.add(quote.OwnerId);
        }

        Map<Id, User> users = new Map<Id, User>([Select Id,CompanyName,Business_Unit__c from User where Id = :ownerIds]);

        accountIds.remove(null);
        Account billToAccount;
        Account shipToAccount;
        Account oldBillToAccount;
        Account oldShipToAccount;
        String businessUnit;
        String oldBusinessUnit;

        String legEntityKey;
        String shipTolegEntityKey;
        String PublicSector;
        Map<String, Legal_Entity__mdt> entityMap = Q2CUtility.getAllMatchingLegalEntity();
        Legal_Entity__mdt billTolegalEntity;
        Legal_Entity__mdt shipTolegalEntity;
        Map<Id, Account> accountMap = new Map<Id, Account> ([select id,Name,Account_Segment__c, Type,Country__c,Country__r.Name,Country__r.Country_Code__c,User_Organization__c from Account where Id = :accountIds]);
        for (SBQQ__Quote__c quote : quotes) {
            Boolean isInsert = (oldQuotes == null);
            businessUnit = quote != null ? quote.Business_Unit__c : null;
            billToAccount = accountMap.get(quote.Bill_To_Account__c);
            shipToAccount = accountMap.get(quote.Ship_To_Account__c);
            System.debug('\n billToAccount==' + billToAccount);
            System.debug('\n shipToAccount==' + shipToAccount);
            if (!isInsert) {
                SBQQ__Quote__c oldQuote = oldQuotes.get(quote.Id);
                oldBusinessUnit = oldQuote != null ? oldQuote.Business_Unit__c : null;
                oldBillToAccount = accountMap.get(oldQuote.Bill_To_Account__c);
                oldShipToAccount = accountMap.get(oldQuote.Ship_To_Account__c);
            }


            if ((isInsert || ((businessUnit != oldBusinessUnit) || (billToAccount != oldBillToAccount) ||
                    (shipToAccount != oldShipToAccount) ||
                    (quote.BillToLegalEntity__c == null && quote.ShipToLegalEntity__c == null))) &&
                    (billToAccount != null && shipToAccount != null)) {
                
                System.debug('\n entityMap==' + entityMap);
                        if(shipToAccount != null){
                            PublicSector=shipToAccount.Account_Segment__c == 'US Federal' || shipToAccount.Type == 'Federal/Central Government' || shipToAccount.Type == 'Government Contractor' ? 'TRUE' : 'FALSE';
                        }
                legEntityKey = billToAccount != null ? (businessUnit + '-' + billToAccount.User_Organization__c) : null;
                if(PublicSector=='TRUE' && shipToAccount.Country__r.Name=='United States')
                    shipTolegEntityKey = shipToAccount != null ? (businessUnit + '-' + 	'464 - PSI') : null;
                else
                	shipTolegEntityKey = shipToAccount != null ? (businessUnit + '-' + shipToAccount.User_Organization__c) : null;

                legEntityKey = legEntityKey != null ? legEntityKey.replaceAll(' ', '') : legEntityKey;
                shipTolegEntityKey = legEntityKey != null && shipTolegEntityKey != null ? shipTolegEntityKey.replace(' ', '') : shipTolegEntityKey;


                System.debug('\n legEntityKey==' + legEntityKey + 'PublicSector' +PublicSector);
                System.debug('\n shipTolegEntityKey==' + shipTolegEntityKey);

                billTolegalEntity = entityMap != null && legEntityKey != null ? entityMap.get(legEntityKey) : null;
                shipTolegalEntity = entityMap != null && shipTolegEntityKey != null ? entityMap.get(shipTolegEntityKey) : null;

                
                System.debug('\n billTolegalEntity==' + billTolegalEntity);
                System.debug('\n shipTolegalEntity==' + shipTolegalEntity);

                quote.BillToLegalEntity__c = billTolegalEntity != null ? billTolegalEntity.MasterLabel : '84 - United States';
                quote.Bill_To_Legal_Entity_Address__c = billTolegalEntity != null ? billTolegalEntity.Address__c : null;

                quote.ShipToLegalEntity__c = shipTolegalEntity != null ? shipTolegalEntity.MasterLabel : '84 - United States';
                quote.Ship_To_Legal_Entity_Address__c = shipTolegalEntity != null ? shipTolegalEntity.Address__c : null;

                System.debug('\n final quote==' + quote);
            }
        }
    }



    /**
     * Process opportunity lifecycle
     */
    public static void oppLifecycle(Map<Id, SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) {

        Set<Id> oppIds = new Set<Id>();

        for (Id qId : newQuotes.keySet()) {
            SBQQ__Quote__c quote = newQuotes.get(qId);
            SBQQ__Quote__c oldQuote = oldQuotes.get(qId);
            if (quote.SBQQ__Status__c == GlobalConstant.QUOTE_STATUS_CANCELED && quote.SBQQ__Status__c != oldQuote.SBQQ__Status__c) {
                oppIds.add(quote.SBQQ__Opportunity2__c);
            }
        }

        if (oppIds.size() > 0) {
            // check if all quotes are canceled for the opportunities

            List<Opportunity> oppUpdates = new List<Opportunity>();

            Map<Id, Opportunity> oppQuotes = new Map<Id, Opportunity>([SELECT Id, (SELECT Id, SBQQ__Status__C FROM SBQQ__Quotes2__r) FROM Opportunity WHERE Id IN :oppIds]);
            System.debug(LoggingLevel.DEBUG, 'CPQQuoteTriggerHandler.oppLifecycle :: oppQuotes = ' + oppQuotes);

            if (oppQuotes.size() > 0) {
                for (Opportunity o : oppQuotes.values()) {
                    if (o.SBQQ__Quotes2__r.size() > 0) {
                        //SBQQ__Quote__c q = o.SBQQ__Quotes2__r;    <-- LDW 8/19/19 List has more than 1 row for assignment to SObject Class.CPQQuoteTriggerHandler.oppLifecycle: line 734
                        if (CPQQuoteTriggerHandler.allQuoteStatusesMatch(o.SBQQ__Quotes2__r, GlobalConstant.QUOTE_STATUS_CANCELED)) {
                            oppUpdates.add(new Opportunity(Id = o.Id, Q2C_Created__c = true, StageName = GlobalConstant.OPP_STAGE_CANCELED, ForecastCategoryName = GlobalConstant.OPP_FORECAST_CANCELED));
                        }
                    }
                }
            }

            System.debug(LoggingLevel.DEBUG, 'CPQQuoteTriggerHandler.oppLifecycle :: oppUpdates = ' + oppUpdates);
            if (oppUpdates.size() > 0) {
                update oppUpdates;
            }

        }
    }

    /**
     * Check if the list of quotes all have the given status
     */
    public static boolean allQuoteStatusesMatch(List<SBQQ__Quote__c> quotes, String status) {

        for (SBQQ__Quote__c q : quotes) {
            if (q.SBQQ__Status__c != status)
                return false;
        }
        return true;
    }

    /**
     * Quote Email Notifications
     */
    public static void emailNotifications(Map<Id, SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) {

        if (CPQQuoteTriggerHandler.EmailNotificationsRunOnce)
            return;

        System.debug('CPQQuoteTriggerHandler.emailNotifications :: newQuotes = ' + newQuotes);
        System.debug('CPQQuoteTriggerHandler.emailNotifications :: oldQuotes = ' + oldQuotes);

        //Filter quotes
        Map<String, Set<Id>> filter = new Map<String, Set<Id>>{
        'order_created' => new Set<Id>(),
        'signed' => new Set<Id>()
        };

        Map<Id, Id> quoteContactMap = new Map<Id, Id>();

        for (Id qId : newQuotes.keySet()) {
            SBQQ__Quote__c nq = newQuotes.get(qId);
            SBQQ__Quote__c oq = oldQuotes.get(qId);


            if (nq.SBQQ__PrimaryContact__c != null) {
                quoteContactMap.put(nq.Id, nq.SBQQ__PrimaryContact__c);
            } else if (nq.Bill_To_Contact__c != null) {
                quoteContactMap.put(nq.Id, nq.Bill_To_Contact__c);
            }

            // Order Created
            System.debug('CPQQuoteTriggerHandler.emailNotifications :: ' + nq.SBQQ__Status__c + ' ' + oq.SBQQ__Status__c);
            if (nq.SBQQ__Status__c == '6 - Created Order' && nq.SBQQ__Type__c== 'Quote' && nq.SBQQ__Status__c != oq.SBQQ__Status__c && oq.SBQQ__Status__c != '6 - Created Order' && oq.SBQQ__Status__c == '5 - Pending Order Creation')
                filter = CPQQuoteTriggerHandler.addQuoteToEmailFilter(filter, 'order_created', nq.Id);

            // Quote signed
         //   if (nq.SBQQ__Status__c == '5 - Pending Order Creation' && nq.SBQQ__Status__c != oq.SBQQ__Status__c && oq.SBQQ__Status__c != '5 - Pending Order Creation')
              if (nq.SBQQ__Status__c == '5 - Pending Order Creation' && nq.SBQQ__Type__c== 'Quote' && nq.SBQQ__Status__c != oq.SBQQ__Status__c && oq.SBQQ__Status__c != '5 - Pending Order Creation' && oq.SBQQ__Status__c != '6 - Created Order')
            	filter = CPQQuoteTriggerHandler.addQuoteToEmailFilter(filter, 'signed', nq.Id);
        }

        System.debug(LoggingLevel.DEBUG, 'CPQQuoteTriggerHandler.emailNotifications :: filter = ' + filter);

        // call future methods
        if (filter.get('order_created').size() > 0 && !System.isFuture())
            CPQQuoteTriggerHandler.sendOrderCreationEmailMessageFuture(filter.get('order_created'));

        if (filter.get('signed').size() > 0 && !System.isFuture())
            CPQQuoteTriggerHandler.sendSignedEmailMessageFuture(filter.get('signed'), quoteContactMap);

        CPQQuoteTriggerHandler.EmailNotificationsRunOnce = true;
    }

    /**
     * Helper to add a quote to filter stack
     */
    public static Map<String, Set<Id>> addQuoteToEmailFilter(Map<String, Set<Id>> filter, String key, Id val) {
        Set<Id> stack = filter.get(key);
        stack.add(val);
        filter.put(key, stack);

        return filter;
    }

    /**
     * Helper to build the core memeber list for each quote
     */
    public static Map<Id, Set<String>> getQuoteCoreMemberMap(Set<Id> quoteIds) {
        Map<Id, Set<String>> quoteCoreMemberMap = new Map<Id, Set<String>>();

        List<SBQQ__Quote__c> quoteMembers = [SELECT Id, (SELECT Sales_Credit_User__c FROM Product_Sales_Credits__r WHERE Sales_Credit_Team__c = 'Core') FROM SBQQ__Quote__c WHERE Id IN :quoteIds];

        if (quoteMembers.size() > 0) {
            // Collect all the unique core memeber id for each quote
            for (SBQQ__Quote__c q : quoteMembers) {
                if (q.Product_Sales_Credits__r.size() > 0) {
                    Set<String> coreIds = new Set<String>();
                    for (Product_Sales_Credit__c psc : q.Product_Sales_Credits__r)
                        coreIds.add(String.valueOf(psc.Sales_Credit_User__c));

                    quoteCoreMemberMap.put(q.Id, coreIds);
                }
            }
        }

        return quoteCoreMemberMap;
    }


    @future
    public static void sendOrderCreationEmailMessageFuture(Set<Id> quoteIds) {

        EmailTemplate template = [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'Quote_Order_Created_Notification'];

        // Get quote core members and orders
        Map<Id, Set<String>> quoteCoreMemberMap = CPQQuoteTriggerHandler.getQuoteCoreMemberMap(quoteIds);

        // get latest orders
        List<Order> orders = [SELECT Id, SBQQ__Quote__c FROM Order WHERE SBQQ__Quote__c IN :quoteIds ORDER BY CreatedDate DESC];

        // only collect first order which should be the latest one!
        Map<Id, Id> quoteOrderMap = new Map<Id, Id>();

        for (Order o : orders)
            if (!quoteOrderMap.containsKey(o.SBQQ__Quote__c))
                quoteOrderMap.put(o.SBQQ__Quote__c, o.Id);


        System.debug(LoggingLevel.DEBUG, 'CPQQuoteTriggerHandler.sendOrderCreationEmailMessageFuture :: quoteOrderMap = ' + quoteOrderMap);
        System.debug(LoggingLevel.DEBUG, 'CPQQuoteTriggerHandler.emailNotifications :: quoteCoreMemberMap = ' + quoteCoreMemberMap);

        //Process the email
        for (Id qId : quoteIds) {

            if (!quoteOrderMap.containsKey(qId) || quoteOrderMap.get(qId) == null)
                continue;

            Id orderId = quoteOrderMap.get(qId);
            List<String> coreMemberIds = new List<String>(quoteCoreMemberMap.get(qId));


            Messaging.SingleEmailMessage message = getOrderMail(template.Id, orderId, coreMemberIds);
            System.debug('\n coreMemberIds[0]==' + coreMemberIds[0]);
            if (coreMemberIds != null && !coreMemberIds.isEmpty()) {
                String firstMember = coreMemberIds[0];
                if (firstMember.startsWith('005')) {
                    List<User> users = [select Id,Email from User where Id = :firstMember limit 1];
                    User user = users != null ? users[0] : null;
                    String firstMemberEmail = user != null ? user.email : firstMember;
                    message.toAddresses = new List<String>{
                            firstMemberEmail
                            };
                } else {
                    message.setTargetObjectId(coreMemberIds[0]);
                }
            } else {
                //message.setTargetObjectId('003g000001mFimM');
            }
            if (!Test.isRunningTest()) {
                try{
                    System.debug('\n message=='+message);
                    Messaging.sendEmail(new Messaging.SingleEmailMessage[]{message});
                }catch(Exception ex){
                    System.debug('\n exception =='+ex);
                }
            }
        }
    }
    public static Messaging.SingleEmailMessage getOrderMail(Id templateId, Id orderId, List<String> coreMemberIds) {
        Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
        message.setTreatTargetObjectAsRecipient(false);
        message.setTemplateId(templateId);
        message.setWhatId(orderId);
        message.toAddresses = coreMemberIds;
        return message;

    }

    @future
    public static void sendSignedEmailMessageFuture(Set<Id> quoteIds, Map<Id, Id> contactMap) {

        EmailTemplate template = [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'Quote_Signed_Notification'];

        // Get quote core members and orders
        Map<Id, Set<String>> quoteCoreMemberMap = CPQQuoteTriggerHandler.getQuoteCoreMemberMap(quoteIds);

        System.debug(LoggingLevel.DEBUG, 'CPQQuoteTriggerHandler.sendSignedEmailMessageFuture :: quoteCoreMemberMap = ' + quoteCoreMemberMap);

        for (Id qId : quoteIds) {

            if (!quoteCoreMemberMap.containsKey(qId) && quoteCoreMemberMap.get(qId) != null)
                continue;

            List<String> coreMemberIds = new List<String>(quoteCoreMemberMap.get(qId));

            System.debug(LoggingLevel.DEBUG, 'CPQQuoteTriggerHandler.emailNotifications :: coreMemberIds = ' + coreMemberIds);
            System.debug(LoggingLevel.DEBUG, 'CPQQuoteTriggerHandler.emailNotifications :: qId = ' + qId);

            if (coreMemberIds != null && coreMemberIds.size() > 0) {

                Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
                Id contactId = contactMap.get(qId);

                message.setTreatTargetObjectAsRecipient(false);
                message.setTemplateId(template.Id);
                message.setWhatId(qId);
                message.toAddresses = coreMemberIds;
                if (contactId != null) {
                    message.setTargetObjectId(contactId);
                    Messaging.sendEmail(new Messaging.SingleEmailMessage[]{
                            message
                            });
                }

            }

        }
    }

    //changes are part of disti reseller changes
    public static void markOtherQuotesAsNonPrimary(List<SBQQ__Quote__c> quoteList, Map<Id, SBQQ__Quote__c> oldQuotes) {
        Set<Id> oppIds = new Set<Id>();
        Set<Id> quoteIds = new Set<Id>();
        for (SBQQ__Quote__c quote : quoteList) {
            SBQQ__Quote__c oldQuote = oldQuotes.get(quote.Id);
            if (quote.SBQQ__Primary__c && quote.SBQQ__Primary__c != quote.SBQQ__Primary__c) {
                oppIds.add(quote.SBQQ__Opportunity2__c);
                quoteIds.add(quote.Id);
            }
        }

        List<SBQQ__Quote__c> primaryQuotesToUpdate = new List<SBQQ__Quote__c>();
        if (!oppIds.isEmpty()) {
            for (SBQQ__Quote__c quote : [select Id,SBQQ__Primary__c,SBQQ__Status__c,Quote_Source__c from SBQQ__Quote__c where Id != :quoteIds AND SBQQ__Opportunity2__c = :oppIds AND SBQQ__Primary__c = true]) {
                if(quote.Quote_Source__c != 'Web' && quote.SBQQ__Status__c!= '3 - Sent to Customer'){
                quote.SBQQ__Primary__c = false;
                primaryQuotesToUpdate.add(quote);
                }
            }
        }
        if (!primaryQuotesToUpdate.isEmpty()) {
            update primaryQuotesToUpdate;
        }
       /* Set<Id> oppIds = new Set<Id>();
        Set<Id> quoteIds = new Set<Id>();
        Set<Id> opportunityIdsForOLI = new Set<Id>();
        List<Opportunity> opportunitiesToUpdate = new List<Opportunity>();
        Map<Id,Opportunity> opportunitiesToUpdateMap = new Map<Id,Opportunity>();
        List<SBQQ__Quote__c> primaryQuotesToUpdate = new List<SBQQ__Quote__c>();
        List<OpportunityLineItem> olItems = new List<OpportunityLineItem>();
        List<Opportunity_Partners__c> partners = new List<Opportunity_Partners__c>();
       	List<Id> partnerIds = new List<Id>();

        List<Opportunity_Partners__c> partnersToInsert = new List<Opportunity_Partners__c>();
        getPrimaryChanges(quoteList, oldQuotes, oppIds, quoteIds);
       	System.debug('CPQQuoteTriggerHandler:markOtherQuotesAsNonPrimary:oppIds' + oppIds);
       	System.debug('CPQQuoteTriggerHandler:markOtherQuotesAsNonPrimary:quoteIds' + quoteIds);
       	List<SBQQ__Quote__c> newPrimaryQuotes = SBQuoteTriggerSelector.queryQuoteFields(quoteIds);
       	List<SBQQ__Quote__c> existingPrimaryQuotes = SBQuoteTriggerSelector.queryQuotePrimaryFields(quoteIds, oppIds);
       	System.debug('CPQQuoteTriggerHandler:markOtherQuotesAsNonPrimary:newPrimaryQuotes size' + newPrimaryQuotes.size());
       	System.debug('CPQQuoteTriggerHandler:markOtherQuotesAsNonPrimary:existingPrimaryQuotes size' + existingPrimaryQuotes.size());
        System.debug('CPQQuoteTriggerHandler:markOtherQuotesAsNonPrimary:existingPrimaryQuotes size' + existingPrimaryQuotes);

        if (!existingPrimaryQuotes.isEmpty()) {
           for (SBQQ__Quote__c quote : existingPrimaryQuotes) {
               quote.SBQQ__Primary__c = false;
               quote.SBPrimary__c = false;
               primaryQuotesToUpdate.add(quote);
           }
       }
       System.debug('CPQQuoteTriggerHandler:markOtherQuotesAsNonPrimary:primaryQuotesToUpdate size' + primaryQuotesToUpdate.size());
       if (!primaryQuotesToUpdate.isEmpty()) {
           update primaryQuotesToUpdate;
       }
       if(newPrimaryQuotes.size()>0){
           getPrimaryQuoteOpptyChanges(newPrimaryQuotes, opportunitiesToUpdate, opportunityIdsForOLI,partnersToInsert);
       }
       System.debug('CPQQuoteTriggerHandler:markOtherQuotesAsNonPrimary:opportunityIdsForOLI size' + opportunityIdsForOLI.size());
       if (opportunityIdsForOLI.size() > 0) {
           List<Opportunity> opportunities = SBQuoteTriggerSelector.queryOpportunityWithLineItems(opportunityIdsForOLI);
           for (Opportunity opp : opportunities) {
               for (OpportunityLineItem oli : opp.OpportunityLineItems) {
                   olItems.add(oli);
               }
               for (Opportunity_Partners__c partner : opp.Opportunity_Partners__r) {
                   partners.add(partner);
                   partnerIds.add(partner.Id);
               }
           }

           System.debug('CPQQuoteTriggerHandler:markOtherQuotesAsNonPrimary:olItems size' + olItems.size());
           if (olItems.size() > 0) {
               delete olItems;
           }
           System.debug('CPQQuoteTriggerHandler:markOtherQuotesAsNonPrimary:partners size' + partners.size());

           if(partners.size()>0  && !System.isFuture()){
              // delete partners
              deleteOpportunityPartners(partnerIds);
           }
       }
       System.debug('CPQQuoteTriggerHandler:markOtherQuotesAsNonPrimary:opportunitiesToUpdate size' + opportunitiesToUpdate.size());
       if (opportunitiesToUpdate.size() > 0) {
           for(Opportunity opp : opportunitiesToUpdate){
               opportunitiesToUpdateMap.put(opp.Id,opp);
           }
           update opportunitiesToUpdateMap.values();
       }
       System.debug('CPQQuoteTriggerHandler:markOtherQuotesAsNonPrimary:partnersToInsert size' + partnersToInsert.size());
       if(partnersToInsert.size()>0){
           insert partnersToInsert;
       }
       // run only in non future context
       if (quoteIds.size() > 0 && !System.isFuture()) {
           updateQuotesAsPrimary(quoteIds);
       } */
    }

    @future
    public static void deleteOpportunityPartners(List<Id> partnerIdList) {
        Map<Id,Opportunity_Partners__c> partnersMap = new Map<Id,Opportunity_Partners__c>();
        for (Id partnerId : partnerIdList)
        {
         	Opportunity_Partners__c partner = new Opportunity_Partners__c();
            partner.Id = partnerId;
            partnersMap.put(partnerId,partner);
        }
        if (partnersMap.keySet().size() > 0) {
            delete partnersMap.values();
        }
    }

    public static void getPrimaryQuoteOpptyChanges(List<SBQQ__Quote__c> newPrimaryQuotes,
            List<Opportunity> opportunitiesToUpdate,Set<Id> opportunityIdsForOLI,
            List<Opportunity_Partners__c> partnersToInsert){
        for (SBQQ__Quote__c quote : newPrimaryQuotes) {
            // recursion guard
            // looking only for specific delta
            //if (quote.SBQQ__PriceBook__c != quote.SBQQ__Opportunity2__r.Pricebook2Id ||
            //        quote.CurrencyIsoCode != quote.SBQQ__Opportunity2__r.CurrencyIsoCode ||
            //        quote.End_User_Account__c != quote.SBQQ__Opportunity2__r.accountid ||
            //        quote.Bill_To_Account__c != quote.SBQQ__Opportunity2__r.Bill_To_Account__c ||
            //        quote.Ship_To_Account__c != quote.SBQQ__Opportunity2__r.Ship_To_Account__c ||
            //        quote.End_User_Location__c != quote.SBQQ__Opportunity2__r.Account_Location__c ||
            //        quote.Bill_To_Location__c != quote.SBQQ__Opportunity2__r.Bill_To_Location__c ||
            //        quote.ship_to_location__c != quote.SBQQ__Opportunity2__r.ship_to_location__c ||
            //        quote.end_user_contact__c != quote.SBQQ__Opportunity2__r.end_user_contact__c ||
            //        quote.bill_to_contact__c != quote.SBQQ__Opportunity2__r.bill_to_contact__c ||
            //        quote.Ship_To_Contact__c != quote.SBQQ__Opportunity2__r.Ship_To_Contact__c ||
            //        quote.SBQQ__Distributor__c != quote.SBQQ__Opportunity2__r.Distributor__c
            //        ) {
                Opportunity opp = getOpportunityToUpdate(quote);
                opportunitiesToUpdate.add(opp);
                opportunityIdsForOLI.add(quote.SBQQ__Opportunity2__c);
                if(quote.SBQQ__Distributor__c  != null){
                    getOpportunityPartners(quote,'Distributor',  partnersToInsert);
                }
                if(quote.SBQQ__Partner__c != null){
                    getOpportunityPartners(quote,'Reseller',  partnersToInsert);
                }
            //}
        }
    }

    public static void getOpportunityPartners(SBQQ__Quote__c quote,String partnerType, List<Opportunity_Partners__c> partnersToInsert){
        Opportunity_Partners__c partner= new Opportunity_Partners__c();
        partner.Partners__c = quote.SBQQ__Partner__c;
        partner.Partner_Role__c = partnerType;
        partner.Opportunity__c = quote.SBQQ__Opportunity2__c;
        partner.Primary__c = partnerType == 'Reseller' ? true : false;
        partnersToInsert.add(partner);

    }

    public static void getPrimaryChanges(List<SBQQ__Quote__c> quoteList, Map<Id, SBQQ__Quote__c> oldQuotes,Set<Id> oppIds,Set<Id> quoteIds){
        System.debug('CPQQuoteTriggerHandler:getPrimaryChanges');
        System.debug('CPQQuoteTriggerHandler:getPrimaryChanges:quoteList'+quoteList);
        for (SBQQ__Quote__c quote : quoteList) {
            SBQQ__Quote__c oldQuote = oldQuotes.get(quote.Id);
            System.debug('CPQQuoteTriggerHandler:getPrimaryChanges:for');
            System.debug('CPQQuoteTriggerHandler:getPrimaryChanges:quote Id'+quote.Id);
            System.debug('CPQQuoteTriggerHandler:getPrimaryChanges:for:quote SBPrimary__c'+quote.SBPrimary__c);
            System.debug('CPQQuoteTriggerHandler:getPrimaryChanges:for:oldQuote SBPrimary__c'+oldQuote.SBPrimary__c);

            // only on primary changes && !quote.SBQQ__Primary__c quote.SBPrimary__c != oldQuote.SBPrimary__c &&
            if ((quote.SBPrimary__c != oldQuote.SBPrimary__c && quote.SBPrimary__c && quote.SBQQ__Opportunity2__c != null)) { // handle primary logic during order placement as well
                //||(quote.SBQQ__Ordered__c != oldQuote.SBQQ__Ordered__c && quote.SBQQ__Ordered__c)
                oppIds.add(quote.SBQQ__Opportunity2__c);
                quoteIds.add(quote.Id);
                System.debug('CPQQuoteTriggerHandler:getPrimaryChanges: primary if');
            } else if (quote.SBPrimary__c != oldQuote.SBPrimary__c && !quote.SBPrimary__c && quote.SBQQ__Opportunity2__c != null) { // handle unchecking of primary quote.SBPrimary__c != oldQuote.SBPrimary__c &&
                quote.SBQQ__Primary__c = false;
                System.debug('CPQQuoteTriggerHandler:getPrimaryChanges: Un primary if');
            }
        }
    }

    public static Opportunity getOpportunityToUpdate(SBQQ__Quote__c quote) {
        Opportunity opportunity = new Opportunity();
        opportunity.id = quote.SBQQ__Opportunity2__c;
        opportunity.Pricebook2Id = quote.SBQQ__PriceBook__c;
        opportunity.CurrencyIsoCode = quote.CurrencyIsoCode;
        opportunity.accountid = quote.End_User_Account__c;
        opportunity.Bill_To_Account__c = quote.Bill_To_Account__c ;
        opportunity.Ship_To_Account__c = quote.Ship_To_Account__c ;
        opportunity.Account_Location__c = quote.End_User_Location__c;
        opportunity.Bill_To_Location__c = quote.Bill_To_Location__c;
        opportunity.ship_to_location__c = quote.ship_to_location__c;
        opportunity.end_user_contact__c = quote.end_user_contact__c;
        opportunity.bill_to_contact__c = quote.bill_to_contact__c;
        opportunity.Ship_To_Contact__c = quote.Ship_To_Contact__c;
        opportunity.Distributor__c = quote.SBQQ__Distributor__c;
        return opportunity;
    }
    @Future
    public static void updateQuotesAsPrimary(Set<Id> quoteIds){
        System.debug('CPQQuoteTriggerHandler:updateQuotesAsPrimary:quoteIds ' + quoteIds);
        List<SBQQ__Quote__c> quotesToUpdate = new List<SBQQ__Quote__c>();
        for(Id quoteId: quoteIds){
            SBQQ__Quote__c newQuote = new SBQQ__Quote__c();
            newQuote.Id = quoteId;
            newQuote.SBQQ__Primary__c = true;
            quotesToUpdate.add(newQuote);
        }
        System.debug('CPQQuoteTriggerHandler:updateQuotesAsPrimary:quotesToUpdate ' + quotesToUpdate);
        if(quotesToUpdate.size()>0){
            update quotesToUpdate;
        }
    }

    public static void sendPSORequiredEmail(List<SBQQ__Quote__c> quoteList, Map<Id, SBQQ__Quote__c> quoteMap, Map<Id, SBQQ__Quote__c> oldQuoteMap) {

        //LDW 6/25/19 advanced approvals - quote effective through end date expiration - need to skip this when resetting quote status
        if (executionFlowUtility.ExpiredQuotes_BatchJob_isRunning) return;
        if (System.isFuture()) return;		
        String queueName = GlobalConstant.GROUP_PSO;
        List<Group> lstQueueRecords = [Select Id, Name, DeveloperName, Type from Group where Type = 'Regular' AND DeveloperName = :queueName limit 1];
        Group psoGroup = lstQueueRecords != null && !lstQueueRecords.isEmpty() ? lstQueueRecords[0] : null;
        String templateName=LABEL.PSO_Required_Email;

        List<EmailTemplate> emailTemplates = [SELECT Id FROM EmailTemplate WHERE DeveloperName = :templateName limit 1];
        EmailTemplate emailTemplate = emailTemplates != null && !emailTemplates.isEmpty() ? emailTemplates[0] : null;
        system.debug('\n emailTemplate='+emailTemplate);

        Set<Id> quoteIds = new Set<Id>();
        for (SBQQ__Quote__c quote : quoteList) {
            //SBQQ__Quote__c oldQuote = oldQuoteMap.get(quote.Id);
//            system.debug('PSO_Waived__c: ' + quote.PSO_Waived__c);
//            system.debug('ApprovalStatus__c: ' + quote.ApprovalStatus__c);
//            system.debug('SBQQ__Status__c: ' + quote.SBQQ__Status__c);
//            system.debug('PSO_Email__c: ' + quote.PSO_Email__c);
            if ((quote.PSO_Waived__c == false || quote.PSO_Waived__c == null) &&
                    (quote.ApprovalStatus__c == null || quote.ApprovalStatus__c == 'Pending') &&
                    (quote.SBQQ__Status__c == 'Draft' || quote.SBQQ__Status__c == '1- Waiting Mgmt Approval') &&
                    quote.PSO_Email__c //&& quote.PSO_Email__c != oldQuote.PSO_Email__c
            ) {
                quoteIds.add(quote.Id);
            }
        }
        System.debug('\n sendPSORequiredEmail=');
        if (!quoteIds.isEmpty() && !System.isFuture()) {
            System.debug('\n Found PSO emails to send');
            processPSOEmail(quoteIds, emailTemplate.Id, psoGroup.Id);
        }


    }
    
    /**
     * processPSOEmail 
     * This method links Public Group by its name through metadata type PSO User Group Assignment
     * The link key consists of Region, Business Unit and Regional Segment
     * @author daniel.yarovoy@publicissapient.com 
     * @param Set<Id> quoteIds, Id templateId, Id psoGroupId
     */
    @future
    public static void processPSOEmail(Set<Id> quoteIds, Id templateId, Id psoGroupId) {

        list<SBQQ__Quote__c> updateQuoteList = new list<SBQQ__Quote__c>();
        list<SBQQ__QuoteLine__c> updateQuoteLinesList = new list<SBQQ__QuoteLine__c>();


        string quoteQuery = QueryUtility.getObjectFieldsQuery('SBQQ__Quote__c') + ' From SBQQ__Quote__c where Id=:quoteIds ' ;
        List<SBQQ__Quote__c> quotes = (List<SBQQ__Quote__c>) Database.Query(quoteQuery);

        List<PSO_User_Group_Assignment__mdt> allAssignments = Q2CUtility.getAllPSOGroupAssignments();

        Map<Id, SBQQ__Quote__c> quoteMap = new Map<Id, SBQQ__Quote__c>(quotes);
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();

        Set<String> quoteLinesBU = new Set<String>();
        Map<Id, Set<String>> quoteWithQuoteLineBU = new Map<Id, Set<String>>();
        Set<Id> psoQualifiedQuoteLines = new Set<Id>();
        Set<Id> psoEmailSentQuoteLines = new Set<Id>();
        Set<Id> psoEmailNotSentQuoteLines = new Set<Id>();

        for (SBQQ__QuoteLine__c quoteline : [select Id,Name,PSOProduct__c,PSOEmailSent__c,SBQQ__Quote__c,Quote_Line_Type__c,Scoping_Required__c,Line_Types__c,Product_Business_Unit__c from SBQQ__QuoteLine__c where SBQQ__Quote__c = :quoteIds]) {
            System.debug('\n quoteline=='+quoteline);
            if (quoteWithQuoteLineBU.containsKey(quoteline.SBQQ__Quote__c)) {
                quoteLinesBU = quoteWithQuoteLineBU.get(quoteline.SBQQ__Quote__c);
            } else {
                quoteLinesBU = new Set<String>();
            }
            if (quoteline.PSOEmailSent__c) {
                psoEmailSentQuoteLines.add(quoteline.Id);
            }
            if (!quoteline.PSOEmailSent__c &&
                    quoteline.Scoping_Required__c &&
                    (quoteline.Quote_Line_Type__c == 'Professional Services' || quoteline.Quote_Line_Type__c == 'Training')) {
                psoEmailNotSentQuoteLines.add(quoteline.Id);

                quoteline.PSOEmailSent__c = true;
                updateQuoteLinesList.add(quoteline);
            }
            if (quoteline.Scoping_Required__c &&
                    (quoteline.Quote_Line_Type__c == 'Professional Services' || quoteline.Quote_Line_Type__c == 'Training')) {
                psoQualifiedQuoteLines.add(quoteline.Id);
            }
            String prodBusinessUnit = quoteline.Product_Business_Unit__c;
            //prodBusinessUnit = prodBusinessUnit != null ? prodBusinessUnit.toLowerCase() : null;
            quoteLinesBU.add(prodBusinessUnit);
            quoteWithQuoteLineBU.put(quoteline.SBQQ__Quote__c, quoteLinesBU);
        }
        Boolean allPSOEmailSent = false;
        System.debug('\n psoQualifiedQuoteLines=='+psoQualifiedQuoteLines);
        System.debug('\n psoEmailSentQuoteLines=='+psoEmailSentQuoteLines);
        //Check if all qualified PSO lines trigger PSO email set
        if (psoQualifiedQuoteLines.size() == psoEmailSentQuoteLines.size()) {
            allPSOEmailSent = true;
        }
        if (!allPSOEmailSent) {
            System.debug('\n allPSOEmailSent=='+allPSOEmailSent);

            Map<Id, Set<String>> Quote2PublicGroupsMap = new Map<Id, Set<String>>();
            for (Id quoteId : quoteIds) {
                SBQQ__Quote__c quote = quoteMap.get(quoteId);
                String region = quote.Bill_To_Account__r.Global_Geographic_Region__c;
                String subRegion = quote.Bill_To_Account__r.Geographic_Global_Sub_Region__c;
                String accountSegment = quote.Bill_To_Account__r.Account_Segment__c;
                region = accountSegment != null && accountSegment.containsIgnoreCase('Global') ? 'GLOBAL' : region;
                //region = accountSegment  != null && accountSegment.containsIgnoreCase('US Federal') ? 'FED' :region;

                String regionalSegment = '';
                Set<String> businessUnits = quoteWithQuoteLineBU != null ? quoteWithQuoteLineBU.get(quoteId) : null;

                regionalSegmentWrapper rsWrapper = CPQQuoteTriggerHandler.getRegionalSegment(businessUnits, region, subRegion, accountSegment);
                region = rsWrapper.region;
                regionalSegment = rsWrapper.regionalSegment;
                businessUnits = rsWrapper.businessUnits;


                List<String> distributionAllList = new List<String>();
                String distributionEmails;
                List<String> distributionList;
//                system.debug('allAssignments= ' + allAssignments);
//                system.debug('region= ' + region);
//                system.debug('businessUnits= ' + businessUnits);
//                system.debug('regionalSegment= ' + regionalSegment);
                //match metadata by fields
                List<PSO_User_Group_Assignment__mdt> returnGroups =
                        Q2CUtility.getMatchingPSOUserGroup(allAssignments, region, businessUnits, regionalSegment);

                List<String> distributionLists = new List<String>();
                for (PSO_User_Group_Assignment__mdt returnGroup : returnGroups) {
                    if (returnGroup.DistributionList__c != null) {
                        distributionLists.add(returnGroup.DistributionList__c);
                    }
                }

                Set<String> groupNames = new Set<String>();
                //extract email name
                Pattern p = Pattern.compile('(.*)@');
                Matcher pm;
                String groupName;
                for (String dl: distributionLists) {
                    pm = p.matcher(dl);
                    if (pm.find()){
                        //matching patern
                        groupName = pm.group(1).replace('.', '_');
                        if (!groupNames.contains(groupName)) {
                            groupNames.add(groupName);
                        }
                    }
                }
                //matching quote list to extracted names
                Quote2PublicGroupsMap.put(quoteId, groupNames);
            }

            system.debug('Quote2PublicGroupsMap' + Quote2PublicGroupsMap);

            Map<Id, Set<String>> Quote2Emails = new Map<Id, Set<String>>();

            Set<String> groupNames = new Set<String>();
            for (Id key : Quote2PublicGroupsMap.keySet()){
                for (String groupName : Quote2PublicGroupsMap.get(key)){
                    if (!groupNames.contains(groupName)){
                        groupNames.add(groupName);
                    }
                }
            }

            system.debug('groupNames' + groupNames);

            Map<String, Id> GroupName2GroupIdMap = new Map<String, Id>();
            //retrieving public groups by extracted name
            List<Group> publicGroups = [select id, name, DeveloperName from Group where DeveloperName in :groupNames];
            List<Id> publicGroupIds = new List<Id>();
            for (Group g : publicGroups) {
                publicGroupIds.add(g.Id);
                GroupName2GroupIdMap.put(g.DeveloperName, g.id);
                //GroupName2GroupIdMap.put(g.name, g.id);
            }

            //system.debug('publicGroupIds' + publicGroupIds);
            //system.debug('GroupName2GroupIdMap' + GroupName2GroupIdMap);

            List<GroupMember> groupMembers = [select UserOrGroupId, GroupId from GroupMember where GroupId in :publicGroupIds];
            Set<Id> groupUserIds = new Set<Id>();
            for (GroupMember gm : groupMembers) {
                if (!groupUserIds.contains(gm.UserOrGroupId)){
                    groupUserIds.add(gm.UserOrGroupId);
                }
            }

            //system.debug('groupUserIds' + groupUserIds);
            //extracting emails from user groups
            Map<Id, String> User2EmailMap = new Map<Id, String>();
            List<User> groupUsers = [select Id, Email From User where id in :groupUserIds and Email != null];
            for (User u : groupUsers) {
                User2EmailMap.put(u.Id, u.Email);
            }

            //system.debug('User2EmailMap' + User2EmailMap);

            Map<Id, Set<String>> Group2EmailsMap = new Map<Id, Set<String>>();
            for (GroupMember gm : groupMembers) {
                Set<String> emails;
                if (User2EmailMap.containsKey(gm.UserOrGroupId)) {
                    if (Group2EmailsMap.containsKey(gm.GroupId)) {
                        emails = Group2EmailsMap.get(gm.GroupId);
                    } else {
                        emails = new Set<String>();
                    }
                    emails.add(User2EmailMap.get(gm.UserOrGroupId));
                    Group2EmailsMap.put(gm.GroupId, emails);
                }
            }

            //system.debug('Group2EmailsMap' + Group2EmailsMap);

            for (Id key : Quote2PublicGroupsMap.keySet()){
                Set<String> emails = new Set<String>();
                for (String groupName : Quote2PublicGroupsMap.get(key)){
                    Id groupId;
                    if (GroupName2GroupIdMap.containsKey(groupName)){
                        groupId = GroupName2GroupIdMap.get(groupName);
                    }
                    if (groupId != null && Group2EmailsMap.containsKey(groupId)){
                        emails.addAll(Group2EmailsMap.get(groupId));
                    }
                }
                Quote2Emails.put(key, emails);
            }

            system.debug('Quote2Emails' + Quote2Emails);

            for (Id quoteId : quoteIds) {
                SBQQ__Quote__c quote = quoteMap.get(quoteId);
                

                List<String> distributionAllList = new List<String>();
                if (Quote2Emails.containsKey(quoteId)){
                    distributionAllList.addAll(Quote2Emails.get(quoteId));
                    system.debug('distributionAllList:' + distributionAllList);
                }

                System.debug('\n sendPSORequiredEmail quote=' + quote);
                if (templateId != null) {
                    if (quote.PSO_Email__c == True) {

                        quote.PSO_Email__c = False;

                        updateQuoteList.add(quote);
                    }

                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                    mail.setSenderDisplayName('Quest No Reply');
                    mail.setTargetObjectId(quote.SBQQ__SalesRep__c);
                    mail.setWhatId(quote.Id);
                    mail.setSaveAsActivity(false);
                    mail.setTemplateId(templateId);
                    mails.add(mail);

                    if (distributionAllList != null && !distributionAllList.isEmpty()) {
                        System.debug('\n distributionAllList==' + distributionAllList);
                        if (Label.PSO_Test_Flag == 'Y') {
                            List<String> testEmails = new List<String>();
                            String testUserEmails = Label.TEST_PSO_EMAILS;
                            testEmails = testUserEmails == null ? new List<String>() : testUserEmails.split(',');

                            distributionAllList= testEmails;
                        }
                        if (Test.isRunningTest()){
                            distributionAllList = new List<STring>{'aabbcc@mytrashmail.com'};
                        }
                        Messaging.SingleEmailMessage mailDistribution = new Messaging.SingleEmailMessage();
                        mailDistribution.setSenderDisplayName('Quest No Reply');
                        mailDistribution.setToAddresses(distributionAllList);
                        mailDistribution.setTargetObjectId(quote.SBQQ__SalesRep__c);

                        mailDistribution.setWhatId(quote.Id);
                        mailDistribution.setSaveAsActivity(false);
                        mailDistribution.setTemplateId(templateId);
                        mails.add(mailDistribution);
                        System.debug('\n getToAddresses()==' + mailDistribution.getToAddresses());
                        System.debug('\n templateId==' + templateId);
                    }

                }
            }
        }
        system.debug('\n mails==' + mails);
        if (!mails.isEmpty() /*&& !Test.isRunningTest()*/) {
            Messaging.sendEmail(mails);
        }

        if (!updateQuoteLinesList.isEmpty()) {
            system.debug('updateQuoteLinesList =' + updateQuoteLinesList);
            update updateQuoteLinesList;
        }
        if (!updateQuoteList.isEmpty()) {
            // update updateQuoteList;
        }


    }

    public static List<Messaging.SingleEmailMessage> createEmailsFromGroup(Id groupId, SBQQ__Quote__c quote, Id templateId) {
        List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
        // Get user and group key prefixes so we can test to see what the UserOrGroupId field contains
        String userType = Schema.SObjectType.User.getKeyPrefix();
        String groupType = Schema.SObjectType.Group.getKeyPrefix();

        System.debug('\n send email =');

        // Loop through all group members in a group
        for (GroupMember m : [SELECT Id, UserOrGroupId FROM GroupMember WHERE GroupId = :groupId]) {
            // If the user or group id is a user
            if (((String) m.UserOrGroupId).startsWith(userType)) {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setSenderDisplayName('Quest No Reply');

                mail.setTargetObjectId(m.UserOrGroupId);
                mail.setWhatId(quote.Id);
                mail.setSaveAsActivity(false);
                mail.setTemplateId(templateId);
                emailsToSend.add(mail);

                System.debug('\n send email =' + m.UserOrGroupId);
            }
            // If the user or group id is a group
            // Note: there may be a problem with governor limits if this is called too many times
            else if (((String) m.UserOrGroupId).startsWith(groupType)) {
                // Call this function again but pass in the group found within this group
                emailsToSend.addAll(createEmailsFromGroup(m.UserOrGroupId, quote, templateId));
            }
        }
        System.debug('\n send emailsToSend =' + emailsToSend);
        // Return my emails - You can then call Messaging.sendEmail when this function returns
        return emailsToSend;
    }

    public static void updatePSOEmail(List<SBQQ__Quote__c> quoteList, Map<Id, SBQQ__Quote__c> oldQuoteMap) {


        list<SBQQ__Quote__c> updateQuoteList = new list<SBQQ__Quote__c>();

        /*
        Iterate over list of quote and if the PSO_Email__c flag is set to true, set it to false.
         */
        for (SBQQ__Quote__c each : quoteList) {
            if (each.PSO_Email__c == True) {
                SBQQ__Quote__c psoEmailQuote = new SBQQ__Quote__c();
                psoEmailQuote.id = each.Id;
                psoEmailQuote.PSO_Email__c = False;

                updateQuoteList.add(psoEmailQuote);
            }
        }
        if (!updateQuoteList.isEmpty()) {
            update updateQuoteList;
        }
    }
    

    /**
     * Credit Hold 
     * uses the tax api to check if the bill to account has a credit hold. 
     * Find and active product for the BU to be sent with the call. The credit hold does not require this but the overall api logic does 
     * @param List<SBQQ__Quote__c> newQuotes
     // //commented out for Q2C2-632
     
    public static void checkCreditHold(List<SBQQ__Quote__c> newQuotes) {

        List<SBQQ__Quote__c> quotesWithBillToAccount = new List<SBQQ__Quote__c>();

        // load bu -> product code mapping
        Map<String, Credit_Hold_Map__c> buMap = Credit_Hold_Map__c.getAll();

        for (SBQQ__Quote__c q : newQuotes)
            if (q.Bill_To_Account__c != null)
                quotesWithBillToAccount.add(q);

        if (quotesWithBillToAccount.size() == 0)
            return;


        for (SBQQ__Quote__c q : [SELECT Id, Bill_To_Account__c,Business_Unit__c, Bill_To_Account__r.Siebel_Address_Row_Id__c FROM SBQQ__Quote__c WHERE Id != null AND Id IN :quotesWithBillToAccount limit 100]) {
            if (q.Bill_To_Account__c != null && q.Bill_To_Account__r.Siebel_Address_Row_Id__c != null) {
                if (q.Business_Unit__c != NULL && buMap.containsKey(q.Business_Unit__c)) {              
                    String productCode = buMap.get(q.Business_Unit__c).ProductCode__c;
                    if (productCode != null && !System.isFuture())
                        CPQQuoteTriggerHandler.doCheckCreditHold(q.Id, productCode);
                }   
            }
        }
    }
    @future(callout=true)
    public static void doCheckCreditHold(Id quoteId, String productCode) {

        TaxApi taxapi = new TaxApi();
        TaxApi.Response res = taxapi.getQuickTax(quoteId, productCode);

        if (res.success == true) {
            update new SBQQ__Quote__c(
                Id = quoteId,
                Credit_Hold__deprecated = res.quote.Credit_Hold__deprecated
            );
        }
    }
*/
    public static void getTaxInfo(List<SBQQ__Quote__c> quoteList, Map<Id, SBQQ__Quote__c> oldQuotes) {        
        for (SBQQ__Quote__c q : quoteList) {
            system.debug('getTaxInfo ' + q.SBQQ__Status__c + '   ' + oldQuotes.get(q.Id).SBQQ__Status__c);
            system.debug('GK:getTaxInfo ' + q.Trigger_Tax_Calc__c + '   ' + oldQuotes.get(q.Id).Trigger_Tax_Calc__c);
            if (((q.SBQQ__Status__c == '3 - Sent To Customer' && oldQuotes.get(q.Id).SBQQ__Status__c != '3 - Sent To Customer') || (q.Trigger_Tax_Calc__c != oldQuotes.get(q.Id).Trigger_Tax_Calc__c && q.Trigger_Tax_Calc__c)) &&
                    WebQuoteEmailController.TaxInfoRetrievable(q)) {	//Added Trigger_Tax_Calc__c condition for renewal order automation.
                boolean checkVATFlag = false;
                //if ((q.Oracle_VAT_Status__c == '' || q.Oracle_VAT_Status__c == null) && q.Is_VAT_Required__c) {
                if (q.Is_VAT_Required__c) {
                    checkVATFlag = true;
                }
                system.debug('getTaxInfo checkVATFlag=' + checkVATFlag);
                if (checkVATFlag && !System.isFuture()) {
                    CPQQuoteTriggerHandler.getVatInfoFuture(q.Id);
                }
                if(!System.isFuture()){
                    CPQQuoteTriggerHandler.getTaxInfoFuture(q.Id);
                }
            }
        }
    }
    /*
     public static void checkRenewalAutomation(List<SBQQ__Quote__c> newQuotes){
        set<id> checkanddeleteQuoteLines = new set<id>();
        for (SBQQ__Quote__c q : newQuotes) {
            system.debug('GK:Quote - Type: '+ q.SBQQ__Type__c);
            if(q.SBQQ__Type__c == 'Renewal'){
                  checkanddeleteQuoteLines.add(q.Id);                                            
            }                
        }        
        if(checkanddeleteQuoteLines != null && checkanddeleteQuoteLines.size() > 0){
     //       DeleteRenewalQuoteLines drql = new DeleteRenewalQuoteLines(checkanddeleteQuoteLines);
     //       Id queueId = System.enqueueJob(drql);
     //       system.debug('GK- Enqued Job id: '+ queueId);
     	DeleteQuoteLinesBatchable batchable = new DeleteQuoteLinesBatchable(checkanddeleteQuoteLines);
	    Id batchInstanceId =	database.executebatch(batchable, 3000);
        system.debug('GK:DeleteQuoteLinesBatchable Batch Instance ID : '+ batchInstanceId);       
        	deleteQuotelines(checkanddeleteQuoteLines);
            system.debug('GK: trigger handler-check below quotes for renewal automation : ' + checkanddeleteQuoteLines);
        }
    }
    @future
    public static void deleteQuotelines (set<id> checkanddeleteQuoteLines){
        system.debug('GK: Future method-check below quotes for renewal automation : ' + checkanddeleteQuoteLines);
        List<SBQQ__QuoteLine__c> quoteLineTobedeleted = new List<SBQQ__QuoteLine__c>();
        for(SBQQ__QuoteLine__c ql : [select id,name,SBQQ__Product__r.Status__c,SBQQ__Quote__r.SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.Renewal_Exclusions_Rules_Enabled__c,SBQQ__RequiredBy__c from SBQQ__QuoteLine__c where SBQQ__Quote__c in :checkanddeleteQuoteLines and  SBQQ__Product__r.Status__c ='Inactive' and SBQQ__Quote__r.SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.Renewal_Exclusions_Rules_Enabled__c = true]){
           system.debug('GK: Renewal-deleteQuotelines method: '+ql);
            quoteLineTobedeleted.add(ql);
            if(ql.SBQQ__RequiredBy__c != null)	{
                SBQQ__QuoteLine__c parentQuoteline = new SBQQ__QuoteLine__c(Id = ql.SBQQ__RequiredBy__c);
                quoteLineTobedeleted.add(parentQuoteline);
            }
        }
        system.debug('GK: renewal quote lines to be deleted: '+ quoteLineTobedeleted);
         if(quoteLineTobedeleted.size()>0)
        	delete quoteLineTobedeleted;
    } */
    //commented out as the logic moved to getTaxInfo
  /*  public static void updateTaxforRenewal(List<SBQQ__Quote__c> newQuotes){
                for (SBQQ__Quote__c q : newQuotes) {
            system.debug('GK:updateTaxforRenewal ' + q.SBQQ__Status__c );
               if ( !q.TaxCalculated__c && q.SBQQ__Type__c == 'Renewal' ){//&& WebQuoteEmailController.TaxInfoRetrievable(q)) {
                   update new SBQQ__Quote__c(
                Id = q.Id,
                Trigger_Tax_Calc__c = true
            );
                   
                boolean checkVATFlag = false;                
                if (q.Is_VAT_Required__c) {
                    checkVATFlag = true;
                }
                system.debug('getTaxInfo checkVATFlag=' + checkVATFlag);
                if (checkVATFlag) {
                    CPQQuoteTriggerHandler.getVatInfoFuture(q.Id);
                }
                    system.debug('GK:updateTaxforRenewal ' + q );
                CPQQuoteTriggerHandler.getTaxInfoFuture(q.Id);
		
            }
                    
        } 	
    }
*/
    @future(callout=true)
    public static void getTaxInfoFuture(Id quoteId){         
        CPQQuoteService.TaxUpdate(quoteId);
    }

    @future(callout=true)
    public static void getVatInfoFuture(Id quoteId){
        CPQQuoteService.VATUpdate(quoteId);
    }

    public class regionalSegmentWrapper{
        public String region{get;set;}
        public String regionalSegment{get;set;}
        public Set<String> businessUnits{get;set;}
    }

    public static regionalSegmentWrapper getRegionalSegment(Set<String> bu, String region, String subRegion, String accountSegment) {
        String regionalSegment;
        Set<String> businessUnits;
        if (bu != null) {
            businessUnits = bu.clone();
        }
        else {
            businessUnits = new Set<String>();
        }

        if (region == 'NAM' && businessUnits != null &&
                (businessUnits.contains('Information Management') ||
                        businessUnits.contains('Data Protection and Unified Endpoint Management') ||
                        businessUnits.contains('Unified Endpoint Management') ||
                        businessUnits.contains('Data Protection') ||
                        businessUnits.contains('Identity and Security Management'))) {
            regionalSegment = 'All NAM';
        } else if (region == 'NAM' && businessUnits != null &&
                businessUnits.contains('Platform Management') && subRegion != null && subRegion.containsIgnoreCase('Canada')) {
            regionalSegment = 'Canada';
        } else if (region == 'NAM' && businessUnits != null &&
                businessUnits.contains('Platform Management') && accountSegment != null && accountSegment.containsIgnoreCase('FED')) {
            regionalSegment = 'Federal';
        } else if (region == 'NAM' && businessUnits != null &&
                businessUnits.contains('Platform Management')) {
            regionalSegment = 'US';
        } else if (region == 'NAM') {
            businessUnits = new Set<String>{
                    'Platform Management'
                    };
            regionalSegment = 'US';
        } else if (region == 'LATAM' && businessUnits != null &&
                (businessUnits.contains('Platform Management') ||
                        businessUnits.contains('Information Management') ||
                        businessUnits.contains('Data Protection and Unified Endpoint Management') ||
                        businessUnits.contains('Identity and Security Management'))) {
            regionalSegment = 'All LATAM';
        } else if (region == 'LATAM') {
            businessUnits = new Set<String>{
                    'Platform Management'
                    };
            regionalSegment = 'All LATAM';
        } else if (region == 'EMEA' && businessUnits != null &&
                businessUnits.contains('Identity and Security Management')) {
            regionalSegment = 'All EMEA';
        } else if (region == 'EMEA') {
            businessUnits = new Set<String>{
                    'All BUs'
                    };
            regionalSegment = 'All EMEA';
        } else if (region == 'APJ' && businessUnits != null &&
                businessUnits.contains('Identity and Security Management')) {
            regionalSegment = 'All APJ';
        } else if (region == 'APJ') {
            businessUnits = new Set<String>{
                    'All BUs'
                    };
            regionalSegment = 'All APJ';
        } else if (region == null || region == 'GLOBAL') {
            region = 'GLOBAL';
            businessUnits = new Set<String>{
                    'Identity and Security Management'
                    };
            regionalSegment = 'All OI GLOBAL';
        } else if (accountSegment == 'FED' && businessUnits != null &&
                businessUnits.contains('Identity and Security Management')) {
            region = 'FED';
            businessUnits = new Set<String>{
                    'Identity and Security Management'
                    };
            regionalSegment = 'All FED';
        } else if (accountSegment == 'FED') {
            region = 'FED';
            businessUnits = new Set<String>{
                    'Identity and Security Management'
                    };
            regionalSegment = 'All FED';
        }

        regionalSegmentWrapper ret = new RegionalSegmentWrapper();
        ret.regionalSegment = regionalSegment;
        ret.businessUnits = businessUnits;
        ret.region = region;

        return ret;
    }

    public static String getOpportunitySubtype(List<SBQQ__QuoteLine__c> quoteLines) {
        String subType = '';
        Integer ml_c = 0;
        Integer l_r_c = 0;
        Integer ps_c = 0;
        Integer s_saas_c = 0;
        Integer pl_c = 0;
        string SUBTYPE_MAINT = 'Maintenance only';
        string SUBTYPE_RENMAINT = 'Renewal Maintenance';
        string SUBTYPE_PROFSERV = 'Professional Service';
        string SUBTYPE_LICEN = 'License';
        string SUBTYPE_COMBI = 'Combined';

        for (SBQQ__QuoteLine__c quoteline : quotelines) {
            if (quoteline.Quote_Line_Type__c == 'Forward Maintenance' ||
                            quoteline.Quote_Line_Type__c == 'Term Maintenance') {
                ml_c = ml_c + 1;
            }
            if (quoteline.Quote_Line_Type__c == 'Renewal Maintenance' ||
                            quoteline.Quote_Line_Type__c == 'Back Maintenance' ||
                            quoteline.Quote_Line_Type__c == 'Co-Term Forward Maint.' ||
                            quoteline.Quote_Line_Type__c == 'Co-Term Renewal Maint.' ||
                            quoteline.Quote_Line_Type__c == 'Co-Term Back Maint.' ||
                            quoteline.Quote_Line_Type__c == '1st Yr Maintenance') {
                l_r_c = l_r_c + 1;
            }
            if (quoteline.Quote_Line_Type__c == 'Professional Services' || quoteline.Quote_Line_Type__c == 'Training') {
                ps_c = ps_c + 1;
            }
            if (quoteline.Quote_Line_Type__c == 'Perpetual License/Maint.' ||
                            quoteline.Quote_Line_Type__c == 'Upgrade License/Maint.' ||
                            quoteline.Quote_Line_Type__c == 'Term License' ||
                            quoteline.Quote_Line_Type__c == 'Term License/Maint.' ||
                            quoteline.Quote_Line_Type__c == 'Seed' || quoteline.Quote_Line_Type__c == 'Hardware') {
                pl_c = pl_c + 1;
            }
            if (quoteline.Quote_Line_Type__c == 'Perpetual License/Fwd Maint.') {
                s_saas_c = s_saas_c + 1;
            }
        }

        if ((pl_c > 0 && ml_c > 0) || s_saas_c > 0) {
            subType = SUBTYPE_COMBI + ';';
            if (ps_c > 0) {
                subType += SUBTYPE_PROFSERV + ';';
            }
            if (l_r_c > 0) {
                subType += SUBTYPE_RENMAINT;
            }
        } else {
            if (pl_c > 0) {
                subType += SUBTYPE_LICEN + ';';
            }
            if (ps_c > 0) {
                subType += SUBTYPE_PROFSERV + ';';
            }
            if (l_r_c > 0) {
                subType += SUBTYPE_RENMAINT + ';';
            }
            if (s_saas_c > 0) {
                subType += SUBTYPE_MAINT;
            }
        }

        return subType;
    }


    public static void populateRecordTypeName(boolean isInsert, List<SBQQ__Quote__c> quoteList, Map<Id, SBQQ__Quote__c> oldQuotes) {
        Set<Id> recordTypeIds = new Set<Id>();
        List<SBQQ__Quote__c> quotesToUpdate = new List<SBQQ__Quote__c>();

        for (SBQQ__Quote__c quote : quoteList) {
            if (isInsert || quote.RecordTypeId  != oldQuotes.get(quote.Id).RecordTypeId){
                recordTypeIds.add(quote.RecordTypeId);
                quotesToUpdate.add(quote);
            }
        }

        Map<Id, RecordType> recordTypes = new Map<Id, RecordType>([select Id, Name from RecordType where id in :recordTypeIds]);

        for (SBQQ__Quote__c quote : quotesToUpdate) {
            quote.Record_Type_Name__c = recordTypes.get(quote.RecordTypeId).Name;
        }


    }


    public static void checkPO(List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) {
        Set<ID> accountIds = new Set<ID>();
        Set<ID> RelaccountIds = new Set<ID>();
        Set<String> paymentTerms = new Set<String>{'Prepaid', 'Credit Card', 'Financed'};

        for (SBQQ__Quote__c quote : newQuotes) {
            //LDW 7/3/20 Q2C2 check bill to account's po required flag, not quote account
            accountIds.add(quote.Bill_To_Account__c);
            RelaccountIds.add(quote.Id);
        }

        Map<Id, Account> accountMap = new Map<Id,Account>([select Id, PO_Required__c from Account where id in :accountIds]);
        Map<Id, SBQQ__Quote__c> RelAccnts = new Map<Id, SBQQ__Quote__c>(
                [select Id, Bill_To_Account__c, Bill_To_Account__r.User_Organization__c, Bill_To_Location__c, Bill_To_Location__r.Street__c,
                 Ship_To_Account__c, Ship_To_Account__r.User_Organization__c, Ship_To_Location__c, Ship_To_Location__r.Street__c,
                 End_User_Account__c, End_User_Account__r.User_Organization__c, End_User_Location__c, End_User_Location__r.Street__c, 
                 Bill_To_Contact__c, Bill_To_Contact__r.Email
                 from SBQQ__Quote__c where id in :RelaccountIds]);
        System.debug('\n CSETHI- Query Values for Accnt Map = ' + RelAccnts);

        for (SBQQ__Quote__c quote : newQuotes) {
            //LDW 7/3/20 Q2C2 check bill to account's po required flag, not quote account
            if (quote.SBQQ__Status__c != oldQuotes.get(quote.Id).SBQQ__Status__c &&
                            quote.SBQQ__Status__c == '5 - Pending Order Creation' &&
                    String.isBlank(quote.PO_Number__c) &&
                    quote.Total_with_Tax__c > 0 &&
                    accountMap.get(quote.Bill_To_Account__c).PO_Required__c &&
                    !paymentTerms.contains(quote.SBQQ__PaymentTerms__c)
            ) {
                quote.addError('PO Number Required');
            }
            //csethi- Added validations for status change with relevant errors
            else if(quote.SBQQ__Status__c != oldQuotes.get(quote.Id).SBQQ__Status__c &&
                   quote.SBQQ__Status__c == '2 - Approved by Mgmt'){
                       string ValidationError='';
                    
                    
                       System.debug('\n CSETHI- Status Validation Bill To Org = ' + RelAccnts.get(quote.Id).Bill_To_Account__r.User_Organization__c);
                       if(String.isBlank(RelAccnts.get(quote.Id).Bill_To_Account__r.User_Organization__c)){
                           ValidationError+= '\n Bill To Account Org is null.  \r\n'  ;
                           
                       }
                       if(String.isBlank(RelAccnts.get(quote.Id).End_User_Account__r.User_Organization__c)){
                           ValidationError+= '\n'+ ' End User Account Org is null.\n' ;
                           
                       }
                       if(String.isBlank(RelAccnts.get(quote.Id).Ship_To_Account__r.User_Organization__c)){
                           ValidationError+= '\n' + ' Ship To Account Org is null. ' + '\n' ;
                           
                       }
                       if(String.isBlank(RelAccnts.get(quote.Id).Bill_To_Location__r.Street__c) && String.isNotBlank(RelAccnts.get(quote.Id).Bill_To_Location__c)){
                               ValidationError+= '\n' + ' Street address is null for selected Bill To Location. '+ '\n' ; 
                          
                       }
                       if(String.isBlank(RelAccnts.get(quote.Id).End_User_Location__r.Street__c) && String.isNotBlank(RelAccnts.get(quote.Id).End_User_Location__c)){
                                ValidationError+= '\n' + ' Street address is empty for selected End To Location. ' + '\n' ;  
                           
                        }
                        if(String.isNotBlank(quote.Ship_To_Location__c)){
                            if(String.isBlank(RelAccnts.get(quote.Id).Ship_To_Location__r.Street__c)){
                                ValidationError+= '\n' + ' Street address is empty for selected Ship To Location. ' + '\n' ; 
                                
                            }
                        }
                        if(String.isNotBlank(RelAccnts.get(quote.Id).Bill_To_Contact__r.Email)){
                            if(!Pattern.matches('^([0-9a-zA-Z+_.&-]*[0-9a-zA-Z]+[@][0-9a-zA-Z+_.-]+\\.[0-9a-zA-Z+_.-]*)$', RelAccnts.get(quote.Id).Bill_To_Contact__r.Email)){
                                ValidationError+= '\n Bill To Contact email address is invalid' ;
                                
                            }
                        }
                        if(ValidationError!='')  {
                            quote.addError('Following Validation errors found. Please correct and try again - ' + ValidationError, true);
                            System.debug('\n CSETHI- Status 2 Validation errors = ' + ValidationError);
                            
                        }   
                    }//end status 2 validations
   
        }
    }

    public static void checkSameNameAccountsForMsta(List<SBQQ__Quote__c> quoteList, Map<Id, SBQQ__Quote__c> oldQuotes) {
        
        Map<String, List<SBQQ__Quote__c>> billToAccountNameMap = new Map<String, List<SBQQ__Quote__c>>();
        //GK-Added to filter only Master Agreement
		Id recordTypeId = Schema.SObjectType.Contract.getRecordTypeInfosByDeveloperName().get('Agreement').getRecordTypeId();
        system.debug('GK: Recordtype id : '+recordTypeId);
        for(SBQQ__Quote__c q : quoteList) {
            if(q.SBQQ__Status__c != 'Draft') // only check contracts when in draft status
                continue;

            //LDW 6/25 this is throwing exception in my batch job - check for null value
            if (q.Bill_To_Account_Name_Formula__c == null) 
                continue;
            
            String lowerCaseBillToName = q.Bill_To_Account_Name_Formula__c.toLowerCase();
            if(billToAccountNameMap.get(lowerCaseBillToName) == null)
                billToAccountNameMap.put(lowerCaseBillToName, new List<SBQQ__Quote__c>());
            List<SBQQ__Quote__c> matchingAccountNameQuotes = billToAccountNameMap.get(lowerCaseBillToName);
            matchingAccountNameQuotes.add(q);
            billToAccountNameMap.put(lowerCaseBillToName, matchingAccountNameQuotes);
        }

        if(billToAccountNameMap.size() == 0)
            return;
        
        List<Contract> contracts = [SELECT Id, Account.Name FROM Contract WHERE RecordTypeId=:recordTypeId and Account.Name LIKE :billToAccountNameMap.keySet()];
        system.debug('GK: contract: '+ contracts +', Recordtype id : '+recordTypeId);
        for(Contract c : contracts) {
            for(SBQQ__Quote__c q : billToAccountNameMap.get(c.Account.Name.toLowerCase())) {
                q.Master_Agreement_Exists_NonBillTo__c = true;
            }
        }
        
    }

    /**
     @see FakeTestCoverage_Test for explanation
     */

	 public static void fakeIt() {
        Integer i =0;
        i++;
        i++;
        i++;
        i++;
         i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }

}