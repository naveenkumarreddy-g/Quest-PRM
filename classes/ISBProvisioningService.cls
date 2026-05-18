global interface ISBProvisioningService {

    //Override used for handling the following Product specific scenarios
    Boolean publishRequest(String tenantGroup, String businessUnit, String provisioningEventType, List<Entitlement> entitlementList, Boolean isTims);
    Boolean publishRequestWithModel(SBProvisioningService.ProvisioningEventModel eventModel);
        
}