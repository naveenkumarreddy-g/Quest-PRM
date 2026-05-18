public class ProductSalesCreditTriggerHelper {
    
    // Test Class: ProductSalesCreditTriggerHelper_Test
    
    // LDW 5/17/19 Quote lines --> Product Sales Credits --> Oppty Forecast Groups --> Oppty Splits --> Oppty Team
    // I can't do oppty splits here because oppties without quotes need splits generated from 
    // forecast groups. I don't want split logic in 2 places so need to pull out all of that code 
    
    public static boolean bStopSingleProcessing = false;
    public static boolean bDoBulkProcessing = false;
    public static boolean bBatchReprocessMode = false;
    
    private static set<id> updatedToPrimary = new set<id>();
    
    static final string SALES_CREDIT_CORE = 'Core';
    static final string SALES_CREDIT_NONCORE = 'Non-Core';
    
    public static void defaultCurrency(List<Product_Sales_Credit__c> triggerNew)
    {
        for (Product_Sales_Credit__c g : triggerNew)
        {
            if (g.Quote_Currency__c != null)
            {
                g.currencyIsoCode = g.Quote_Currency__c;
            }
        }
    }
    
    public static boolean validate(map<id, Product_Sales_Credit__c> theList, boolean isDelete)
    {
        //If we're editing via the AddProductSalesCredits VF page or adding via ApplySalesCredits VF page we don't need validation here.
        if (bStopSingleProcessing || QuoteLineTriggerHandler.QuoteLineCreateSalesCredits) 
        {
            system.debug('*** ldw scValidate - leaving due to single processing flags');
            return true;
        }
        
        if (theList == null)
        {
            system.debug('*** ldw scValidate - leaving due to no records in theList');
            return true;
        }
        
        //Get the quote line IDs and map quote line to one of the sales credit records being updated/added/deleted
        Set<id> quoteLineIds = new Set<Id>();
        Map<id, id> quoteLineToSCId = new Map<Id, Id>();
        for (Product_Sales_Credit__c p : theList.values())
        {
            quoteLineIds.add(p.quote_line__c);
            quoteLineToSCId.put(p.quote_line__c, p.id);
        }
        
        system.debug('*** ldw scValidate ' + quoteLineIds.size() + ', ' + quoteLineToScId.size());
        
        //21808 Validate for submit for processing is different than UI.  In UI, log errors by sales credit ID.  
        //  For submit for processing, need errors by quote line
		Map<Id, string> errorList = validate(quoteLineIds, true);
        
        //Map the errors back to the sales credit line being edited / inserted / deleted
        for (id e : errorList.keyset())
        {
            if (quoteLineToSCId.containsKey(e))
            {
                id scId = quoteLineToSCId.get(e);
                addError(errorList, scId, errorList.get(e));
            }
        }
        
        //Show the errors
        for (id e : errorList.keyset())
        {
            if (theList.containsKey(e))
            {
                theList.get(e).addError(errorList.get(e));
            }
        }
        
        //Return success status
        if (errorList != null && errorList.size() > 0)
            return false;
        else 
            return true;
    }
    
    public static Map<Id, string> validate(set<id> quoteLineIds, boolean bySCID) {
        //Get the existing product sales credits for the quote lines - map<quote line, map<sales credit id, sales credit record>>
        // Can't do this by querying sales credits, need to query quote lines in case the last sales credit was deleted

        Map<Id, string> errorList = new Map<Id, string>();
        for (SBQQ__QuoteLine__c ql : [select id, name, ACV_New__c, ACV_Cross_Sell__c, ACV_Upsell__c, ACV_Renewal__c, ACV_Price_Increase__c, ACV_Sales_Type__c,
                                      (Select id, name, Sales_Credit_User__c, Sales_Credit_Team__c, Sales_Credit_Split__c, ACV_Type__c 
                                       from Product_Sales_Credits__r)
                                      from sbqq__quoteline__c
                                      where id in :quoteLineIds])
        {
            map<string, decimal> corePctMap = new map<string, decimal>();
            decimal nonCorePct = 0.0;
            
            string sMsg = '';
            Set<string> repIDs = new Set<string>();
            
            system.debug('*** ldw checking quote line ' + ql.id);
            
            for (Product_Sales_Credit__c sc : ql.product_sales_credits__r)
            {
                //Logging errors on sales credit or quote line?
                id errorRecId = sc.id;
                if (!bySCID) errorRecId = ql.Id;
                
                string acvType = sc.ACV_Type__c;
                
                system.debug('*** ldw ' + sc.Sales_Credit_Team__c);
                system.debug('*** ldw ' + sc.Sales_Credit_Split__c);
                system.debug('*** ldw ' + acvType);
                
                //sMsg += 'Must have at least one Core rep. ';
                //sMsg += 'Core reps must total 100%. ';
                //sMsg += 'Non-Core reps cannot be more than 400%. ';
                if (sc.sales_credit_team__c == SALES_CREDIT_CORE) 
                {
                    decimal pct = 0.0;
                    if (corePctMap.containsKey(acvType)) pct = corePctMap.get(acvType);
                    pct += sc.sales_credit_split__c;
                    corePctMap.put(acvType, pct);
                }
                else
                {
                    nonCorePct += sc.sales_credit_split__c;
                }

                system.debug('*** ldw core ' + corePctMap);
                system.debug('*** ldw noncore ' + nonCorePct);
                
                //sMsg += 'Individual reps cannot have more than 100%. ';
                if (sc.sales_credit_split__c == null || sc.sales_credit_split__c == 0.0 || sc.sales_credit_split__c > 100.0)
                    addError(errorList, errorRecId, 'Reps must have a split value from 0-100%.');
                
                //sMsg += 'Reps cannot be added twice. ';
                string key = sc.Sales_Credit_User__c + '|' + acvType;
                if (repIds.contains(key))
                    addError(errorList, errorRecId, 'Reps cannot be added twice per ACV Type.');
                else
                    repIds.add(key);
            }

            if(!OwnerChangeUtility.isRunning) 
            {
                // Must have at least 1 Core <-- this has to be one for each of the dollar values != on the quote line
                if (isNotZero(ql.ACV_New__c) && !corePctMap.containsKey('New')) 
                    addError(errorList, ql.Id, 'Must have at least one Core rep for ACV Type \'New\'.  ');
                if (isNotZero(ql.ACV_Upsell__c) && !corePctMap.containsKey('Upsell')) 
                    addError(errorList, ql.Id, 'Must have at least one Core rep for ACV Type \'Upsell\'.  ');
                if (isNotZero(ql.ACV_Cross_Sell__c) && !corePctMap.containsKey('Cross Sell')) 
                    addError(errorList, ql.Id, 'Must have at least one Core rep for ACV Type \'Cross Sell\'.  ');
                if (isNotZero(ql.ACV_Price_Increase__c) && !corePctMap.containsKey('Price Increase')) 
                    addError(errorList, ql.Id, 'Must have at least one Core rep for ACV Type \'Price Increase\'.  ');
                if (isNotZero(ql.ACV_Renewal__c) && !corePctMap.containsKey('Renewal')) 
                    addError(errorList, ql.Id, 'Must have at least one Core rep for ACV Type \'Renewal\'.  ');
                        
                for (string acv : corePctMap.keyset())
                {
                    decimal corePct = corePctMap.get(acv);
                    if (corePct > 0.0 && corePct != 100.0)
                        addError(errorList, ql.Id, 'Core reps must total 100% for ACV Type \'' + acv + '\'. ');
                }
                
                if (nonCorePct > 400.0)
                    addError(errorList, ql.Id, 'Non-Core Reps cannot be more than 400%.');
            }
        }
        
        system.debug('*** ldw scValidate error size ' + errorList.size());
        return errorList;
    }
    
    public static void addError(map<id, string> errorList, id scId, string sMsg)
    {
        system.debug('*** ldw scValidate found error ' + sMsg + ' for record id ' + scId);
        
        if (errorList.containskey(scId)) 
            errorList.put(scId, errorList.get(scId) + ' ' + sMsg);
        else
            errorList.put(scId, sMsg);
    }
    
    public static void processSalesCredits(List<Id> quoteIdList)
    {
        //LDW ITQTC-4895 9/10/19 need to know when sales credits come from quote lines. If we're coming from quote line entry 
        // we can ONLY do sales credit manager IDs. no forecast groups. I started pulling sales credit managers into a separate method
        // but it's duplicating 95% of this code. It's the same queries and same processing logic through the sales credits so
        // a separate method doesn't make sense. the only thing below that doesn't apply in this scenario is forecast groups so 
        // i'll use this same method just skip forecast groups when the quote line sale credit flag is true (same flag I was using
        // in the trigger to skip this entirely).
        
        
        //Check the trigger flag, normally turned off at trigger level but this can be called 
        // from process builder or other functions like sales credit VF pages
        boolean doTriggerLogic = CustomSettings.TriggerSwitch('Product Sales Credit').Trigger_Function__c;
        if (!doTriggerLogic) 
        {
            system.debug('*** ldw leaving processSalesCredits - trigger switch is off');
            return;
        }
        
        
        //Need different handling for single line add/edit/delete vs. bulk using VF page
        //If we're stopping single processing but we're not yet doing bulk, exit. 
        //Flags set in AddProductSalesCredits VF page.
        if (bStopSingleProcessing && !bDoBulkProcessing) 
        {
            system.debug('*** ldw doSplit - leaving due to single processing and bulk processing flags');
            return;
        }
        
        
        //Make sure we have something to process
        if (quoteIdList == null || quoteIdList.size() == 0) return;
        
        
        //Query quotes for oppty ID and sales credit info
        map<id, id> opptyToQuoteMap = new map<id, id>();
        map<Id, Id> quoteToOpptyMap = new Map<Id, Id>();
        Map<Id, List<Product_Sales_Credit__c>> quoteList = new map<Id, List<product_sales_credit__c>>();
        Map<id, SalesCreditManagers> mgrMap = new Map<Id, SalesCreditManagers>();
        map<id, boolean> quotePrimaryMap = new Map<Id, Boolean>();
        
        //Deleting all quote lines isn't clearing the forecast groups & splits, messing up forecasting.  Oppty amount is $0 but forecast still has old amount.
        for (sbqq__quote__c q : [select id, sbqq__opportunity2__c, sbqq__primary__c from sbqq__quote__c where id in :quoteIdList]) {
            system.debug('*** ldw working on quote ' + q.id + ' for oppty ' + q.sbqq__opportunity2__c);
            
            //Store oppty IDs separately
            opptyToQuoteMap.put(q.SBQQ__Opportunity2__c, q.id);
            
            //Map quote ID to oppty id
            quoteToOpptyMap.put(q.id, q.SBQQ__Opportunity2__c);
            
            //Store which quotes are primary, forecast groups only apply to primary but sales mgr fields for approvals are for all
            quotePrimaryMap.put(q.id, q.SBQQ__PRimary__c);
            if (updatedToPrimary.contains(q.id)) // <-- if we're here because quote is changing to primary via trigger, it's not stored in DB yet
                quotePrimaryMap.put(q.id, true);
        }
        
         // Q2C2-2640 don't want these fake renewal lines to generate FG, only applies to renewal quotes. use the interfacing to oracle flag.
         // LDW 18639 acv type not arr type, 19984 new acv1 from the quote line, not old acv
        for (product_sales_credit__c sc : [select quote__r.id, quote__r.SalesRep_Mgr_DP__c, quote__r.SalesRep_Mgr_IM__c, 
                                           quote__r.SalesRep_Mgr_OI__c, quote__r.SalesRep_Mgr_PM__c, quote__r.SalesRep_Mgr_UEM__c, quote__r.sbqq__primary__c, 
                                           id, Sales_Credit_Split__c, quote__r.currencyIsoCode, sales_Credit_Split_Amount__c, sales_credit_team__c, sales_credit_user__c, 
                                           sales_credit_user__r.full_name__c, sales_credit_user__r.managerid, sales_credit_user__r.manager.full_name__c,
                                           quote_line__r.sbqq__product__r.product_family__c, quote_line__r.sbqq__product__r.product_solution_area__c,
                                           quote_line__r.forecast_group_product_category__c, quote_line__r.sbqq__product__r.Product_Business_Unit__c,
                                           quote_line__r.isDP__c, quote_line__r.isOI__c, quote_line__r.isIM__c, quote_line__r.isPM__c, quote_line__r.isUEM__c,
                                           quote_line__r.TCV__c, quote_line__r.MRR__c, quote_line__r.ACV1__c, acv_type__c, 
                                           quote_line__r.acv_new__c, quote_line__r.acv_cross_sell__c, quote_line__r.acv_upsell__c, quote_line__r.acv_renewal__c, quote_line__r.acv_price_increase__c,
                                           quote_line__r.Renewal_Booking__c, quote_line__r.Sales_Booking__c, percent_of_total__c
                                           from Product_Sales_Credit__c
                                           where quote_line__r.SBQQ__Product__r.SBQQ__ExcludeFromOpportunity__c = false
                                           and ((Quote__r.Quote_Type__c = 'Existing Business' and quote_line__r.Interfacing_To_Oracle__c = true) or Quote__r.Quote_Type__c != 'Existing Business')
                                           and quote__c in :quoteIdList 
                                           //and sbqq__quote__r.SBQQ__PRimary__c = true <--- Need any quote for the sales manager fields, fix this
                                           and quote__r.SBQQ__Opportunity2__c != null]) 
        {
            system.debug('*** ldw working on sales credits ' + sc.sales_credit_user__r.full_name__c + '/' + sc.sales_credit_team__c + ' for quote ' + sc.quote__r.id);
            
            //Add quote & sales credits to map
            if (!quoteList.containskey(sc.quote__r.id))
            {
                quoteList.put(sc.quote__r.id, new list<product_sales_credit__c>());
            }
            quoteList.get(sc.quote__r.id).add(sc);
            
            //Store sales credit rep managers for approvals
            addCurrentSalesCreditMgrs(mgrMap, sc.quote__r.id, sc.quote__r.SalesRep_Mgr_DP__c, sc.quote__r.SalesRep_Mgr_IM__c, sc.quote__r.SalesRep_Mgr_OI__c, sc.quote__r.SalesRep_Mgr_PM__c, sc.quote__r.SalesRep_Mgr_UEM__c);
        }
        
        system.debug('*** ldw processSalesCredits quoteIdList ' + quoteIdList.size());
        
        //Figure Oppty Forecast groups & sales rep managers by BU 
        Map<id, Map<id, map<string, OpptyForecastProd>>> ofpMap = new Map<Id, Map<id, map<string, OpptyForecastProd>>>();
        
        for (Id quote : quoteIdList)
        {
            id opptyId = quoteToOpptyMap.get(quote);
            
            boolean isPrimary = false;
            if (quotePrimarymap.containskey(quote)) isPrimary = quotePrimaryMap.get(quote);
            
            //If we have sales credits, create forecast groups
            if (quoteList != null && quoteList.size() > 0 && quoteList.get(quote) != null && quoteList.get(quote).size() > 0)
            {
                //Sum up amounts per rep, totaling across all products for the quote
                for (Product_Sales_Credit__c psc : quoteList.get(quote))
                {
                    //Determine forecast groups for the oppty based on rep, core/non-core, bu, product family, solution area, quote line type, amount
                    //Primary quotes only. We can't update oppty forecast groups with a non-primary quote
                    if (isPrimary)
                    {
                        system.debug('*** ldw processSalesCredits product is ' + psc.quote_line__r.Forecast_Group_Product_Category__c);
                        system.debug('*** ldw processSalesCredits acv type is ' + psc.acv_type__c);
                        
                        // LDW 18639 acv type not arr type, 19984 new acv1 from the quote line, not old acv 
                        // LDW 21656 dollars (acv, mrr, tcv, bookings) doubling if quote line has more than one ACV dollar populated 
                        // 		therefore more than one sales credit.  Need to know the percent of that sales credit amount vs total 
                        // 		amount of quote line (which for now is acv)
                        determineForecastGroup(ofpMap, opptyId, psc.Sales_Credit_User__c, psc.quote_line__r.sbqq__product__r.Product_Family__c, 
                                               psc.sales_credit_split_amount__c, psc.Sales_Credit_Split__c, psc.quote_line__r.sbqq__product__r.Product_Business_Unit__c, 
                                               psc.quote_line__r.sbqq__product__r.Product_Solution_Area__c, 
                                               psc.Sales_Credit_Team__c, psc.quote_line__r.Forecast_Group_Product_Category__c, psc.quote__r.currencyIsoCode, '',
                                               psc.Quote_Line__r.ACV1__c, psc.quote_line__r.TCV__c, psc.quote_line__r.MRR__c, psc.ACV_Type__c,
                                               psc.quote_line__r.Renewal_Booking__c, psc.quote_line__r.Sales_Booking__c, psc.percent_of_total__c);
                    }
                    
                    //Determine rep managers by BU for approvals. Do this whether it's a primary quote or not. Only for Core rep
                    if (psc.Sales_Credit_Team__c == SALES_CREDIT_CORE)
                    {
                        addNewSalesCreditMgr(mgrMap, quote, psc.sales_credit_user__r.managerid, psc.sales_credit_user__r.manager.full_name__c, psc.quote_line__r.isDP__c, psc.quote_line__r.isIM__c, psc.quote_line__r.isOI__c, psc.quote_line__r.isPM__c, psc.quote_line__r.isUEM__c);
                    }
                }
            }
            else
            {
                system.debug('*** ldw process sales credits - quote ' + quote + ' has no sales credits!');
                //Placeholder
                if (isPrimary)
                { 
                    //Primary quotes only. We can't update oppty forecast groups with a non-primary quote
                    ofpMap.put(quote, new Map<id, map<string, OpptyForecastProd>>());
                }
                
                mgrMap.put(quote, new SalesCreditManagers());
            }
            
        }
        
        //Insert the forecast product interest
        if(QuoteLineTriggerHandler.QuoteLineCreateSalesCredits)
        {
            system.debug('*** ldw processSaleCredits quote line sales credits flag is true, not inserting forecast groups.');
            boolean bCheckForTest = false;
            bcheckfortest = true; //Just making sure through test coverage it actually comes through here.
        }
        else
        {
            if (ofpMap != null && ofpMap.size() > 0)
                insertForecastGroups(ofpMap, opptyToQuoteMap);
        }
        
        //Update quote for new sales credit rep managers - not for batch mode
        if (mgrMap != null && mgrMap.size() > 0 && !bBatchReprocessMode)
            updateSalesCreditMgrs(mgrMap);
    }
    
    public static void addCurrentSalesCreditMgrs(map<id, SalesCreditManagers> mgrMap, id quoteId, id dpMgr, id imMgr, id oiMgr, id pmMgr, id uemMgr)
    {
        SalesCreditManagers mgr = new SalesCreditManagers();
        if (mgrMap.containsKey(quoteId))
        {
            mgr = mgrMap.get(quoteId);
        }
        
        mgr.dpManagerOld = dpMgr;
        mgr.imManagerOld = imMgr;
        mgr.oiManagerOld = oiMgr;
        mgr.pmManagerOld = pmMgr;
        mgr.uemManagerOld = uemMgr;
        mgr.quoteid = quoteid;
        
        system.debug('*** ldw addCurrentSalesCreditMgrs ' + mgr);
        
        mgrMap.put(quoteId, mgr);
    }
    
    public static void addNewSalesCreditMgr(Map<Id, SalesCreditManagers> mgrMap, id quoteId, id mgrId, string mgrName, decimal isDP, decimal isIM, decimal isOI, decimal isPM, decimal isUEM)
    {
        SalesCreditManagers mgr = new SalesCreditManagers();
        if (mgrMap.containsKey(quoteId))
        {
            mgr = mgrMap.get(quoteId);
        }
        
        system.debug('*** ldw addNewSalesCreditMgr ' + mgrName + ', ' + isDP + ', ' + isIM + ', ' + isOI + ', ' + isPM + ', ' + isUEM);
        //These fields were built as numeric not boolean, for approvals.
        if (isDP > 0.0)
            mgr.dpManager = mgrId;
        else if (isIM > 0.0)
            mgr.imManager = mgrId;
        else if (isOI > 0.0)
            mgr.oiManager = mgrId;
        else if (isPM > 0.0)
            mgr.pmManager = mgrId;
        else if (isUEM > 0.0)
            mgr.uemManager = mgrId;
        
        mgr.quoteid = quoteID;
        
        mgrMap.put(quoteId, mgr);
    }
    
    public static void updateSalesCreditMgrs(Map<Id, SalesCreditManagers> mgrMap)
    {
        List<sbqq__quote__c> toUpd = new list<sbqq__quote__c>();
        
        for (SalesCreditManagers mgr : mgrMap.values())
        {
            boolean bChanged = false;
            if (fieldchange(mgr.dpManager, mgr.dpManagerOld)) bChanged = true;
            if (fieldchange(mgr.imManager, mgr.imManagerOld)) bChanged = true;
            if (fieldchange(mgr.oiManager, mgr.oiManagerOld)) bChanged = true;
            if (fieldchange(mgr.pmManager, mgr.pmManagerOld)) bChanged = true;
            if (fieldchange(mgr.uemManager, mgr.uemManagerOld)) bChanged = true;
            
            if (bChanged)
            {
                system.debug('*** ldw updateSalesCreditMgrs ' + mgr);
                
                toUpd.add(new SBQQ__Quote__c(id = mgr.quoteId, 
                                             SalesRep_Mgr_DP__c = mgr.dpManager, 
                                             SalesRep_Mgr_IM__c = mgr.imManager, 
                                             SalesRep_Mgr_OI__c = mgr.oiManager, 
                                             SalesRep_Mgr_PM__c = mgr.pmManager, 
                                             SalesRep_Mgr_UEM__c = mgr.uemManager));
            }
        }
        
        if (toUpd != null && toUpd.size() > 0)
        {
            if (quoteLineQueueHelper.platformEventProcessing)
            {
                Database.SaveResult[] results = Database.update(toUpd, false);
                
                for (Integer i = 0; i < results.size(); i++) {
                    Database.SaveResult dr = results[i];
                    SBQQ__Quote__c original = toUpd[i];
                    
                    if (!dr.isSuccess() || QuoteLineQueueHelper.throwTestPlatformEventDMLError) {
                        // Collect all error messages for this row
                        string sMsg = 'updateSalesCreditMgrs: Record ' + original.Id + ' failed ';
                        for (Database.Error err : dr.getErrors()) {
                            sMsg += '[' + err.getStatusCode() + '] ' + err.getMessage() + '; ';
                        }
                        
                        system.debug('updateSalesCreditMgrs Error:  ' + sMsg);
                        
                        QuoteLineQueueHelper.storePlatformError(original.Id, sMsg);
                    }
                } 
            } else {
                update toUpd;
            }
        }
    }
    
    public static void determineForecastGroup(Map<id, Map<id, map<string, OpptyForecastProd>>> ofpMap, 
                                              id opptyId, id salesRep, string prodFam, decimal amount, decimal split,
                                              string bu, string sa, string creditTeam, string lineType, string currencyCode, string comment,
                                              decimal acv, decimal tcv, decimal mrr, string acvType, decimal renBook, decimal salesBook, decimal pctOfTotal)
    {
        system.debug('*** ldw determineForecastGroup: ' + bu + ' ' + sa + ' ' + prodFam + ' ' + lineType);
        system.debug('*** ldw determineForecastGroup - acvType = ' + acvType);
        system.debug('*** ldw determineForecastGroup - split = ' + split + ', pct of total ' + pctOfTotal);
        
        // LDW 21656 dollars (acv, mrr, tcv, bookings) doubling if quote line has more than one ACV dollar populated 
        // 		therefore more than one sales credit.  Need to know the percent of that sales credit amount vs total 
        // 		amount of quote line (which for now is acv). So calcSplit needs to use pctOfTotal not splitPct.
                                
        // Add oppty forecast group records
        OpptyForecastProd fp = new OpptyForecastProd(salesRep, opptyId, amount, bu, sa, prodFam, creditTeam, lineType, currencyCode, acv, tcv, mrr, acvType, salesBook, renBook, pctOfTotal);
        fp.comment = comment;
        fp.calcSplit(pctOfTotal);	
        
        //Need to group by oppyt, rep, product family, line type & acv type
        // LDW 18639 acv type not arr type
        string sKey = prodFam + '|' + lineType + '|' + acvType + '|' + creditTeam;
        
        system.debug('*** ldw determineForecastGroup - sKey = ' + sKey);
        
        if (ofpMap.containsKey(opptyId))
        {
            if (ofpMap.get(opptyId).containsKey(salesRep))
            {
                //Already have entries for this rep & oppty, check family / line type / acv type
                if (ofpMap.get(opptyId).get(salesRep).containskey(sKey)) 
                {
                    //Need to add these amounts to existing amounts for product family / line type / acv type
                    OpptyForecastProd temp = ofpMap.get(opptyId).get(salesRep).get(sKey);
                    fp.amount += temp.amount;
                    if (!string.isblank(temp.comment)) fp.comment += temp.comment +', ';
                    if (fp.comment != null && fp.comment.length() > 5000) fp.comment = fp.comment.left(5000);
                    
                    
                    fp.annualContractValue += temp.annualContractValue;
                    fp.totalContractValue += temp.totalContractValue;
                    fp.monthlyRecurringRevenue += temp.monthlyRecurringRevenue;
                    fp.salesBooking += temp.salesBooking;
                    fp.renewalBooking += temp.renewalBooking;
                    
                    ofpMap.get(opptyId).get(salesRep).put(sKey, fp);
                }
                else
                {
                    //New product family for this rep
                    ofpMap.get(opptyId).get(salesRep).put(sKey, fp);
                }
            }
            else
            {
                //New entry for this rep / opp
                ofpMap.get(opptyId).put(salesRep, new Map<string, opptyForecastProd>{ sKey => fp });
            }
        }
        else
        {
            //new entry for this opp
            Map<string, OpptyForecastProd> temp = new Map<string, OpptyForecastProd>{ sKey => fp };
                ofpMap.put(opptyId, new Map<id, map<string, opptyForecastProd>>{ salesRep => temp } );
        }
    }
    
    public static void insertForecastGroups(Map<id, Map<id, map<string, OpptyForecastProd>>> ofpMap, map<id, id> opptyToQuoteMap)
    {
        //Delete existing oppty forecast products - #22230 not from the oppty to quote map since that includes non primary quotes, take
        //  from the list of forecast groups getting inserted.
        List<Opportunity_Forecast_Group__c> fpListOld = new List<Opportunity_Forecast_Group__c>();
        for (Opportunity_Forecast_Group__c fp : [select id, opportunity__r.SBQQ__PrimaryQuote__c 
                                                 from Opportunity_Forecast_Group__c 
                                                 where opportunity__c in :ofpMap.keyset()])
        {
            fpListold.add(fp);
        }
        
        //Insert the new forecast product interest
        List<Opportunity_Forecast_Group__c> fpListNew = new List<Opportunity_Forecast_Group__c>();
        if (ofpMap.size() > 0)
        {
            for (id opp : ofpMap.keyset())
            {
                map<id, map<string, OpptyForecastProd>> o = ofpMap.get(opp);
                for (id rep : o.keyset())
                {
                    Map<string, OpptyForecastProd> r = o.get(rep);
                    for (string fam : r.keyset())
                    {
                        OpptyForecastProd ofp = r.get(fam);
                        
                        system.debug('*** ldw insertForecastGroups - acvType = ' + ofp.acvType);
                        
                        Opportunity_Forecast_Group__c newOfp = new Opportunity_Forecast_Group__c();
                        newOFP.Opportunity__c = opp;
                        newOFP.Sales_Rep__c = rep;
                        newOFP.Amount__c = ofp.amount;
                        newOFP.Business_Unit__c = ofp.prodBU;
                        newOFP.Solution_Area__c = ofp.solArea;
                        newOFP.Product_Family__c = ofp.prodFam;
                        newOFP.sales_credit_team__c = ofp.creditTeam;
                        newOFP.Product_Category__c = ofp.prodCat;
                        newOFP.CurrencyIsoCode = ofp.currencyIsoCode;
                        newOFP.comments__c = ofp.comment;
                        newOFP.ACV__c = ofp.annualContractValue;
                        newOFP.TCV__c = ofp.totalContractValue;
                        newOFP.MRR__c = ofp.monthlyRecurringRevenue;
                        newOFP.ACV_Type__c = ofp.acvType;
                        newOFP.Sales_Booking__c = ofp.salesBooking;
                        newOFP.Renewal_Booking__c = ofp.renewalBooking;
                        
                        fpListNew.add(newOFP);
                    }
                }
            }
            
            //Set a flag indicating apex is editing forecast groups so we can prevent user from editing when the oppty has been quoted.
            executionFlowUtility.forecastGroup_systemEdit = true;
            
            //Don't want to call the opptyForecastProduct logic twice for deletes & adds, logic is just updating oppty 
            //header amounts. Only do that once.
            if (fpListOld.size() > 0 && fpListNew.size() > 0)
                executionFlowUtility.doNotFireTrigger = true;
            else
                executionflowutility.doNotFireTrigger = false;
            
            if (fpListold.size() > 0)
            {
                if (quoteLineQueueHelper.platformEventProcessing)
                {
                    Database.DeleteResult[] results = Database.delete(fpListOld, false);
                    
                    for (Integer i = 0; i < results.size(); i++) {
                        Database.DeleteResult dr = results[i];
                        Opportunity_Forecast_Group__c original = fpListOld[i];
                        
                        if (!dr.isSuccess() || QuoteLineQueueHelper.throwTestPlatformEventDMLError) {
                            // Collect all error messages for this row
                            string sMsg = 'deleteForecastGroups: Record ' + original.Id + ' failed ';
                            for (Database.Error err : dr.getErrors()) {
                                sMsg += '[' + err.getStatusCode() + '] ' + err.getMessage() + '; ';
                            }
                            
                            system.debug('deleteForecastGroups Error: ' + sMsg);
                            
                            QuoteLineQueueHelper.storePlatformError(opptyToQuoteMap.get(original.Opportunity__c), sMsg);
                        }
                    }
                } else {
                    delete fplistOld;
                }
            }

            executionflowutility.doNotFireTrigger = false;
            
            if (fpListnew.size() > 0) {

                if (quoteLineQueueHelper.platformEventProcessing)
                {
                    Database.SaveResult[] results = Database.insert(fpListnew, false);
                    
                    for (Integer i = 0; i < results.size(); i++) {
                        Database.SaveResult dr = results[i];
                        Opportunity_Forecast_Group__c original = fpListnew[i];
                        
                        if (!dr.isSuccess() || QuoteLineQueueHelper.throwTestPlatformEventDMLError) {
                            // Collect all error messages for this row
                            string sMsg = 'insertForecastGroups: Record ' + original.Id + ' failed ';
                            for (Database.Error err : dr.getErrors()) {
                                sMsg += '[' + err.getStatusCode() + '] ' + err.getMessage() + '; ';
                            }
                            
                            system.debug('insertForecastGroups Error: ' + sMsg);
                            
                            QuoteLineQueueHelper.storePlatformError(opptyToQuoteMap.get(original.Opportunity__c), sMsg);
                        }
                    } 
                } else {
                    insert fplistnew;
                }
            }
            
            //Clear flag
            executionFlowUtility.forecastGroup_systemEdit = false;
        }
    }
    
    public static void determineOpptyRefreshPath(Set<id> opptyIdSet, set<id> quoteIdSet, List<id> renewalOpptyIdList)
    {
        if(opptyIdSet != null && opptyIdSet.size() > 0)
        {
            system.debug('*** ldw determineOpptyRefreshPath found ' + opptyIdSet.size() + ' oppties ');
            
            //LDW Q2C2-507 - assign forecast groups for renewal oppties based on SRCs
            //LDW 9/4/20 Q2C2 warranty - unless the oppty assignment is locked (manual transfers)
            for (Opportunity o : [select id, sbqq__PrimaryQuote__c, SBQQ__Renewal__c, lock_assignment__c from opportunity where id in :opptyIdSet])
            {
                if (o.sbqq__PrimaryQuote__c != null && (!o.sbqq__renewal__c || o.lock_assignment__c))
                {
                    system.debug('*** ldw determineOpptyRefreshPath adding quote ID ' + o.sbqq__PrimaryQuote__c);
                    quoteIdSet.add(o.sbqq__PrimaryQuote__c);
                }
                else if (o.sbqq__renewal__c && !o.lock_assignment__c)
                {
                    system.debug('*** ldw determineOpptyRefreshPath adding renewal oppty ID ' + o.id);
                    renewalOpptyIdList.add(o.id);
                }
            }
        }
    }
    
    @invocableMethod(label='Refresh Oppty Forecast Groups')
    public static void refreshOpptyForecastGroups(List<id> oppIdList)
    {
        Set<id> opptyIdSet = new set<id>();
        opptyIdSet.addall(oppIdList);
        
        set<Id> quoteIdSet = new set<Id>();
        List<id> renewalOpptyIdList = new List<id>();
        determineOpptyRefreshPath(opptyIdSet, quoteIdSet, renewalOpptyIdList);
        
        if (quoteIdSet != null && quoteIdSet.size() > 0)
        {
            system.debug('*** ldw refreshOpptyForecastGroups found ' + quoteIdSet.size() + ' quotes ');
            
            List<id> quoteIdList = new list<Id>();
            quoteIdList.addall(quoteIdSet);
            processSalesCredits(quoteIdList);	//OK to call inline since called from button
        }
        if (renewalOpptyIdList != null && renewalOpptyIdList.size() > 0)
        {
            system.debug('*** ldw refreshOpptyForecastGroups found ' + renewalOpptyIdList.size() + ' renewal oppties ');
            doRenewalOpptyForecastGroups(renewalOpptyIdList);
        } 
        
    }
    
    @future  //Errors here can't prevent the creation of the renewal oppty
    public static void createRenewalOpptyForecastGroups(List<Id> oppIdList)
    {
        doRenewalOpptyForecastGroups(oppIdList);
    }
    
    public static void doRenewalOpptyForecastGroups(List<id> oppIdList)
    {
        system.debug('*** ldw doRenewalOpptyForecastGroups');
        
        if (oppIdList == null || oppIdList.size() == 0)
            return;
        
        map<id, id> opptyToQuoteMap = new map<id, id>();
        
        set<id> termSubSaaS = new set<id>();
        set<id> nottermSubSaaS = new set<id>();
        
        List<opportunityLineItem> allLines = new list<opportunityLineItem>();
        List<OpportunityLineItem> oppProdList = new LIst<OpportunityLineITem>();
        List<OpportunityLineItem> fieldRepList = new List<opportunityLineItem>();
        
         //Different assignment based on product matrix 
        //LDW 9/4/20 q2c2 warranty - skip assignment if the oppty assignment is locked (manual transfers)
        //LDW 18639 acv type not arr type, 19984 new acv1 from the quote line, not old acv
        for (OpportunityLineItem oli : [select id, opportunityid, opportunity.accountid, opportunity.currencyisocode, totalprice, forecast_group_product_category__c, 
                                        pricebookentry.product2.product_business_unit__c, pricebookentry.product2.product_solution_area__c, 
                                        pricebookentry.product2.product_family__c , pricebookentry.product2.productcode, 
                                        pricebookentry.product2.product_hierarchy__r.assignment_sales_team__r.name,
                                        pricebookentry.product2.Product_Type2__c, pricebookentry.product2.product_group__c,
                                        opportunity.sbqq__renewedcontract__r.sbqq__renewalOwner__c,
                                        ACV1__c, TCV__c, MRR__c,
                                        SBQQ__QuoteLine__c, SBQQ__QuoteLine__r.sbqq__product__r.Product_Solution_Area__c, //LDW OCI-33
                                        opportunity.account.country__r.Global_Geographic_Region__c,
                                        opportunity.account.US_Federal__c,
                                        acv_new__c, acv_cross_sell__c, acv_upsell__c, acv_renewal__c, acv_price_increase__c, Renewal_Booking__c, Sales_Booking__c,
                                        SBQQ__QuoteLine__r.SBQQ__Quote__c
                                        from OpportunityLineItem 
                                        where opportunityId in : oppIdList
                                        and opportunity.lock_assignment__c = false])
        {
            opptyToQuoteMap.put(oli.opportunityid, oli.SBQQ__QuoteLine__r.sbqq__quote__c);
            
            string productCode = oli.pricebookentry.product2.productcode != null ? oli.pricebookentry.product2.productcode : '';
            string productType = oli.pricebookentry.product2.product_type2__c != null ? oli.pricebookentry.product2.product_Type2__c : '';
            string productGroup = oli.pricebookentry.product2.product_group__c != null ? oli.pricebookentry.product2.product_group__c : '';
            
            //LDW 2/21/2021 KES-582 - one SAAS product line doesn't behave as term, so make an exception. This same code exists in Quote Line Trigger Handler
            //  for quote line assignment. Fix in both places.
            if (RenewalAssignmentHandler.isTermSubSaaSProduct(productGroup, productType)) {
                system.debug('*** ldw adding product ' + productCode + ' for oppty ' + oli.opportunityid + ' with type ' + productType + ' to the termSubSaaS set');
                termSubSaaS.add(oli.OpportunityId);
            }
            else
            {
                system.debug('*** ldw adding product ' + productCode + ' for oppty ' + oli.opportunityid + ' with type ' + productType + ' to the notTermSubSaaS set');
                notTermSubSaaS.add(oli.OpportunityId);
            }
            allLines.add(oli);
        }
        
        if (allLines == null || allLines.size() == 0)
        {
            system.debug('*** all lines is empty, exiting');
            return;
        }
        
        for (OpportunityLineItem oli : allLines)
        {
            if (RenewalAssignmentHandler.isContractRepAssignment(oli.OpportunityId, termSubSaaS, nottermSubSaaS,
                                                                 oli.pricebookentry.product2.product_business_unit__c, oli.opportunity.account.country__r.Global_Geographic_Region__c, 
                                                                 oli.pricebookentry.product2.product_group__c, oli.pricebookentry.product2.product_type2__c, oli.opportunity.account.US_Federal__c)) 
            {
                //Oppties with only term / sub / saas go to the field rep (the contract rep)
                fieldRepList.add(oli);
            } 
            else
            {
                //Any other combo of products goes to the renewal rep (the assignment engine)
                oppProdList.add(oli);
            }
        }
        
        allLines.clear();
        
        system.debug('*** ldw doRenewalOpptyForecastGroups: have oppty product records');
        
        map<id, TMRouting_Helper.assignee> toAssign = new map<id, TMRouting_Helper.assignee>();
        if (oppProdList != null && oppProdList.size() > 0)
        {
            toAssign = RenewalAssignmentHandler.doRenewalOpptyAssignment(oppProdList);
        }
        
        system.debug('*** ldw doRenewalOpptyForecastGroups: after assignment: ' + toAssign);
        
        //Map the owner from the SRC and oppty territory
        map<id, id> opptyOwner = new map<id, id>();
        map<id, id> opptyTerritory = new map<id, id>();
        Map<id, Map<id, map<string, OpptyForecastProd>>> ofpMap = new Map<Id, Map<id, map<string, OpptyForecastProd>>>();
        
        if (toAssign != null && toAssign.size() > 0)
        {
            for (opportunityLineItem oli : oppProdList)
            {
                TMRouting_Helper.assignee obj = toAssign.get(oli.id);
                system.debug('*** ldw working on assignee ' + obj);
                
                string comment = oli.pricebookentry.product2.productcode + '=' + obj.assignmentMsg;
                id repId = obj.assignedOwnerId;
                
                system.debug('*** ldw determineForecastGroup 1 - Renewal rep is ' + obj.assignedOwnerId + ' and assigned territory is ' + obj.assignedTerritory);
                
                //Create the forecast group
                // LDW 18639 acv type not arr type,19984 new acv1 from the quote line, not old acv <-- bug, need to take one of 5 acv dollars not acv1
                for (string acvType : getACVTypes(oli))
                {
                    // LDW 21656 dollars (acv, mrr, tcv, bookings) doubling if quote line has more than one ACV dollar populated 
                    // 		therefore more than one sales credit.  Need to know the percent of that sales credit amount vs total 
                    // 		amount of quote line (which for now is acv). 
        			decimal acvDollar = getACVDollar(acvType, oli);
                    decimal pctOfTotal = 0.0;
                    if (oli.ACV1__c != null && oli.ACV1__c != 0) pctOfTotal = (acvDollar / oli.ACV1__c) * 100;
					pctOfTotal.setScale(4, RoundingMode.HALF_UP);                    
                    
                    determineForecastGroup(ofpMap, oli.opportunityId, repId, oli.pricebookentry.product2.product_family__c,
                                       acvDollar, null, oli.pricebookentry.product2.product_business_unit__c,
                                       oli.pricebookentry.product2.product_solution_area__c, 'Core', oli.forecast_group_product_category__c,
                                       oli.opportunity.currencyisocode, comment,
                                       oli.ACV1__c, oli.TCV__c, oli.MRR__c, acvType, oli.Renewal_Booking__c, oli.Sales_Booking__c, pctOfTotal);      
                }
                
                //Store the rep as the oppty owner
                opptyOwner.put(oli.opportunityId, repId);
                opptyTerritory.put(oli.opportunityId, obj.assignedTerritoryId);
            }
        }
        
        //Do field rep assignment
        if (fieldReplist != null && fieldReplist.size() > 0)
        {
            for (OpportunityLineItem oli : fieldRepList)
            {
                id repId = TMRouting.NO_SALES_CREDIT_USER;
                string comment = 'No Renewal Owner on the Contract';
                
                if (oli.opportunity.sbqq__renewedcontract__r.sbqq__renewalOwner__c != null)
                {
                    system.debug('*** ldw field rep assignment, using rep ' + oli.opportunity.sbqq__renewedcontract__r.SBQQ__RenewalOwner__c);
                    repId = oli.opportunity.sbqq__renewedcontract__r.SBQQ__RenewalOwner__c;
                    comment = '';
                }
                
                system.debug('*** ldw determineForecastGroup 2 - Renew');
                
                // LDW 18639 acv type not arr type, 19984 new acv1 from the quote line, not old acv <-- bug, need to take one of 5 acv dollars not acv1
                for (string acvType : getACVTypes(oli))
                {
                    // LDW 21656 dollars (acv, mrr, tcv, bookings) doubling if quote line has more than one ACV dollar populated 
                    // 		therefore more than one sales credit.  Need to know the percent of that sales credit amount vs total 
                    // 		amount of quote line (which for now is acv). 
        			decimal acvDollar = getACVDollar(acvType, oli);
                    decimal pctOfTotal = 0.0;
                    if (oli.ACV1__c != null && oli.ACV1__c != 0) pctOfTotal = (acvDollar / oli.ACV1__c) * 100;
					pctOfTotal.setScale(4, RoundingMode.HALF_UP);                    
                        
                    determineForecastGroup(ofpMap, oli.opportunityId, repId, oli.pricebookentry.product2.product_family__c,
                                       acvDollar, null, oli.pricebookentry.product2.product_business_unit__c,
                                       oli.pricebookentry.product2.product_solution_area__c, 'Core', oli.forecast_group_product_category__c,
                                       oli.opportunity.currencyisocode, comment,
                                       oli.ACV1__c, oli.TCV__c, oli.MRR__c, acvType, oli.Renewal_Booking__c, oli.Sales_Booking__c, pctOfTotal);
                }
                
                //Store the rep as the oppty owner
                opptyOwner.put(oli.opportunityId, repId);
                // ** DO ** what is the territory here??
            }
        }
        
        //Insert also does the deletion so call even if nothing found above.
        insertForecastGroups(ofpMap, opptyToQuoteMap);
        
        system.debug('*** ldw doRenewalOpptyForecastGroups inserted forecast groups going to set owner');
        
        //Set the oppty owner
        if (opptyOwner != null && opptyOwner.size() > 0)
        {
            //Want to skip the logic that updates forecast groups based on oppty owner change
            executionFlowUtility.RenewalOpptyOwnerIsRunning = true;
            
            //Update the oppty owner
            if (opptyOwner != null && opptyOwner.size() > 0)
            {
                List<Opportunity> toUpd = new list<Opportunity>();
                for (id o : opptyOwner.keyset())
                {
                    system.debug('*** ldw doRenewalOpptyOwner have oppty ' + o + ' and owner ' + opptyOwner.get(o));
                    
                    toUpd.add(new opportunity(id = o, ownerid = opptyOwner.get(o), 
                                              Territory2Id = (opptyTerritory != null && opptyTerritory.containskey(o) ? opptyTerritory.get(o) : null)));
                }
                
                system.debug('*** ldw doRenewalOpptyOwner going to update ' + toUpd + ' oppties');
                
                if (quoteLineQueueHelper.platformEventProcessing)
                {
                    Database.SaveResult[] results = Database.update(toUpd, false);
                    
                    for (Integer i = 0; i < results.size(); i++) {
                        Database.SaveResult dr = results[i];
                        opportunity original = toUpd[i];
                        
                        if (!dr.isSuccess() || QuoteLineQueueHelper.throwTestPlatformEventDMLError) {
                            // Collect all error messages for this row
                            string sMsg = 'updateOpptyOwner: Record ' + original.Id + ' failed ';
                            for (Database.Error err : dr.getErrors()) {
                                sMsg += '[' + err.getStatusCode() + '] ' + err.getMessage() + '; ';
                            }
                            
                            system.debug('updateOpptyOwner Error: ' + sMsg);
                            
                            QuoteLineQueueHelper.storePlatformError(opptyToQuoteMap.get(original.Id), sMsg);
                        }
                    }
                } else {
                    update toUpd;
                }
            }
        }
    }
    
    public static set<string> getACVTypes(opportunityLineItem oli)
    {
        set<string> acvTypes = new set<string>();
        if (isNotZero(oli.ACV_New__c)) acvTypes.add('New');
        if (isNotZero(oli.ACV_Upsell__c)) acvTypes.add('Upsell');
        if (isNotZero(oli.ACV_Cross_Sell__c)) acvTypes.add('Cross Sell');
        if (isNotZero(oli.ACV_Price_Increase__c)) acvTypes.add('Price Increase');
        if (isNotZero(oli.ACV_Renewal__c)) acvTypes.add('Renewal');
        return acvTypes;
    }
    public static decimal getACVDollar(string acvType, product_sales_credit__c ql)
    {
        if (acvType == 'New') return ql.Quote_Line__r.ACV_New__c;
        if (acvType == 'Cross Sell') return ql.Quote_Line__r.ACV_Cross_Sell__c;
        if (acvType == 'Upsell') return ql.Quote_Line__r.ACV_Upsell__c;
        if (acvType == 'Price Increase') return ql.Quote_Line__r.ACV_Price_Increase__c;
        if (acvType == 'Renewal') return ql.Quote_Line__r.ACV_Renewal__c;
        return 0.0;
    }
    public static decimal getACVDollar(string acvType, OpportunityLineItem ql)
    {
        if (acvType == 'New') return ql.ACV_New__c;
        if (acvType == 'Cross Sell') return ql.ACV_Cross_Sell__c;
        if (acvType == 'Upsell') return ql.ACV_Upsell__c;
        if (acvType == 'Price Increase') return ql.ACV_Price_Increase__c;
        if (acvType == 'Renewal') return ql.ACV_Renewal__c;
        return 0.0;
    }    
    
    public static boolean isNotZero(decimal d)
    {
        if (d == null || d == 0) return false;
        return true;
    }

    public static void handleSalesCreditPlatformEvent(list<id> quoteIdList)
    {
        //line field changes checked above in platform event handler, called from quote line trigger
        
        system.debug('*** ldw handleSalesCreditPlatformEvent: skipping = ' + executionFlowUtility.RenewalCreationIsRunning + ', ' + executionFlowUtility.SkipQuoteLineSalesCredits);
        
        //Q2C2 renewal quotes get created to sync to renewal oppty then deleted. So handle initial assignment via time based workflow.
        // All other times go ahead ad process the updates.
        if (executionFlowUtility.RenewalCreationIsRunning)
        {
            system.debug('*** ldw handleSalesCreditPlatformEvent leaving because RenewalCreationIsRunning = true');
            return;
        }
        
        //LDW 9/29/20 during quote clone, want to skip sales credits till the end. cloning from old quote not recreating.
        if (executionFlowUtility.SkipQuoteLineSalesCredits)
        {
            system.debug('*** ldw handleSalesCreditPlatformEvent, skip flag is true, leaving');
            return;
        }
        
        //Set up error handling
        QuoteLineQueueHelper.platformEventProcessing = true;
		QuoteLineQueueHelper.platformEventErrorMap = new map<id, string>();    
        for (id q : quoteIdList)
        	QuoteLineQueueHelper.platformEventErrorMap.put(q, 'Processed Successfully (SCPE)');

		//Process quotes        
        processSalesCredits(quoteIdList);	//OK to call inline, called from LightningFlowHelper
        
        if (Test.isRunningTest() && QuoteLineQueueHelper.throwTestPlatformEventError)
            throw new SBException('Test Error');
    }
    
    public static void doQuoteChanges(List<SBQQ__Quote__c> triggernew, Map<Id, SBQQ__Quote__c> triggeroldmap, boolean isUpdate, boolean isDelete)
    {
        if (executionFlowutility.RenewalCreationIsRunning)
        {
            system.debug('*** ldw doQuoteChanges leaving, renewal creation is running');
        }
        
        if (isDelete)
        {
            //Ather said to ignore quote delete for now. Only admins can do it in extreme cases and they will have to manually fix up oppties.
            // Or...if an oppty has an additional quote and the deleted one was primary, the other will automatically be come primary which
            // triggers the oppty splits sync in the logic below.
        }
        else if (isUpdate)
        {
            system.debug('*** ldw doQuoteChanges ' + triggernew.size());
            
            Set<Id> quoteIDset = new set<Id>();
            
            for(SBQQ__Quote__c q : triggernew)
            {
                boolean bPrimary = false;
                if (q.SBQQ__Primary__c != triggeroldmap.get(q.Id).SBQQ__Primary__c) bPrimary = true;
                
                //Only care if the primary flag changes or the primary oppty on the quote 
                if (bPrimary ||
                    (q.SBQQ__Opportunity2__c != null && q.SBQQ__Opportunity2__c != triggeroldmap.get(q.id).sbqq__opportunity2__c)) 
                {
                    quoteIDset.add(q.Id);
                    
                    if (bPrimary) updatedToPrimary.add(q.id);
                }
            }
            
            if (quoteIDset != null && quoteIDset.size() > 0)
            {
                system.debug('*** ldw doQuoteChanges have ' + quoteIDSet.size());
                
                //List<Id> quoteIdList = new List<Id>();
                //quoteIdList.addall(quoteIdSet);
                //processSalesCredits(quoteIdList); <-- call PE instead
                
                //19263 publish this to a PE to process separately
                QuoteLineQueueHelper.handleSalesCreditCreationAsync(quoteIdSet, 'Q-Update');
            }
        }
        else
        {
            //Not supposed to come here for inserts to ignore.
        }
        
    }
    
    public static boolean fieldChange(id oldVal, id newVal)
    {
        if ((oldVal == null && newVal != null) ||
            (oldVal != null && newVal == null) ||
            (oldVal != newVal))
            return true;
        else
            return false;
    } 
    
    public static boolean fieldChange(string oldVal, string newVal)
    {
        if ((string.isBlank(oldVal) && !string.isBlank(newVal)) ||
            (!string.isBlank(oldVal) && string.isBlank(newVal)) ||
            (oldVal != newVal))
            return true;
        else
            return false;
    } 
    
    public static boolean fieldChange(decimal oldVal, decimal newVal)
    {
        if ((oldVal == null && newVal != null) ||
            (oldVal != null && newVal == null) ||
            (oldVal != newVal))
            return true;
        else
            return false;
    }
    
    public static Decimal getSplitAmount(Decimal amount, Decimal split)
    {
        split = split ?? 0.0;
        amount = amount ?? 0.0;
        
        if (split == 0 || amount == 0)
            return 0;
        
        System.debug('ProductSalesCreditTriggerHelper.getSplitAmount :: split = ' + split + ', amount = ' + amount);
        
        return (amount * (split/100)).setScale(2, RoundingMode.HALF_UP);
    }
    

    
    public class OpptyForecastProd
    {
        public id salesRepId { get; set; }
        public id opptyId { get; set; }
        public decimal amount { get; set; }
        public decimal annualContractValue { get; set; }
        public decimal totalContractValue { get; set; }
        public decimal monthlyRecurringRevenue { get; set; }
        public decimal salesBooking { get; set; }
        public decimal renewalbooking { get; set; }
        public string prodbu { get; set; }
        public string solArea { get; set; }
        public string prodFam { get; set; }
        public string creditTeam { get; set; }
        public string prodCat { get; set; }
        public string CurrencyIsoCode { get; set; }
        public string comment { get; set; }
        public string acvType { get; set; }  
        public decimal pctOfTotal { get; set; }
        
        public OpptyForecastProd(id rep, id opp, decimal amt, string bu, string sol, string fam, string team, string lType, 
                               string currCode, decimal acv, decimal tcv, decimal mrr, string acvt, decimal salesBook, decimal renBook, decimal pctTot)
        {
            salesrepid = rep;
            opptyid = opp;
            amount = amt ?? 0;
            annualContractValue = (acv == null ? 0 : acv);
            totalContractValue = (tcv == null ? 0 : tcv);
            monthlyRecurringRevenue = (mrr == null ? 0 : mrr);
            prodbu = bu;
            solArea = sol;
            prodfam = fam;
            creditTeam = team;
            prodCat = lType;
            CurrencyIsoCode = currCode;
            acvType = acvt;
            salesBooking = salesBook ?? 0;
            renewalBooking = renBook ?? 0;
            pctOfTotal = pctTot ?? 0;
            
            system.debug('*** ldw opptyForecastProd acvType = ' + acvType);
        }
        
        public void calcSplit(Decimal split)
        {
            annualContractValue = ProductSalesCreditTriggerHelper.getSplitAmount(annualContractValue, split);
            totalContractValue = ProductSalesCreditTriggerHelper.getSplitAmount(totalContractValue, split);
            monthlyRecurringRevenue = ProductSalesCreditTriggerHelper.getSplitAmount(monthlyRecurringRevenue, split);
            salesBooking = ProductSalesCreditTriggerHelper.getSplitAmount(salesBooking, split);
            renewalBooking = ProductSalesCreditTriggerHelper.getSplitAmount(renewalBooking, split);
        }
    }
    
    public class SalesCreditManagers
    {
        public id quoteId { get; set; }
        public id dpManager { get; set; }
        public id imManager { get; set; }
        public id oiManager { get; set; }
        public id pmManager { get; set; }
        public id uemManager { get; set; }
        
        public id dpManagerOld { get; set; }
        public id imManagerOld { get; set; }
        public id oiManagerOld { get; set; }
        public id pmManagerOld { get; set; }
        public id uemManagerOld { get; set; }
        
    } 
}