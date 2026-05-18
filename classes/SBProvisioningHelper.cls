/**
* Provisioning Helper class to publish messages to Azure Topic.
*/
global class SBProvisioningHelper {
    
    public static void publishAzureServiceBusEventViaQueue(List<SBProvisioningService.ProvisioningEventModel> provisioningModels){
        try {
            System.debug('SBProvisioningHelper: publishAzureServiceBusEventViaQueue: enqueue job with payload ' + provisioningModels);
            Boolean isJobQueued = true;
            do {
                Integer queueLimit = (System.Limits.getLimitQueueableJobs() - System.Limits.getQueueableJobs());
                System.debug('SBProvisioningHelper: publishAzureServiceBusEventViaQueue:  getLimitQueueableJobs ' + System.Limits.getLimitQueueableJobs());
                System.debug('SBProvisioningHelper: publishAzureServiceBusEventViaQueue:  getQueueableJobs ' + System.Limits.getQueueableJobs());
                System.debug('SBProvisioningHelper: publishAzureServiceBusEventViaQueue:  isJobQueued ' + isJobQueued);
                System.debug('SBProvisioningHelper: publishAzureServiceBusEventViaQueue:  queueLimit ' + queueLimit);
                if (queueLimit > 0) {
                    isJobQueued = false;
                    System.debug('SBProvisioningHelper: publishAzureServiceBusEventViaQueue:  queueLimit is greater than zero queue another job ' + isJobQueued);
                    ID jobID = System.enqueueJob(new SBProvisioningQueue(provisioningModels));
                    System.debug('SBProvisioningHelper: publishAzureServiceBusEventViaQueue: enqueue job ' + jobID);
                }
            } while (isJobQueued);
        } catch (Exception ex) {
            System.debug('SBProvisioningHelper: publishAzureServiceBusEventViaQueue: enqueue job Exception: ');
            System.debug(ex);
            throw ex;
        }
    }
    
    @future(callout=true)
    public static void publishAzureServiceBusEvent(String data, String productProvisioningService){
        publishAzureServiceBusEventSync(data, productProvisioningService);
    }
    
    
    
    public static void publishAzureServiceBusEventSync(List<SBProvisioningService.ProvisioningEventModel> provisioningModels){
        if(provisioningModels.size() > 0){
            for(SBProvisioningService.ProvisioningEventModel provModel: provisioningModels){
                SBProvisioningHelper.publishAzureServiceBusEventSync(JSON.serialize(provModel), provModel.productProvisioningService);
            }
        }
    }
    
    public static void publishAzureServiceBusEventSync(String data, String productProvisioningService){
        if (String.isBlank(productProvisioningService))
            productProvisioningService = SBEntitlementConstants.PROVISIONING_DEFAULT_SERVICE;
        
        Type tProvisioningService = Type.forName(productProvisioningService);
        ISBProvisioningService provisioningService = (ISBProvisioningService)tProvisioningService.newInstance();
        SBProvisioningService.ProvisioningEventModel eventModel = (SBProvisioningService.ProvisioningEventModel)JSON.deserialize(data, SBProvisioningService.ProvisioningEventModel.class);
        provisioningService.publishRequestWithModel(eventModel);
    }


}