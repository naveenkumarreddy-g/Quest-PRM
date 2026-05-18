global class SSSubProdTermHelper {

   	/**
    * Method to retrieve SPTs tied to a Product based on Subscription Term Type
    *
    * @param  productId    				Product Id
    * @param  subscriptionTermType    	Subscription Term Type
    * 
    * @return List<Map<String, String>>	List of Map containing all the SPT details       		
    */
    global static List<Map<String, String>> getSPTList(String productId,String subscriptionTermType) {
        
        List<ccrz__E_SubProdTerm__c> subProdTermList = [SELECT id,name,ccrz__OrderFrequencyUOM__c,ccrz__EffectiveStart__c,ccrz__EffectiveEnd__c,
                                                        ccrz__OrderFrequency__c,ccrz__AutoRenew__c, ccrz__InstallmentCount__c, ccrz__InstallmentFrequency__c, ccrz__InstallmentFrequencyUOM__c 
                                                        FROM ccrz__E_SubProdTerm__c 
                                                        WHERE Trial__c = false and id in (select ccrz__SubProdTerm__c from ccrz__E_PriceListItem__c where ccrz__RecurringPrice__c = false 
                                                                     and ccrz__Product__r.id=:productId)];
        
        System.debug('SSSubProdTermHelper: getSPTList: subProdTermList ' + subProdTermList);
        
        return getSPTDetails(subProdTermList, subscriptionTermType);        
    }


    global static List<Map<String, String>> getSPTDetails(List<ccrz__E_SubProdTerm__c> subProdTermList, String subscriptionTermType) {
        List<Map<String, String>> subscriptionTermList = new List<Map<String, String>>();
        Boolean isSPTFound = false;
        for (ccrz__E_SubProdTerm__c subProdTerm : subProdTermList) {        
            if(subProdTerm.ccrz__InstallmentFrequencyUOM__c.equalsIgnoreCase(subscriptionTermType))
                isSPTFound = true;
            //if the Subscription term type is passed then add only
            if(isSPTFound || subscriptionTermType == null)
            {
                Map<String, String> subscriptionInfo = new Map<String, String>();
                boolean autoRenewal = subProdTerm.ccrz__AutoRenew__c;
                boolean availableForSubscription =  true;
                
                Decimal installmentCount = subProdTerm.ccrz__InstallmentCount__c;
                Decimal installmentFrequency = subProdTerm.ccrz__InstallmentFrequency__c;
                String installmentUOM = subProdTerm.ccrz__InstallmentFrequencyUOM__c;
                String subProdTermId = subProdTerm.Id;
                String name = subProdTerm.Name;
                
                subscriptionInfo.put('subscriptionTermId', subProdTermId);
                subscriptionInfo.put('subscriptionAutoRenewal', String.valueOf(autoRenewal));
                subscriptionInfo.put('subscriptionDuration', '');
                subscriptionInfo.put('subscriptionFrequency', String.valueOf(installmentFrequency));
                subscriptionInfo.put('subscriptionInstallmentFrequency', String.valueOf(installmentFrequency));
                subscriptionInfo.put('subscriptionInstallmentCount', String.valueOf(installmentCount));
                //Added to differentiate between 1 year and 3 year subscription 
                subscriptionInfo.put('subscriptionInstallmentUOM', String.valueOf(installmentUOM));
                subscriptionInfo.put('subscriptionName', String.valueOf(name));
                subscriptionInfo.put('availableForSubscription', String.valueOf(availableForSubscription));          
                subscriptionTermList.add(subscriptionInfo);
                isSPTFound = false;
            }
        }    
        return subscriptionTermList;
    }    
    
   	/**
    * Method to retrieve SPTs tied to a Product for Trial Subscriptions
    *
    * @param  productId    				Product Id
    * @param  subscriptionTermType    	Subscription Term Type
    * 
    * @return List<Map<String, String>>	List of Map containing all the SPT details       		
    */
    global static List<Map<String, String>> getTrialSPTList(String productId,String subscriptionTermType) {
        
        List<ccrz__E_SubProdTerm__c> subProdTermList = [SELECT id,name,ccrz__OrderFrequencyUOM__c,ccrz__EffectiveStart__c,ccrz__EffectiveEnd__c,
                                                        ccrz__OrderFrequency__c,ccrz__AutoRenew__c, ccrz__InstallmentCount__c, ccrz__InstallmentFrequency__c, ccrz__InstallmentFrequencyUOM__c 
                                                        FROM ccrz__E_SubProdTerm__c 
                                                        WHERE Trial__c = true and id in (select ccrz__SubProdTerm__c from ccrz__E_PriceListItem__c where ccrz__RecurringPrice__c = false 
                                                                     and ccrz__Product__r.id=:productId)];
        
        System.debug('SSSubProdTermHelper: getTrialSPTList: subProdTermList ' + subProdTermList);
        
        return getSPTDetails(subProdTermList, subscriptionTermType); 
    }
}