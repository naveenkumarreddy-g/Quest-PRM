public class OpptyForecastGroupHelper {
    
    public final static string PROD_FAM_MAINT = 'Maintenance';
    public final static string PROD_FAM_LICENSE = 'License';
    public final static string PROD_FAM_PSO = 'Professional Services';
    public final static string PROD_FAM_HARDWARE = 'Hardware';
    public final static string PROD_FAM_SUBSCRIPTION = 'Subscription';
    public final static string PROD_FAM_OTHER = 'Other';
    
    public static boolean OpptySplitsBatchMode = false;

	//ADO 17913 LDW no automatic splits creation
	/*    
    public static Map<String, OpportunitySplitType> opptySplitTypes
    {
        get {
            if (opptySplitTypes == null) 
            {
                opptySplitTypes = new map<string, opportunitysplittype>();
                for (OpportunitySplitType s : [SELECT Id, DeveloperName, MasterLabel FROM OpportunitySplitType])
                {
                    opptySplitTypes.put(s.MasterLabel, s);      // Non-Core, Core - Bookings ones
                }                
            }
            return opptySplitTypes;
        }
        set;
    }
    */
    
    public static void defaultSalesRep(List<Opportunity_Forecast_Group__C> triggerNew)
    {
        Set<Id> oppIds = new Set<Id>();
        for (Opportunity_Forecast_Group__c g : triggerNew) 
        {
            if (g.Sales_Rep__c == null)
            {
                oppIds.add(g.Opportunity__c);
            }
        }
        System.debug(LoggingLevel.DEBUG, 'OpptyForecastGroupHelper.defaultSalesRep :: oppIds = ' + oppIds);
        Map<Id, Opportunity> ownerMap = new Map<Id, Opportunity>([SELECT Id, OwnerId FROM Opportunity WHERE Id IN :oppIds]);
        if (ownerMap.size() > 0) 
        {
            for (Opportunity_Forecast_Group__c g : triggerNew) 
                if (g.Sales_Rep__c == null)
                    g.Sales_Rep__c = ownerMap.get(g.Opportunity__c).OwnerId;
        }
    }

    public static void defaultCurrency(List<Opportunity_Forecast_Group__C> triggerNew)
    {
    	for (Opportunity_Forecast_Group__c g : triggerNew)
        {
            if (g.Opportunity_Currency__c != null)
            {
                g.currencyIsoCode = g.Opportunity_Currency__c;
            }
        }
    }
    
    public static void onBeforeInsertUpdate(boolean isInsert, boolean isUpdate, List<Opportunity_Forecast_Group__C> triggerNew, Map<Id, Opportunity_Forecast_Group__C> triggerOldMap)
    {
		//LDW ITQTC-4948 9/27/19 need to have a USD amount based on oppty close date, not today's date, otherwise it won't 
		//		match the amount USD on the oppty and reporting is off.  Set on insert, and on update only when amount changes.
		//		Also need to update from oppty trigger when close date changes.
            
        system.debug('*** ldw OpptyForecastGroupHelper.onBeforeInsertUpdate - triggernew ' + triggernew.size());

        map<id, List<Opportunity_Forecast_Group__c>> forecastGroups = new map<id, List<Opportunity_Forecast_Group__c>>();
        for(Opportunity_forecast_group__c g : triggernew)
        {
            if (isInsert)
            {
                if (!forecastGroups.containsKey(g.opportunity__c)) 
                {
                    forecastGroups.put(g.opportunity__c, new List<Opportunity_Forecast_Group__c>());
                }
                forecastGroups.get(g.Opportunity__c).add(g);
            }

            if (isUpdate)
            {
                Opportunity_Forecast_Group__c oldG = triggeroldmap.get(g.id);
                
                //Only care if amount changes
                //BKFX-5466 ldw additional fields to convert to USD with rate as of oppty close date 
                if (oldG != null && 
                    (OpptyForecastGroupHelper.fieldChange(g.Amount__c, oldG.Amount__c) ||
                     OpptyForecastGroupHelper.fieldChange(g.ACV__c, oldG.ACV__c) ||
                     OpptyForecastGroupHelper.fieldChange(g.Subscription_Term__c, oldG.Subscription_Term__c) ||
                     OpptyForecastGroupHelper.fieldChange(g.Business_Unit__c, oldG.Business_Unit__c) ||
                     OpptyForecastGrouphelper.fieldChange(g.Product_Family__c, oldG.Product_Family__c) ||
                     OpptyForecastGroupHelper.fieldChange(g.MRR__c, oldG.MRR__c) ||
                     OpptyForecastGroupHelper.fieldChange(g.TCV__c, oldG.TCV__c) ||
                     OpptyForecastGroupHelper.fieldChange(g.Sales_Booking__c, oldG.Sales_Booking__c) ||
                     OpptyForecastGroupHelper.fieldChange(g.Renewal_Booking__c, oldG.Renewal_Booking__c))                    
                   )
                {
                    if (!forecastGroups.containsKey(g.opportunity__c)) 
                    {
                        forecastGroups.put(g.opportunity__c, new List<Opportunity_Forecast_Group__c>());
                    }
                    forecastGroups.get(g.Opportunity__c).add(g);
                }
            }
        }
        
        if (forecastGroups != null && forecastGroups.size() > 0)
        {
            map<id, Opportunity> oppties = new map<id, opportunity>([select id, currencyisocode, closedate from opportunity where id in :forecastGroups.keyset()]);
            calculateAmountUSD(oppties, forecastGroups);
        }
        
    }

    public static void calculateAmountUSD(map<id, Opportunity> oppties,  map<id, List<Opportunity_forecast_group__c>> forecastGroups)
    {
        set<string> currencies = new set<string>();
        for (id opp : forecastGroups.keyset())
        {
            if (forecastGroups.get(opp) != null)
            {
                for (Opportunity_Forecast_Group__c fg : forecastGroups.get(opp))
                {
                    currencies.add(fg.currencyisocode);
                }
            }
        }
        
        map<string, List<DatedConversionRate>> mapCurrency = new map<string, List<DatedConversionRate>>();
        //for (DatedConversionRate ct : [Select ConversionRate, IsoCode, NextStartDate, StartDate from DatedConversionRate where isocode in :currencies order by createddate])
        for (DatedConversionRate ct : CachedQueryHelper.datedConversionRates)
        {
            if (!mapCurrency.containsKey(ct.isocode))
            {
                mapCurrency.put(ct.isocode, new list<DatedConversionRate>());
            }
            mapCurrency.get(ct.isocode).add(ct);
        }
        
        List<Opportunity_Forecast_Group__c> toUpd = new List<Opportunity_Forecast_Group__c>();
        for (Id opp : forecastGroups.keyset())
        {
            if (forecastgroups.get(opp) != null)
            {
                for(Opportunity_Forecast_Group__c g : forecastgroups.get(opp))
                {
                    Opportunity o = oppties.get(opp);
                    List<DatedConversionRate> rates = mapCurrency.get(g.currencyisocode);
                    
                    if (rates != null && o!= null)
                    {
                        Decimal divider = getRate(rates, o.closedate);
                        
                        //BKFX-5466 ldw additional fields to convert to USD with rate as of oppty close date
                        system.debug('*** ldw OpptyForecastGroupHelper.calculateAmountUSD - rate is ' + divider + ', close date ' + o.closedate);
                        system.debug('*** ldw OpptyForecastGroupHelper.calculateAmountUSD - amt is ' + g.amount__c + 
                                     ', acv is ' + g.Annual_Contract_Value__c + 
                                     ', bookings is ' + g.Bookings_Value__c + 
                                     ', mrr is ' + g.Monthly_Recurring_Revenue__c + 
                                     ', tcv is ' + g.Total_Contract_Value__c);
                        
						//g.Amount_USD_at_Oppty_Close__c = getConvertedAmt(g.amount__c, divider);
						g.ACV_USD_at_Oppty_Close__c = getConvertedAmt(g.Annual_Contract_Value__c, divider);    
                        g.Bookings_Value_USD_at_Oppty_Close__c = getConvertedAmt(g.Bookings_Value__c, divider);
                        g.MRR_USD_at_Oppty_Close__c = getConvertedAmt(g.Monthly_Recurring_Revenue__c, divider);
                        g.TCV_USD_at_Oppty_Close__c = getConvertedAmt(g.Total_Contract_Value__c, divider);
                        g.Renewal_Booking_USD_Oppty_Close_Date__c = getConvertedAmt(g.Renewal_Booking__c, divider);
                        g.Sales_Booking_USD_Oppty_Close_Date__c = getConvertedAmt(g.Sales_Booking__c, divider);
                        
                        system.debug('*** ldw OpptyForecastGroupHelper.calculateAmountUSD - usd - acv ' + g.ACV_USD_at_Oppty_Close__c + 
                                     ', booking ' + g.Bookings_Value_USD_at_Oppty_Close__c + 
                                     ', mrr ' + g.MRR_USD_at_Oppty_Close__c + 
                                     ', tcv ' + g.TCV_USD_at_Oppty_Close__c);

                        if (opportunityTriggerHandler.opptyCloseDateChange)
                        	toUpd.add(g);
                    }
                }
            }
        }
        
        if (opportunityTriggerHandler.OpptyCloseDateChange)
        {
            update toUpd;
        }
    }
    
    public static decimal getConvertedAmt(decimal amt, decimal divider)
    {
        system.debug('*** ldw OpptyForecastGroupHelper.getConvertedAmt - amt is ' + amt + ', rate is ' + divider);
        
        if(amt != null && divider != 0 && divider > 0)
        {
             return amt.Divide(divider, 2, System.Roundingmode.HALF_EVEN);
        }
        else
        {
            return 0.00;
        }
    }
    
    public static decimal getRate(List<DatedConversionRate> rates, date rateDate)
    {
        decimal returnRate = 1.0;
        
        if(rates != null && rates.size() > 0)
        {
            for(DatedConversionRate r : rates)
            {
                //system.debug('*** ldw OpptyForecastGroupHelper.getRate ' + r);
                
                if(rateDate >= r.StartDate && rateDate < r.NextStartDate)
                    returnRate = r.ConversionRate;
            }
        }
        
        system.debug('*** ldw OpptyForecastGroupHelper.getRate - returning ' + returnRate);
        
        return returnRate;
    }
    
    public static void processForecastGroups(List<Opportunity_Forecast_Group__c> triggerList)
    {
        system.debug('*** ldw processForecastGroups skipping: ' + ownerChangeUtility.isRunning);
        
        if(OwnerChangeUtility.isRunning)	
            return;     
        
        system.debug('*** ldw processForecastGroups getting oppty ids: ' + 
                     executionFlowUtility.forecastGroup_systemEdit + ', ' + 
                     FeatureManagement.checkPermission('Forecast_Group_Super_User'));
        
        //Get the oppty iDs
        set<id> theOppties = new set<id>();
        for (Opportunity_Forecast_Group__c p : triggerList)
        {
            system.debug('*** ldw processForecastGroups working on FG: ' + p.id);

            if (p.opportunity_lines__c > 0 && executionFlowUtility.forecastGroup_systemEdit == false && !FeatureManagement.checkPermission('Forecast_Group_Super_User'))
            {
                p.addError('Cannot modify Forecast Groups if the opportunity has an associated quote.');
                system.debug('*** ldw processForecastGroups: Cannot modify Forecast Groups if the opportunity has an associated quote.');
            }
            else
            {
                system.debug('*** ldw processForecastGroups adding oppty: ' + p.Opportunity__c);
                
                theOppties.add(p.Opportunity__c);    
            }
        }

		createPlatformEvents(theOppties);        
    }
    
    public static void processForecastGroups_ByOpptySet(set<id> theOppties)
    {
        createPlatformEvents(theOppties);
    }
    
    public static void createPlatformEvents(set<id> theOppties)
    {
        //ADO 17913 LDW no automatic splits creation
        //Trying platform events to process forecast groups
        List<Process_Oppty_Forecast_Groups__e> eventsToInsert = new List<Process_Oppty_Forecast_Groups__e>();
        if (theOppties != null && theOppties.size() > 0)
        {
            List<errorLog__c> errors = new list<errorLog__c>();
            
            for (id opptyId : theOppties)
            {
                Process_Oppty_Forecast_Groups__e evt = new Process_Oppty_Forecast_Groups__e(Opportunity_Id__c = opptyId);
            	system.debug('*** ldw creatPlatformEvents ' + evt);
                eventsToInsert.add(evt);
            }
            
            List<Database.SaveResult> ret = EventBus.publish(eventsToInsert);
            
            for (integer i=0; i< ret.size(); i++)
            {
                if (!ret[i].isSuccess())
                {
                    for (Database.Error e : ret[i].getErrors())
                    { 
                        system.debug('*** ldw processForecastGroups upsert error ' + e.getMessage());
                        string sMsg = 'Opp Id: ' + eventsToInsert[i].opportunity_id__c + ' - ' + e.getMessage();
                        
                        errorLog__c log = new errorLog__c(Description__c = sMsg, Source__c = 'OpptyForecastGroupHelper.ProcessForecastGroups',
                                                          Severity__c = 'High', Source_Record_Id__c = eventsToInsert[i].opportunity_id__c);
                        errors.add(log);                  
                    }
                }
            } 
            
            if (test.isRunningTest()) errors.add(new errorlog__c(description__c = 'this is a test'));
        
            if (errors != null && errors.size() > 0)
            {
                system.debug('*** ldw OpptyForecastGroupHelper.processForecastGroups - errors ' + errors);
                
                insert errors;
            }  
        }
    }
    
    //ADO 17913 LDW no automatic splits creation - this method now just handles the oppty header amount fields, product BUs & product families concatenations
    public static void handleOpptyForecastGroupsPlatformEvent(set<id> theOppties)
    {
		system.debug('*** ldw handleOpptyForecastGroupsPlatformEvent querying for rest of the FG records');
        
        /*
        //18553 quote lines designate maint vs. license by support percentage.  
        //  So sum quote lines for maint and license amount
        Map<Id, Decimal> quoteLineMaintAmtByOpp = new Map<Id, Decimal>();
        Map<Id, Decimal> quoteLineLicenseAmtByOpp = new Map<Id, Decimal>();
        for (AggregateResult ar : [
            SELECT SBQQ__Quote__r.SBQQ__Opportunity2__c oppId, SUM(Maintenance_Amount__c) maintTotal, SUM(License_Amount__c) licTotal
            FROM sbqq__quoteline__c
            where sbqq__quote__r.SBQQ__Opportunity2__c in :theOppties
            GROUP BY sbqq__quote__r.SBQQ__Opportunity2__c]) 
        {
            quoteLineMaintAmtByOpp.put((Id) ar.get('oppId'), (Decimal) ar.get('maintTotal'));
            quoteLineLicenseAmtByOpp.put((Id) ar.get('oppId'), (Decimal) ar.get('licTotal'));
        }
        */
        
        //Get all the remaining forecast group records for the oppty.  
        map<id, Oppty> theMap = new map<id, Oppty>();
        for (Opportunity o : [select id, name, license_amount__c, maintenance_amount__c, service_amount__c, amount, hardware_amount__c, subscription_amount__c,
                              License_Subscription_Hardware_Amount__c, product_business_units2__c, Product_Families__c, Number_of_LineItems__c, Opty_Amount__c,Amount_USD__c,
                              License_Amount_USD__c,CurrencyIsoCode,CloseDate,OwnerId, 
                              (select id, business_unit__c, product_family__c, amount__c, sales_credit_team__c, product_category__c, sales_rep__c, sales_rep__r.full_name__c, 
                               Is_Oppty_Owner__c
                               from Opportunity_Forecast_Groups__r) 
                              from opportunity
                              where id in :theOppties])
        {
            system.debug('*** ldw handleOpptyForecastGroupsPlatformEvents working on oppty ' + o.name);
            
            Oppty tempOppty = new Oppty();
            if (theMap.containskey(o.id)) tempOppty = themap.get(o.id);
            
            //get BU & store old values
            tempOppty.opptyId = o.id;
            tempOppty.opptyName = o.name;
            tempOppty.oldBU = o.product_business_units2__c;
            tempOppty.oldPF = o.Product_Families__c;
            tempOppty.oldAmt = o.amount;
            tempOppty.oldLicenseAmt = o.license_Amount__c;
            tempOppty.oldMaintAmt = o.maintenance_Amount__c;
            tempOppty.oldPSOAmt = o.service_Amount__c;
            tempOppty.oldHardwareAmt = o.hardware_amount__c;
            tempOppty.oldSubscriptionAmt = o.subscription_amount__c;
            tempOppty.oldCombinedAmt = o.License_Subscription_Hardware_Amount__c;	//ITQTC-4872
            tempOppty.closedate = o.CloseDate;
            tempOppty.ISOcode = o.CurrencyIsoCode;
            
            if (o.opportunity_forecast_groups__r != null && o.opportunity_forecast_Groups__r.size() > 0)
            {
                for (Opportunity_Forecast_Group__c p : o.opportunity_forecast_groups__r)
                {
                    system.debug('*** ldw handleOpptyForecastGroupsPlatformEvent working on forecast group ' + p.sales_rep__r.full_name__c + ', ' + p.Product_Category__c);
                    
                    string family = getProductFamily(p.Product_Category__c);
                    
                    //Map the amounts - don't want the non-core amounts rolling up to the oppty total
                    if (p.sales_credit_team__c == 'Core' && p.Product_Category__c != null)
                    {   
                        //The rest come from the amount from the forecast group
                        decimal fgAmt = (p.amount__c == null ? 0.0 : p.amount__c);
                        tempOppty.amount += fgAmt;
                        
                        //18853 assume these come from forecast groups for now, check before storing if there's a quote, will overwrite
                        //split out other to handle at the end
                        if (family == PROD_FAM_MAINT)
                        {	
                            tempOppty.maintAmount += fgAmt;
                        }
                        else if (family == PROD_FAM_LICENSE)
                        {
                            tempOppty.licenseAmount += fgAmt;
                            //tempOppty.combinedAmount += fgAmt;	moving to below
                        }
                        else if (family == PROD_FAM_OTHER)
                        {
                            tempOppty.otherAmount += fgAmt;
                        }
                        else if (family == PROD_FAM_PSO)
                        {
                            tempOppty.psoAmount += fgAmt;
                        }
                        else if (family == PROD_FAM_HARDWARE)
                        {
                            tempOppty.hardwareAmount += fgAmt;
                            tempOppty.combinedAmount += fgAmt;	//ITQTC-4872
                        }             
                        else if (family == PROD_FAM_SUBSCRIPTION)
                        {
                            tempOppty.subscriptionAmount += fgAmt;
                            tempOppty.combinedAmount += fgAmt;	//ITQTC-4872
                        } 
                        else
                        {
                            system.debug('*** ldw handleOpptyForecastGroupsPlatformEvent family is not valid ' + family);
                        }
                    }     
                    
                    tempOppty.BUs.add(p.business_unit__c);
                    tempOppty.PFs.add(p.product_family__c);
                }
            }

            /*
			//18553 license & maint comes from quote line rollups if we have a quote.
			if (quoteLineMaintAmtByOpp != null && quoteLineMaintAmtByOpp.containskey(o.id))
                tempOppty.maintAmount = quoteLineMaintAmtByOpp.get(o.id);
            if (quoteLineLicenseAmtByOpp != null && quoteLineLicenseAmtByOpp.containskey(o.id))
                tempOppty.licenseAmount = quoteLineLicenseAmtByOpp.get(o.id);
            */
            
            //moving: combined = license + other
            tempOppty.combinedAmount = tempOppty.licenseAmount + tempOppty.otherAmount;
            
            //Store the oppty updates
            theMap.put(o.id, tempOppty);
        }
        
        if (!OpptySplitsBatchMode)
        {
            //See if we need to update oppty amounts (not for batch mode, only do splits in batch no oppty updates)
            List<Opportunity> toUpdate = new List<Opportunity>();
            for (Oppty opp : theMap.values())
            {
                decimal totalAmt = 0.0;
                boolean bChanged = false;
                decimal License_Amount_USD =calcUSDamount (opp.licenseAmount, opp.closedate, opp.ISOcode);
                //Make sure we update only when necessary
                if (fieldChange(opp.oldBU, opp.BUs))
                    bChanged = true;
                if (fieldChange(opp.oldPF, opp.PFs))
                    bChanged = true;
                if (fieldChange(opp.oldLicenseAmt, opp.licenseAmount))
                    bChanged = true;
                if (fieldChange(opp.oldMaintAmt,opp.maintAmount))
                    bChanged = true;
                if (fieldChange(opp.oldPSOAmt, opp.psoAmount))
                    bChanged = true;
                if (fieldChange(opp.oldHardwareAmt, opp.hardwareAmount))
                    bChanged = true;
                if (fieldChange(opp.oldSubscriptionAmt, opp.subscriptionAmount))
                    bChanged = true;
                if (fieldChange(opp.oldAmt, opp.amount))
                    bChanged = true;
                if (fieldChange(opp.oldCombinedAmt, opp.combinedAmount))	//ITQTC-4872	** will have to do data conversion to populate this
                    bChanged = true;
                
                //LDW 8/21/19 can't do this if we're changing oppty owner and oppty has no quotes.  Matt exited at the very top of this method for oppties with quotes, however
                //  I need this to process for oppties without quotes...but it can't self update if any of the amounts should happen to be off.  It will throw an error.
                if (bChanged && !OwnerChangeUtility.opptyOwnerChange)
                {
                    toUpdate.add(new opportunity( id = opp.opptyId, 
                                                 amount = opp.amount, 
                                                 License_Amount_USD__c = License_Amount_USD, 
                                                 license_amount__c = opp.licenseamount, 
                                                 maintenance_amount__c = opp.maintAmount,
                                                 service_amount__c = opp.psoAmount, 
                                                 hardware_amount__c = opp.hardwareAmount,
                                                 subscription_amount__c = opp.subscriptionAmount,
                                                 license_subscription_hardware_amount__c = opp.combinedAmount,	//ITQTC-4872 ** will have to do data conversion to populate this
                                                 product_business_units2__c = String.join(new List<String>(opp.BUs), '; '),
                                                 Product_Families__c = string.join(new List<string>(opp.PFs), '; ')));
                    
                    system.debug('*** ldw handleOpptyForecastGroupsPlatformEvent updating oppty ' + opp.opptyName);
                } 
                else
                {
                    system.debug('*** ldw handleOpptyForecastGroupsPlatformEvent skipping oppty (no values changing) ' + opp.opptyName);
                }
            }
            
            if (toUpdate.size() > 0)
                update toUpdate;
        }
    }

    //ADO 17913 LDW no automatic splits creation
	/*    
    public static void handleOpptySplitsPlatformEvent(set<id> theOppties)
    {
        //All splits for all quotes
        Map<Id, Map<String, SplitInfo>> newSplitsMap = new Map<Id, Map<String, SplitInfo>>(); 
        
		system.debug('*** ldw processForecastGroups querying for rest of the FG records');
        
        set<id> opptyIdSetForProdSplits = new set<id>();
        
        //Get all the remaining forecast group records for the oppty.  
        map<id, Oppty> theMap = new map<id, Oppty>();
        for (Opportunity o : [select id, name, license_amount__c, maintenance_amount__c, service_amount__c, amount, hardware_amount__c, subscription_amount__c,
                              License_Subscription_Hardware_Amount__c, product_business_units2__c, Product_Families__c, Number_of_LineItems__c, Opty_Amount__c,Amount_USD__c,
                              License_Amount_USD__c,CurrencyIsoCode,CloseDate,OwnerId, 
                              bookings_value__c, bookings_value_pm__c, bookings_value_ism__c, bookings_value_oid__c,
                              (select id, business_unit__c, product_family__c, amount__c, sales_credit_team__c, product_category__c, sales_rep__c, sales_rep__r.full_name__c, 
                               Is_Oppty_Owner__c, bookings_value__c
                               from Opportunity_Forecast_Groups__r) 
                              from opportunity
                              where id in :theOppties])
        {
            system.debug('*** ldw opptyForecastGroup processForecastGroups working on oppty ' + o.name);
            
            if (o.Number_of_LineItems__c > 0) opptyIdSetForProdSplits.add(o.id);
            
            Oppty tempOppty = new Oppty();
            if (theMap.containskey(o.id)) tempOppty = themap.get(o.id);
            
            //get BU & store old values
            tempOppty.opptyId = o.id;
            tempOppty.opptyName = o.name;
            tempOppty.oldBU = o.product_business_units2__c;
            tempOppty.oldPF = o.Product_Families__c;
            tempOppty.oldAmt = o.amount;
            tempOppty.oldLicenseAmt = o.license_Amount__c;
            tempOppty.oldMaintAmt = o.maintenance_Amount__c;
            tempOppty.oldPSOAmt = o.service_Amount__c;
            tempOppty.oldHardwareAmt = o.hardware_amount__c;
            tempOppty.oldSubscriptionAmt = o.subscription_amount__c;
            tempOppty.oldCombinedAmt = o.License_Subscription_Hardware_Amount__c;	//ITQTC-4872
            tempOppty.closedate = o.CloseDate;
            tempOppty.ISOcode = o.CurrencyIsoCode;
            
            //Splits for each oppty, stored in map above
            Map<String, SplitInfo> newSplits = new map<string, splitInfo>();
            
            if (o.opportunity_forecast_groups__r != null && o.opportunity_forecast_Groups__r.size() > 0)
            {
                for (Opportunity_Forecast_Group__c p : o.opportunity_forecast_groups__r)
                {
                    system.debug('*** ldw opptyForecastGroup processForecastGroups working on forecast group ' + p.sales_rep__r.full_name__c + ', ' + p.Product_Category__c);
                    
                    string family = getProductFamily(p.Product_Category__c);
                    
                    //Map the amounts - don't want the non-core amounts rolling up to the oppty total
                    if (p.sales_credit_team__c == 'Core' && p.Product_Category__c != null)
                    {   
                        //Always add bookings amount
                        if (p.Bookings_Value__c != null)
                        {
                            tempOppty.bookingsAmount += p.Bookings_Value__c;
                            if (p.business_unit__c == SBConstants.BU_PlatformMgmt) tempOppty.bookingsAmountPM += p.bookings_value__c;
                            if (p.business_unit__c == SBConstants.BU_OneIdentity) tempOppty.bookingsAmountOID += p.bookings_value__c;
                            if (p.business_unit__c != SBConstants.BU_PlatformMgmt && p.business_unit__c != SBConstants.BU_OneIdentity) tempOppty.bookingsAmountISM += p.bookings_value__c;
                        }
                        
                        //The rest come from the amount from the forecast group
                        decimal fgAmt = (p.amount__c == null ? 0.0 : p.amount__c);
                        tempOppty.amount += fgAmt;
                        
                        if (family == PROD_FAM_MAINT)
                        {	
                            tempOppty.maintAmount += fgAmt;
                        }
                        else if (family == PROD_FAM_LICENSE || family == PROD_FAM_OTHER)
                        {
                            tempOppty.licenseAmount += fgAmt;
                            tempOppty.combinedAmount += fgAmt;	//ITQTC-4872
                        }
                        else if (family == PROD_FAM_PSO)
                        {
                            tempOppty.psoAmount += fgAmt;
                        }
                        else if (family == PROD_FAM_HARDWARE)
                        {
                            tempOppty.hardwareAmount += fgAmt;
                            tempOppty.combinedAmount += fgAmt;	//ITQTC-4872
                        }             
                        else if (family == PROD_FAM_SUBSCRIPTION)
                        {
                            tempOppty.subscriptionAmount += fgAmt;
                            tempOppty.combinedAmount += fgAmt;	//ITQTC-4872
                        } 
                        else
                        {
                            system.debug('*** ldw processForecastGroups family is not valid ' + family);
                        }
                    }     
                    
                    tempOppty.BUs.add(p.business_unit__c);
                    tempOppty.PFs.add(p.product_family__c);
                }
            }
            
            //Store the oppty updates
            theMap.put(o.id, tempOppty);

            //Now figure the splits based on the soon-to-be oppty amounts
            for (Opportunity_Forecast_Group__c p : o.opportunity_forecast_Groups__r)
            {
                Oppty to = theMap.get(o.id);
                
                string family = getProductFamily(p.Product_Category__c);
                
                //Determine oppty splits based on forecast groups - this is just a main Core vs. Non-Core, but the core has 
                //the product family & bu based amounts & percentages calculated.  One oppty split will be created from
                //each non-core, several will be created from each core.
                determineSplit(newSplits, p, o.id, family, to);
            }
            
            system.debug('*** ldw opptyForecastGroup newSplits.size ' + newSplits.size());
            system.debug('*** ldw opptyForecastGroup newSplits ' + newSplits);
            
            //Store the splits for this quote                
            newSplitsMap.put(o.id, newSplits);
        }
        
		system.debug('*** ldw processForecastGroups here, oppty set for prod splits: ' + opptyIdSetForProdSplits);
             
		//Everything now needs a product split in order to appear in the lower forecast group list on the 
		//  oppty product split forecast type, even when it's 100% owned.
		//  
		//  Oppty Product Splits are tied to the oppty line, but the percentages & reps come from the corresponding
		//  quote line.  Amount is no longer the sales credit amount, but the bookings amount from the oppty line.
		//  Need the base Bookings product splits plus the BU-specific splits
		//  
		//  Need to either get existing product splits for the owner or create dummy ones
		
		if (opptyIdSetForProdSplits != null && opptyIdSetForProdSplits.size() > 0)
        {
            map<id, map<id, id>> opptyLineToQuoteLineMap = new map<id, map<id, id>>();
            map<id, list<product_sales_credit__c>> quoteLineToSalesCreditsMap = new map<id, list<product_sales_credit__c>>();
            map<id, decimal> opptyLineToBookingsmap = new map<id, decimal>();
            
            //Need the split type for oppty product
            map<string, id> splitTypeMap = new map<string, id>();
            for (opptyLineItemSplitType s : [SELECT Id, OpportunitySplitType.masterLabel FROM OpptyLineItemSplitType where isActive = true])
            {
				splitTypeMap.put(s.OpportunitySplitType.masterLabel, s.id);                
            }
                
            //Get owner's oppty product splits for each oppty line (create if don't exist)
        	for (opportunitylineitem oli : [select opportunityid, id, sbqq__quoteline__c, opportunity.ownerid, opportunity.owner.name, 
                                            bookings_value__c, business_unit__c,
                                            (select id, splittypeid, splitownerid from opportunitylineitemsplits 
                                             where is_oppty_owner__c = true and splittypeid in :splitTypeMap.values()) 
                                            from opportunitylineitem where opportunityid in :opptyIdSetForProdSplits])    
            {
                //Need bookings amount for the split, not sales credit amount
                opptyLineToBookingsMap.put(oli.id, oli.bookings_value__c);
                
                //Need map of oppty line to quote line for corresponding sales credits
                if (!opptyLineToQuoteLineMap.containskey(oli.opportunityid))
                    opptyLineToQuoteLineMap.put(oli.opportunityId, new map<id, id>());
                opptyLineToQuoteLineMap.get(oli.opportunityId).put(oli.id, oli.sbqq__quoteline__c);
                
		        system.debug('*** ldw processForecastGroups adding opptyLine ' + oli.id + ' to quote line ' + oli.SBQQ__QuoteLine__c);
		        system.debug('*** ldw processForecastGroups have line splits ' + oli.opportunitylineitemsplits);
                
                //Need 2 default splits per product, bookings (total) and bookings by BU.  Create dummy ones and populate split ID 
                // in case it already exists so we update not insert (otherwise it will error).
                string splitTypeForBu = getSplitTypeForBU(oli.business_unit__c);
                
                SplitInfo osBookings = createProductSplit(oli, splitTypeMap.get(SBConstants.SPLIT_BOOKINGS));
                SplitInfo osBU = createProductSplit(oli, splitTypeMap.get(splitTypeForBU));
                
                for (opportunitylineitemsplit x : oli.opportunitylineitemsplits) {
                    if (x.splittypeId == splitTypeMap.get(SBConstants.SPLIT_BOOKINGS)) osBookings.splitId = x.id;
                    if (x.splitTypeId == splitTypeMap.get(splitTypeForBU)) osBU.splitID = x.id;
                }                

                system.debug('*** ldw processForecastGroups osBookings (' + osBookings.splitId + ') = ' + osBookings);
                system.debug('*** ldw processForecastGroups osBU (' + osBU.splitId + ') = ' + osBU);
                
                //Store both
                if (!newSplitsMap.containskey(oli.opportunityid))
                    newSplitsMap.put(oli.opportunityid, new map<string, splitInfo>());
                
                //Bookings split
                string theKey = oli.id + ' | ' + oli.opportunity.ownerid + ' | ' + splitTypeMap.get(SBConstants.SPLIT_BOOKINGS);
                system.debug('*** ldw processForecastGroups existing oppty split owner (bookings) is ' + osBookings.splitOwnerId + ' key is ' + theKey);
                
                if (!newSplitsMap.get(oli.opportunityid).containskey(thekey))
                    newSplitsMap.get(oli.opportunityid).put(theKey, osBookings);
                system.debug('*** ldw processForecastGroups added line split (bookings) ' + osBookings);
                
                //BU specific split
                theKey = oli.id + ' | ' + oli.opportunity.ownerid + ' | ' + splitTypeMap.get(splitTypeForBU);
                system.debug('*** ldw processForecastGroups existing oppty split owner (bu) is ' + osBU.splitOwnerId + ' key is ' + theKey);
                
                if (!newSplitsMap.get(oli.opportunityid).containskey(thekey))
                    newSplitsMap.get(oli.opportunityid).put(theKey, osBU);
                system.debug('*** ldw processForecastGroups added line split (bu) ' + osBU);
            }
            
            system.debug('*** processForecastGroups starting with new splits ' + newSplitsMap);
            
            //Need sales credits for each quote line
            for (product_sales_credit__c psc : [select quote_line__c, sales_credit_user__c, sales_credit_user__r.name, Sales_Credit_Split__c, 
                                                Sales_Credit_Split_Amount__c, is_oppty_owner__c, business_unit__c
                                                from Product_Sales_Credit__c 
                                                where sales_credit_team__c = 'Core'
                                                and Quote_Line__r.SBQQ__Quote__r.SBQQ__Opportunity2__c in :opptyIdSetForProdSplits ])
            {
                if (!quoteLineToSalesCreditsMap.containskey(psc.quote_line__c))
                	quoteLineToSalesCreditsMap.put(psc.quote_line__c, new list<product_sales_credit__c>());
                
                quoteLineToSalesCreditsMap.get(psc.quote_line__c).add(psc);
		        system.debug('*** ldw processForecastGroups adding quote line ' + psc.quote_line__c + ' to sales credit ' + psc.id);
            }
                
            //Determine oppty product splits
			for (id opptyId : opptyIdSetForProdSplits)
            {
                //Get the splits created so far
                Map<String, SplitInfo> newSplits = newSplitsMap.get(opptyId);
                boolean prodSplit = false;
                
                if (opptyLineToQuoteLineMap != null && opptyLineToQuoteLineMap.containskey(opptyId)) {
                    for (id opptyLineId : opptyLineToQuoteLineMap.get(opptyId).keyset())
                    {
                        id quoteLineId = opptyLineToQuoteLineMap.get(opptyId).get(opptyLineId);

				        system.debug('*** ldw processForecastGroups working on oppty line ' + opptyLineId + ', quote line ' + quoteLineId);

                        decimal bookingsAmount = opptyLineToBookingsMap.containskey(opptyLineId) ? opptyLineToBookingsMap.get(opptyLineId) : 0.0;
                        
                        if (quoteLineToSalesCreditsMap != null && quoteLineToSalesCreditsMap.containskey(quotelineId)) {
                            for (product_sales_credit__c psc : quoteLineToSalesCreditsMap.get(quoteLineId))
                            {
						        system.debug('*** ldw processForecastGroups creating product split for quote line ' + quotelineid + ', sales credit ' + psc.id);
	                        	system.debug('*** ldw processForecastGroups creating product split for sales credit ' + psc);
                                
                                //Do the bookings one
                                id splitTypeId = splitTypeMap.get(SBConstants.SPLIT_BOOKINGS);
                                string theKey = opptyLineId + ' | ' + psc.Sales_Credit_User__c + ' | ' + splitTypeId;
						        system.debug('*** ldw processForecastGroups creating product split by key ' + theKey);
                                SplitInfo osBookings = createProductSplit(newSplits, theKey, psc, splitTypeId, opptyId, opptyLineId, bookingsAmount);
                                newSplits.put(theKey, osBookings);   
                                
                                //Do the BU one
                                string splitTypeForBu = getSplitTypeForBU(psc.business_unit__c);
                                splitTypeId = splitTypeMap.get(splitTypeForBu);
                                theKey = opptyLineId + ' | ' + psc.Sales_Credit_User__c + ' | ' + splitTypeId;
						        system.debug('*** ldw processForecastGroups creating product BU split by key ' + theKey);
                                SplitInfo osBU = createProductSplit(newSplits, theKey, psc, splitTypeId, opptyId, opptyLineId, bookingsAmount);
                                newSplits.put(theKey, osBU);   
                                
                                prodSplit = true;
                            }
                        }
                    }
                }
                
                //Mark the others as having product splits so we know not to insert / update the "Core" 
                //split since those are now managed even for non oppty owner
                if (prodSplit) {
                    for (SplitInfo s : newSplits.values())
                    {
                        if (!s.isProductSplit) s.HasProductSplits = true;   
                    }
                }
                
                //Store the splits for this quote                
                newSplitsMap.put(opptyId, newSplits);
            }
        }
        
        if (!OpptySplitsBatchMode)
        {
            //See if we need to update oppty amounts (not for batch mode, only do splits in batch no oppty updates)
            List<Opportunity> toUpdate = new List<Opportunity>();
            for (Oppty opp : theMap.values())
            {
                decimal totalAmt = 0.0;
                boolean bChanged = false;
                decimal Amount_USD =  calcUSDamount (opp.amount, opp.closedate, opp.ISOcode);
                decimal License_Amount_USD =calcUSDamount (opp.licenseAmount, opp.closedate, opp.ISOcode);
                //Make sure we update only when necessary
                if (fieldChange(opp.oldBU, opp.BUs))
                    bChanged = true;
                if (fieldChange(opp.oldPF, opp.PFs))
                    bChanged = true;
                if (fieldChange(opp.oldLicenseAmt, opp.licenseAmount))
                    bChanged = true;
                if (fieldChange(opp.oldMaintAmt,opp.maintAmount))
                    bChanged = true;
                if (fieldChange(opp.oldPSOAmt, opp.psoAmount))
                    bChanged = true;
                if (fieldChange(opp.oldHardwareAmt, opp.hardwareAmount))
                    bChanged = true;
                if (fieldChange(opp.oldSubscriptionAmt, opp.subscriptionAmount))
                    bChanged = true;
                if (fieldChange(opp.oldAmt, opp.amount))
                    bChanged = true;
                if (fieldChange(opp.oldCombinedAmt, opp.combinedAmount))	//ITQTC-4872	** will have to do data conversion to populate this
                    bChanged = true;
                //Don't need to check bookings amount, is just a rollup field at the oppty header level
                
                //LDW 8/21/19 can't do this if we're changing oppty owner and oppty has no quotes.  Matt exited at the very top of this method for oppties with quotes, however
                //  I need this to process for oppties without quotes...but it can't self update if any of the amounts should happen to be off.  It will throw an error.
                if (bChanged && !OwnerChangeUtility.opptyOwnerChange)
                {
                    toUpdate.add(new opportunity( id = opp.opptyId, 
                                                 amount = opp.amount, 
                                                 Opty_Amount__c = Amount_USD,
                                                 Amount_USD__c = Amount_USD,
                                                 License_Amount_USD__c = License_Amount_USD, 
                                                 license_amount__c = opp.licenseamount, 
                                                 maintenance_amount__c = opp.maintAmount,
                                                 service_amount__c = opp.psoAmount, 
                                                 hardware_amount__c = opp.hardwareAmount,
                                                 subscription_amount__c = opp.subscriptionAmount,
                                                 license_subscription_hardware_amount__c = opp.combinedAmount,	//ITQTC-4872 ** will have to do data conversion to populate this
                                                 product_business_units2__c = String.join(new List<String>(opp.BUs), '; '),
                                                 Product_Families__c = string.join(new List<string>(opp.PFs), '; ')));
                    
                    system.debug('*** ldw opptyForecastGroup updating oppty ' + opp.opptyName);
                } 
                else
                {
                    system.debug('*** ldw opptyForecastGroup skipping oppty (no values changing) ' + opp.opptyName);
                }
            }
            
            if (toUpdate.size() > 0)
                update toUpdate;
        }
        
        if (newSplitsMap != null)
        {
            system.debug('*** ldw opptyForecastGroup newSplitsMap.size ' + newSplitsMap.size());
        
            //Insert oppty splits based on forecast groups
            insertOpptySplits(newSplitsMap);
        }
    }
    
    public static SplitInfo createProductSplit(OpportunityLineItem oli, id splitTypeId) 
    {
        if (splittypeid == null)
        {
            errorLog__c log = new errorLog__c(Description__c = 'No split type id' + oli.id, Source__c = 'OpptyForecastGroupHelper.createProductSplit (Product)',
                                              Severity__c = 'High', Source_Record_Id__c = oli.id);
            insert log;
        	return null;    
        }
        
        SplitInfo os = new SplitInfo();
        os.isProductSplit = true;
        os.isOpptyOwner = true;
        os.SplitOwnerId = oli.opportunity.ownerid;
        os.SplitTypeId = splitTypeId;
        os.OpportunityId = oli.opportunityid;  
        os.OpportunityLineId = oli.id;
        os.splitOwnerName = oli.opportunity.owner.name;
        os.splitamount = 0.00;		//Start out at 0, will get populated below	
        os.SplitPercentage = 0.00;	//Start out at 0, will get populated below	
        system.debug('*** ldw createProductSplit creating default product split ' + os);
        return os;
    }
    
    public static SplitInfo createProductSplit(Map<String, SplitInfo> newSplits, string theKey, product_sales_credit__c psc, id splitTypeId, id opptyId, id opptyLineId, decimal bookingsAmount ) {
        if (splittypeid == null)
        {
            errorLog__c log = new errorLog__c(Description__c = 'No split type id working on oppty' + opptyId, Source__c = 'OpptyForecastGroupHelper.createProductSplit (Product)',
                                              Severity__c = 'High', Source_Record_Id__c = opptyLineId);
            insert log;
        	return null;    
        }
        
        splitInfo os = new splitInfo();
        if (newSplits.containskey(theKey))
        {
            os = newSplits.get(theKey);
            system.debug('*** ldw createProductSplit have existing product split ' + os);
        }
        os.isProductSplit = true;
        os.isOpptyOwner = psc.Is_Oppty_Owner__c;
        os.SplitOwnerId = psc.Sales_Credit_User__c; 
        os.SplitTypeId = splitTypeId;
        os.OpportunityId = opptyId;  
        os.OpportunityLineId = opptyLineId;
        os.splitOwnerName = psc.sales_credit_user__r.name;
        os.splitamount = bookingsAmount; // bookings amount now not sales credit line amount
        os.SplitPercentage = psc.sales_credit_split__c;	
        
        system.debug('*** ldw createProductSplit updating split ' + os.splitId + ' for rep ' + os.splitownername + ' with pct ' + os.splitpercentage + ' and amt ' + os.splitamount);
        
        return os;
    }
    
    public static string getSplitTypeForBU(string bu) {
        //"ISM" is NOT identity and security mgmt it's information and systems mgmt.  Identity and security mgmt is One Identity (OID) 
        //  everything else (IM, DP, UEM) is ISM. 
        if (bu == SBConstants.BU_PlatformMgmt) return SBConstants.SPLIT_BOOKINGS_PM;
        if (bu == SBConstants.BU_OneIdentity) return SBConstants.SPLIT_BOOKINGS_OID;
        else return SBConstants.SPLIT_BOOKINGS_ISM;
    }
    */
    
    //BKFX-6238 - currently all the existing methods are specific to the scope of thta logic only.
    // calcUSDamount is a generic static method which returns USD equivalent of the inputs: amount, close date, ISO code
    public static decimal calcUSDamount (decimal amount, Date closedate, string ISOcode){
        Decimal usdAmount = 0;
        
        map<string,double> mapCurrency = new map<string, Double>();
		List<DatedConversionRate> lstCurrency = CachedQueryHelper.datedConversionRates;
		CurrencyHelper[] objCH = new CurrencyHelper[lstCurrency.size()];
		Integer counter = 0;
        for (DatedConversionRate ct: lstCurrency) {
            
            currencyhelper ch = new currencyhelper();
            ch.conversionRate = ct.ConversionRate;
            ch.ISOCode = ct.IsoCode;
            ch.nextStartDate = ct.NextStartDate;
            ch.startDate = ct.StartDate;
            mapCurrency.put(ct.IsoCode, ct.ConversionRate);
            
            objCH[counter++] = ch;        
		}
        Decimal divider = mapCurrency(closedate,ISOcode, objCH);
        if(amount != null && divider != 0){
            if(amount != 0 && divider > 0){
                usdAmount = amount.Divide(divider, 2, System.Roundingmode.HALF_EVEN);
            }
        }
        
        return usdAmount;
    }
    public static decimal mapCurrency(Date closedate, string ISOcode, currencyhelper[] objCH)
    {
        decimal returnValue = 1.0;
        
        if(objCH.size() >0)
        {
            for(Integer i=0; i<objCH.size(); i++)
            {
                if(closedate>= objCh[i].StartDate && closedate< objCh[i].NextStartDate && ISOcode == objCh[i].ISOCode)
                    returnValue = objCh[i].ConversionRate;
            }
        }
        
        return returnValue;
    }
    //BKFX-6238-End
    public static string getProductFamily(string productCategory)
    {
        string family = PROD_FAM_OTHER;
        if (productCategory != null && productCategory.contains('License')) family = PROD_FAM_LICENSE;
        if (productCategory != null && productCategory.contains('Maint')) family = PROD_FAM_MAINT;
        if (productCategory != null && productCategory.contains('PSO')) family = PROD_FAM_PSO;
        if (productCategory != null && productCategory.contains('Hardware')) family = PROD_FAM_HARDWARE;
        
        //KES-315 LDW 1/8/21 we have 2 new subscription values for zuora replacement
        if (productCategory != null && (productCategory.contains('Subscription') || productCategory.contains('SAAS'))) 
            family = PROD_FAM_SUBSCRIPTION;
        
        return family;
    }
    
    //ADO 17913 LDW no automatic splits creation
	/*    
    public static void clearOpptySplits(Set<Id> opptyIDs)
    {
        //Delete the product splits - can't delete the oppty owner ones, we have them and will update if necessary
        List<opportunityLineItemSplit> toDel = [SELECT Id FROM OpportunityLineItemSplit
												where opportunitylineitem.opportunityid in :opptyIds and Is_oppty_owner__c = false];
        if (toDel != null && toDel.size() > 0) 
        {
            system.debug('*** ldw clearOpptySplits deleting ' + toDel.size() + ' oppty line splits');
            delete toDel;
        	toDel.clear();        
        }
        
        //Delete the oppty splits - can't delete the "Core" one
        List<OpportunitySplit> todelete = [select id from opportunitysplit 
                                           where opportunityid in :opptyIDs and splittype.masterLabel != 'Core' and Is_oppty_owner__c = false];
        
        if (toDelete != null && toDelete.size() > 0) 
        {
	        system.debug('*** ldw clearOpptySplits deleting ' + toDelete.size() + ' oppty splits');
            delete toDelete;
        	toDelete.clear();        
        }
    }

   
    public static void determineSplit(Map<String, SplitInfo> newSplits, Opportunity_Forecast_Group__c p, id opptyId, string prodFam, Oppty tempOppty)
    {
        decimal netTotal = p.amount__c;
        id salesRep = p.sales_rep__c;
        string salesRepName = p.sales_rep__r.full_name__c;
 		string creditTeam = p.Sales_Credit_Team__c;
        
        decimal dSplitAmt = 0.0;
        
        // Get the product's amount
        if (netTotal != null)
        {
            dSplitAmt = netTotal;
        }
        
        system.debug('*** ldw determineSplit prodAmt ' + dSplitAmt);
           
        //Increment on the rep's split - either create new entry or add to existing
        //  Using key because rep can potentially have core and non-core on the same quote
        //  and those are different running totals which create different oppty split records.
        //  At this point just one for each rep, core vs. non-core.
        string theKey = salesRep + ' | ' + creditTeam;
        SplitInfo os = null;
        if (newSplits.containskey(theKey))
        {
            //update existing row in map
            os = newSplits.get(theKey);
        } 
        else
        {
            system.debug('*** ldw determineSplit new split - credit team ' + creditTeam);
            
            //create new row in map
            os = new SplitInfo();
            os.SplitOwnerId = salesRep;
            os.SplitOwnerName = salesRepName;
            os.OpportunityId = opptyId;
            os.SplitNote = '';
            
            if (creditTeam == SBConstants.SALES_CREDIT_CORE)
            {
                os.SplitTypeId = opptySplitTypes.get(SBConstants.SALES_CREDIT_CORE).id;	//Temp ID for now, will be replaced by bookings type.
                os.SplitTypeText = SBConstants.SPLIT_CORE;
            } 
            else
            {
                os.SplitTypeid = opptySplitTypes.get(SBConstants.SALES_CREDIT_NONCORE).id;
                os.SplitTypeText = SBConstants.SPLIT_NONCORE;
            }
        }
        
        system.debug('*** ldw determineSplit product family = ' + prodFam);
        
        //Bookings Amount
        decimal dBookingsSplitAmt = (p.bookings_value__c == null ? 0.0 : p.Bookings_Value__c);
		//Add on the amount
        os.SplitAmountBookings += dBookingsSplitAmt;	
        //Recalc the percentage
        if (tempOppty.bookingsAmount != 0.0) os.splitpercentageBookings = (os.SplitAmountBookings / tempOppty.bookingsamount) * 100;	// this bookings amt / total oppty bookings amt
        system.debug('*** ldw determineSplit oppty bookings Amount ' + tempOppty.bookingsAmount + ', split bookings amount ' + os.SplitAmountBookings);
        
        //Bookings Amount - by BU now
        if (p.Business_Unit__c == SBConstants.BU_PlatformMgmt) {
            //Add on the amount
            os.SplitAmountBookingsPM += dBookingsSplitAmt;	
            //Recalc the percentage
            if (tempOppty.bookingsAmount != 0.0) os.splitpercentageBookingsPM = (os.SplitAmountBookingsPM / tempOppty.bookingsamount) * 100;	// this bookings amt / total oppty bookings amt
            system.debug('*** ldw determineSplit oppty bookings Amount ' + tempOppty.bookingsAmount + ', split bookings amount (PM) ' + os.SplitAmountBookingsPM);
        } else if (p.Business_Unit__c == SBConstants.BU_OneIdentity) {
            //Add on the amount
            os.SplitAmountBookingsOID += dBookingsSplitAmt;	
            //Recalc the percentage
            if (tempOppty.bookingsAmount != 0.0) os.splitpercentageBookingsOID = (os.SplitAmountBookingsOID / tempOppty.bookingsamount) * 100;	// this bookings amt / total oppty bookings amt
            system.debug('*** ldw determineSplit oppty bookings Amount ' + tempOppty.bookingsAmount + ', split bookings amount (OID) ' + os.SplitAmountBookingsOID);
        } else {
            //Add on the amount
            os.SplitAmountBookingsISM += dBookingsSplitAmt;	
            //Recalc the percentage
            if (tempOppty.bookingsAmount != 0.0) os.splitpercentageBookingsISM = (os.SplitAmountBookingsISM / tempOppty.bookingsamount) * 100;	// this bookings amt / total oppty bookings amt
            system.debug('*** ldw determineSplit oppty bookings Amount ' + tempOppty.bookingsAmount + ', split bookings amount (ISM) ' + os.SplitAmountBookingsISM);
        }
        
        //Total line amount
        decimal newAmt = os.SplitAmount + dSplitAmt;
        os.splitAmount = newAmt;
        if (tempOppty.amount != 0.0) os.splitpercentage = (os.splitAmount / tempOppty.amount) * 100;			//ITQTC-4930 - 9/16/19 ldw - amount could be negative
		
        system.debug('*** ldw determineSplit opptyAmount ' + tempOppty.amount + ', split amount ' + os.splitAmount);

        //Maintenance 
        if (prodFam == PROD_FAM_MAINT)
        {
            newAmt = os.SplitAmountMaint + dSplitAmt;
            os.SplitAmountMaint = newAmt;
            if (tempOppty.maintAmount != 0.0) os.splitPercentageMaint = (os.SplitAmountMaint / tempOppty.maintAmount) * 100;		//ITQTC-4930 - 9/16/19 ldw - amount could be negative
            os.HasMaint = true;
        }
        
        //License - License also includes other
        //KES-316 "License" oppty split Also needs to include hardware & subscription.  PCT calculated from the "combinedAmount" not the "licenseAmount"
        else if (prodFam == PROD_FAM_LICENSE || prodFam == PROD_FAM_OTHER || prodFam == PROD_FAM_HARDWARE || prodFam == PROD_FAM_SUBSCRIPTION)
        {
            newAmt = os.SplitAmountLicense + dSplitAmt;
            os.SplitAmountLicense = newAmt;
            //if (tempOppty.licenseAmount != 0.0) os.splitPercentageLicense = (os.SplitAmountLicense / tempOppty.licenseAmount) * 100;	//ITQTC-4930 - 9/16/19 ldw - amount could be negative
            if (tempOppty.combinedAmount != 0.0) os.splitPercentageLicense = (os.SplitAmountLicense / tempOppty.combinedAmount) * 100;	
            os.HasLicense = true;
        }
        
        //PSO 
        else if (prodFam == PROD_FAM_PSO)
        {
            newAmt = os.SplitAmountPSO + dSplitAmt;
            os.SplitAmountPSO = newAmt;
            if (tempOppty.psoAmount != 0.0) os.splitPercentagePSO = (os.SplitAmountPSO / tempOppty.psoAmount) * 100;	//ITQTC-4930 - 9/16/19 ldw - amount could be negative
            os.HasPSO = true;
        }

        //Store the splits for this rep
        newSplits.put(theKey, os);
        
        system.debug('*** ldw determineSplit oppty split (' + theKey + ') ' + 
                     os.SplitOwnerName + ' | ' + 
                     os.SplitAmount + ' | ' + 
                     os.SplitAmountLicense + ' (License) | ' + 
                     os.SplitAmountMaint + ' (Maint) | ' + 
                     os.SplitAmountPSO + ' (PSO) | ' + 
                     os.SplitAmountBookings + ' (Bookings) | ' +
                     os.SplitAmountBookingsPM + ' (BookingsPM) | ' +
                     os.SplitAmountBookingsISM + ' (BookingsISM) | ' +
                     os.SplitAmountBookingsOID + ' (BookingsOID) | ' +
                     os.HasLicense + ' (has license) | ' + 
                     os.HasMaint + ' (has maint) | ' +
                     os.HasPSO + ' (has pso) | ' + 
                     os.splitpercentage + ' | ' +
                     os.splitPercentageLicense + ' | ' +
                     os.splitPercentageMaint + ' | ' +
                     os.splitPercentagePSO + ' | ' +
                     os.splitpercentageBookings + ' | ' +
                     os.splitpercentageBookingsPM + ' | ' +
                     os.splitpercentageBookingsISM + ' | ' +
                     os.splitpercentageBookingsOID + ' | ' +
                     os.splittypetext );
    }

    private static decimal roundPercent(decimal pct)
    {
        integer roundingScale = 2;
    	return pct.setScale(roundingScale, RoundingMode.HALF_UP);
    }
    
    public static void insertOpptySplits(Map<Id, Map<String, SplitInfo>> newSplitsMap)
    {
        List<OpportunitySplit> addSplits = new List<OpportunitySplit>();
		List<OpportunityLineItemSplit> addLineSplits = new List<OpportunityLineItemSplit>();
        
        ClearOpptySplits(newSplitsMap.keyset());

        //Create oppty splits for each oppty forecast group
        for (id opptyId : newSplitsMap.keyset())
        {
            Map<string, splitInfo> splits = newSplitsMap.get(opptyId);
            
            for (SplitInfo s : splits.values())
            {
                system.debug('*** ldw insertOpptySplits for ' + s.splitownername + ' IsProdSplit ' + s.IsProductSplit + ' HasProductSplits ' + s.HasProductSplits + ' splitType ' + s.SplitTypeId + ' SplitPct ' + s.SplitPercentage + ' SplitAmt ' + s.SplitAmount);
            
                if (s.SplitTypeid == opptySplitTypes.get(SBConstants.SALES_CREDIT_CORE).id)
                {
                    system.debug('*** ldw insertOpptysplits shouldnt be adding splits for Core type');
                	continue;    
                }
                
                //Product Splits are different object
                if (s.IsProductSplit)
                {
                    OpportunityLineItemSplit ols = new OpportunityLineItemSplit();
                    ols.splitPercentage = roundPercent(s.splitpercentage);
                    if (s.splitId != null)
                    {
                        ols.id = s.splitId;
                        system.debug('*** ldw insertOpptySplits have existing split ' + ols);
                    }
                    else
                    {
                        ols.splitNote = s.splitNote;
                        ols.splitOwnerId = s.splitOwnerId;
                        ols.OpportunityLineItemId = s.opportunityLineId;
                        ols.splitTypeId = s.splitTypeId;
                    }
                    system.debug('*** ldw insertOpptySplits adding product split ' + ols);
                    addLineSplits.add(ols);
                }
                else
                {
                    //Skip basic Core split, we only have non-core and BU specific ones.
                    if ( s.SplitTypeid == opptySplitTypes.get(SBConstants.SALES_CREDIT_NONCORE).id)
                    {
                        OpportunitySplit os = new OpportunitySplit();
                        os.SplitNote = s.SplitNote;
                        os.SplitOwnerId = s.SplitOwnerId; 
                        os.SplitPercentage = roundPercent(s.splitpercentage);
                        os.SplitTypeId = s.splitTypeId;
                        os.OpportunityId = s.OpportunityId;  
                        addSplits.add(os);
                        
                        system.debug('*** ldw insertOpptySplits added non-core oppty split: ' + os);
                    }
                    else
                    {
                        //Bookings Split if we have no product
                        if (!s.HasProductSplits) {
                            OpportunitySplit os = new OpportunitySplit();
                            os.SplitNote = s.SplitNote;
                            os.SplitOwnerId = s.SplitOwnerId; 
                            os.SplitPercentage = roundPercent(s.SplitPercentageBookings);
                            os.SplitTypeId = s.splitTypeId;
                            os.OpportunityId = s.OpportunityId;  
                            addSplits.add(os);
    
                            system.debug('*** ldw insertOpptySplits added bookings oppty split: ' + os);
                        } else {
                            system.debug('*** ldw insertOpptySplits do nothing');
                        }
                    }
                }
            }
        }

        List<errorlog__c> errors = new list<errorlog__c>();            

        //Insert product splits for all the oppties
        system.debug('*** ldw insertOpptySplits inserting ' + addLineSplits.size() + ' oppty product splits');
        system.debug('*** ldw insertOpptySplits inserting ' + addLineSplits);
        if (addLineSplits.size() > 0) 
        {
            //Update individually to store any errors
            Database.UpsertResult [] ret = Database.upsert(addLineSplits, false);

            for (integer i=0; i< ret.size(); i++)
            {
                if (!ret[i].isSuccess())
                {
                    for (Database.Error e : ret[i].getErrors())
                    { 
                        system.debug('*** ldw insertSplits insert product split error ' + e.getMessage());
                        string sMsg = 'Opp Line Id: ' + addLineSplits[i].opportunityLineItemId + ' / Split Id : ' + addLineSplits[i].id + ' (' + addLineSplits[i].splitPercentage + '): ' + e.getMessage();
                        
                        errorLog__c log = new errorLog__c(Description__c = sMsg, Source__c = 'OpptyForecastGroupHelper.InsertSplits (Product)',
                                                          Severity__c = 'High', Source_Record_Id__c = addLineSplits[i].opportunityLineItemId);
                        errors.add(log);                  
                    }
                }
            } 
            
            if (test.isRunningTest()) errors.add(new errorlog__c(description__c = 'this is a test'));
        }
        
        //Insert splits for all the oppties
        system.debug('*** ldw insertOpptySplits inserting ' + addSplits.size() + ' oppty splits');
        system.debug('*** ldw insertOpptySplits inserting ' + addSplits);
        if (addSplits.size() > 0) 
        {
            //Update individually to store any errors
            Database.UpsertResult [] ret = Database.upsert(addSplits, false);

            for (integer i=0; i< ret.size(); i++)
            {
                if (!ret[i].isSuccess())
                {
                    for (Database.Error e : ret[i].getErrors())
                    { 
                        system.debug('*** ldw insertSplits upsert error ' + e.getMessage());
                        string sMsg = 'Opp Id: ' + addSplits[i].opportunityId + ' / Split Id : ' + addSplits[i].id + ' (' + addSplits[i].splitPercentage + '): ' + e.getMessage();
                        
                        errorLog__c log = new errorLog__c(Description__c = sMsg, Source__c = 'OpptyForecastGroupHelper.InsertSplits',
                                                          Severity__c = 'High', Source_Record_Id__c = addSplits[i].opportunityId);
                        errors.add(log);                  
                    }
                }
            } 
            
            if (test.isRunningTest()) errors.add(new errorlog__c(description__c = 'this is a test'));
        }
    
        if (errors != null && errors.size() > 0)
        {
            system.debug('*** ldw OpptyForecastGroupHelper.insertSplits - errors ' + errors);
            
            insert errors;
        }  
        
    }   
 	*/
    
    public static boolean fieldChange(id oldStr, id newStr)
    {
        if ((oldStr == null && newStr != null) ||
            (oldStr != null && newStr == null) ||
            (oldStr != newStr))
            return true;
        else
            return false;
    }
    public static boolean fieldChange(string oldStr, string newStr)
    {
        if ((oldStr == null && newStr != null) ||
            (oldStr != null && newStr == null) ||
            (oldStr != newStr))
            return true;
        else
            return false;
    }
    public static boolean fieldChange(decimal oldVal, decimal newVal)
    {
        if ((oldVal == null && newVal != null && newVal > 0.0) ||
            (oldVal != null && oldVal > 0.0 && newVal == null) ||
            (oldVal != newVal))
            return true;
        else
            return false;
    }    
    public static boolean fieldChange(string oldVal, set<string> newVal)
    {
        if (oldVal == null || oldVal == '')
        {
            if (newVal == null || newVal.size() == 0) return false;
            else return true;
        }
        
        for (string s : newVal)
        {
            if (!oldVal.contains(s)) return true;
        }
        
        return false;
    }
    
    public class Oppty
    {
        public id opptyId				{ get; set; }
        public string opptyName			{ get; set; }
        public Date closedate			{ get; set; }
        public string ISOcode			{ get; set; }
        public decimal amount 			{ get { if (amount == null) return 0.0; else return amount; } set; }
        public decimal otherAmount 		{ get { if (otherAmount == null) return 0.0; else return otherAmount; } set; }
        public decimal licenseAmount 	{ get { if (licenseAmount == null) return 0.0; else return licenseAmount; } set; }
        public decimal maintAmount 		{ get { if (maintAmount == null) return 0.0; else return maintAmount; } set; }
        public decimal psoAmount 		{ get { if (psoAmount == null) return 0.0; else return psoAmount; } set; }
        public decimal hardwareAmount	{ get { if (hardwareAmount == null) return 0.0; else return hardwareAmount; } set; }
        public decimal subscriptionAmount	{ get { if (subscriptionAmount == null) return 0.0; else return subscriptionAmount; } set; }
        public decimal combinedAmount  	{ get { if (combinedAmount == null) return 0.0; else return combinedAmount; } set; }
        public decimal bookingsAmount 	{ get { if (bookingsAmount == null) return 0.0; else return bookingsAmount; } set; }
        public decimal bookingsAmountPM { get { if (bookingsAmountPM == null) return 0.0; else return bookingsAmountPM; } set; }
        public decimal bookingsAmountISM { get { if (bookingsAmountISM == null) return 0.0; else return bookingsAmountISM; } set; }
        public decimal bookingsAmountOID { get { if (bookingsAmountOID == null) return 0.0; else return bookingsAmountOID; } set; }
        
        public set<string> BUs 			{ get; set; }
        public set<string> PFs			{ get; set; }
        
        public string oldBU 			{ get { if (oldBU == null) return ''; else return oldBU; } set; }
        public string oldPF 			{ get { if (oldPF == null) return ''; else return oldPF; } set; }
        public decimal oldAmt 			{ get { if (oldAmt == null) return 0.0; else return oldAmt; } set; }
        public decimal oldOtherAmt 		{ get { if (oldOtherAmt == null) return 0.0; else return oldOtherAmt; } set; }
        public decimal oldLicenseAmt 	{ get { if (oldLicenseAmt == null) return 0.0; else return oldLicenseAmt; } set; }
        public decimal oldMaintAmt 		{ get { if (oldMaintAmt == null) return 0.0; else return oldMaintAmt; } set; }
        public decimal oldPSOAmt 		{ get { if (oldPSOAmt == null) return 0.0; else return oldPSOAmt; } set; }
        public decimal oldHardwareAmt	{ get { if (oldHardwareAmt == null) return 0.0; else return oldHardwareAmt; } set; }
        public decimal oldSubscriptionAmt	{ get { if (oldSubscriptionAmt == null) return 0.0; else return oldSubscriptionAmt; } set; }
        public decimal oldCombinedAmt { get { if (oldCombinedAmt == null) return 0.0; else return oldCombinedAmt; } set; }
        
        public Oppty()
        {
            opptyId = null;
            opptyName = '';
            amount = 0.0;
            otherAmount = 0.0;
            licenseAmount = 0.0;
            maintAmount = 0.0;
            psoAmount = 0.0;
            hardwareAmount = 0.0;
            subscriptionAmount = 0.0;
            combinedAmount = 0.0;
            bookingsAmount = 0.0;
            bookingsAmountPM = 0.0;
            bookingsAmountISM = 0.0;
            bookingsAmountOID = 0.0;
            ISOcode='';
            closedate=null;
            
            BUs = new set<string>();
            PFs = new set<string>();
            
            oldBU = '';
            oldPF = '';
            oldAmt = 0.0;
            oldOtherAmt = 0.0;
            oldLicenseAmt = 0.0;
            oldMaintAmt = 0.0;
            oldPSOAmt = 0.0;
            oldHardwareAmt = 0.0;
            oldSubscriptionAmt = 0.0;
            oldCombinedAmt = 0.0;	//ITQTC-4872
        }
    }

    public class CurrencyHelper {
        public string ISOCode;
        public Decimal ConversionRate;
        public Date NextStartDate;
        public Date StartDate;
    }  
    
    //ADO 17913 LDW no automatic splits creation
	/*    
    public class SplitInfo 
    {
        public id SplitId { get; set; }
        
        public decimal SplitPercentage { get; set; }
        public decimal SplitPercentageLicense { get; set; }
        public decimal SplitPercentageMaint { get; set; }
        public decimal SplitPercentagePSO { get; set; }
        public decimal SplitPercentageBookings { get; set; }
        public decimal SplitPercentageBookingsPM { get; set; }
        public decimal SplitPercentageBookingsISM { get; set; }
        public decimal SplitPercentageBookingsOID { get; set; }
        
        public decimal SplitAmount { get; set; }
        public decimal SplitAmountLicense { get; set; }
        public decimal SplitAmountMaint { get; set; }
        public decimal SplitAmountPSO { get; set; }
        public decimal SplitAmountBookings { get; set; }
        public decimal SplitAmountBookingsPM { get; set; }
        public decimal SplitAmountBookingsISM { get; set; }
        public decimal SplitAmountBookingsOID { get; set; }
        
        public string SplitNote { get; set; }
        public id OpportunityId { get; set; }
        public id OpportunityLineId { get; set; 
                                    }
        public id SplitTypeId { get; set; }
        public string SplitTypeText { get; set; }
        
        public id SplitOwnerId { get; set; }
        public string SplitOwnerName { get; set; }

        //LDW 9/16/19 ITQTC-4934 need to know when to create $0 splits based on having these amounts on forecast group
        public boolean HasLicense { get; set; }
        public boolean HasMaint { get; set; }
        public boolean HasPSO { get; set; }
        
        public boolean IsProductSplit {get; set; }
        public boolean HasProductSplits { get; set; }
        public boolean IsOpptyOwner { get; set; }
        
        public SplitInfo()
        {
            SplitId = null;
            
            SplitAmountLicense = 0.0;
            SplitAmountMaint = 0.0;
            SplitAmountPSO = 0.0;
            SplitAmount = 0.0;
            SplitAmountBookings = 0.0;
            SplitAmountBookingsPM = 0.0;
            SplitAmountBookingsISM = 0.0;
            SplitAmountBookingsOID = 0.0;
            
            SplitPercentageLicense = 0.0;
            SplitPercentageMaint = 0.0;
            SplitPercentagePSO = 0.0;
            SplitPercentage = 0.0;
            SplitPercentageBookings = 0.0;
            SplitPercentageBookingsPM = 0.0;
            SplitPercentageBookingsISM = 0.0;
            SplitPercentageBookingsOID = 0.0;
            
            SplitNote = '';
            OpportunityId = null;
			OpportunityLineId = null;
            
            SplitTypeId = null;
            SplitTypeText = '';
            SplitOwnerId = null;
            SplitOwnerName = '';

            HasLicense = false;
            HasMaint = false;
            HasPSO = false;
            IsOpptyOwner = false;
            IsProductSplit = false;
            HasProductSplits = false;
        }
    }
	*/
}