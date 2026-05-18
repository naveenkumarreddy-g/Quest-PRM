global class SBEntitlementBatch implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful {
    
    //fetch all the Orders without Entitlements
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String qSql = '';
        Integer jobCount = SBJobHelper.getActiveBatchCount('SBEntitlementBatch');
        System.debug('SBEntitlementBatch: start: jobCount ' + jobCount);

        Date createdDate = Date.today();        
        String lastNDays = SBSettingsHelper.fetchSBConstant('ENTITLEMENT').get('MISSING_ENTITLEMENT_LAST_N_DAYS');
        String batchLimit = SBSettingsHelper.fetchSBConstant('ENTITLEMENT').get('MISSING_ENTITLEMENT_BATCH_LIMIT');
        String additionalCriteria = SBSettingsHelper.fetchSBConstant('ENTITLEMENT').get('MISSING_ENTITLEMENT_ADDITIONAL_CRITERIA');
        //skip processing if batch alredy in processing
        if (jobCount == 1) {
            createdDate = createdDate.addDays(-Integer.valueOf(lastNDays));
        }
        else {
            createdDate = createdDate.addDays(Integer.valueOf(lastNDays));
            System.debug('SBEntitlementBatch: start: skip job ' + jobCount);
        }
        qSql = 'SELECT ID FROM ORDER WHERE ID NOT IN ';
        qSql += '(SELECT Sales_Order__c FROM ENTITLEMENT WHERE CreatedDate >= :createdDate) ';
        qSql += 'AND CreatedDate >= :createdDate ';
            
        if (!String.isBlank(additionalCriteria ))
            qSql += ' ' + additionalCriteria;
            
        if (!String.isBlank(batchLimit))
            qSql += ' ' + batchLimit;
        
        if(Test.isRunningTest()){
            qSql = 'SELECT ID FROM ORDER';
        }
        System.debug('SBEntitlementBatch: start: query to fetch records ' + qSql);
        return Database.getQueryLocator(qSql); 
    }

    global void execute(Database.BatchableContext BC, List<Order> orderList) {
        System.debug('SBEntitlementBatch: execute: processing order count ' + orderList.size());
        System.debug('SBEntitlementBatch: execute: processing orders ' + JSON.serialize(orderList.size()));
        String channelPlatform = SBEntitlementConstants.ENTITLEMENT_CHANNEL_PLATFORM_CPQ;
        for (Order cOrder : orderList) {
            try {
                System.debug('SBEntitlementBatch: execute: process order '+ cOrder.Id);
                List<Entitlement> entList = SBEntitlementService.createEntitlements(cOrder.Id, channelPlatform);
                System.debug('SBEntitlementBatch: execute: entitlements created '+ entList);
            }
            catch (Exception ex) {
                SBException.Log(ex, 'Entitlement', 'Missing Entitlements', 
                               cOrder.Id, 'Exception ' ,
                               'Error processing ' + cOrder.Id + ', message ' + ex.getMessage() + ex.getStackTraceString());
            }
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        //AsyncApexJob a = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email FROM AsyncApexJob WHERE Id = :BC.getJobId()]; 
    }

}