global class SBPublishProvisioningEventBatchJob implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful {
	global Database.QueryLocator start(Database.BatchableContext BC) {
        Date todayDate = Date.today();
        String gracePeriod = SBSettingsHelper.fetchSBConstantValue(PRVEntitlementHelper.PROVISIONING_MODULE, 'ENT_INITIAL_PROV_EVNT_GRACE_PERIOD');      
        System.debug('SBPublishProvisioningEventBatchJob: execute: gracePeriod ' + gracePeriod+' : '+String.isNotBlank(gracePeriod));
        if(String.isNotBlank(gracePeriod)){
            try{
                todayDate = todayDate.addDays(Integer.valueOf(gracePeriod));
            }catch(Exception e){
                System.debug('SBPublishProvisioningEventBatchJob: execute: todayDate ex:' + e.getMessage());
            }
        }
        System.debug('SBPublishProvisioningEventBatchJob: execute: todayDate ' + todayDate);
        Date minDate = Date.today();
        String prevCheckDays = SBSettingsHelper.fetchSBConstantValue(PRVEntitlementHelper.PROVISIONING_MODULE, 'ENTITLEMENT_PROV_EVENT_JOB_RECHECK_DAYS');      
        System.debug('SBPublishProvisioningEventBatchJob: execute: prevCheckDays ' + prevCheckDays+' : '+String.isNotBlank(prevCheckDays));
        if(String.isNotBlank(prevCheckDays)){
            try{
                minDate = minDate.addDays(0 - Integer.valueOf(prevCheckDays));
            }catch(Exception e){
                System.debug('SBPublishProvisioningEventBatchJob: execute: prevCheckDays ex:' + e.getMessage());
            }
        }
        System.debug('SBPublishProvisioningEventBatchJob: execute: minDate ' + minDate);
        String extraQueryString = '';
        String extraQ1 = SBSettingsHelper.fetchSBConstantValue(PRVEntitlementHelper.PROVISIONING_MODULE, 'ENTITLEMENT_PROV_EVENT_JOB_CRITERIA1');
        String extraQ2 = SBSettingsHelper.fetchSBConstantValue(PRVEntitlementHelper.PROVISIONING_MODULE, 'ENTITLEMENT_PROV_EVENT_JOB_CRITERIA2');
        if(String.isNotBlank(extraQ1)){
            extraQueryString += ' '+extraQ1;
        }
        if(String.isNotBlank(extraQ2)){
            extraQueryString += ' '+extraQ2;
        }
        if(String.isNotBlank(extraQueryString)){
            extraQueryString = '('+extraQueryString+')';
        }else{
            //Just a catch to ignore this job if no criteria's mentioned, to stop it from sending events for all orders
            extraQueryString = 'Id = null';
        }
        String qSql = 'SELECT Id FROM Order WHERE '+extraQueryString;
        System.debug('SBPublishProvisioningEventBatchJob: qSql: '+qSql);
        return Database.getQueryLocator(qSql); 
    }
    global void execute(Database.BatchableContext BC, List<Order> orders) {
        for(Order orderActual: orders){
            String orderId = orderActual.Id;
            List<Entitlement> entitlementList = new List<Entitlement>();        
            String opportunityId = '';
            String quoteId = '';
            String quoteType = '';
            String entitlementGroupId = '';
    
            //for the given order, retrieve Order, OrderItems, Quote, QuoteProducts, Contract, Subscriptions, Previous Entitlements
            List<OrderItem> orderItemList = SBEntitlementService.filterPSOLines(SBOrderSelector.getOrderItems(orderId));
            List<SBQQ__Subscription__c> subscriptionList = new List<SBQQ__Subscription__c>();
            Map<String, Map<String, Object>> pgTransTypeMap = new Map<String, Map<String, Object>>();
            //Map of Entitlement and Provisioning Service names based on Product Group
            Map<String, Map<String, String>> pgServiceMap = new Map<String, Map<String, String>>();
            
            if (orderItemList.size() > 0) {
                opportunityId = orderItemList[0].Order.OpportunityId; 
                System.debug('SBPublishProvisioningEventBatchJob: execute: opportunityId ' + opportunityId);
                //retrieve quote and quote type
                quoteId = orderItemList[0].SBQQ__QuoteLine__r.SBQQ__Quote__c; 
                List<SBQQ__QuoteLine__c> quoteLineList = SBQuoteSelector.getQuoteLines(quoteId);
                System.debug('SBPublishProvisioningEventBatchJob: execute: quoteId ' + quoteId);
                System.debug('SBPublishProvisioningEventBatchJob: execute: quote Line List ' + quoteLineList);
                System.debug('SBPublishProvisioningEventBatchJob: execute: quote Line List size ' + quoteLineList.size());
                quoteType = orderItemList[0].SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c;
                System.debug('SBPublishProvisioningEventBatchJob: execute: quoteType ' + quoteType);
                //retrieve Contract and Subscriptions in case of an amendent or renewal quote            
                String contractId = '';
                contractId = orderItemList[0].SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__MasterContract__c;
                System.debug('SBPublishProvisioningEventBatchJob: execute: contractId ' + contractId);
                if (String.isBlank(contractId)) {
                    System.debug('SBPublishProvisioningEventBatchJob: execute: contractId is null ' + contractId);
                    //if the contract is not an amendment, see if it is a Renewal
                    if (quoteType.equals('Renewal')) {
                        contractId = orderItemList[0].SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Opportunity2__r.SBQQ__RenewedContract__c;                        
                        System.debug('SBPublishProvisioningEventBatchJob: execute: renewed contractId is ' + contractId);
                    }
                }
                if (!String.isBlank(contractId)) {
                    subscriptionList = SBContractSelector.getSubscriptions(contractId);
                    System.debug('SBPublishProvisioningEventBatchJob: execute: subscriptionList ' + subscriptionList);
                }
                
                //retrieve transaction type by product group. 
                //this is to handle Cross-Sell scenarios where a new product could be added as part of an amendment
                List<String> tenantGroupList = SBEntitlementService.getTransTypeByProdGroup(opportunityId, quoteId, quoteType, orderId, contractId, 
                                                                       quoteLineList, orderItemList,  subscriptionList, 
                                                                       pgTransTypeMap, pgServiceMap);
                
                if (tenantGroupList.size() > 0) {
                    System.debug('SBPublishProvisioningEventBatchJob: execute: pgTransTypeMap ' + pgTransTypeMap);
                    System.debug('SBPublishProvisioningEventBatchJob: execute: pgServiceMap ' + pgServiceMap);
                    System.debug('SBPublishProvisioningEventBatchJob: execute: tenantGroupList ' + tenantGroupList);
                    
                    List<Entitlement> newEntitlementList = new List<Entitlement>();
                    Map<String, String> prodGroupPostProcService = new Map<String, String>();
                    Map<String, List<String>> prodGroupRelatedSKUList = new Map<String, List<String>>();
                    List<String> relatedEntitlementList = new List<String>();
                    //use this map to capture the end date to be updated on the parent entitlements and publisheed
                    Map<String, Object> parentProdGroupEndDate = new Map<String, Object>();
                    
                    Double finalVersionNumber = 1;
                    List<AggregateResult> aggEnts = [SELECT MAX(Version_Number__c)versionMax FROM Entitlement WHERE Sales_Order__c = :orderId];
                    if(aggEnts.size() > 0){
                        try{
                            finalVersionNumber = Double.valueOf(aggEnts[0].get('versionMax'));
                        }catch(Exception e){
                        }
                    }
                    
                    //create the new Entitlements
                    newEntitlementList = [SELECT Id FROM Entitlement WHERE Sales_Order__c = :orderId AND Version_Number__c = :finalVersionNumber];  
                    System.debug('SBPublishProvisioningEventBatchJob: execute: parentProdGroupEndDate ' + parentProdGroupEndDate);
                    System.debug('SBPublishProvisioningEventBatchJob: execute: prodGroupPostProcService ' + prodGroupPostProcService);
                    System.debug('SBPublishProvisioningEventBatchJob: execute: prodGroupRelatedSKUList ' + prodGroupRelatedSKUList);
                    
                    SBEntitlementService.publishProvisioningRequest(tenantGroupList, newEntitlementList, 
                                               new List<Entitlement>(), pgTransTypeMap, pgServiceMap,
                                               false);
                    System.debug('SBPublishProvisioningEventBatchJob: execute: published provisioning request ' + tenantGroupList);                     
                }
            }
            else {
                System.debug('SBPublishProvisioningEventBatchJob: execute: No Order Items Retrieved: ' + orderId);               
            }
        }
    }
    global void finish(Database.BatchableContext BC) {
        if(!test.isRunningTest())
        {
		SBPublishProvisioningEventBatchJobTrials entBatchTrials = new SBPublishProvisioningEventBatchJobTrials();
        Database.executebatch(entBatchTrials, 1);
        }
    }
}