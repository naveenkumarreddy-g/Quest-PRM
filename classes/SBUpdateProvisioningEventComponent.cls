global without sharing class SBUpdateProvisioningEventComponent {
    
    global static Set<String> permittedOrderTypes = new Set<String>{
        'SAAS Only',
        'Subscription Only',
        'SHO',
        'Hybrid'
    };
    
	@AuraEnabled
    global static String sendOutUpdateEventForOrder(String objectId) {
        Order od = [SELECT Id,Provisioning_Events_Sent__c, Type__c FROM Order WHERE Id = : objectId];
        if(permittedOrderTypes.contains(od.Type__c)){
            od.Provisioning_Events_Sent__c = System.now();
            List<Entitlement> entitlements =[SELECT Id,Product__r.Tenant_Group__c,Product__r.Entitlement_Service__c,Product__r.Provisioning_Service__c,Product__r.Entitlement_Product_Code__c,
                                             AccountId,Serial_Number__c,Tenant_Id__c,Product_Config__c,TIMS_License_Number__c,Passthru_Config__c,License_Config__c,Version_Number__c,Instance_Url__c,
                                             Entitlement_Group_Id__c FROM Entitlement WHERE Sales_Order__c =: od.Id];
            SBEntitlementService.publishProvisioningRequestForTrials(entitlements, SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_UPDATE, '', '', true);
            System.debug('Order Id: '+od.Id);
            OrderTriggerHandler.triggerEnabled = false;
            update od;
            OrderTriggerHandler.triggerEnabled = true;
            return 'SUCCESS';
        }else{
            return 'Provisioning events not allowed on the order type.';
        }
    }
    
}