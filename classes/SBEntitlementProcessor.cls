global class SBEntitlementProcessor implements Queueable, Database.AllowsCallouts {

    global List<Entitlement> newEntitlementList;
    global List<SBQQ__QuoteLine__c> qlList;
    global List<String> tenantGroupList;
    global List<Entitlement> newEntitlementListAll; 
    global List<Entitlement> parentEntitlementList;
    global Map<String, Map<String, Object>> pgTransTypeMap;
    global Map<String, Map<String, String>> pgServiceMap;
    global Boolean publishAllWithNoUpdates;
    global Integer processedRecordCount;
    global Integer batchRecordCount;
    global Boolean isProcessingCompleted;
    global List<Entitlement> updatedParentEntitlementList;
    
    global SBEntitlementProcessor(List<Entitlement> newEntitlementList, List<SBQQ__QuoteLine__c> qlList,
                                 List<String> tenantGroupList, List<Entitlement> newEntitlementListAll,
                                 List<Entitlement> updatedParentEntitlementList, Map<String, Map<String, Object>> pgTransTypeMap,
                                 Map<String, Map<String, String>> pgServiceMap, Boolean publishAllWithNoUpdates,
                                  
                                 Integer processedRecordCount, Integer batchRecordCount){
        this.newEntitlementList = newEntitlementList ;  
        this.qlList = qlList;
        this.tenantGroupList = tenantGroupList;
        this.newEntitlementListAll = newEntitlementListAll;
        this.pgTransTypeMap = pgTransTypeMap;
        this.pgServiceMap = pgServiceMap;
        this.publishAllWithNoUpdates = publishAllWithNoUpdates;
        this.processedRecordCount = processedRecordCount;
        this.batchRecordCount = batchRecordCount;
        this.updatedParentEntitlementList = updatedParentEntitlementList;
    }
    
    global void execute(QueueableContext context) {
        System.debug('SBEntitlementProcessor: execute: enter ### ');
        System.debug('###### SBEntitlementProcessor started #### ' + DateTime.now());
        isProcessingCompleted = false;
        System.debug('SBEntitlementProcessor: execute: processedRecordCount ### ' + processedRecordCount);
        Integer iQLStartIndex = processedRecordCount;
       	System.debug('SBEntitlementProcessor: execute: iQLStartIndex ### ' + iQLStartIndex + ', List Size ' + qlList.size());
        if (iQLStartIndex < (qlList.size() - 1)) {
            Integer iQLEndIndex = processedRecordCount + batchRecordCount;
            if (iQLEndIndex > (qlList.size() - 1)) {
                iQLEndIndex = qlList.size() - 1;
            }
        	System.debug('SBEntitlementProcessor: execute: iQLEndIndex ### ' + iQLEndIndex);
            List<SBQQ__QuoteLine__c> currentQLList = new List<SBQQ__QuoteLine__c>(); 
            for (Integer i=iQLStartIndex;i<=iQLEndIndex;i++) {
                currentQLList.add(qlList[i]);
            }
       		System.debug('SBEntitlementProcessor: execute: Processing quote line indexes iQLStartIndex ### ' + iQLStartIndex + ', iQLEndIndex ' + iQLEndIndex);
            SBEntitlementService.createAdjustedEntitlements(newEntitlementList, currentQLList) ;
            processedRecordCount = iQLEndIndex;
        }
        else {
        	System.debug('SBEntitlementProcessor: execute: publishing provisioning request ### ' + processedRecordCount);
            SBEntitlementService.publishProvisioningRequest(tenantGroupList, newEntitlementList, 
                                               updatedParentEntitlementList, pgTransTypeMap, pgServiceMap,
                                              false);
            isProcessingCompleted = true;
        }
                
        //enqueue another job to process the remaining data set
        if (!isProcessingCompleted) {
            SBEntitlementProcessor entProc = new SBEntitlementProcessor(newEntitlementList, qlList,
                                 tenantGroupList, newEntitlementListAll,
                                 updatedParentEntitlementList, pgTransTypeMap,
                                 pgServiceMap, publishAllWithNoUpdates,
                                 processedRecordCount,  batchRecordCount);
            Id jobId;
            if(!Test.isRunningTest()){
            	jobId = System.enqueueJob(entProc);            
            }
            System.debug('###### SBEntitlementProcessor job initiated ' + jobId);
            System.debug('###### SBEntitlementProcessor gove limits 1. SOQL Queries used / SOQL Queries allowed: ' + Limits.getQueries() + '/' + Limits.getLimitQueries());
            System.debug('###### SBEntitlementProcessor gove limits 2. Number of records queried so far /  Number allowed: ' + Limits.getDmlRows() + '/' + Limits.getLimitDmlRows());
            System.debug('###### SBEntitlementProcessor gove limits 3. Number of DML statements used so far / Number allowed: ' +  Limits.getDmlStatements() + '/' + Limits.getLimitDmlStatements());   
            System.debug('###### SBEntitlementProcessor gove limits 4. Amount of CPU time (in ms) used so far / CPU usage time (in ms) allowed: ' + Limits.getCpuTime() + '/' + Limits.getLimitCpuTime());
            System.debug('###### SBEntitlementProcessor gove limits 5. Future methods: ' + Limits.getFutureCalls() + '/' + Limits.getLimitFutureCalls());          
            System.debug('###### SBEntitlementProcessor gove limits 6. Callouts methods: ' + Limits.getCallouts() + '/' + Limits.getLimitCallouts());          
            System.debug('###### SBEntitlementProcessor completed ' + DateTime.now());
            
        }
        System.debug('###### SBEntitlementProcessor completed #### ' + DateTime.now());
    }    

}