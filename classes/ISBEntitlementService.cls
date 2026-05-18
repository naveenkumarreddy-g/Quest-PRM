global Interface ISBEntitlementService {
    
    //Override used for handling the following Product specific scenarios
    //Bundles - in case of a bundle SKU like NFR, retrieve any child Entitlements
    List<Map<String, Object>> getProductOverrideList(String productCode, Integer quantity);
    
    //Method to check if any Related Entitlements needs to be created like CDL 
    //Returns the list of Related SKUs that need to be created
    List<String> hasRelatedEntitlements(String productCode);
    

}