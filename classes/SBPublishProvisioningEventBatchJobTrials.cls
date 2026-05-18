global class SBPublishProvisioningEventBatchJobTrials implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful {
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
        String extraQ1 = SBSettingsHelper.fetchSBConstantValue(PRVEntitlementHelper.PROVISIONING_MODULE, 'ENT_PROV_EVENT_JOB_CRITERIA_TRIALS1');
        String extraQ2 = SBSettingsHelper.fetchSBConstantValue(PRVEntitlementHelper.PROVISIONING_MODULE, 'ENT_PROV_EVENT_JOB_CRITERIA_TRIALS2');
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
        String qSql = 'SELECT Id FROM Eval_Request__c WHERE '+extraQueryString;
        System.debug('SBPublishProvisioningEventBatchJob: qSql: '+qSql);
        return Database.getQueryLocator(qSql); 
    }
    global void execute(Database.BatchableContext BC, List<Eval_Request__c> evalReqs) {
        Set<String> entIds = new Set<String>();  
        for(Eval_Request__c evalReq: evalReqs){
            String evalReqId = evalReq.Id;
            List<Entitlement> ents = [SELECT Id FROM Entitlement WHERE Eval_Request__c =: evalReqId];
            for(Entitlement ent: ents){
                entIds.add(ent.Id);
            }
        }  
        List<Entitlement> entitlementList = Database.query(PRVEntitlementHelper.getEntSearchQueryForEntitlementIds(entIds));
        SBEntitlementService.publishProvisioningRequestForTrials(entitlementList, SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_TRIAL,
                                                                     '', ''); 
    }
    global void finish(Database.BatchableContext BC) {
        
    }
}