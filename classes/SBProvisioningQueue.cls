global without sharing class SBProvisioningQueue implements Queueable, Database.AllowsCallouts {

    global List<SBProvisioningService.ProvisioningEventModel> provisioningModels;

    global SBProvisioningQueue(List<SBProvisioningService.ProvisioningEventModel> provisioningModels) {
        this.provisioningModels = provisioningModels;
    }

    global void execute(QueueableContext context) {
        SBProvisioningHelper.publishAzureServiceBusEventSync(provisioningModels);
    }

}