public class ContractTriggerHandler {
    
    public static Boolean enabled = true;
    
    public static Boolean runBeforeUpdateOnce = true;
    
    public static Boolean runMergePPMSubscriptionsOnce = false;
    

    public static void beforeInsert(List<Contract> newList) {
        setAccountMsta(newList);        
        PRVEntitlementHelper.updateContractAmendmentStartDate(newList);
        setMDQSegmentBehavior(newList);
    }
    
    public static void beforeUpdate(Map<Id, Contract> newMap, Map<Id, Contract> oldMap) {
        setAccountMsta(newMap.values());         
        if (runBeforeUpdateOnce) {
            setAccountMsta(newMap.values());          
            renewalGenerationStatusChanged(newMap, oldMap);
            runBeforeUpdateOnce=false;
        }
    }
    
    public static void afterUpdate(List<Contract> contracts, Map<Id, Contract> oldContracts) {
        setAutoRenewal(contracts,oldContracts);
        
        if(!executionFlowUtility.ContractTriggerMultipleRun){
        
            System.debug('ContractTriggerHandler: afterUpdate: Updating PPM subscriptions for ####### ' + contracts);

            List<String> contractIdList = new List<String>();
            for (Contract ct : contracts) {
                if(ct.UpdateAssetDates__c==false && ct.SBQQ__Quote__c!=null)
                    contractIdList.add(ct.Id);
            }
            
            if (contractIdList.size()>0) {
                if (!ContractTriggerHandler.runMergePPMSubscriptionsOnce)
                    SBSubscriptionUtil.mergePPMSubscriptions(contractIdList);
            }
        }
        SBSubscriptionHandler.updateRenewalUpliftRateFromContract(contracts, oldContracts);
    }
    
    
    static void setAutoRenewal(List<Contract> Contracts, Map<Id, Contract> oldContracts){
        
        set<Id> listofOpties = new set<Id>();
        Map<Id, Boolean> listofOptiesMap = new Map<Id, Boolean>();
        for(Contract c: Contracts){
            if(c.Non_Automatic_Renewal__c != oldContracts.get(c.Id).Non_Automatic_Renewal__c && c.SBQQ__RenewalOpportunity__c != null){                
                listofOptiesMap.put(c.SBQQ__RenewalOpportunity__c, c.Non_Automatic_Renewal__c);
            }
        }
        system.debug('GK- opty map: '+ listofOptiesMap);
        if(listofOptiesMap.size() >0 ){
            List<SBQQ__Quote__c> listofQuotes = [select id,Quote_Source__c,SBQQ__Partner__c, Auto_Renewal__c,SBQQ__Opportunity2__c from SBQQ__Quote__c where SBQQ__Opportunity2__c in : listofOptiesMap.keyset()];// and (Quote_Source__c <> 'Channel' and SBQQ__Partner__c = NULL)];//removed the condition for BKFX-342
            for(SBQQ__Quote__c q: listofQuotes){
                q.Auto_Renewal__c=listofOptiesMap.get(q.SBQQ__Opportunity2__c);
            }
            system.debug('GK- quote list: '+ listofQuotes);
            if(listofQuotes.size() >0)
                update listofQuotes;
        }
    }
    
    static void setAccountMsta(List<Contract> newList) {
        Set<Id> accountIds = new Set<Id>();
        
        for(Contract c : newList) {
            if(c.Type__c == 'MSTA')
                accountIds.add(c.AccountId);
        }
        
        if(accountIds.size() == 0)
            return;
        
        List<Account> updateAccounts = [SELECT Id FROM Account WHERE Id IN :accountIds AND Has_MSTA_Contract__c = false];
        for(Account a : updateAccounts) {
            a.Has_MSTA_Contract__c = true;
        }
        if(updateAccounts.size() > 0)
            update updateAccounts;
    }
    
    public static void setMDQSegmentBehavior(List<Contract> newList){
        for(Contract ct: newList){
            ct.SBQQ__MDQRenewalBehavior__c = 'De-segmented';
        }
        //Enable below if OI is segmented and OI renewal should default to segmented
        /*Set<Id> orderIds = new Set<Id>();
        Set<Id> quoteIds = new Set<Id>();
        
        for(Contract c : newList) {
            if(String.isNotBlank(c.SBQQ__Order__c)){orderIds.add(c.SBQQ__Order__c);}
            if(String.isNotBlank(c.SBQQ__Quote__c)){quoteIds.add(c.SBQQ__Quote__c);}
        }
        Map<String, String> orderToBU = new Map<String, String>();
        Map<String, String> quoteToBU = new Map<String, String>();
        if(!orderIds.isEmpty()){
            List<Order> allOrders = [SELECT Id, Business_Unit__c FROM Order WHERE Id IN :orderIds AND Business_Unit__c != null];
            for(Order od: allOrders){
                orderToBU.put(od.Id, od.Business_Unit__c);
            }
        }
        if(!quoteIds.isEmpty()){
            List<SBQQ__Quote__c> allQuotes = [SELECT Id, Business_Unit__c FROM SBQQ__Quote__c WHERE Id IN :quoteIds AND Business_Unit__c != null];
            for(SBQQ__Quote__c qt: allQuotes){
                quoteToBU.put(qt.Id, qt.Business_Unit__c);
            }
        }
        for(Contract ct: newList){
            if((String.isNotBlank(ct.SBQQ__Order__c) && orderToBU.containsKey(ct.SBQQ__Order__c) && orderToBU.get(ct.SBQQ__Order__c) == SBConstants.BusinessUnit_Quest) ||
              (String.isNotBlank(ct.SBQQ__Quote__c) && quoteToBU.containsKey(ct.SBQQ__Quote__c) && quoteToBU.get(ct.SBQQ__Quote__c) == SBConstants.BusinessUnit_Quest)){
                ct.SBQQ__MDQRenewalBehavior__c = 'De-segmented';
            }
        }*/
    }
   
    
    
    public static void updateContractAmendmentStartDate(List<Contract> contracts){
        System.debug('ContractTriggerHandler: updateContractAmendmentStartDate: contracts: '+ contracts);
        PRVEntitlementHelper.updateContractAmendmentStartDate(contracts);
    }
    
    
    public static void partialRenewCheck(Set<String> contractIds){
        List<SBQQ__Subscription__c> subs = [SELECT Id, SBQQ__Contract__c, Status__c  FROM SBQQ__Subscription__c WHERE SBQQ__Contract__c IN :contractIds];
        Map<String, Integer> contractToTotalSubs = new Map<String, Integer>();
        Map<String, Integer> contractToRenewedSubs = new Map<String, Integer>();
        for(SBQQ__Subscription__c sub: subs){
            if(!contractToTotalSubs.containsKey(sub.SBQQ__Contract__c)){
                contractToTotalSubs.put(sub.SBQQ__Contract__c, 0);
            }
            contractToTotalSubs.put(sub.SBQQ__Contract__c, contractToTotalSubs.get(sub.SBQQ__Contract__c)+1);
            if(String.isNotBlank(sub.Status__c) && sub.Status__c.equalsIgnoreCase(SBConstants.SUBSCRIPTION_STATUS_RENEWED)){
                if(!contractToRenewedSubs.containsKey(sub.SBQQ__Contract__c)){
                    contractToRenewedSubs.put(sub.SBQQ__Contract__c, 0);
                }
                contractToRenewedSubs.put(sub.SBQQ__Contract__c, contractToRenewedSubs.get(sub.SBQQ__Contract__c)+1);
            }
        }
        
        
        Map<String, Contract> partialRenewedContracts = new Map<String, Contract>();
        for(String contractId: contractIds){
            if(contractToTotalSubs.containsKey(contractId) && contractToRenewedSubs.containsKey(contractId) && 
               contractToRenewedSubs.get(contractId) > 0){
                   if(!partialRenewedContracts.containsKey(contractId)){
                       partialRenewedContracts.put(contractId, new Contract(
                           Id = contractId,
                           Status = SBConstants.SUBSCRIPTION_STATUS_RENEWED
                       ));
                   }
                   if(contractToRenewedSubs.get(contractId) != contractToTotalSubs.get(contractId)){
                       partialRenewedContracts.get(contractId).Partial_Renew__c = true;
                   }
               } 
        }
        if(partialRenewedContracts.values().size() > 0){
            executionFlowUtility.ContractTriggerMultipleRun=true;
            update partialRenewedContracts.values();
            
            
        }
    }
    
    /**
     * Renewal Generation status changed
     * Update the linked queue item status if linked and meets the criteria for an update
     */
    public static void renewalGenerationStatusChanged(Map<Id, Contract> contracts, Map<Id, Contract> oldContracts) {

        System.debug(LoggingLevel.DEBUG, 'ContractTriggerHandler.renewalGenerationStatusChanged');

        // get status changed
        Map<Id, Contract> filtered = ContractTriggerHandler.getRenewalStatusChanged(contracts, oldContracts);
        
        System.debug(LoggingLevel.DEBUG, 'ContractTriggerHandler.renewalGenerationStatusChanged :: filtered.size() = ' +filtered.size());
        if (filtered.size() == 0 )
            return;
       	buildRenewalQueueUpdates(filtered);
    }
    
    public static void buildRenewalQueueUpdates(Map<Id, Contract> filtered){
        List<Renewal_Batch_Queue__c> queueUpdates = new List<Renewal_Batch_Queue__c>();
        // Check if the queue item status exists and needs to be changed. skip if the queue is aleady completed
        for (Id cId: filtered.keySet()) {
            Contract c = filtered.get(cId);

            if (c.get('Last_Queue_Item__c') != null && c.get('Renewal_Creation_Status__c') != 'Success') {
                String status = (String)c.get('Renewal_Creation_Status__c');

                // remap diff statuses
                status = (status=='In Progress') ? 'Processing' : status;
                status = (status=='Completed') ? 'Success' : status;

                // update queue status
                if (c.get('Queue_Status__c') == null || (c.get('Queue_Status__c') != null && status != c.get('Queue_Status__c'))) {

                    String ex = '';
                    String exShort = '';
                    String exType = '';

                    if (status=='Failed' && c.get('Renewal_Creation_Error__c') != null) {
                        ex = (String)c.get('Renewal_Creation_Error__c');
                        exShort = ex.left(200);
                        exType = 'System';
                    }
                    
                    queueUpdates.add(new Renewal_Batch_Queue__c(Id=(Id)c.get('Last_Queue_Item__c'), Status__c=status, Exception__c=exShort, Exception_Full__c=ex, Exception_Type__c=exType));
                }

            }
        }

        System.debug(LoggingLevel.DEBUG, 'ContractTriggerHandler.renewalGenerationStatusChanged :: queueUpdates.size() = ' + queueUpdates.size());
        if (queueUpdates.size() > 0 && !Test.isRunningTest()) {
            update queueUpdates;
        }
    }

    public static Map<Id, Contract> getRenewalStatusChanged(Map<Id, Contract> contracts, Map<Id, Contract> oldContracts) {

        Map<Id, Contract> filtered = new Map<Id, Contract>();

        for (Id cId: contracts.keySet()) {
            System.debug(LoggingLevel.DEBUG, 'ContractTriggerHandler.getRenewalStatusChanged :: cId = ' +cId);
            Contract newContract = contracts.get(cId);
            Contract oldContract = oldContracts.get(cId);
            System.debug(LoggingLevel.DEBUG, 'ContractTriggerHandler.getRenewalStatusChanged :: newContract = ' +newContract);

            if (newContract.get('Renewal_Creation_Status__c') != null && newContract.get('Renewal_Creation_Status__c') != oldContract.get('Renewal_Creation_Status__c')) {
                filtered.put(cId, newContract);
            }
        }
        
        return filtered;
    }
}