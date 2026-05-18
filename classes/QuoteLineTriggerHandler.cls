//  TEST CLASS - seems to be QuoteLineTest not QuoteLineTriggerHandler_Test
//  
public class QuoteLineTriggerHandler 
{
	public static boolean QuoteLineCreateSalesCredits = false;

    public static void handleQuoteLinePlatformEvent(map<id, set<id>> quoteLineIdMap)
    {
        system.debug('handleQuoteLinePlatformEvent: start = ' + quoteLineIdMap);
        
        map<id, sbqq__quoteline__c> quoteLines = new map<id, sbqq__quoteline__c>();
        set<id> quoteIdSet = new set<id>();
        
        for (id qId : quoteLineIdMap.keyset())
        {
            quoteIdSet.add(qId);
            for (id qlId : quoteLineIdMap.get(qId))
            {
                quoteLines.put(qlId, null);
            }
        }
        
        //Set up error handling
        QuoteLineQueueHelper.platformEventProcessing = true;
		QuoteLineQueueHelper.platformEventErrorMap = new map<id, string>();    
        for (id q : quoteIdSet)
        	QuoteLineQueueHelper.platformEventErrorMap.put(q, 'Processed Successfully (QLPE)');
        
        //Create sales credits
        createProductSalesCredits(quoteLines);
        
        if (Test.isRunningTest() && QuoteLineQueueHelper.throwTestPlatformEventError)
            throw new SBException('Test Error');
        
        //Add events to process for the successful quotes
        if (quoteIdSet != null)
        {
			QuoteLineQueueHelper.handleForecastGroupCreationAsync(quoteIdSet, 'PE-CreateSC');           
        }
    }
        
	public static void createProductSalesCredits(Map<Id, SBQQ__QuoteLine__c> triggerNew)
	{
		//Create sales credits for the quote owner, as long as the quote isn't a renewal quote or siebel migrated quote
		
		if (executionFlowUtility.SkipQuoteLineSalesCredits)
		{
			system.debug('*** ldw createProductSalesCredits, skip flag is true, leaving');
			return;
		}
		
        //Process quote lines
		List<Product_Sales_Credit__c> toInsert = new List<Product_Sales_Credit__c>();
		List<id> toAssign = new list<id>();
		set<id> quoteLinesGettingInserts = new Set<id>();
        
		id opptyID = null;  //<-- testing setting oppty owner here rather than in auto proc
		
		//LDW 9/4/20 q2c2 warranty - if the oppty "lock assignment" flag is set, we're not assigning based on engine just create another sales credit
		//      for the quote owner as we would for new business.
		for (SBQQ__QuoteLine__c ql : [select id, sbqq__quote__r.ownerid, sbqq__quote__r.currencyIsoCode, sbqq__quote__c, sbqq__quote__r.sbqq__opportunity2__r.sbqq__renewal__c, sbqq__quote__r.sbqq__opportunity2__r.lock_assignment__c, 
									  sbqq__product__r.sbqq__chargetype__c, SBQQ__HasConsumptionSchedule__c,Rebill_Product_Sales_Credit__c,Rebill_Product_Sales_Credit__r.Sales_Credit_User__c,
                                      acv_new__c, acv_upsell__c, acv_cross_sell__c, acv_price_increase__c, acv_renewal__c, sbqq__quote__r.Quote_Type__c,
                                      SBQQ__SegmentIndex__c, acv_sales_type__c
									  from SBQQ__QuoteLine__c 
									  where id in :triggerNew.keyset()
									  and sbqq__quote__r.RecordType.DeveloperName not in ('Siebel_Migrated_Quotes')])
		{
            // 19813 multi-year sales credits:  If is renewal and not multi year (not segmented or first year) 
            // If multi year (renewal or new business, doesn't matter), default sales rep to NO_SALES_CREDIT_USER.
            // 0 and 1 are first year, 2+ is segments
            
            boolean multiYear = false;
            if (ql.SBQQ__SegmentIndex__c != null && ql.SBQQ__SegmentIndex__c > 1) multiYear = true;

			//Renewal quotes get assigned - unless the lock assignment flag is set on oppty.  if locked, create sales credit from oppty owner as we do for new business
			if (!multiyear && ql.sbqq__quote__r.sbqq__opportunity2__r.sbqq__renewal__c && !ql.sbqq__quote__r.sbqq__opportunity2__r.lock_assignment__c)
			{
				system.debug('*** ldw createProductSalesCredits assign quote ' + ql.sbqq__quote__c);
				toAssign.add(ql.sbqq__quote__c);
				
				opptyId = ql.sbqq__quote__r.sbqq__opportunity2__c;  //<-- testing setting here rather than in autoproc
				system.debug('*** ldw createProductSalesCredits oppty id ' + opptyid);
			}
			else
			{
				system.debug('*** ldw createProductSalesCredits create default sales credit for quote ' + ql.sbqq__quote__c);
				String salesCreditUserId = ql.sbqq__quote__r.ownerid;
                
				if(String.isNotBlank(ql.Rebill_Product_Sales_Credit__c)){
					salesCreditUserId = ql.Rebill_Product_Sales_Credit__r.Sales_Credit_User__c;
				}

                
                if (multiYear) salesCreditUserId = TMRouting.NO_SALES_CREDIT_USER;

                //get acv types - create sales credit defaults based on which dollars are populated
				for (string a : getACVTypesFromQuoteLine(ql))
                {
                    quoteLinesGettingInserts.add(ql.id); // keep track of inserts so we can delete before create, only for the ones changing
                    
                    system.debug('*** ldw createProductSalesCredits adding new sales credit for quote line ' + ql.id + ' and acv type ' + a);
                    toInsert.add(new Product_Sales_Credit__c(Quote_Line__c = ql.id, Sales_Credit_Split__C = 100.0, 
                                                             Sales_Credit_Team__c = 'Core', Assignment_Method__c = 'System',
                                                             Quote__c = ql.sbqq__quote__c, Sales_Credit_User__c = salesCreditUserId, 
                                                             currencyIsoCode = ql.sbqq__quote__r.currencyIsoCode,
                                                             ACV_Type__c = a));
                }
            }
		}

		//Assign renewal quotes
		if (toAssign != null && toAssign.size() > 0)
		{
			system.debug('*** ldw createProductSalesCredits assign sales credits count ' + toAssign.size());
			
			// IF renewal quote creation is running, skip this.  time delayed PB will pick it up.  Else assign.
			if (executionFlowUtility.RenewalCreationIsRunning)
			{
				system.debug('*** ldw createProductSalesCredits skipping assignment, renewal creation is running');
			}
			else
			{
				doRenewalQuoteAssignments(toAssign, false);
			}
		}   

        //Insert sales credits
		if (toInsert.size() > 0)
		{
            //Get existing sales credits for these quote lines (new due to acv type ticket, something can change on a QL to make a new acv $ populate or go to 0)
            //  so no longer creating sales credits just on QL insert, now also on QL update.  Delete old and recreate
            //  #21807 have to delete and recreate
            list<Product_Sales_Credit__c> toDel = [select id, Quote__c, quote_line__c, Sales_Credit_Team__c, Sales_Credit_User__c, ACV_Type__c, sales_credit_split__c
                                                   from product_sales_credit__c
                                                   where quote_line__c in :quoteLinesGettingInserts and Sales_Credit_team__c = 'Core'];
            
            if (toDel.size() > 0)
            {
                QuoteLineCreateSalesCredits = true;	// this is preventing forecast groups from quote lines
                
                if (QuoteLineQueueHelper.platformEventProcessing)
                {
                    Database.DeleteResult[] results = Database.delete(toDel, false);
                    
                    for (Integer i = 0; i < results.size(); i++) {
                        Database.DeleteResult dr = results[i];
                        Product_Sales_Credit__c original = toDel[i];
                        
                        if (!dr.isSuccess() || QuoteLineQueueHelper.throwTestPlatformEventDMLError) {
                            // Collect all error messages for this row
                            string sMsg = 'deleteSalesCredits: Quote ' + original.Quote__c + ' Quote Line ' + original.Quote_Line__c + ' SC ID ' + original.id + ' failed ';
                            for (Database.Error err : dr.getErrors()) {
                                sMsg += '[' + err.getStatusCode() + '] ' + err.getMessage() + '; ';
                            }
                            
                            system.debug('deleteSalesCredits Error:  ' + sMsg);

                            QuoteLineQueueHelper.storePlatformError(original.quote__c, sMsg);
                        }
                    }
                } else {
                    delete toDel;
                }
                
                QuoteLineCreateSalesCredits = false;
            }
            
			//LDW ITQTC-4895 9/10/19 need to know when sales credits come from quote lines
			QuoteLineCreateSalesCredits = true;	// this is preventing forecast groups from quote lines

            if (QuoteLineQueueHelper.platformEventProcessing)
            {
                Database.SaveResult[] results = Database.insert(toInsert, false);
                
                for (Integer i = 0; i < results.size(); i++) {
                    Database.SaveResult dr = results[i];
                    Product_Sales_Credit__c original = toInsert[i];
                    
                    if (!dr.isSuccess() || QuoteLineQueueHelper.throwTestPlatformEventDMLError) {
                        // Collect all error messages for this row
                        string sMsg = 'insertSalesCredits: Quote ' + original.Quote__c + ' Quote Line ' + original.Quote_Line__c + ' SC ID ' + original.id + ' failed ';
                        for (Database.Error err : dr.getErrors()) {
                            sMsg += '[' + err.getStatusCode() + '] ' + err.getMessage() + '; ';
                        }
                        
                        system.debug('insertSalesCredits Error:  ' + sMsg);
                        
                        QuoteLineQueueHelper.storePlatformError(original.quote__c, sMsg);
                    }
                }
            } else {
                insert toInsert;
            }
            
			QuoteLineCreateSalesCredits = false;
		}
	}
	
    // #18639 sales credits by acv type
    public static set<string> getACVTypesFromQuoteLine(sbqq__quoteline__c ql)
    {
        set<string> acvTypes = new set<string>();
        if ((ql.ACV_New__c ?? 0) != 0) acvTypes.add('New');
        if ((ql.ACV_Upsell__c ?? 0) != 0) acvTypes.add('Upsell');
        if ((ql.ACV_Cross_Sell__c ?? 0) != 0) acvTypes.add('Cross Sell');
        if ((ql.ACV_Price_Increase__c ?? 0) != 0) acvTypes.add('Price Increase');
        if ((ql.ACV_Renewal__c ?? 0) != 0) acvTypes.add('Renewal');
        
        //Provide a default so we have at least one credit per line even if zero.
        if (acvTypes.size() == 0)
        {
            //Take from ACV Sales Type first
            if (!string.isblank(ql.acv_sales_type__c))
                acvTypes.add(ql.ACV_Sales_Type__c);
            else if (ql.sbqq__quote__r.Quote_Type__c == 'Existing Business')
                acvTypes.add('Renewal');
            else
                acvTypes.add('New');
        }
            
        return acvTypes;
	}
    
    @invocableMethod(label='Refresh Renewal Quote Sales Credits') // Called from CPQ Quote Renewal Assignment Wait Step
	public static void refreshRenewalQuoteSalesCredits(List<id> quoteIdSet)
	{
		system.debug('*** ldw refreshRenewalQuoteSalesCredits - ' + quoteIdSet);
		
        executionFlowutility.RenewalCreationIsRunning = true;
		doRenewalQuoteAssignments(quoteIdSet, true);
	}
	
	@future //Errors here can't prevent the creation of the renewal oppty, doesn't look like it's called though
	public static void assignRenewalSalesCredits(List<Id> quoteIdSet)
	{
		executionFlowutility.RenewalCreationIsRunning = true;		
        doRenewalQuoteAssignments(quoteIdSet, true);
	}

	public static void doRenewalQuoteAssignments(List<id> quoteIdList, boolean realtime)
	{
		system.debug('*** ldw doRenewalQuoteAssignments ' + quoteIdList);
		
		if (quoteIdList == null || quoteIdList.size() == 0) return;
		
		List<Product_Sales_Credit__c> toInsert = new List<Product_Sales_Credit__c>();
		map<string, Product_Sales_Credit__c> toDeleteMap = new map<string, Product_Sales_Credit__c>();
        set<id> quoteLinesGettingInserts = new Set<id>();
        
		//LDW 12/7/20 kestrel - modifying code to handle multiple quotes, changing from set of line ids to map by quote id
		map<id, set<id>> termSubSaaS = new map<id,set<id>>();
		map<id, set<id>> nottermSubSaaS = new map<id, set<id>>();
		
		List<sbqq__quoteline__c> allLines = new list<sbqq__quoteline__c>();
		List<sbqq__quoteline__c> toAssign = new LIst<sbqq__quoteline__c>();
		List<sbqq__quoteline__c> fieldRepList = new List<sbqq__quoteline__c>();
		
		//LDW 9/4/20 q2c2 warranty - skip assignment if the oppty assignment is locked (manual transfers)
		//KES-348 - sales credit "sales comp type" determined by product attributes
		//LDW 2/21/2021 KES-582 - one SAAS product line doesn't behave as term, so make an exception.  This same code exists in Product Sales Credit Trigger Handler
		//  for forecast group assignment.  Fix in both places.
		for (sbqq__quoteline__c qli : [select id, sbqq__quote__r.currencyIsoCode, sbqq__quote__c, sbqq__product__r.productcode, 
										sbqq__product__r.Product_Type2__c, sbqq__product__r.product_group__c,
									   sbqq__quote__r.sbqq__opportunity2__r.sbqq__renewedcontract__r.SBQQ__RenewalOwner__c,
									   sbqq__product__r.sbqq__chargetype__c, SBQQ__HasConsumptionSchedule__c,
									   sbqq__quote__r.SBQQ__Account__c, sbqq__product__r.product_hierarchy__r.assignment_sales_team__r.name,
									   sbqq__product__r.product_business_unit__c,
									   sbqq__quote__r.sbqq__account__r.country__r.Global_Geographic_Region__c,
									   sbqq__quote__r.sbqq__account__r.US_Federal__c,
                                       acv_new__c, acv_upsell__c, acv_cross_sell__c, acv_price_increase__c, acv_renewal__c, sbqq__quote__r.Quote_Type__c,
                                       SBQQ__SegmentIndex__c, acv_sales_type__c
									  from SBQQ__QuoteLine__c 
									  where sbqq__quote__c in :quoteIdList
									  and sbqq__quote__r.sbqq__opportunity2__r.lock_assignment__c = false])
		{
			string productCode = qli.sbqq__product__r.productcode != null ? qli.sbqq__product__r.productcode : '';
			string productType = qli.sbqq__product__r.product_type2__c != null ? qli.sbqq__product__r.product_Type2__c : '';
			string productGroup = qli.sbqq__product__r.product_group__c != null ? qli.sbqq__product__r.product_group__c : '';
			
			//LDW 2/21/2021 KES-582 - one SAAS product line doesn't behave as term, so make an exception.  This same code exists in Quote Line Trigger Handler
			//  for quote line assignment.  Fix in both places.
			if (RenewalAssignmentHandler.isTermSubSaaSProduct(productGroup, productType))
			{
				system.debug('*** ldw doRenewalQuoteAssignments adding product ' + productCode + ' for quote ' + qli.sbqq__quote__c + ' with type ' + productType + ' to the termSubSaaS set');
				if (!termSubSaas.containskey(qli.sbqq__quote__c))
					termSubSaas.put(qli.sbqq__quote__c, new set<id>());
				
				termSubSaaS.get(qli.sbqq__quote__c).add(qli.sbqq__quote__c);
			}
			else
			{
				system.debug('*** ldw doRenewalQuoteAssignments adding product ' + productCode + ' for quote ' + qli.sbqq__quote__c + ' with type ' + productType + ' to the notTermSubSaaS set');
				if (!notTermSubSaaS.containskey(qli.sbqq__quote__c))
					notTermSubSaaS.put(qli.sbqq__quote__c, new set<id>());
				
				notTermSubSaaS.get(qli.sbqq__quote__c).add(qli.sbqq__quote__c);
			}
			allLines.add(qli);
		}
		
		if (allLines == null || allLines.size() == 0)
		{
		  system.debug('*** ldw retrning, nothing to assign');
			return;
		}
		
		for (sbqq__quoteline__c qli : allLines)
		{
			set<id> termSubSaaSLines = termSubSaas.get(qli.sbqq__quote__c);
			set<id> nonTermSubSaaSLines = notTermSubSaaS.get(qli.sbqq__quote__c);
			
            // 19813 multi-year sales credits:  If is renewal and not multi year (not segmented or first year) 
            // If multi year (renewal or new business, doesn't matter), default sales rep to NO_SALES_CREDIT_USER.
            // Pass them through to the field rep assignment but overwrite the user in that loop. 0 and 1 are first year, 2+ is segments
            
            boolean multiYear = false;
            if (qli.SBQQ__SegmentIndex__c != null && qli.SBQQ__SegmentIndex__c > 1) multiYear = true;

            if (multiYear) {
				system.debug('*** ldw doRenewalQuoteAssignments adding to noSalesCredit list');
                fieldRepList.add(qli);
            }
            
			else if (RenewalAssignmentHandler.isContractRepAssignment(qli.sbqq__quote__c, termSubSaaSLines, nonTermSubSaaSLines,
						qli.sbqq__product__r.product_business_unit__c, qli.sbqq__quote__r.sbqq__account__r.country__r.Global_Geographic_Region__c, 
						qli.sbqq__product__r.product_group__c, qli.sbqq__product__r.Product_Type2__c, qli.sbqq__quote__r.sbqq__account__r.US_Federal__c))  {
				system.debug('*** ldw doRenewalQuoteAssignments adding to field rep list');
				
				//Quotes with only term / sub / saas go to the field rep (the contract rep)
				fieldRepList.add(qli);
			}
			else {
				system.debug('*** ldw doRenewalQuoteAssignments adding to assignment list');
				
				//Any other combo of products goes to the renewal rep (the assignment engine)
				toAssign.add(qli);
			}
		}
		
		map<id, TMRouting_Helper.assignee> assigned = new map<id, TMRouting_Helper.assignee>();
		if (toAssign != null && toAssign.size() > 0)
		{
			assigned = RenewalAssignmentHandler.doRenewalQuoteAssignment(toAssign);
		}

		system.debug('*** ldw doRenewalQuoteAssignments: after assignment: ' + assigned);

		//Map the owner from the SRC and oppty territory
		map<id, id> quoteOwner = new map<id, id>();
		map<id, id> quoteTerritory = new map<id, id>();

		if (assigned != null && assigned.size() > 0)
		{
			for (sbqq__quoteline__c ql : toAssign)
			{
				TMRouting_Helper.assignee obj = assigned.get(ql.id);
				system.debug('*** ldw working on assignee ' + obj);

				string comment = ql.sbqq__product__r.productcode + '=' + obj.assignmentMsg;
				id repId = obj.assignedOwnerId;

				system.debug('*** ldw doRenewalQuoteAssignments 1 - Renewal rep is ' + obj.assignedOwnerId + ' and assigned territory is ' + obj.assignedTerritory);
				
                //get acv types - create sales credit defaults based on which dollars are populated
				for (string a : getACVTypesFromQuoteLine(ql))
                {
                    quoteLinesGettingInserts.add(ql.id); // keep track of inserts so we can delete before create, only for the ones changing
                    
                    system.debug('*** ldw doRenewalQuoteAssignments adding new sales credit for quote line ' + ql.id + ' and acv type ' + a);
                    toInsert.add(new Product_Sales_Credit__c(Quote_Line__c = ql.id, Sales_Credit_Split__C = 100.0, 
                                                             Sales_Credit_Team__C = 'Core', Assignment_Method__c = 'System',
                                                             Quote__c = ql.sbqq__quote__c, Sales_Credit_User__c = repId,
                                                             currencyIsoCode = ql.sbqq__quote__r.currencyIsoCode, comments__c = comment,
                                                             ACV_Type__c = a));                        
                }
                
				//Store the rep as the quote owner
				quoteOwner.put(ql.sbqq__quote__c, repId);
				quoteTerritory.put(ql.sbqq__quote__c, obj.assignedTerritoryId); //we don't have a territory on a quote
			}
		}
		
		//Do field rep assignment
		if (fieldReplist != null && fieldReplist.size() > 0)
		{
			for (sbqq__quoteline__c ql : fieldRepList)
			{
				id repId = TMRouting.NO_SALES_CREDIT_USER;
				string comment = 'No Renewal Owner on the Contract';
				
                // 19813 multi-year sales credits, 0 and 1 are first year, 2+ is segments
                boolean multiYear = false;
                if (ql.SBQQ__SegmentIndex__c != null && ql.SBQQ__SegmentIndex__c > 1) multiYear = true;

                if (multiYear) { 
					system.debug('*** ldw doRenewalQuoteAssignments multi year rep is NSC NSC');
                    repId = TMRouting.NO_SALES_CREDIT_USER;
                    comment = 'Multi Year - subsequent years are No Sales Credit';
                }
				else if (ql.sbqq__quote__r.sbqq__opportunity2__r.sbqq__renewedcontract__r.sbqq__renewalOwner__c != null)
				{
					system.debug('*** ldw doRenewalQuoteAssignments field rep assignment using renewal owner ' + ql.sbqq__quote__r.sbqq__opportunity2__r.sbqq__renewedcontract__r.sbqq__renewalOwner__c);
					repId = ql.sbqq__quote__r.sbqq__opportunity2__r.sbqq__renewedcontract__r.sbqq__renewalOwner__c;
					comment = '';
				}
				
				//get acv types - create sales credit defaults based on which dollars are populated
				for (string a : getACVTypesFromQuoteLine(ql))
                {
                    quoteLinesGettingInserts.add(ql.id); // keep track of inserts so we can delete before create, only for the ones changing
                    
                    system.debug('*** ldw doRenewalQuoteAssignments field rep assignment adding new sales credit for quote line ' + ql.id + ' and acv type ' + a);
                    toInsert.add(new Product_Sales_Credit__c(Quote_Line__c = ql.id, Sales_Credit_Split__C = 100.0, 
                                                             Sales_Credit_Team__C = 'Core', Assignment_Method__c = 'System',
                                                             Quote__c = ql.sbqq__quote__c, Sales_Credit_User__c = repId, 
                                                             currencyIsoCode = ql.sbqq__quote__r.currencyIsoCode, comments__c = comment,
                                                             ACV_Type__c = a));              
                }
                
				//Store the rep as the quote owner
				quoteOwner.put(ql.sbqq__quote__c, repId);
			}
		}
		
		//Insert sales credits
		if (toInsert.size() > 0)
		{
			//Want to recalc oppty splits at the end, not as each line is added / updated
			ProductSalesCreditTriggerHelper.bStopSingleProcessing = true;
			
            //Get existing sales credits for these quote lines (new due to acv type ticket, something can change on a QL to make a new acv $ populate or go to 0)
            //  so no longer creating sales credits just on QL insert, now also on QL update.  Delete old and recreate
            //  #21807 have to delete and recreate
            list<Product_Sales_Credit__c> toDel = [select id, quote__c, quote_line__c, Sales_Credit_Team__c, Sales_Credit_User__c, ACV_Type__c, sales_credit_split__c
                                                   from product_sales_credit__c
                                                   where quote_line__c in :quoteLinesGettingInserts and Sales_Credit_team__c = 'Core'];
            
            if (toDel.size() > 0)
            {
                QuoteLineCreateSalesCredits = true;	// this is preventing forecast groups from quote lines

                if (QuoteLineQueueHelper.platformEventProcessing)
                {
                    Database.DeleteResult[] results = Database.delete(toDel, false);
                    
                    for (Integer i = 0; i < results.size(); i++) {
                        Database.DeleteResult dr = results[i];
                        Product_Sales_Credit__c original = toDel[i];
                        
                        if (!dr.isSuccess() || QuoteLineQueueHelper.throwTestPlatformEventDMLError) {
                            // Collect all error messages for this row
                            string sMsg = 'deleteSalesCredits_renewal: Quote ' + original.Quote__c + ' Quote Line ' + original.Quote_Line__c + ' SC ID ' + original.id + ' failed ';
                            for (Database.Error err : dr.getErrors()) {
                                sMsg += '[' + err.getStatusCode() + '] ' + err.getMessage() + '; ';
                            }
                            
                            system.debug('deleteSalesCredits_renewal Error:  ' + sMsg);
                            
                            QuoteLineQueueHelper.storePlatformError(original.quote__c, sMsg);
                        }
                    }
                } else {
                    delete toDel;
                }
                
                QuoteLineCreateSalesCredits = false;
            }
			
            system.debug('*** ldw doRenewalQuoteAssignments inserting sales credits');
            QuoteLineCreateSalesCredits = true;
            
            if (QuoteLineQueueHelper.platformEventProcessing)
            {
                Database.SaveResult[] results = Database.insert(toInsert, false);
                
                for (Integer i = 0; i < results.size(); i++) {
                    Database.SaveResult dr = results[i];
                    Product_Sales_Credit__c original = toInsert[i];
                    
                    if (!dr.isSuccess() || QuoteLineQueueHelper.throwTestPlatformEventDMLError) {
                        // Collect all error messages for this row
                        string sMsg = 'insertSalesCredits_renewal: Quote ' + original.Quote__c + ' Quote Line ' + original.Quote_Line__c + ' SC ID ' + original.id + ' failed ';
                        for (Database.Error err : dr.getErrors()) {
                            sMsg += '[' + err.getStatusCode() + '] ' + err.getMessage() + '; ';
                        }

                        system.debug('insertSalesCredits_renewal Error:  ' + sMsg);                        
                        
                        QuoteLineQueueHelper.storePlatformError(original.quote__c, sMsg);
                    }
                }
            } else {
                insert toInsert;
            }
            
            QuoteLineCreateSalesCredits = false;
			
            //19263 publish this to a PE to process separately
			//ProductSalesCreditTriggerHelper.bDoBulkProcessing = true;
			//ProductSalesCreditTriggerHelper.processSalesCredits(quoteIdList); <-- call PE Instead
			set<id> theIds = new set<id>();
            theIds.addall(quoteIdList);
			QuoteLineQueueHelper.handleForecastGroupCreationAsync(theIds, 'PE-CreateSCRenew');
		}

		//Update the quote owner
		if (quoteOwner != null && quoteOwner.size() > 0)
		{
			system.debug('*** ldw doRenewalQuoteAssignments setting quote owner');
			
			List<SBQQ__Quote__c> toUpd = new list<SBQQ__Quote__c>();
			for (id q : quoteOwner.keyset())
			{
				toUpd.add(new SBQQ__Quote__c(id = q, ownerid = quoteOwner.get(q)));
			}

            if (QuoteLineQueueHelper.platformEventProcessing)
            {
                Database.SaveResult[] results = Database.update(toUpd, false);
                
                for (Integer i = 0; i < results.size(); i++) {
                    Database.SaveResult dr = results[i];
                    sbqq__quote__c original = toUpd[i];
                    
                    if (!dr.isSuccess() || QuoteLineQueueHelper.throwTestPlatformEventDMLError) {
                        // Collect all error messages for this row
                        string sMsg = 'updateQuoteOwner_renewal: Quote ' + original.Id + ' failed ';
                        for (Database.Error err : dr.getErrors()) {
                            sMsg += '[' + err.getStatusCode() + '] ' + err.getMessage() + '; ';
                        }
                        
                        system.debug('updateQuoteOwner Error:  ' + sMsg);
                        
                        QuoteLineQueueHelper.storePlatformError(original.Id, sMsg);
                    }
                }
            } else {
                update toUpd;
            }
		}

	}
   
}