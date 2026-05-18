global class SSPlatformEventsHelper {
    
    global static Provisioning_Event__e createProvisioningEvent(String eventType, String tenantGroup, String businessUnit, String serialNumber, String serialNumVersionNumUrlParams, String entitlementIdList) {
        //Publish salesforce event
        Provisioning_Event__e  entProvEvent = new Provisioning_Event__e(
            Event_Type__c = eventType,
            Tenant_Group__c = tenantGroup,
            Business_Unit__c = businessUnit,
            Serial_Number__c = serialNumber,
            Entitlement_Id_List__c = entitlementIdList, 
            Entitlement_Service__c = URL.getSalesforceBaseUrl().toExternalForm() + SBEntitlementConstants.ENTITLEMENT_SERVICE_URL + serialNumVersionNumUrlParams
        );
        return entProvEvent;
    }

    global static List<String> publishEvents(List<SObject> eventData){
        List<String> errors = new List<String>();
        List<Database.SaveResult> results = EventBus.publish(eventData);
        for (Database.SaveResult sr : results) {
            if (sr.isSuccess()) {
            } else {
                for(Database.Error err : sr.getErrors()) {
                    errors.add('Error returned: ' +
                                 err.getStatusCode() +
                                 ' - ' +
                                 err.getMessage());
                }
            }
            
        }
        return errors;
    }
    
    global static List<String> publishEventsToSalesforceEventBus(List<SObject> eventData){
        List<String> errors = new List<String>();
        List<Database.SaveResult> results = EventBus.publish(eventData);
        for (Database.SaveResult sr : results) {
            if (sr.isSuccess()) {
            } else {
                for(Database.Error err : sr.getErrors()) {
                    errors.add('Error returned: ' +
                                 err.getStatusCode() +
                                 ' - ' +
                                 err.getMessage());
                }
            }
            
        }
        return errors;
    }
    global static String publishEventsToSalesforceEventBus(SObject eventData){
        String error = '';
        Database.SaveResult result = EventBus.publish(eventData);
        if (!result.isSuccess()) {
            for(Database.Error err : result.getErrors()) {
                error += ('Error returned: ' +
                          err.getStatusCode() +
                          ' - ' +
                          err.getMessage());
                error += '\n';
            }
        }
        return error;
    }
}