global without sharing class SBEntitlementCreateTenantQueue implements Queueable, Database.AllowsCallouts {

    global String orderId;
    global String channelPlatform;

    global SBEntitlementCreateTenantQueue(String orderId, String channelPlatform) {
        this.orderId = orderId;
        this.channelPlatform = channelPlatform;
    }

    global void execute(QueueableContext context) {
        List<Entitlement> entList = SBEntitlementService.createEntitlements(orderId, channelPlatform);
    }

}