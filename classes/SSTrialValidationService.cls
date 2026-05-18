global without sharing class SSTrialValidationService implements ISSTrialValidationService{
    
    global static List<String> entCancelled = new List<String>{
        	SBEntitlementConstants.ENTITLEMENT_STATUS_FAILED,
            SBEntitlementConstants.ENTITLEMENT_STATUS_CANCELLED,
            SBEntitlementConstants.ENTITLEMENT_STATUS_OFFBOARDED,
            SBEntitlementConstants.ENTITLEMENT_STATUS_SUSPENDED
    };
    
    global static String validateContact(String email, Set<String> productSKUList){
        List<Contact> existingContacts = SSCCObjectsHelper.getContactsByEmail(email);
        System.debug('SSTrialValidationService: validateContact: existingContacts: '+existingContacts);
        if(existingContacts != null && existingContacts.size() > 0){
            Contact contactLocal = existingContacts.get(0);
            Date todayLastYear = Date.today().addYears(-1);
            List<Entitlement> ents = [SELECT Id, CC_Subscription__r.ccrz__SubscriptionProduct__r.ccrz__SKU__c, Eval_Request__r.Ship_To_Contact__c,
                                       Fulfillment_Status__c  
                                      FROM Entitlement WHERE StartDate >= :todayLastYear AND Is_Trial__c = true
                                     AND CC_Subscription__r.ccrz__SubscriptionProduct__r.ccrz__SKU__c IN :productSKUList AND 
                                     Eval_Request__r.Ship_To_Contact__c = :contactLocal.Id AND Fulfillment_Status__c NOT IN :entCancelled];
            System.debug('SSTrialValidationService: validateContact: ents.size(): '+ents.size());
            Set<String> skus = new Set<String>();
            for(Entitlement ent: ents){
                skus.add(ent.CC_Subscription__r.ccrz__SubscriptionProduct__r.ccrz__SKU__c);
            }
            System.debug('SSTrialValidationService: validateContact: skus: '+skus);
            if(skus.size() > 0){
                String skuNames = '';
                for(String sku: skus){
                    skuNames += sku+', ';
                }
                skuNames = skuNames.replaceAll('\\s*,\\s*$', '');
                return 'Trial subscription already exists for SKUs: '+skuNames+' having start date within last one year';
            }
        }
        return '';
    }
    
    
    global static String validateTenant(String tenantId, Set<String> productSKUList){
        Date todayDate = Date.today();
        List<Entitlement> ents = [SELECT Id, CC_Subscription__r.ccrz__SubscriptionProduct__r.ccrz__SKU__c, Eval_Request__r.Ship_To_Contact__c,
                                  Fulfillment_Status__c, Tenant_ID__c  
                                  FROM Entitlement WHERE Is_Trial__c = true
                                  AND CC_Subscription__r.ccrz__SubscriptionProduct__r.ccrz__SKU__c IN :productSKUList AND 
                                  Tenant_ID__c = :tenantId AND Fulfillment_Status__c NOT IN :entCancelled];
        Set<String> skus = new Set<String>();
        for(Entitlement ent: ents){
            skus.add(ent.CC_Subscription__r.ccrz__SubscriptionProduct__r.ccrz__SKU__c);
        }
        if(skus.size() > 0){
            String skuNames = '';
            for(String sku: skus){
                skuNames += sku+', ';
            }
            skuNames = skuNames.replaceAll('\\s*,\\s*$', '');
            return 'Trial subscription already exists for SKUs: '+skuNames+' having tenant id: '+tenantId;
        }
        return '';
    }
}