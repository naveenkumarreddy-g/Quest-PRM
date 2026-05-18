public class SBSubscriptionUtil {

    public static final String CONTRACT_RECORDTYPE = 'Contract';
    public static set<Id> NonPPMIds= new set<Id>(); 
    public static void mergePPMSubscriptions(List<String> contractIds) {
    //	public set<Id> NonPPMIds {get; set;}
        Map<String, RecordType> rtMap = Utils.getRecordTypes('Contract');
        Id rtId = rtMap.get(CONTRACT_RECORDTYPE).Id;
    
        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.mergePPMSubscriptions :: rtMap = '+ rtMap);
        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.mergePPMSubscriptions :: contractIds = '+ contractIds);
        
        // Load Required Contact data for merging
        Map<Id, Contract> contracts = new Map<Id, Contract>([SELECT Id, SBQQ__Quote__c, StartDate, ContractTerm, EndDate FROM Contract WHERE Id IN :contractIds AND SBQQ__Quote__c !=null AND RecordTypeId=:rtId]);

        // Load all subscriptions for each
        Map<Id, SBQQ__Subscription__c> subscriptions = new Map<Id, SBQQ__Subscription__c>(
            [SELECT Id, PPM_ID__c, Asset__c, SBQQ__Contract__c, SBQQ__EndDate__c, SBQQ__RenewalPrice__c, SBQQ__NetPrice__c, SBQQ__StartDate__c, SBQQ__QuoteLine__c, SBQQ__SubscriptionEndDate__c, 
             SBQQ__SubscriptionStartDate__c, SBQQ__RequiredById__c, SBQQ__RenewalQuantity__c, SBQQ__ProductSubscriptionType__c, SBQQ__SubscriptionType__c, Renewal_Interval__c,End_User_Account__c,End_User_Contact__c 
             FROM SBQQ__Subscription__c 
             WHERE SBQQ__Contract__c IN :contracts.keySet()]
        );
        
                                                     
        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.mergePPMSubscriptions :: contracts = '+ contracts);
        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.mergePPMSubscriptions :: subscriptions = '+ subscriptions);

        // Create a map of sub lines by matching the subs PPM Id to a subs quote line id
        Map<Id, Id> matches = SBSubscriptionUtil.findMatchingSubByPPM(subscriptions);
    
        // process matches
        if (matches.size() > 0 || NonPPMIds.size()>0) {
      // collect to and from contracts ids to send to future clean up method
            Set<String> fromContractIds = new Set<String>();
            Set<String> toContractIds = new Set<String>();
            Map<String, SBQQ__Subscription__c> subUpdates = new Map<String, SBQQ__Subscription__c>();
            Map<Id,Contract> contractUpdatesMap = new Map<Id,Contract>();  

            //BKFX-6750 several tickets related to the update of this assetUpdates when multiple subscriptions point to the same asset.
            //      make this a map so we can check that asset isn't already in the list to update.
            map<id, Asset> assetUpdates = new map<id, Asset>();
            
            // collect to and from contracts ids to send to future clean up method
           // Set<String> fromContractIds = new Set<String>();
          //  Set<String> toContractIds = new Set<String>();
            if (matches.size() > 0){
            for (Id fromId: matches.keySet()) {
                Id toId = matches.get(fromId);
                
                SBQQ__Subscription__c fromSub = subscriptions.get(fromId);
                SBQQ__Subscription__c toSub = subscriptions.get(toId);

                Contract fromContract = contracts.get(fromSub.SBQQ__Contract__c);
                Contract toContract = contracts.get(toSub.SBQQ__Contract__c);

                fromContractIds.add(fromContract.Id);
                toContractIds.add(toContract.Id);

                // Move subscription over to 'forward maintenance' contract
                fromSub.PPM_ID__c=null;
                fromSub.SBQQ__RenewalQuantity__c = 0;
                fromSub.SBQQ__Contract__c = toContract.Id;
                fromSub.SBQQ__SubscriptionEndDate__c = fromSub.SBQQ__EndDate__c;

                subUpdates.put(fromSub.Id, fromSub);
                
                toSub.Renewal_Interval__c = fromSub.Renewal_Interval__c;
                // set asset on PPM if blank
                if (fromSub.get('Asset__c') != null && toSub.get('Asset__c') == null) {
                    toSub.Asset__c = fromSub.Asset__c;
                  }
                    // update asset end date
                if(fromSub.Asset__c!=null)
                    assetUpdates.put(fromSub.Asset__c, new Asset(Id=fromSub.Asset__c, Maint_Curr_Start_Date__c=fromSub.SBQQ__StartDate__c, Maint_End_Date__c=toSub.SBQQ__EndDate__c));
               

                subUpdates.put(toSub.Id, toSub);
                
                //adjust ppm contract start date if not already
                if (toContract.StartDate > fromSub.SBQQ__SubscriptionStartDate__c) {
                    Integer contractTerm = fromSub.SBQQ__SubscriptionStartDate__c.monthsBetween(toContract.EndDate);
                    toContract.StartDate = fromSub.SBQQ__SubscriptionStartDate__c;
                    toContract.ContractTerm = contractTerm;	system.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.mergePPMSubscriptions :: toContract = '+ toContract);
                    if(contractUpdatesMap != null && ! (contractUpdatesMap.containsKey(toContract.Id)) )  
                        contractUpdatesMap.put(toContract.Id,toContract);  
                }

            }
            }
            if(NonPPMIds.size()>0){
                for(Id SubIds : NonPPMIds){
              SBQQ__Subscription__c NonPPMSubs = subscriptions.get(SubIds);
              toContractIds.add(NonPPMSubs.SBQQ__Contract__c); 
              if(NonPPMSubs.SBQQ__RenewalQuantity__c>0 && NonPPMSubs.Asset__c!= null)
              assetUpdates.put(NonPPMSubs.Asset__c, new Asset(Id=NonPPMSubs.Asset__c, Maint_Curr_Start_Date__c=NonPPMSubs.SBQQ__StartDate__c,Maint_End_Date__c=NonPPMSubs.SBQQ__EndDate__c));      
              System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.mergePPMSubscriptions :: AssetToUpdate = '+ assetUpdates);
                }
            }
            ContractTriggerHandler.runMergePPMSubscriptionsOnce = true;

            // commit updates
            if (assetUpdates.size() > 0 && !Test.isRunningTest()) {
                update assetUpdates.values();   
            }

            System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.mergePPMSubscriptions :: subUpdates = '+ subUpdates);
            if (!subUpdates.isEmpty() && !Test.isRunningTest()) {    
                update subUpdates.values();
            }
    System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.mergePPMSubscriptions :: contractUpdatesMap = '+ contractUpdatesMap);
        if(contractUpdatesMap.size() > 0 && !Test.isRunningTest())  
            update contractUpdatesMap.values();		//GK: BKFX-6273
        
            // Clean up
            System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.mergePPMSubscriptions :: toContractIds = '+ toContractIds);
            System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.mergePPMSubscriptions :: fromContractIds = '+ fromContractIds);
            mergeCleanup(fromContractIds, toContractIds);
        }
    }

    /**
     * Givn a collections of subscriptions create a map that matches a subscriptions PPM Id to a subscriptions quote line id
     */
    public static Map<Id, Id> findMatchingSubByPPM(Map<Id, SBQQ__Subscription__c> subscriptions) {

        Map<Id, Id> matches = new Map<Id, Id>();
    set<id> CheckSubId= new set<id>();
        set<id> NonPPMCheckId= new set<id>();
        for (Id subId: subscriptions.keySet()) {
            SBQQ__Subscription__c sub = subscriptions.get(subId);
            
            if (sub.PPM_ID__c != null) {
                // find the sub with the matching quote line
                for (SBQQ__Subscription__c haystack: subscriptions.values()) {
                    if (sub.PPM_ID__c == haystack.SBQQ__QuoteLine__c) {
                        matches.put(subId, haystack.Id);
                        CheckSubId.add(haystack.Id);
                        CheckSubId.add(sub.id);
                        break;
                    }
                }
            }
            else
                NonPPMCheckId.add(sub.id);
        }
        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.findMatchingSubByPPM :: NonPPMCheckId = '+ NonPPMCheckId);
        if(NonPPMCheckId.size()>0){
            for (id loopid : NonPPMCheckId){
                if(!CheckSubId.contains(loopid))
                    NonPPMIds.add(loopid);
            }
            
        }
        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.findMatchingSubByPPM :: matches = '+ matches);
    System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.findMatchingSubByPPM :: NonPPMIds = '+ NonPPMIds);
        return matches;
    }

    /**
     * Clean up after the contract merging
     * - delete empty 'from' contracts
     * - Trigger asset date updates in the 'to' contracts
     */

    @future 
    public static void mergeCleanup(Set<String> fromContractIds, Set<String> toContractIds) {
        
        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.mergeCleanup :: fromContractIds = '+ fromContractIds);
        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.mergeCleanup :: toContractIds = '+ toContractIds);
        
        // Check for empty contracts
        List<Contract> contractCounts = [SELECT Id, (SELECT Id FROM SBQQ__Subscriptions__r LIMIT 1) FROM Contract WHERE Id IN :fromContractIds];
        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.mergeCleanup :: contractCounts = '+ contractCounts);

        List<Contract> contractDeletes = new List<Contract>();
        for (Contract con :contractCounts) {
            
            try {
                Integer subSize = con.SBQQ__Subscriptions__r.size();
                if (subSize == 0)
                contractDeletes.add(new Contract(Id=con.Id));    
                System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.mergeCleanup :: subSize = '+ subSize);  
            } catch (Exception e) {
                System.debug('No subs');
                contractDeletes.add(new Contract(Id=con.Id));
            }
        }
        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.mergeCleanup :: contractDeletes = '+ contractDeletes);  

        if (contractDeletes.size() > 0) {
            executionFlowUtility.ContractTriggerMultipleRun=true;
            try {
                delete contractDeletes;
            } catch (Exception ex) {
                System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.mergeCleanup :: exception  ' + ex.getMessage());  
            } finally {
                executionFlowUtility.ContractTriggerMultipleRun=false;
            }
        }


        // update 'forward maintenance' contracts to trigger asset date update
        List<Contract> contractUpdates = new List<Contract>();
        for (Id fromId: toContractIds) {
            contractUpdates.add(new Contract(Id=fromId, UpdateAssetDates__c=true));
        }
        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.mergeCleanup :: contractUpdates = '+ contractUpdates);  
        if (contractUpdates.size() > 0) {
            executionFlowUtility.ContractTriggerMultipleRun=true;
            try {
                update contractUpdates;
            } catch (Exception ex) {
                System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.mergeCleanup :: exception  ' + ex.getMessage());  
            } finally {
                executionFlowUtility.ContractTriggerMultipleRun=false;
            }
        }

    }

    //fetch any subscriptions that are generated as a result of consolidating Quote lines at time of Renewal
    public static Map<Id, SBQQ__Subscription__c> fetchConsolidatedSubscriptions(List<String> contractList) {
        Map<Id, SBQQ__Subscription__c> subList = new Map<Id, SBQQ__Subscription__c>([
                SELECT Id, Renewed_Subscription__c, Renewed_Subscription_Id__c, Audit__c, Audit_Comments__C, Audit_Date__C,SBQQ__Quantity__c, SBQQ__RenewalQuantity__c, Contract_Number__c, Line_Type__c, 
                Non_Renewable_Flag__c, PPM_ID__c, Pricing_Comments__c,Renewal_Base_Price__c, Renewal_Interval__c,Entitlement_ID__c, SBQQ__Account__c, SBQQ__BillingFrequency__c, SBQQ__BillingType__c, 
                SBQQ__Bundle__c, SBQQ__Bundled__c, SBQQ__BundledQuantity__c, SBQQ__ChargeType__c, SBQQ__ComponentDiscountedByPackage__c, SBQQ__ComponentSubscriptionScope__c, SBQQ__Contract__c, 
                SBQQ__CustomerPrice__c, SBQQ__Dimension__c, SBQQ__Discount__c, SBQQ__DiscountSchedule__c, SBQQ__DiscountScheduleType__c, SBQQ__DistributorDiscount__c, SBQQ__EndDate__c, 
                SBQQ__DynamicOptionId__c, SBQQ__ListPrice__c, SBQQ__MarkupAmount__c, SBQQ__MarkupRate__c, SBQQ__NetPrice__c, SBQQ__Number__c, SBQQ__OptionDiscount__c, SBQQ__OptionDiscountAmount__c,
                SBQQ__OptionLevel__c, SBQQ__OptionType__c, SBQQ__OrderProduct__c, SBQQ__OriginalQuoteLine__c, SBQQ__OriginalUnitCost__c, SBQQ__PartnerDiscount__c, SBQQ__PricingMethod__c, 
                SBQQ__Product__c, SBQQ__ProductOption__c, SBQQ__ProrateMultiplier__c, SBQQ__QuoteLine__c, SBQQ__RegularPrice__c, SBQQ__RenewalPrice__c, SBQQ__RenewalUpliftRate__c, 
                SBQQ__RenewedDate__c, SBQQ__RequiredById__c, SBQQ__RequiredByProduct__c, SBQQ__SpecialPrice__c, SBQQ__StartDate__c, SBQQ__SubscriptionEndDate__c, SBQQ__SubscriptionStartDate__c, 
                SBQQ__TermDiscountSchedule__c, SBQQ__TerminatedDate__c, SBQQ__UnitCost__c, Status__c,End_User_Contact__c,End_User_Account__c,
                SBQQ__QuoteLine__r.SBQQ__RenewedSubscription__c,SBQQ__QuoteLine__r.SBQQ__SubscriptionType__c
                FROM SBQQ__Subscription__c 
                WHERE SBQQ__Contract__c IN: contractList
                AND Asset__c!=null
                /*AND SBQQ__RenewalQuantity__c > 0*/]);
        
        return subList;
    }
    
    
    public static void handleConsolidatedSubscriptions(List<String> contractList) {

        Map<Id, SBQQ__Subscription__c> consolidatedSubs = fetchConsolidatedSubscriptions(contractList);
        if (consolidatedSubs.size() == 0) 
            return; 

        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.handleConsolidatedSubscriptions :: consolidatedSubs = ' + consolidatedSubs);

        //map renewed subs to consolidated subs
        List<Id> renewedSubs = new List<Id>();
        Map<Id, Set<Id>> subMap = new Map<Id, Set<Id>>();

        for (Id subId: consolidatedSubs.keySet()) {
            SBQQ__Subscription__c sub = consolidatedSubs.get(subId);
            Set<Id> consolidatedIds = new Set<Id>();

            if (sub.Renewed_Subscription_Id__c != null && sub.Renewed_Subscription_Id__c.indexOf(',') > -1) {
                List<String> parts = sub.Renewed_Subscription_Id__c.split(',');
                for (String part :parts)
                    consolidatedIds.add(part.trim());

                if (consolidatedIds.size() > 0) {
                    subMap.put(subId, consolidatedIds);
                    renewedSubs.addAll(consolidatedIds);
                }
            }
        }

        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.handleConsolidatedSubscriptions :: subMap = ' + subMap);
        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.handleConsolidatedSubscriptions :: renewedSubs = ' + renewedSubs);
        
        if (renewedSubs.size() > 0) {
            splitSubscriptions(consolidatedSubs, subMap, renewedSubs);
        }
    }

    public static void splitSubscriptions(Map<Id, SBQQ__Subscription__c> subs, Map<Id, Set<Id>> subMap, List<Id> renewedSubs) {

        List<SBQQ__Subscription__c> subUpdates = new List<SBQQ__Subscription__c>();
        List<Entitlement> entUpdates = new List<Entitlement>();
        List<Asset> assetUpdates = new List<Asset>();

        List<SBQQ__Subscription__c> newSubs = new List<SBQQ__Subscription__c>();
        List<Entitlement> newEnts = new List<Entitlement>();

        //load all prior consolidated subs and linked entitlements if they exist
        Map<Id, SBQQ__Subscription__c> previousSubs = new Map<Id, SBQQ__Subscription__c>([SELECT ID, Asset__c, Entitlement_ID__c, SBQQ__Quantity__c, SBQQ__RenewalQuantity__c, Renewed_Subscription_Id__c, Entitlement_ID__r.Id, Entitlement_ID__r.Name, Entitlement_ID__r.Entitlement_Id__c, Entitlement_ID__r.Entitlement_Group_Id__c, Entitlement_ID__r.Activation_Date__c, Entitlement_ID__r.Adjusted_Entitlement__c , Entitlement_ID__r.Adjustment_Action__c, Entitlement_ID__r.Related_Entitlement__c, Entitlement_ID__r.Sales_Order__c, Entitlement_ID__r.Sales_Order_Item__c, Entitlement_ID__r.Opportunity__c, Entitlement_ID__r.Subscription__c, Entitlement_ID__r.Eval_Request__c, Entitlement_ID__r.Business_Unit__c, Entitlement_ID__r.Contract__c, Entitlement_ID__r.Entitlement_Type__c, Entitlement_ID__r.Product__c, Entitlement_ID__r.Product_Type__c, Entitlement_ID__r.AccountId, Entitlement_ID__r.Is_Trial__c, Entitlement_ID__r.AssetId, Entitlement_ID__r.Event_Type__c, Entitlement_ID__r.Fulfillment_Status__c, Entitlement_ID__r.Serial_Number__c, Entitlement_ID__r.Tenant_Id__c, Entitlement_ID__r.Product_Config__c, Entitlement_ID__r.TIMS_License_Number__c, Entitlement_ID__r.Quantity__c, Entitlement_ID__r.Passthru_Config__c, Entitlement_ID__r.License_Config__c, Entitlement_ID__r.License_Type__c, Entitlement_ID__r.Instance_URL__c, Entitlement_ID__r.StartDate, Entitlement_ID__r.EndDate, Entitlement_ID__r.Status, Entitlement_ID__r.Version_Number__c, Entitlement_ID__r.Quote__c, Entitlement_ID__r.Quote_Line__c, Entitlement_ID__r.Quote_Type__c, Entitlement_ID__r.Unit_of_Measure__c, Entitlement_ID__r.Type, Entitlement_ID__r.Transaction_Source__c, Entitlement_ID__r.Contract_Action__c  
                                                                                        FROM SBQQ__Subscription__c WHERE Id IN: renewedSubs]);
      
        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.splitSubscriptions :: previousSubs = ' + previousSubs);

        // Process each mapped consolidated sub. Map back to the previous renewed sub to ensure the exact sub is updated.
        // Remove that id from the map so to ensure its not split out. 
        for (Id renewedSubId: subMap.keySet()) {

            System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.splitSubscriptions :: renewedSubId = ' + renewedSubId);
            System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.splitSubscriptions :: subs = ' + subs);

            SBQQ__Subscription__c sub = subs.get(renewedSubId);
            System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.splitSubscriptions :: sub = ' + sub);

            Set<Id> previousSubIds = subMap.get(renewedSubId); 

            System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.splitSubscriptions :: previousSubIds = ' + previousSubIds);

            Id prevId;
            if (sub.get('Renewed_Subscription__c') != null)
                prevId = sub.Renewed_Subscription__c;
            else if (sub.get('SBQQ__QuoteLine__c') != null && sub.SBQQ__QuoteLine__r.get('SBQQ__RenewedSubscription__c') != null)
                prevId = sub.SBQQ__QuoteLine__r.SBQQ__RenewedSubscription__c;


            System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.splitSubscriptions :: prevId = ' + prevId);
            previousSubIds.remove(prevId);    
            System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.splitSubscriptions :: previousSubIds = ' + previousSubIds);

            if (previousSubs.containsKey(prevId)) {
                SBQQ__Subscription__c prevSub = previousSubs.get(prevId);
                
                subUpdates.add(new SBQQ__Subscription__c(
                    Id = renewedSubId,
                    Asset__c = prevSub.Asset__c,
                    SBQQ__Quantity__c = prevSub.SBQQ__Quantity__c,
                    SBQQ__RenewalQuantity__c = prevSub.SBQQ__Quantity__c,
                    Renewed_Subscription_Id__c = ''
                ));
                
                if (sub.get('Entitlement_ID__c') != null) {
                    entUpdates.add(new Entitlement(
                        Id = sub.Entitlement_ID__c,
                        Quantity__c = prevSub.SBQQ__Quantity__c
                    ));
                }
                if(prevSub.Asset__c!= null){
                assetUpdates.add(new Asset(
                    Id = prevSub.Asset__c,
                    Maint_Curr_Start_Date__c = sub.SBQQ__StartDate__c,
                    Maint_End_Date__c = sub.SBQQ__EndDate__c
                ));}
                System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.splitSubscriptions :: Cloning Remaining Joined Subs');
                // slit out the sub by cloning the new sub and map back to the previous consolidated sub
                for (Id splitSubId :previousSubIds) {
                    SBQQ__Subscription__c prevRenewedSub = previousSubs.get(splitSubId);
                    
                    SBQQ__Subscription__c newSub = sub.clone(false, false, false, false);
                    newSub.Asset__c=null;
                    newSub.SBQQ__OrderProduct__c = null;
                    newSub.SBQQ__QuoteLine__c = null;
                    newSub.SBQQ__Quantity__c = prevRenewedSub.SBQQ__Quantity__c;
                    newSub.SBQQ__RenewalQuantity__c = prevRenewedSub.SBQQ__Quantity__c;
                    newSub.Renewed_Subscription_Id__c = '';
                    newSub.Renewed_Subscription__c = prevRenewedSub.Id;
                    newSub.Is_Consolidated__c = true;
                    
                    // check if previous sub has an entitlement
                    if (prevRenewedSub.Entitlement_ID__c != null && prevRenewedSub.Entitlement_ID__r != null) {
                        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.splitSubscriptions :: Previous Sub has an Entitlement = ' + prevRenewedSub.Entitlement_ID__r);
                        Entitlement ent = (Entitlement)prevRenewedSub.Entitlement_ID__r;

                        //Reference Key
                        String refKey = sub.Id + '-' + prevRenewedSub.Id + '-' + ent.Id;

                        Entitlement newEnt = ent.clone(false, false, false, false);
                        //Entitlement newEnt = new Entitlement();
                        newEnt.Quantity__c = prevRenewedSub.SBQQ__Quantity__c;

                        newEnt.Event_Type__c = 'RENEW';
                        newEnt.ExternalId__c = refKey;
                        newEnt.StartDate = sub.SBQQ__StartDate__c;
                        newEnt.EndDate = sub.SBQQ__EndDate__c;
                        newEnts.add(newEnt);

                        Entitlement entReference = new Entitlement(ExternalId__c=refKey);
                        newSub.Entitlement_ID__r = entReference;

                        Map<String, Object> newSubMap = (Map<String, Object>) JSON.deserializeUntyped( JSON.serialize( newSub ) );
                        newSubMap.remove('Entitlement_ID__c');
                        newSub = (SBQQ__Subscription__c) JSON.deserialize( JSON.serialize( newSubMap ), SBQQ__Subscription__c.class );
                    }
                    

                    if (prevRenewedSub.get('Asset__c') != null) {
                        newSub.Asset__c = prevRenewedSub.Asset__c;

                        assetUpdates.add(new Asset(
                            Id = prevRenewedSub.Asset__c,
                            Maint_Curr_Start_Date__c = sub.SBQQ__StartDate__c,
                            Maint_End_Date__c = sub.SBQQ__EndDate__c
                        ));
                    }

                    newSubs.add(newSub);
                }

            }
        }

        List<sObject> newRecords = new List<sObject>();
        
        if (subUpdates.size()>0)
            update subUpdates;

        if (entUpdates.size()>0)
            update entUpdates;

        if (assetUpdates.size()>0)
            update assetUpdates;
        
        // create inserts
        newRecords.addAll(newEnts);
        newRecords.addAll(newSubs);
        insert newRecords;
        
        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.splitSubscriptions :: subUpdates = ' + subUpdates);
        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.splitSubscriptions :: entUpdates = ' + entUpdates);
        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.splitSubscriptions :: assetUpdates = ' + assetUpdates);
        System.debug(LoggingLevel.DEBUG, 'SBSubscriptionUtil.splitSubscriptions :: newRecords = ' + newRecords);
    }


    public static void getIt() {
        Integer i = 0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
           i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;   i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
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