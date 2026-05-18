public class SBSupportProductTriggerHandler {
	
	public static final String PROD_VERSION_DISCONTINUED_STAGE = 'Discontinued';
	public static final List<String> VALIDATION_LIFECYCLE_STAGES = new List<String>{'Full Support', 'Limited Support', 'End of Support'};
	
    public static final String PROD_VERSION_MSG = 'At least 1 product version must exist which is not "Discontinued".';
    public static final String SUB_PRODUCT_MSG = 'A sub product named "None" must exist with a module named "Customer Closed".';
    
    // ADO 3249 values in the validation lifecycle stages need a subproduct named "None" wich has module named "customer closed" in order
    // to have that stage, so those values cannot be used on a new record.
	public static void handleBeforeInsert(List<Support_Product__c> triggerNew) {
		for(Support_Product__c prod: triggerNew){
			if(String.isNotBlank(prod.Stage__c) && VALIDATION_LIFECYCLE_STAGES.contains(prod.Stage__c)){
                prod.addError(SUB_PRODUCT_MSG);
			}
		}
	}        
        
    // ADO 3249 the trigger on "before update" calls this but it was named handleBeforeInsert.  Changing to handleBeforeUpdate
	public static void handleBeforeUpdate(Map<Id, Support_Product__c> oldMap, List<Support_Product__c> triggerNew) {
		getValidationErrors(triggerNew);
    }
    
	public static void getValidationErrors(List<Support_Product__c> triggerNew){  
        set<id> prodIdSet = new set<id>();
        set<id> prodVersionSet = new set<id>();
        set<id> supportProdSet = new set<id>();
        
        //Get the support product IDs only, if it's a stage that matters
		for(Support_Product__c prod: triggerNew)
        {
            if(String.isNotBlank(prod.Stage__c) && VALIDATION_LIFECYCLE_STAGES.contains(prod.Stage__c))
            	prodIdSet.add(prod.id);
        }
        
        if (prodIdSet.isEmpty()) return;
        
        //Get required product versions
		//SD-81: At least 1 product version must be created with Stage <> “Discontinued”
        for (Support_Product_Version__c v : [SELECT support_product__c FROM Support_Product_Version__c 
                                            WHERE Stage__c != :PROD_VERSION_DISCONTINUED_STAGE 
                                            AND Support_Product__c in :prodIdSet])
            prodVersionSet.add(v.support_product__c);
        
        //Get rquired sub products / modules
        //ADO 3249 these Stage values require a sub product named "None" which has a module named "Customer Closed"
        for (Support_Sub_Product_Module__c m : [select support_product__c from Support_Sub_Product_Module__c
                                               where support_product__c in :prodIdSet
                                               and Support_Sub_Product__r.Name = 'None'
                                               and Name = 'Customer Closed'])
            supportProdSet.add(m.support_product__c);
        
        //Tag errors
        for(Support_Product__c prod: triggerNew){
            list<string> errors = new list<string>();

            if (!prodVersionSet.contains(prod.id))
                errors.add(PROD_VERSION_MSG);
            
            if (!supportProdSet.contains(prod.id))
                errors.add(SUB_PRODUCT_MSG);
                    
            if (!errors.isEmpty())
                prod.addError(String.join(errors, ' '));
        }
	}
}