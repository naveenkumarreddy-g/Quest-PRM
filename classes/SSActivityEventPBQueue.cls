global without sharing class SSActivityEventPBQueue implements Queueable, Database.AllowsCallouts {

    global SSActivityEventPB.ActivityEventRequest eventReq;

    global SSActivityEventPBQueue(SSActivityEventPB.ActivityEventRequest eventReq) {
        this.eventReq = eventReq;
    }

    global void execute(QueueableContext context) {
        SS_API_Activity__c activity = [SELECT Id, Activity_Id__c , Job_Type__c, Request_Payload__c, Request_URL__c, Error_Message__c, 
                             Error_Stack_Trace__c, Response_Object_Ids__c, Response_Payload__c, Name, Status__c, X_Ref_Id__c 
                             FROM SS_API_Activity__c WHERE Activity_Id__c =: eventReq.activityId LIMIT 1];
        System.debug('Activity Id: '+activity.Id);
        System.debug('Activity Type: '+activity.Job_Type__c);
        if(activity.Job_Type__c == SSAPIActivityHelper.JOB_TYPE_TRIAL){
            try{
                String requestBody = activity.Request_Payload__c;
                System.debug('Trial: requestBody ....... ' + requestBody);
                SSSubscriptionServiceModels.RequestModel request = (SSSubscriptionServiceModels.RequestModel) JSON.deserialize(requestBody, SSSubscriptionServiceModels.RequestModel.class);
                request.apiActivityId = activity.Activity_Id__c;
                request.xRefId = activity.X_Ref_Id__c;
                SSTrialSubscriptionService.createTrialSubscriptionMethod(JSON.serialize(request));
                System.debug('Finished ....... Trial Creation');
            }catch(Exception e){
                System.debug('Trial Exception: '+e.getMessage());
                System.debug('Trial Exception: '+e.getStackTraceString());
                throw e;
            }
        }else if(activity.Job_Type__c == SSAPIActivityHelper.JOB_TYPE_CART_CHECKOUT){
            try{
                String requestBody = activity.Request_Payload__c;
                System.debug('Checkout: requestBody ....... ' + requestBody);
                SSCartCheckoutAPIModels.RequestModel request = (SSCartCheckoutAPIModels.RequestModel) JSON.deserialize(requestBody, SSCartCheckoutAPIModels.RequestModel.class);
                request.apiActivityId = activity.Activity_Id__c;
                request.xRefId = activity.X_Ref_Id__c;
                SSCartCheckoutAPI.continueWithCheckout(request);
            }catch(Exception e){
                System.debug('Checkout Exception: '+e.getMessage());
                System.debug('Checkout Exception: '+e.getStackTraceString());
                throw e;
            }
        }else if(activity.Job_Type__c == SSAPIActivityHelper.JOB_TYPE_AMEND){
            try{
                if(eventReq.stage == 0){
                    String requestBody = activity.Request_Payload__c;
                    System.debug('Amend: requestBody ....... ' + requestBody);
                    SSAmendAPIModels.RequestModel request = (SSAmendAPIModels.RequestModel) JSON.deserialize(requestBody, SSAmendAPIModels.RequestModel.class);
                    request.apiActivityId = activity.Activity_Id__c;
                    request.xRefId = activity.X_Ref_Id__c;
                    SSAmendAPIHelper.proceedWithAmend(request);
                }else{
                    String requestBody = eventReq.extraData;
                    System.debug('Amend 2: requestBody ....... ' + requestBody);
                    SSAmendQuoteLineUpdateAPI.RequestModel request = (SSAmendQuoteLineUpdateAPI.RequestModel) JSON.deserialize(requestBody, SSAmendQuoteLineUpdateAPI.RequestModel.class);
                    SSQuoteManager.amendApiCall(eventReq.extraData, 'amendQuoteLineUpdate');
                }
            }catch(Exception e){
                System.debug('Amend Exception: '+e.getMessage());
                System.debug('Amend Exception: '+e.getStackTraceString());
                throw e;
            }
        }else if(activity.Job_Type__c == SSAPIActivityHelper.JOB_TYPE_RENEW){
            try{
                String requestBody = activity.Request_Payload__c;
                System.debug('Renew: requestBody ....... ' + requestBody);
                SSRenewAPIModels.RequestModel request = (SSRenewAPIModels.RequestModel) JSON.deserialize(requestBody, SSRenewAPIModels.RequestModel.class);
                request.apiActivityId = activity.Activity_Id__c;
                request.xRefId = activity.X_Ref_Id__c;
                SSRenewAPIHelper.renewContract(request);
            }catch(Exception e){
                System.debug('Renew Exception: '+e.getMessage());
                System.debug('Renew Exception: '+e.getStackTraceString());
                throw e;
            }
        }
        else if(activity.Job_Type__c == SSAPIActivityHelper.JOB_TYPE_TRIAL_AMEND_EXTEND){
            try{
                String requestBody = activity.Request_Payload__c;
                System.debug('TRIAL EXTEND: requestBody ....... ' + requestBody);
                SSSubscriptionServiceExtensionModels.RequestModel request = (SSSubscriptionServiceExtensionModels.RequestModel) JSON.deserialize(requestBody, SSSubscriptionServiceExtensionModels.RequestModel.class);
                request.apiActivityId = activity.Activity_Id__c;
                request.xRefId = activity.X_Ref_Id__c;
                SSTrialSubscriptionExtendService.amendExtendTrailSubscription(request);
            }catch(Exception e){
                System.debug('TRIAL EXTEND Exception: '+e.getMessage());
                System.debug('TRIAL EXTEND Exception: '+e.getStackTraceString());
                throw e;
            }
        }

    }
}