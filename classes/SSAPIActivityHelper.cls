global class SSAPIActivityHelper {
    //Job Status
	global static String JOB_STATUS_CREATED = 'CREATED';
	global static String JOB_STATUS_INPROGRESS = 'INPROGRESS';
	global static String JOB_STATUS_SUCCESS = 'SUCCESS';
	global static String JOB_STATUS_ORDER_PROCESS = 'PROCESSING ORDER';
	global static String JOB_STATUS_ERROR = 'ERROR';
    global static String JOB_STATUS_RESCHEDULED = 'RESCHEDULED';
    
    //Job Type
	global static String JOB_TYPE_TRIAL = 'TRIAL';
	global static String JOB_TYPE_AMEND = 'AMEND';
	global static String JOB_TYPE_RENEW = 'RENEW';
    global static String JOB_TYPE_CART_CHECKOUT = 'CART CHECKOUT';
    global static String JOB_TYPE_TRIAL_AMEND_EXTEND = 'TRIAL_AMEND_EXTEND';
    
    //Object Names
    global static String CART_ID = 'SSCARTID';
    global static String CC_ORDER_ID = 'SSCCORDERID';
    global static String OPPORTUNITY_ID = 'SSOPPID';
    global static String AMEND_QUOTE_ID = 'SSAMENDQUOTEID';
    global static String RENEW_QUOTE_ID = 'SSRENEWQUOTEID';
    global static String ORDER_ID = 'SSORDERID';
    
    global static String RESPONSE_PROVISIONING_EVENT = 'API RESPONSE';
    
    global static Map<String, String> mapConstants = SBSettingsHelper.fetchSBConstant('SB_API_ACTIVITY');
    
    global static Map<String, String> objNameToDisplayName = new Map<String, String>{
    	CART_ID => 'cartId',
        CC_ORDER_ID => 'ccOrderId',
        OPPORTUNITY_ID => 'opportunityId',
        AMEND_QUOTE_ID => 'quoteId',
        RENEW_QUOTE_ID => 'quoteId',
        ORDER_ID => 'orderId'    
    };
    
	global static String JOB_OBJECTID_UPDATE = 'OBJECTID_UPDATE';
    
    
    global static SS_API_Activity__c createNewActivity(String activityType, String requestURI, String requestBody, String xRefId,
                                                      String activityId, Integer maxRetriesAllowed){
        Integer maxRetries = 1;
        if(maxRetriesAllowed != null && maxRetriesAllowed > 1){
            maxRetries = maxRetriesAllowed;
        }else if(mapConstants.containsKey('MAX_NUMBER_OF_RETRIES')){
            try{
                maxRetries = Integer.valueOf(mapConstants.get('MAX_NUMBER_OF_RETRIES'));
            }catch(Exception e){
                
            }
        }                                                       
        SS_API_Activity__c job = new SS_API_Activity__c(
            Job_Type__c = activityType,
            Request_Payload__c = requestBody,
            Request_URL__c = requestURI,
            Status__c = SSAPIActivityHelper.JOB_STATUS_CREATED,
            X_Ref_Id__c = xRefId,
            Activity_Id__c = activityId,
            Max_number_of_retries__c = maxRetries,
            Number_of_retries__c = 1
        );
        insert job;
        return job;
    }
    
    global static void updateSSJobWithNewObjectId(SS_API_Activity__c  job, String objectName, String objectId){
        if(job.Status__c == JOB_STATUS_CREATED){
            job.Status__c = JOB_STATUS_INPROGRESS;
        }
        if(String.isNotBlank(objectName) && String.isNotBlank(objectId)){
            if(String.isNotBlank(job.Response_Object_Ids__c)){
                job.Response_Object_Ids__c += ';';
            }
            if(job.Response_Object_Ids__c == null){
                job.Response_Object_Ids__c = objectName + ':' + objectId;
            	update job;
            }else if(!job.Response_Object_Ids__c.contains(objectId)){
                job.Response_Object_Ids__c += objectName + ':' + objectId;
            	update job;
            }
        }
    }
    
    global static void updateSSJobWithError(SS_API_Activity__c  job, String errorMessage, String errorStackTrace){
        job.Status__c = JOB_STATUS_ERROR;
        job.Error_Message__c = errorMessage;
        job.Error_Stack_Trace__c = errorStackTrace;
        update job;
        System.debug('updateSSJobWithError:'+errorMessage);
        String activityId = job.Activity_Id__c;
        String errorCriteria = null;
        if(mapConstants.containsKey('RETRY_ERROR_CRITERIA')){
            errorCriteria = mapConstants.get('RETRY_ERROR_CRITERIA');
        }
        if(errorCriteria == null){
            errorCriteria = '';
        }
        System.debug('errorCriteria:'+errorCriteria);
        List<String> errCrtiteria = errorCriteria.split(',');
        Boolean retryStuff = false;
        for(String errcr: errCrtiteria){
            if(String.isNotBlank(errcr) &&
               errorMessage.containsIgnoreCase(errcr.trim())){
                   retryStuff = true;
                   break;
               }
        }
        System.debug('retryStuff:'+retryStuff);
        if(retryStuff){
            SS_API_Activity__c actJob = [SELECT Id, Number_of_retries__c, Max_number_of_retries__c, Last_run_date__c FROM 
                                    SS_API_Activity__c WHERE Activity_Id__c =: activityId LIMIT 1];
            Decimal maxRetries = actJob.Max_number_of_retries__c;
            if(maxRetries == null){
                maxRetries = 1;
            }
            Decimal noOfRetriesDone = actJob.Number_of_retries__c;
            if(noOfRetriesDone == null){
                noOfRetriesDone = 1;
            }
        	System.debug('noOfRetriesDone:'+noOfRetriesDone);
        	System.debug('maxRetries:'+maxRetries);
            if(noOfRetriesDone < maxRetries){
                Integer nextScheduleInMin = 5;
                if(mapConstants.containsKey('RETRY_FOR_ERROR_IN_MINUTES')){
                    try{
                        nextScheduleInMin = Integer.valueOf(mapConstants.get('RETRY_FOR_ERROR_IN_MINUTES'));
                    }catch(Exception e){}
                }
        		System.debug('nextScheduleInMin:'+nextScheduleInMin);
                SSActivityEventSchedulable apexSch = new SSActivityEventSchedulable(activityId); 
                //Seconds, Minutes, Hours, Day of month, Month, Day of week, Optional year 
                DateTime currTime = (DateTime.now()).addMinutes(nextScheduleInMin);
                String CRON_EXP = '0 '+currTime.minute()+' '+currTime.hour()+' '+currTime.day()+' '+currTime.month()+' ? '+currTime.year();
        		System.debug('CRON_EXP:'+CRON_EXP);
                String jobID = System.schedule('ScheduleActivity:'+activityId, CRON_EXP, apexSch);
                actJob.Next_scheduled_run__c = currTime;
                actJob.Status__c = JOB_STATUS_RESCHEDULED;
        		System.debug('jobID:'+jobID);
                update actJob;
            }
        }
    }
    
    global static void updateSSJobStatusToInProgress(SS_API_Activity__c job){
        if(job.Status__c == JOB_STATUS_CREATED){
            job.Status__c = JOB_STATUS_INPROGRESS;
        }
        update job;
    }
    
    global static void updateSSJobWithSuccessAndPayload(SS_API_Activity__c  job, String responsePayload){
        job.Status__c = JOB_STATUS_SUCCESS;
        job.Response_Payload__c = responsePayload;
        update job;
    }
        
    global static void updateSSJobWithOrderProcessAndPayload(SS_API_Activity__c  job, String responsePayload){
        job.Status__c = JOB_STATUS_ORDER_PROCESS;
        job.Response_Payload__c = responsePayload;
        update job;
    }
    
    global static void jobUpdateHttpRequest(String reqBody) {
        SSUtil.makeFutureHttpRequest(reqBody, 'POST', 'jobUpdate');
    }
    
    
    global static String getErrorUpdateJson(String activityId, String errorMessage, String errorStackTrace){
        SSAPIActivityAPI.RequestModel reqBody = new SSAPIActivityAPI.RequestModel();
        reqBody.updateType = JOB_STATUS_ERROR;
        
        SSAPIActivityModel acModel = new SSAPIActivityModel();
        acModel.activityId = activityId;
        acModel.message = errorMessage;
        acModel.errorStackTrace = errorStackTrace;
        
        reqBody.apiActivityModel = acModel;
        return JSON.serialize(reqBody, true);
    }
    
    global static String getInProgressUpdateJson(String activityId){
        SSAPIActivityAPI.RequestModel reqBody = new SSAPIActivityAPI.RequestModel();
        reqBody.updateType = JOB_STATUS_INPROGRESS;
        
        SSAPIActivityModel acModel = new SSAPIActivityModel();
        acModel.activityId = activityId;
        
        reqBody.apiActivityModel = acModel;
        return JSON.serialize(reqBody, true);
    }
    
    global static String getObjectIdUpdateJson(String activityId, String objectName, String objectId){
        SSAPIActivityAPI.RequestModel reqBody = new SSAPIActivityAPI.RequestModel();
        reqBody.updateType = JOB_OBJECTID_UPDATE;
        
        SSAPIActivityModel acModel = new SSAPIActivityModel();
        acModel.activityId = activityId;
        acModel.responseObjectIds = objectName+':'+objectId;
        
        reqBody.apiActivityModel = acModel;
        return JSON.serialize(reqBody, true);
    }
    
    
    global static String getSuccessUpdateJson(String activityId, String responsePayload){
        SSAPIActivityAPI.RequestModel reqBody = new SSAPIActivityAPI.RequestModel();
        reqBody.updateType = JOB_STATUS_SUCCESS;
        
        SSAPIActivityModel acModel = new SSAPIActivityModel();
        acModel.activityId = activityId;
        acModel.responsePayload = responsePayload;
        
        reqBody.apiActivityModel = acModel;
        return JSON.serialize(reqBody, true);
    }
    public static void createActivitySync(String activityId, String jobType, String xRefId, String requestBody, String requestURI, Integer maxRetriesAllowed){
        SS_API_Activity__c job = SSAPIActivityHelper.createNewActivity(jobType, requestURI,
                                                                          requestBody, xRefId, activityId,
                                                                      		maxRetriesAllowed);
        SSActivityEventService.createAndPublishEvent(activityId, 0, '');
    }
    
    @future(callout=true)
    public static void createAndPublishEventAsync(String activityId){
        SSActivityEventService.createAndPublishEvent(activityId, 0, '');
    }
    
    @future(callout=true)
    public static void createActivityFuture(String activityId, String jobType, String xRefId, String requestBody, String requestURI, Integer maxRetriesAllowed){
        SS_API_Activity__c job = SSAPIActivityHelper.createNewActivity(jobType, requestURI,
                                                                          requestBody, xRefId, activityId,
                                                                      		maxRetriesAllowed);
        
        
        SSActivityEventService.createAndPublishEvent(activityId, 0, '');
    }
    
}