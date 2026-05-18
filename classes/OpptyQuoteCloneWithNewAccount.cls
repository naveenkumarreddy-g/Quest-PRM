public without sharing class OpptyQuoteCloneWithNewAccount {
    
    @invocableMethod(Label='Get Ids for Oppty Quote Clone')
    public static List<FlowOutputs> getIds(list<flowInputs> inputs)
    {
        List<flowOutputs> outputs = new list<flowOutputs>();
        FlowOutputs o = new FLowOutputs();
        
        string action = inputs[0].action;
        
        if (action == 'GetContactIds')
        {
            string acctId = inputs[0].accountId;
            if (acctid == null || acctId == '') throw new myException('Missing acctId');
            
            o.contactIds = new List<string>();
            
            for (Contact c : [select id from contact where accountid = :acctId])
            {
                o.contactids.add(c.id);
            }
            
            if (o.contactIds == null || o.contactIds.size() == 0) o.contactIds = null;
        } 
        else if (action == 'GetQuoteIds')
        {
            string opptyId = inputs[0].opptyId;
            if (opptyId == null || opptyId == '') throw new myException('Missing opptyId');

            o.quoteIds = new List<string>();
            
            //LDW 10/6/20 can't do quotes in order status only "open" quotes
            for (sbqq__quote__c c : [select id, SBQQ__Status__c from sbqq__quote__c where sbqq__opportunity2__c = :opptyId])
            {
                if (c.sbqq__status__c == '6 - Created Order' || c.sbqq__status__c == '9 - Under OM review' || c.sbqq__status__c == '10 - Held By OM')
                {
                    o.errorMessage = 'Cannot clone opportunity where one of the quotes is in status 6 - Created Order, 9 - Under OM review, 10 - Held By OM.  The last step of the clone is to cancel the opportunity and all associated quotes, and that cannot happen on quotes of this status.';
                    o.quoteids = null;
                    outputs.add(o);        
                    return outputs;                    
                }
                o.quoteIds.add(c.id);
            }
            
            if (o.quoteIds == null || o.quoteIds.size() == 0) o.quoteIds = null;
        }
        else if (action == 'CheckForInvalidQuoteLines')
        {
            string quoteId = inputs[0].quoteId;
            string opptyId = inputs[0].opptyId;
            string acctId = inputs[0].accountId;
            
            if (quoteId == null || quoteId == '') throw new myException('Missing quoteId');
            if (opptyId == null || opptyId == '') throw new myException('Missing opptyId');
            if (acctId == null || acctId == '') throw new myException('Missing acctId');
            
            system.debug('*** ldw checkForInvalidQuoteLines ' + quoteId + ', ' + opptyid + ', ' + acctid);
            
            Opportunity opp = null;
            Account newAcct = null;
            sbqq__quote__c quote = null;
            
            try {
                opp = [select id, currencyisocode, account_region__c from opportunity where id = :opptyId];
                newAcct = [select id, currencyisocode, global_geographic_region__c from account where id = :acctid];
                quote = [select id, SBQQ__PriceBook__r.name from sbqq__quote__c where id = :quoteid];
            } catch (Exception ex)
            {
                system.debug('error in getIds: ' + ex);
                throw new myException(ex.getMessage() + '\r\n' + ex.getStackTraceString());
            }
            
            if (opp == null) throw new myException('Cannot find oppty with id ' + opptyId);
            if (newAcct == null) throw new myException('Cannot find account with id ' + acctId);
            if (quote == null) throw new myException('Cannot find quote with id ' + quoteid);
            
            o.oldPricebook = quote.SBQQ__PriceBook__r.name;
            o.oldRegion = opp.account_region__c;
            o.newRegion = newAcct.Global_Geographic_Region__c;
            
            validatePriceEntriesForQuoteLines(quoteId, opp.CurrencyIsoCode, newAcct.Global_Geographic_Region__c, o);
        }
        else
        {
            throw new MyException('Invalid action');   
        }
        
        if (o.quoteLineIds == null || o.quoteLineIds.size() == 0) o.quoteLineIds = null;
        
        outputs.add(o);        
        
        return outputs;
    }
    
    public static void validatePriceEntriesForQuoteLines(String quoteId, String currencyIsoCode, string accountRegion, flowOutputs out) {
        Set<Id> productIds = new Set<Id>();
        Map<Id, Id> productEntryIdsMap = new Map<Id, Id>();
        out.quoteLineIds = new list<string>();
        
        try {
            User salesRep = [select Id,CompanyName,Business_Unit__c from User where Id = :UserInfo.getUserId()];
            String oppCurrencyIsoCode = currencyIsoCode;
            String businessUnit = salesRep.CompanyName != null ? salesRep.CompanyName : 'Quest' ;

            System.debug('*** ldw CheckForInvalidQuoteLines validatePriceEntriesForQuoteLines: currency & bu ' + oppcurrencyisocode + ', ' + businessunit);
            
            String quoteBusinessUnit = Q2CUtility.getQuoteBusinessUnit(businessUnit);
            Pricebook2 matchingPrcPricebook2 = Q2CUtility.getPriceBookNameByRegionCurrency(quoteBusinessUnit, accountRegion, oppCurrencyIsoCode);

            System.debug('*** ldw CheckForInvalidQuoteLines validatePriceEntriesForQuoteLines: quote bu ' + quotebusinessunit);
            
            System.debug('*** ldw CheckForInvalidQuoteLines validatePriceEntriesForQuoteLines: quote bu, pricebook ' + quotebusinessunit + ', ' + matchingPrcPricebook2);
            if (matchingPrcPricebook2 != null) System.debug('*** ldw CheckForInvalidQuoteLines validatePriceEntriesForQuoteLines: quote pricebook ' + matchingPrcPricebook2.name);
                         
            string priceBookQuery = '';
            if (quoteBusinessUnit == 'OneIdentity') {
                priceBookQuery = QueryUtility.getObjectFieldsQuery('Pricebook2') + ' From Pricebook2 where CurrencyIsoCode=:oppCurrencyIsoCode AND NAME LIKE \'OI%\' AND IsActive=true ' ;

            } else {
                priceBookQuery = QueryUtility.getObjectFieldsQuery('Pricebook2') + ' From Pricebook2 where CurrencyIsoCode=:oppCurrencyIsoCode AND IsActive=true ' ;
            }

            System.debug('*** ldw CheckForInvalidQuoteLines validatePriceEntriesForQuoteLines: PriceBookQuery: ' + priceBookQuery);
            List<Pricebook2> pricebook2s = (List<Pricebook2>) Database.Query(priceBookQuery);
            system.debug('*** ldw CheckForInvalidQuoteLines validatePriceEntriesForQuoteLines: Default Pricebook is: ' + pricebook2s);
            Pricebook2 pricebook2 = pricebook2s != null && !pricebook2s.isEmpty() ? pricebook2s[0] : null;

            if (quoteBusinessUnit != null && matchingPrcPricebook2 != null) {
                pricebook2 = matchingPrcPricebook2;
            }

            System.debug('*** ldw CheckForInvalidQuoteLines validatePriceEntriesForQuoteLines: selected pricebook is: ' + pricebook2);
            if(pricebook2 != null){
                List<SBQQ__QuoteLine__c> quoteLines = SBOpportunityCurrencySelector.queryQuoteLines(quoteId);
                for (SBQQ__QuoteLine__c line : quoteLines) {
                    productIds.add(line.SBQQ__Product__c);
                }
                if (productIds.size() > 0) {
                    List<PricebookEntry> pricebookEntries = SBOpportunityCurrencySelector.queryPricebookEntries(productIds, pricebook2.Id);
                    for (PricebookEntry entry : pricebookEntries) {
                        productEntryIdsMap.put(entry.Product2Id, entry.Id);
                    }
                    for (SBQQ__QuoteLine__c line : quoteLines) {
                        if (!productEntryIdsMap.containsKey(line.SBQQ__Product__c)) {
                            out.quotelineIds.add(line.id);
                        }
                    }
                }
            }

            out.newpriceBookId = pricebook2 != null ? pricebook2.id : null;
            out.newpricebook = pricebook2.name;
            
            System.debug('*** ldw CheckForInvalidQuoteLines validatePriceEntriesForQuoteLines: pricebook ' + out.newpricebookid);
            System.debug('*** ldw CheckForInvalidQuoteLines validatePriceEntriesForQuoteLines: invalid lines ' + out.quotelineids);
            
        } catch (Exception ex) {
            throw new myException(ex.getMessage() + '\r\n' + ex.getStackTraceString());
        }
    }
    
    //input details that comes to apex from flow
    public class FlowInputs{
    
        @InvocableVariable
        public string action;
        
        @InvocableVariable
        public string accountId;
    
        @InvocableVariable
        public string opptyId;
        
        @InvocableVariable
        public string quoteId;
    }
    
    //output details which goes from apex to flow
    public class FlowOutputs{
        
        @InvocableVariable
        public List<string> contactIds;
        
        @InvocableVariable
        public List<string> quoteIds;       
        
        @InvocableVariable
        public list<string> quoteLineIds;
        
        @InvocableVariable
        public string newPricebookId;
        
        @invocableVariable
        public string oldPricebook;
        
        @invocableVariable
        public string newPricebook;
        
        @invocableVariable
        public string oldRegion;
        
        @invocableVariable
        public string newRegion;
        
        @invocableVariable
        public string errorMessage;
    }    

    public class MyException extends Exception{}    

    // ***************************************************************************************************
        
    /**
     * Proxy to process the oppty clone
     */
    @AuraEnabled
    public static Response ProcessOpptyClone(Id opptyId, Id accountId, id contactId) 
    {       
        system.debug('*** ldw ProcessOpptyClone:  inputs ' + opptyId + ', ' + accountId);
        
        Response res = doOpptyClone(opptyId, accountId, contactId);
        return res;
    }

    /**
     * Proxy to process the reset the close date.  It's set to the original oppty date but then the code
     * seems to go into 3 packages - sbqq, rv, sbaa - when it comes out the close date is today's date.
     */
    @AuraEnabled
    public static Response ProcessOpptyCloseDate(Id opptyId, Id newOpptyId) 
    {       
        system.debug('*** ldw ProcessOpptyCloseDate:  inputs ' + opptyId + ', ' + newOpptyId);
        
        Response res = doOpptyCloseDate(opptyId, newOpptyId);
        return res;
    }
    
    /**
     * Proxy to process the oppty partners
     */
    @AuraEnabled
    public static Response ProcessOpptyPartners(Id opptyId, id newOpptyId) 
    {       
        Response res = doOpptyPartners(opptyId, newOpptyId);
        return res;
    }

    /**
     * Proxy to process the oppty products
     */
    @AuraEnabled
    public static Response ProcessOpptyProducts(Id opptyId, id newOpptyId) {
        
        Response res = doOpptyProducts(opptyId, newOpptyId);
        return res;
    }

    /**
     * Proxy to process the oppty forecast groups
     */
    @AuraEnabled
    public static Response ProcessOpptyForecastGroups(Id opptyId, id newOpptyId) {
        
        Response res = doOpptyForecastGroups(opptyId, newOpptyId);
        return res;
    }

    /**
     * Proxy to process the quote clone
     */
    @AuraEnabled
    public static Response ProcessCloneQuote(Id newOpptyId, id quoteId, string newPB) {
        
        system.debug('*** ldw ProcessCloneQuote:  inputs ' + newOpptyId + ', ' + quoteId + ', ' + newPB);

        Response res = doCloneQuote(newOpptyId, quoteId, newPB);
        return res;
    }    
    
    /**
     * Proxy to process quote partners
     */
    @AuraEnabled
    public static Response ProcessQuotePartners(id newOpptyId, id newQuoteId) {
        
        system.debug('*** ldw ProcessQuotePartners:  inputs ' + newOpptyId + ', ' + newQuoteId);

        Response res = doQuotePartners(newOpptyId, newQuoteId);
        return res;
    }    
    
    /**
     * Proxy to process quote lines
     */
    @AuraEnabled
    public static Response ProcessQuoteLines(id quoteId, Id newQuoteId, string newPB) {
        
        system.debug('*** ldw ProcessQuoteLines:  inputs ' + quoteId + ', ' + newQuoteId + ', ' + newPB);

        Response res = doQuoteLines(quoteId, newQuoteId, newPB);
        return res;
    }    
    
    /**
     * Proxy to copy sales credits
     */
    @AuraEnabled
    public static Response ProcessQuoteSalesCredits(id newQuoteId, string lineMap) {
        
        Response res = doSalesCredits(newQuoteId, lineMap);
        return res;
    } 
    
    /**
     * Proxy to process the quote to opportunity sync
     */
    @AuraEnabled
    public static Response ProcessQuoteSync(id newQuoteId) {
        
        Response res = doQuoteSync(newQuoteId);
        return res;
    }  
    
    /**
     * Proxy to cancel original oppty
     */
    @AuraEnabled
    public static Response ProcessOpptyStatus(Id opptyId) {
        
        Response res = doOpptyStatus(opptyId);
        return res;
    }  
    
   
    // ---------------------------------------------------------------------------------------
    
    public static Response doOpptyClone(Id opptyId, Id accountId, id contactId) 
    {       
        Response resp = new Response();

        system.debug('*** ldw doOpptyClone:  inputs ' + opptyId + ', ' + accountId + ', ' + contactId);

        if (opptyId == null) return setError(resp, 'Opportunity Clone - opportunity ID is missing, cannot continue');
        if (accountId == null) return setError(resp, 'Opportunity Clone - account ID is missing, cannot continue');
        if (contactId == null) return setError(resp, 'Opportunity Clone - contact ID is missing, cannot continue');
        
        String opptyFields = getCreatableFieldNames('opportunity');
        opptyFields += ',owner.full_name__c, account.name ';
        if (opptyFields != null && !opptyFields.contains('Salesforce_Oppty_ID__c'))
            opptyFields += ', Salesforce_Oppty_ID__c';
        if (opptyFields != null && !opptyFields.contains('Legacy_OpportunityId__c'))
            opptyFields += ', Legacy_OpportunityId__c';
        
        //Build the SQL        
        List<String> fillers = new String[]{opptyfields, 'id = :opptyId'};
            String sql = String.format('SELECT {0} from opportunity where {1} limit 1', fillers);
        system.debug('*** ldw doOpptyClone: sql = ' + sql);
        
        Opportunity o = database.query(sql);
        Opportunity newOpp = o.clone(false, true, true);    //preserve create date for veolcity reports
        newOpp.Siebel_Row_Id__c = '';
        newOpp.SBQQ__PrimaryQuote__c = null;
        newOpp.accountId = accountId;
        newOpp.Account_Location__c = null;
        if (o.bill_to_account__c == o.accountid)
        {
            newOpp.Bill_To_Account__c = accountid;
            newOpp.Bill_to_Contact__c = contactid;
            newOpp.Bill_To_Location__c = null;
        }
        newOpp.contactId = contactId;
        newOpp.End_User_Contact__c = contactId;
        if (o.ship_to_account__c == o.accountid)
        {
            newOpp.Ship_To_Account__c = accountid;
            newOpp.Ship_to_Contact__c = contactid;
            newOpp.Ship_To_Location__c = null;
        }
        
        newOpp.name = 'Clone of oppty ' + o.Salesforce_Oppty_ID__c + ' for new account';
        newOpp.stagename = '01 - Prospecting';
        newOpp.Lost_Reason__c = '';
        newOpp.ForecastCategoryName = 'Pipeline';
        newOpp.Forecast_Category_Custom__c = 'Pipeline';
        newOpp.probability = 10;
        newOpp.Source_Opportunity__c = opptyId;
        newOpp.closedate = o.closedate;
        
        //ITSM719388 LDW 3/3/21 if legacy oppty id has a value, need to change to avoid unique constraint
        if (o.Legacy_OpportunityId__c != null && o.Legacy_OpportunityId__c != '')
        {
            newOpp.Legacy_OpportunityId__c = o.Legacy_OpportunityId__c + '-clone';
        }
            
        try {
            insert newOpp;
        } catch (Exception ex)
        {
            return setError(resp, ex.getMessage() + '\r\n' + ex.getStackTraceString());
        }
        
        system.debug('*** ldw doOpptyClone:  new oppty id ' + newOpp.id);
        
        o = [select id, Salesforce_Oppty_ID__c from opportunity where id = :newOpp.id limit 1];

        resp.clonedOpptyId = o.id;
        resp.clonedOpptyName = o.Salesforce_Oppty_ID__c;
        
        resp.success = true;
        return resp;
    }

    public static Response doOpptyCloseDate(Id opptyId, Id newOpptyId) 
    {       
        Response resp = new Response();

        system.debug('*** ldw doOpptyCloseDate:  inputs ' + opptyId + ', ' + newOpptyId);

        if (opptyId == null) return setError(resp, 'Opportunity Close Date - opportunity ID is missing, cannot continue');
        if (newOpptyId == null) return setError(resp, 'Opportunity Close Date - newOpptyId ID is missing, cannot continue');
        
        try {
            Opportunity oldO = [select id, closedate from opportunity where id = :opptyId limit 1];
            Opportunity newO = [select id, closedate from opportunity where id = :newOpptyId limit 1];

            newO.closedate = oldO.closedate;
            update newO;
            
        } catch (Exception ex)
        {
            return setError(resp, ex.getMessage() + '\r\n' + ex.getStackTraceString());
        }
        
        resp.success = true;
        return resp;
    }

    public static Response doOpptyPartners(Id opptyId, id newOpptyId) 
    {       
        Response resp = new Response();

        system.debug('*** ldw doOpptyPartners:  inputs ' + opptyId + ', ' + newOpptyId);
        
        if (opptyId == null) return setError(resp, 'Opportunity Partners - source opportunity ID is missing, cannot continue');
        if (newOpptyId == null) return setError(resp, 'Opportunity Partners - cloned opportunity ID is missing, cannot continue');

        string opptyPartnerFields = getCreatableFieldNames('Opportunity_Partners__c');
        
        //Build the SQL        
        List<String> fillers = new String[] { opptyPartnerFields, 'opportunity__c = :opptyId' };
            String sql = String.format('SELECT {0} from opportunity_partners__c where {1} order by createddate ', fillers);
        system.debug('*** ldw doOpptyPartners: sql = ' + sql);
        
        List<Opportunity_Partners__c> newPartners = new List<Opportunity_Partners__c>();
        for (Opportunity_partners__c op : database.query(sql))
        {
            system.debug('*** ldw doOpptyPartners:  working on partner ' + op.id);
            
            Opportunity_partners__c newOp = op.clone(false, true);
            newOp.Opportunity__c = newOpptyId;
            newPartners.add(newOp);
        }

        if (newPartners != null && newPartners.size() > 0)
        {
            system.debug('*** ldw doOpptyPartners:  inserting ' + newPartners.size() + ' partners');
            
            try {
                insert newPartners;
            } catch (Exception ex)
            {
                return setError(resp, ex.getMessage() + '\r\n' + ex.getStackTraceString());
            }
            
            //Reapply old oppty bill to & bill to contact - gets cleared with setting partner
            Opportunity oldO = [select id, bill_to_account__c, bill_to_location__c, bill_to_contact__c from opportunity where id = :opptyid limit 1];
            Opportunity newO = [select id, bill_to_account__c, bill_to_location__c, bill_to_contact__c from opportunity where id = :newOpptyId limit 1];
            
            newO.bill_to_account__c = oldO.Bill_To_Account__c;
            newO.Bill_To_Location__c = oldO.Bill_To_Location__c;
            newO.Bill_to_Contact__c = oldO.Bill_to_Contact__c;
            
            try {
                update newO;
            } catch (Exception ex)
            {
                return setError(resp, ex.getMessage() + '\r\n' + ex.getStackTraceString());
            }            
        }
        
        system.debug('*** ldw doOpptyPartners:  done');
        
        resp.success = true;
    return resp;
    }
    
    public static Response doOpptyProducts(Id opptyId, id newOpptyId) 
    {   
        Response resp = new Response();
        
        system.debug('*** ldw doOpptyProducts:  inputs ' + opptyId + ', ' + newOpptyId);
        
        if (opptyId == null) return setError(resp, 'Opportunity Products - source opportunity ID is missing, cannot continue');
        if (newOpptyId == null) return setError(resp, 'Opportunity Products - cloned opportunity ID is missing, cannot continue');

        string opptyLineFields = getCreatableFieldNames('opportunitylineitem');
        
        //Build the SQL        
        List<String> fillers = new String[] { opptyLineFields, 'opportunityId = :opptyId' };
            String sql = String.format('SELECT {0} from opportunitylineitem where {1} order by createddate ', fillers);
        system.debug('*** ldw doOpptyProducts: sql = ' + sql);
        
        List<opportunitylineitem> newLines = new List<opportunitylineitem>();
        for (opportunitylineitem oli : database.query(sql))
        {
            system.debug('*** ldw doOpptyProducts:  working on line ' + oli.id);

            opportunitylineitem newLine = oli.clone(false, true);
            newLine.opportunityId = newOpptyId;
            newLine.Siebel_Row_Id__c = '';
            
            //either need unit or total not both.
            if (newLine.UnitPrice >= 0) newLine.TotalPrice = null;
            if ((newLine.UnitPrice == null && newLine.TotalPrice == null) || (newLine.UnitPrice == 0 && newLine.TotalPrice == 0))
            {
                newLine.UnitPrice = 0;
                newLine.TotalPrice = null;
            }
            
            newLines.add(newLine);
        }
        
        if (newLines != null && newLines.size() > 0)
        {
            system.debug('*** ldw doOpptyProducts:  inserting ' + newLines.size() + ' lines');
            
            try {
                insert newLines;
            } catch (Exception ex)
            {
                return setError(resp, ex.getMessage() + '\r\n' + ex.getStackTraceString());
            }
        }
        
        resp.success = true;
        return resp;
    }    
     
    public static Response doOpptyForecastGroups(Id opptyId, id newOpptyId) 
    {
        Response resp = new Response();
        
        system.debug('*** ldw doOpptyForecastGroups:  inputs ' + opptyId + ', ' + newOpptyId);
        
        if (opptyId == null) return setError(resp, 'Opportunity Forecast - source opportunity ID is missing, cannot continue');
        if (newOpptyId == null) return setError(resp, 'Opportunity Forecast - cloned opportunity ID is missing, cannot continue');

        string opptyLineFields = getCreatableFieldNames('Opportunity_Forecast_Group__c');
        
        //Build the SQL        
        List<String> fillers = new String[] { opptyLineFields, 'opportunity__c = :opptyId' };
            String sql = String.format('SELECT {0} from Opportunity_Forecast_Group__c where {1} order by createddate ', fillers);
        system.debug('*** ldw doOpptyForecastGroups: sql = ' + sql);
        
        List<Opportunity_Forecast_Group__c> newFGs = new List<Opportunity_Forecast_Group__c>();
        for (Opportunity_Forecast_Group__c ofg : database.query(sql))
        {
            system.debug('*** ldw doOpptyForecastGroups:  working on forecast group ' + ofg.id);

            Opportunity_Forecast_Group__c newFG = ofg.clone(false, true);
            newFG.opportunity__c = newOpptyId;
            newFGs.add(newFG);
        }
        
        if (newFGs != null && newFGs.size() > 0)
        {
            system.debug('*** ldw doOpptyForecastGroups:  inserting ' + newFGs.size() + ' forecast groups');
            
            try {
                insert newFGs;
            } catch (Exception ex)
            {
                return setError(resp, ex.getMessage() + '\r\n' + ex.getStackTraceString());
            }
        }
        
        resp.success = true;
        return resp;
    }   
    
    public static Response doCloneQuote(id newOpptyId, id quoteId, string priceBookId)
    {
        Response resp = new Response();
        
        system.debug('*** ldw doCloneQuote: inputs ' + newOpptyId + ', ' + quoteId + ', ' + pricebookID);
        
        if (newOpptyId == null) return setError(resp, 'Clone Quote - cloned opportunity ID is missing, cannot continue');
        if (quoteId == null) return setError(resp, 'Clone Quote - source quote ID is missing, cannot continue');
        if (pricebookId == null) return setError(resp, 'Clone Quote - pricebook ID is missing, cannot continue');
        
        boolean currencySwitched = false;
        string currencyIsoCode = '';

        sbqq__quote__c oldQ = [select id, currencyisocode from sbqq__quote__c where id = :quoteId limit 1]; //ldw
        currencyISOCode = oldQ.CurrencyIsoCode; //ldw

        try {

            resp = cloneQuote_New(quoteId, newOpptyId, priceBookId, currencyIsoCode, currencySwitched); //ldw
            
        } catch (Exception ex) {
            system.debug('*** ldw doCloneQuote: Exception stack trace ' + ex.getStackTraceString());
            return setError(resp, ex.getMessage() + '\r\n' + ex.getStackTraceString());
        }
                
        resp.success = true;
        return resp;
    }
    
    public static Response doQuotePartners(id newOpptyId, string newQuoteId)
    {
        Response resp = new Response();
        
        system.debug('*** ldw doQuotePartners: inputs ' + newOpptyId + ', ' + newQuoteId);
        
        if (newOpptyId == null) return setError(resp, 'Quote Partners - cloned opportunity ID is missing, cannot continue');
        if (newQuoteId == null) return setError(resp, 'Quote Partners - cloned quote ID is missing, cannot continue');

        string currencyIsoCode = '';
        
        sbqq__quote__c q = [select id, currencyisocode from sbqq__quote__c where id = :newQuoteId limit 1]; //ldw
        currencyISOCode = q.CurrencyIsoCode;    //ldw

        try {
            resp = cloneQuotePartners(newOpptyId, resp.clonedQuoteId, currencyIsoCode);
            
        } catch (Exception ex) {
            system.debug('*** ldw doQuotePartners: Exception stack trace ' + ex.getStackTraceString());
            return setError(resp, ex.getMessage() + '\r\n' + ex.getStackTraceString());
        }
                
        resp.success = true;
        return resp;
    }
    
    public static Response doQuoteLines(id quoteId, id newQuoteId, string pricebookId)
    {
        Response resp = new Response();
        
        system.debug('*** ldw doQuoteLines:  inputs ' + quoteId + ', ' + newQuoteId);
        
        if (quoteId == null) return setError(resp, 'Quote Lines - source quote ID is missing, cannot continue');
        if (newQuoteId == null) return setError(resp, 'Quote Lines - cloned quote ID is missing, cannot continue');
        if (pricebookId == null) return setError(resp, 'Quote Lines - pricebook ID is missing, cannot continue');

        boolean currencySwitched = false;
        
        Set<Id> productIds = new Set<Id>();
        Map<Id, Id> productEntryIdsMap = new Map<Id, Id>();
        Map<Id, PricebookEntry> productEntrysMap = new Map<Id, PricebookEntry>();
        
        string currencyIsoCode = '';
        String clonedQuoteId = '';
        
        sbqq__quote__c oldQ = [select id, currencyisocode from sbqq__quote__c where id = :quoteId limit 1]; //ldw
        currencyISOCode = oldQ.CurrencyIsoCode; //ldw

        try {
            List<SBQQ__QuoteLine__c> quoteLines = SBOpportunityCurrencySelector.queryQuoteLines(quoteId);
            for (SBQQ__QuoteLine__c line : quoteLines) {
                productIds.add(line.SBQQ__Product__c);
            }
            if (productIds.size() > 0) {
                List<PricebookEntry> pricebookEntries = SBOpportunityCurrencySelector.queryPricebookEntries(productIds, priceBookId);
                for (PricebookEntry entry : pricebookEntries) {
                    productEntryIdsMap.put(entry.Product2Id, entry.Id);
                    productEntrysMap.put(entry.Product2Id,entry);
                }
            }
            
            resp = cloneQuoteLines(quoteId, newQuoteId, currencyIsoCode, productEntrysMap, currencySwitched);
            
        } catch (Exception ex) {
            system.debug('SBOpportunityCurrencyActionCtrl:cloneQuoteWithLines:Exception stack trace'+ ex.getStackTraceString());
            return setError(resp, ex.getMessage() + '\r\n' + ex.getStackTraceString());
        }
                
        resp.success = true;
        return resp;
    }
    
    public static Response doSalesCredits(id newQuoteId, String lineMap) 
    {
        Response resp = new Response();

        system.debug('*** ldw doSalesCredits:  inputs ' + newQuoteId + ', ' + lineMap);
        
        if (newQuoteId == null) return setError(resp, 'Quote Sales Credits - cloned quote ID is missing, cannot continue');
        if (lineMap == null) return setError(resp, 'Quote Sales Credits - line map is missing, cannot continue');

        Map<string, object> lineIdMap = new map<string, object>();
        if (lineMap != null && linemap != '') lineIdMap = (Map<string, object>)JSON.deserializeUntyped(lineMap);
        system.debug('*** ldw doSalesCredits: lineidmap = ' + lineidmap);
        
        List<string> q = new list<string>();
        for (string s : lineIdMap.keyset())
        {
            system.debug('*** ldw doSalesCredits: s = ' + s);
            q.add(s);
        }
        
        String scFields = getCreatableFieldNames('Product_Sales_Credit__c');
        
        //Build the SQL        
        List<String> fillers = new String[]{scFields, 'quote_line__c in :q'};
            String sql = String.format('SELECT {0} from product_sales_Credit__c where {1}', fillers);
        system.debug('*** ldw doSalesCredits: sql = ' + sql);
        
        List<product_sales_credit__c> toUpd = new List<product_sales_credit__c>();
        for (Product_sales_credit__c oldPSC : database.query(sql))
        {
            system.debug('*** ldw doSalesCredits: psc ' + oldPSC.name);

            id oldLine = oldPSC.quote_line__c;
            
            if (lineIDMap.containskey(oldLine))
            {
                product_sales_credit__c newPSC = oldPSC.clone(false, true);
                newPSC.quote__c = newQuoteId;
                
                system.debug('*** ldw doSalesCredits: setting quote line to ' + (string)lineidMap.get(oldLine) + ' and quote to ' + newQuoteId);
                
                newPSC.quote_line__c = (string)lineidMap.get(oldLine);
                toUpd.add(newPSC);
            }
            else
            {
                system.debug('*** ldw doSalesCredits: cannot find new quote line id mapping to old quote line ' + oldLine);                
            }
        }

        if (toUpd != null && toUpd.size() > 0)
        {
            system.debug('*** ldw doSalesCredits: updating ' + toUpd.size() + ' records');
            
            try {
                insert toUpd;
            } catch (Exception ex)
            {
                return setError(resp, ex.getMessage() + '\r\n' + ex.getStackTraceString());
            }            
        }
        
        resp.success = true;
        return resp;
    }
    
    public static Response doQuoteSync(id newQuoteId) 
    {       
        Response resp = new Response();
        
        system.debug('*** ldw doQuoteSync:  inputs ' + newQuoteId);

        if (newQuoteId == null) return setError(resp, 'Quote Sync - cloned quote ID is missing, cannot continue');

        try {
            
            //Setting primary flag on quote syncs to oppty
            SBQQ__Quote__c q = [select id, sbqq__primary__c from sbqq__quote__c where id = :newQuoteId];
            q.sbqq__primary__c = true;
            update q;
            
        } catch (Exception ex) {
            return setError(resp, ex.getMessage() + '\r\n' + ex.getStackTraceString());
        }
    
        resp.success = true;
        return resp;
    } 
    
    public static Response doOpptyStatus(Id opptyId) 
    {
        Response resp = new Response();

        system.debug('*** ldw doOpptyStatus:  inputs ' + opptyId);

        if (opptyId == null) return setError(resp, 'Oppty Status - source opportunity ID is missing, cannot continue');

        try {
            opportunity o = [select id, stagename, Lost_Reason__c, Win_Lost_Comment__c from opportunity where id = :opptyid];
            o.stagename = 'Closed Lost';
            o.lost_reason__c = 'Other';
            o.Win_Lost_Comment__c = 'Cloned - End User Account Change.  Replacement opportunity can be found in the Cloned Opportunities related list.';
            
            //Don't want any quote updates to fire, just cancel it.
            boolean flg = CPQQuoteTriggerHandler.runBeforeUpdateOnce();
            flg = CPQQuoteTriggerHandler.runBeforeUpdateOnce();
            system.debug('*** ldw doOpptyStatus skip cpq quote trigger = ' + flg);
                
            update o; 
        } catch (Exception ex) {
            return setError(resp, ex.getMessage() + '\r\n' + ex.getStackTraceString());
        }
        
        resp.success = true;
        return resp;
    }        
    // --------------------------------------------------------------------------------------------
    
    public static string getCreatableFieldNames(String objectName){
        
        String fieldNames = '';
        
        // Get a map of field name and field token
        Map<String, Schema.SObjectField> fMap = Schema.getGlobalDescribe().get(objectName.toLowerCase()).getDescribe().Fields.getMap();
        list<string> selectFields = new list<string>();
        
        if (fMap != null){
            for (Schema.SObjectField ft : fMap.values()){ // loop through all field tokens (ft)
                Schema.DescribeFieldResult fd = ft.getDescribe(); // describe each field (fd)
                
                if (objectName == 'opportunity')
                {
                	system.debug('*** ldw field name ' + fd.getName() + ', creatable ' + fd.isCreateable() + ', updatable ' + fd.isUpdateable() + ', accessible ' + fd.isAccessible());    
                }
                
                if (fd.isaccessible()){ // field is creatable
                    selectFields.add(fd.getName());
                }
            }
        }
        
        if (!selectFields.isEmpty()){
            for (string s:selectFields){
                fieldNames += s + ',';
            }
            if (fieldNames.endsWith(',')){fieldNames = fieldNames.substring(0,fieldNames.lastIndexOf(','));}
            
        }
        
        return fieldNames;
    }      

    public static Response cloneQuote_new(String quoteId, string newOpptyId, String priceBookId,String currencyIsoCode, Boolean currencySwitched) 
    {    
        //similar method in sbQuoteCloneService
        
        Response resp = new Response();
        
        system.debug('*** ldw cloneQuote:  inputs ' + quoteId + ', ' + newOpptyId + ', ' + priceBookId + ', ' + currencyIsoCode + ', ' + currencySwitched);
        
        SBQQ__Quote__c clonedQuote;
        Legal_Entity__mdt resellerPartnerlegalEntity = null;
        Legal_Entity__mdt distPartnerlegalEntity = null;
        boolean isDistributorPartner=false;
        Contact distributorResellerContact;
        //List<SBQQ__QuoteLine__c>  quoteLines = SBQuoteCloneService.queryQuoteLines(quoteId);
        //List<SBQQ__QuoteLine__c>  quoteLinesToInsert = new List<SBQQ__QuoteLine__c >();
        //Map<Id,SBQQ__QuoteLine__c> oldLineIdsByNewLinesMap = new Map<Id,SBQQ__QuoteLine__c>();
        //Map<Id,Decimal> renewBaseCurrencyMap = new Map<Id,Decimal>();
        //Map<Id,Decimal> renewBaseDefaultCurrencyFinalMap = new Map<Id,Decimal>();
        //Map<Id,Decimal> renewBaseCurrencyFinalMap = new Map<Id,Decimal>();
        String subscriptionCurrency = '';
        
        SBQQ__Quote__c quote = SBQuoteCloneService.queryQuote(quoteId);
        
        String oppId = newOpptyId;  //LDW
        string oppQuery = QueryUtility.getObjectFieldsQuery('Opportunity');
        if (!oppQuery.contains(',contactid') && !oppQuery.contains(', contactid')) oppQuery += ', contactid ';  //LDW
        oppQuery += ' From Opportunity where Id=:oppId ' ;
        system.debug('*** ldw cloneQuote oppty query ' + oppQuery);
        
        List<Opportunity> opportunities = (List<Opportunity>) Database.Query(oppQuery);
        Opportunity opportunity = opportunities != null && !opportunities.isEmpty() ? opportunities[0] : null;
        
        User salesRep = [select Id,CompanyName,Business_Unit__c from User where Id=:UserInfo.getUserId()];
        String businessUnit = salesRep.CompanyName!= null ? salesRep.CompanyName : 'Quest' ;
        String quoteBusinessUnit = Q2CUtility.getQuoteBusinessUnit(businessUnit);
        
        List<Opportunity_Partners__c> oppPartners = Q2CUtility.getOpportunityPartners(opportunity);
        System.debug('\n SBQuoteCloneService:cloneQuote:oppPartners=='+oppPartners);
        Opportunity_Partners__c otherResellerPartner = Q2CUtility.getResellerPartner(oppPartners);
        System.debug('\n SBQuoteCloneService:cloneQuote:otherResellerPartner=='+otherResellerPartner);
        Opportunity_Partners__c resellerPartner = Q2CUtility.getPrimaryResellerPartner(oppPartners);
        System.debug('\n SBQuoteCloneService:cloneQuote:resellerPartner=='+resellerPartner);
        Opportunity_Partners__c otherPartner = Q2CUtility.getRemainderPartner(oppPartners);
        System.debug('\n SBQuoteCloneService:cloneQuote:otherPartner=='+otherPartner);
        
        resellerPartner = resellerPartner == null ? otherResellerPartner : resellerPartner;
        resellerPartner = resellerPartner == null ? otherPartner : resellerPartner;
        Opportunity_Partners__c distributorPartner = Q2CUtility.getDistributorPartner(oppPartners);
        System.debug('\n SBQuoteCloneService:cloneQuote:distributorPartner=='+distributorPartner);
        boolean directSales = Q2CUtility.isDirectSalesMotion(oppPartners);
        boolean tier2Sales = Q2CUtility.isTier2SalesMotion(oppPartners);
        boolean tier3Sales = Q2CUtility.isTier3SalesMotion(oppPartners);
        System.debug('\n SBQuoteCloneService:cloneQuote:directSales=='+directSales);
        System.debug('\n SBQuoteCloneService:cloneQuote:tier2Sales=='+tier2Sales);
        System.debug('\n SBQuoteCloneService:cloneQuote:tier3Sales=='+tier3Sales);

        clonedQuote = quote.clone(false, true, false, false);
        
        SBQuoteCloneService.setClonedQuoteSource(clonedQuote, directSales);
        //LDW 2/17/22 use common method
        SBQuoteCloneService.setClonedQuoteFields(clonedQuote, quote, currencyIsoCode, priceBookId, opportunity);    //ldw

        //CRMEHMT-1205 when cloning with new account the quote primary contact needs to be the same one selected, not carry over from old quote.
        clonedQuote.SBQQ__PrimaryContact__c = opportunity.end_user_contact__c;

        SBQuoteCloneService.setClonedQuotePartners(clonedQuote, quote, tier2Sales, resellerPartner, resellerPartnerlegalEntity, quoteBusinessUnit, tier3Sales, distributorPartner);
        insert clonedQuote;
        System.debug('SBQuoteCloneService: cloneQuote: quote: '+quote);
        System.debug('SBQuoteCloneService: cloneQuote: clonedQuote: '+clonedQuote);

        opportunity.SBQQ__PrimaryQuote__c = clonedQuote.id; //ldw
        update opportunity; //ldw

        resp.clonedQuoteId = clonedQuote.Id;
         
        quote = [select id, name from sbqq__quote__c where id = :clonedQuote.id limit 1];
        resp.clonedQuoteName = quote.name;
        return resp;
    }
  
    public static Response cloneQuotePartners(string newOpptyId, string newQuoteId, String currencyIsoCode) 
    {    
        Response resp = new Response();
        
        system.debug('*** ldw cloneQuotePartners:  inputs ' + newOpptyId + ', ' + newQuoteId + ', ' + currencyIsoCode);
        
        Opportunity opportunity = [Select id from opportunity where id = :newOpptyId limit 1];
        
        List<Opportunity_Partners__c> oppPartners = Q2CUtility.getOpportunityPartners(opportunity);
        System.debug('*** ldw cloneQuotePartners: oppPartners = ' + oppPartners);
        
        List<Quote_Partner__c> quotePartners = new List<Quote_Partner__c>();
        for (Opportunity_Partners__c opptyPartner : oppPartners) {
            quotePartners.add(SBQuoteCloneService.getQuotePartnerFromOpptyPartner(opptyPartner, newQuoteId, currencyIsoCode));
        }
        
        System.debug('*** ldw cloneQuotePartners: :quotePartners Size ' + quotePartners.size());
        if(quotePartners.size()>0){
            try {
            insert quotePartners;
            } catch (Exception ex)
            {
                return setError(resp, ex.getMessage() + '\r\n' + ex.getStackTraceString());                
            }
        }
        
        return resp;
    }
  
    public static Response cloneQuoteLines(String quoteId, string newQuoteId, String currencyIsoCode, Map<Id, PricebookEntry> productEntrysMap, Boolean currencySwitched) 
    {    
        Response resp = new Response();
        
        system.debug('*** ldw cloneQuote:  inputs ' + quoteId + ', ' + newQuoteId + ', ' + currencyIsoCode + ', ' + currencySwitched);
        
        List<SBQQ__QuoteLine__c>  quoteLines = SBQuoteCloneService.queryQuoteLines(quoteId);
        List<SBQQ__QuoteLine__c>  quoteLinesToInsert = new List<SBQQ__QuoteLine__c >();
        Map<Id,SBQQ__QuoteLine__c> oldLineIdsByNewLinesMap = new Map<Id,SBQQ__QuoteLine__c>();
        //Map<Id,Decimal> renewBaseCurrencyMap = new Map<Id,Decimal>();
        //Map<Id,Decimal> renewBaseDefaultCurrencyFinalMap = new Map<Id,Decimal>();
        //Map<Id,Decimal> renewBaseCurrencyFinalMap = new Map<Id,Decimal>();
        String subscriptionCurrency = '';
        
        SBQQ__Quote__c quote = SBQuoteCloneService.queryQuote(quoteId);
        
        //LDW q2c2 oppty clone to change account - we're not switching currency just cloning from original oppty (copied this from docmation's clone code)
        /*
        for (SBQQ__QuoteLine__c line : quoteLines) 
        {
            if (currencySwitched && quote.SBQQ__Type__c == 'Renewal') {
                if (line.SBQQ__RenewedSubscription__c != null && String.IsNotBlank(line.SBQQ__RenewedSubscription__r.CurrencyIsoCode)) {
                    subscriptionCurrency = line.SBQQ__RenewedSubscription__r.CurrencyIsoCode;
                    if (line.SBQQ__RenewedSubscription__r.Renewal_Base_Price__c != null) {
                        renewBaseCurrencyMap.put(line.Id, line.SBQQ__RenewedSubscription__r.Renewal_Base_Price__c);
                    }
                    subscriptionCurrency = line.SBQQ__RenewedSubscription__r.CurrencyIsoCode;
                } else if (line.SBQQ__RenewedAsset__c != null && String.IsNotBlank(line.SBQQ__RenewedAsset__r.CurrencyIsoCode)) {
                    if (line.SBQQ__RenewedAsset__r.Renewal_Base_Price__c != null) {
                        renewBaseCurrencyMap.put(line.Id, line.SBQQ__RenewedAsset__r.Renewal_Base_Price__c);
                    }
                    subscriptionCurrency = line.SBQQ__RenewedAsset__r.CurrencyIsoCode;
                }
            }
        }
        
        if(Test.isRunningTest()){
            subscriptionCurrency = 'USD';
        }
        
        if(currencySwitched){
            DatedConversionRate[] priorRate = SBOpportunityCurrencySelector.queryDatedExchangeEntry(subscriptionCurrency);
            DatedConversionRate[] newRate = SBOpportunityCurrencySelector.queryDatedExchangeEntry(currencyIsoCode);
            System.debug('SBQuoteCloneService: cloneQuote: subscriptionCurrency: '+subscriptionCurrency);
            System.debug('SBQuoteCloneService: cloneQuote: currencyIsoCode: '+currencyIsoCode);
            System.debug('SBQuoteCloneService: cloneQuote: currencySwitched: '+priorRate);
            System.debug('SBQuoteCloneService: cloneQuote: currencySwitched: '+newRate);

            Decimal defaultCurrencyRate = 0;
            Decimal finalCurrencyRate = 0;
            // First converting previous currency into USD which is default currency for dated Exchanges
            if(priorRate.size()>0){
                defaultCurrencyRate = 1/priorRate[0].ConversionRate ;
                System.debug('SBQuoteCloneService: cloneQuote: defaultCurrencyRate: '+defaultCurrencyRate);
                finalCurrencyRate = defaultCurrencyRate*newRate[0].ConversionRate;
                System.debug('SBQuoteCloneService: cloneQuote: finalCurrencyRate: '+finalCurrencyRate);
            }
            for(Id lineId : renewBaseCurrencyMap.keySet()){
                if(renewBaseCurrencyMap.containsKey(lineId)){
                    System.debug('SBQuoteCloneService: cloneQuote: lineId:renewBaseCurrencyMap.get(lineId)*finalCurrencyRate  '+lineId +' ::: '+renewBaseCurrencyMap.get(lineId)*finalCurrencyRate);
                    renewBaseDefaultCurrencyFinalMap.put(lineId,renewBaseCurrencyMap.get(lineId)*finalCurrencyRate);
                }
            }
        }
        */
                                    
        for (SBQQ__QuoteLine__c line : quoteLines) {
            if(productEntrysMap.containsKey(line.SBQQ__Product__c)){
                SBQQ__QuoteLine__c newLine = line.clone(false, true, false, false);
                Double unitPrice = productEntrysMap.get(line.SBQQ__Product__c).UnitPrice;
                newLine.SBQQ__Quote__c  = newQuoteId;
                newLine.SBQQ__PricebookEntryId__c = productEntrysMap.get(line.SBQQ__Product__c).Id;
                newLine.CurrencyIsoCode = currencyIsoCode;
                
                //ldw 2/17/22 Clear out tax
                newLine.TaxAmount__c = 0;
                    
                //LDW not switching currency
                /*
                if(currencySwitched && quote.SBQQ__Type__c == 'Quote'){
                    newLine.SBQQ__ListPrice__c = unitPrice;
                    newLine.SBQQ__AdditionalDiscountAmount__c = null;
                    newLine.SBQQ__Discount__c = null;
                }else if(currencySwitched && quote.SBQQ__Type__c == 'Renewal'){
                    newLine.SBQQ__AdditionalDiscountAmount__c = null;
                    newLine.SBQQ__Discount__c = null;
                    newLine.SBQQ__ListPrice__c = renewBaseDefaultCurrencyFinalMap.containsKey(line.Id) ? renewBaseDefaultCurrencyFinalMap.get(line.Id) : newLine.SBQQ__ListPrice__c;
                    newLine.Renewal_Base_Price__c = renewBaseDefaultCurrencyFinalMap.containsKey(line.Id) ? renewBaseDefaultCurrencyFinalMap.get(line.Id) : newLine.SBQQ__ListPrice__c;
                }
                */
                oldLineIdsByNewLinesMap.put(line.id,newLine);
                quoteLinesToInsert.add(newLine);
            }
        }
        System.debug('SBQuoteCloneService: cloneQuote: quoteLinesToInsert: '+oldLineIdsByNewLinesMap.values());

        executionFlowUtility.SkipQuoteLineSalesCredits = true;  // ldw want to skip sales credits since they get cloned not recreated
                                    
        if(oldLineIdsByNewLinesMap.keySet().size()>0){
            insert oldLineIdsByNewLinesMap.values();

            for(SBQQ__QuoteLine__c line : oldLineIdsByNewLinesMap.values()){
                if(line.SBQQ__RequiredBy__c != null && oldLineIdsByNewLinesMap.containsKey(line.SBQQ__RequiredBy__c)){
                    line.SBQQ__RequiredBy__c = oldLineIdsByNewLinesMap.get(line.SBQQ__RequiredBy__c).Id;
                }
            }
            update oldLineIdsByNewLinesMap.values();
        }

        executionFlowUtility.SkipQuoteLineSalesCredits = false;


        //Ldw return old to new quote line mapping
        map<id, id> lineMap = new map<id,id>();
        for (id l : oldLineIdsByNewLinesMap.keyset())        
        {
            lineMap.put(l, oldLineIdsByNewLinesMap.get(l).Id);
        }
        
        resp.oldQuoteLinesToNew = json.serializepretty(lineMap);
        return resp;
    }
  
    /*
    public static void setClonedQuoteFields(SBQQ__Quote__c clonedQuote, SBQQ__Quote__c quote,String currencyIsoCode, String priceBookId, Opportunity newOpp){   //ldw oppty id
        clonedQuote.CurrencyIsoCode = currencyIsoCode;
        clonedQuote.SBQQ__PriceBook__c = priceBookId;
        clonedQuote.SBQQ__PricebookId__c = priceBookId;
        clonedQuote.SBQQ__Account__c = newOpp.accountid;    //LDW here down
        clonedQuote.End_User_Account__c = newOpp.accountid;
        clonedQuote.Bill_To_Account__c  = newOpp.Bill_To_Account__c;
        clonedQuote.Ship_To_Account__c  = newOpp.Ship_To_Account__c;
        clonedQuote.End_User_Location__c = newOpp.Account_Location__c;
        clonedQuote.Bill_To_Location__c = newOpp.Bill_To_Location__c;
        clonedQuote.ship_to_location__c = newOpp.ship_to_location__c;
        clonedQuote.end_user_contact__c = newOpp.end_user_contact__c;
        clonedQuote.bill_to_contact__c = newOpp.bill_to_contact__c;
        clonedQuote.Ship_To_Contact__c = newOpp.Ship_To_Contact__c;
        clonedQuote.SBQQ__PrimaryContact__c = newOpp.ContactId; //LDW here up
        clonedQuote.SBQQ__Distributor__c = newOpp.Distributor__c;  
        clonedQuote.SBQQ__Partner__c = null;
        clonedQuote.SBPrimary__c = false;
        clonedQuote.SBQQ__Primary__c = false;       //LDW ok to leave as false for now and then the next step will be to mark it primary & sync to oppty
        clonedQuote.SBQQ__Status__c = 'Draft';
        clonedQuote.Bypass_Approval__c = false; //LDW here down
        clonedQuote.Bypass_Approval_Date__c = null;
        clonedQuote.Bypass_Approval_User__c = null;
        clonedQuote.ApprovalStatus__c = '';
        clonedQuote.SubmittedDate__c = null;
        clonedQuote.SubmittedUser__c = null;
        clonedQuote.SBQQ__Opportunity2__c = newOpp.id;
    }
    */
    
    private static Response setError(Response resp, string msg)
    {
        resp.success = false;
        resp.message = msg;
        return resp;
    }

    public class Response {
        @AuraEnabled public Boolean success;
        @AuraEnabled public String message;
        @AuraEnabled public String clonedOpptyId;
        @AuraEnabled public String clonedQuoteId;
        @AuraEnabled public string oldQuoteLinesToNew;

        @AuraEnabled public String clonedOpptyName;
        @AuraEnabled public String clonedQuoteName;
    }
     
}