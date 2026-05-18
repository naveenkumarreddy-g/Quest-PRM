global class OpportunityHelper { 
    
    global static Opportunity getOppty(Id id) {
        
        return [select id, currencyisocode, closedate, Master_Related_Total__c,type, Rebill_Flag__c, stagename, 
                                        (select id, opportunityId, Role from opportunitypartnersfrom), 
                                        (select id, OpportunityId, ContactId, Role from opportunitycontactroles), 
                                       // (select o.Quest_Business_Unit__c From OpportunityLineItems o), 
                                        (select Opportunity__c, Id from Opportunity_Partners__r) from opportunity where id = :id];      
    }
    
    global static Map<String,String> getRecTypes() {
        
        Map<String,String> recTypes = new Map<String,String>();
        
        Map<String,Schema.RecordTypeInfo> types = Schema.SObjectType.Opportunity.getRecordTypeInfosByName(); 
        for (String name : types.keySet())
            recTypes.put(name, types.get(name).getRecordTypeId());
        
        return recTypes;
    }
    
    /**
    * Future Method to close Opportunity
    * @param  opportunityId     Opportunity ID
    * @param  totalAmount      total Amount
    * @return                  
    */
    @future
    global static void closeOpportunityAsync(String opportunityId, Decimal totalAmount, String orderId) {
        OpportunityHelper.updateOpportunityAmountAndClose(opportunityId, totalAmount, orderId);
    }
    
    

    /**
    * Method to update Opportunity Amounts
    * @param  opportunityId    Opportunity ID
    * @param  totalAmount      total Amount
    * @param  orderId          CC Order Id
    * @return                  
    */
    global static void updateOpportunityAmountAndClose(String opportunityId, Decimal totalAmount, String orderId) {
        
        System.debug('OpportunityHelper: updateOpportunityAmountAndClose: opportunityId ' + opportunityId);
        System.debug('OpportunityHelper: updateOpportunityAmountAndClose: totalAmount ' + totalAmount);
        System.debug('OpportunityHelper: updateOpportunityAmountAndClose: orderId ' + orderId);
        
        try {
            List<ccrz__E_Subscription__c> subscriptionList = SSSubscriptionHelper.getCCSubscriptionByOrderId(orderId);  
            System.debug('OpportunityHelper: updateOpportunityAmountAndClose: subscriptionList ' + subscriptionList);
            if (subscriptionList.size() > 0) {
                ccrz__E_Subscription__c subscription = subscriptionList[0];
                System.debug('OpportunityHelper: updateOpportunityAmountAndClose: retrieved subscription ' + subscription);
                String billingFrequency = subscription.ccrz__SPTInstallmentFrequencyUOM__c;
                System.debug('OpportunityHelper: updateOpportunityAmountAndClose: billingFrequency ' + billingFrequency);
                if (billingFrequency.equalsIgnoreCase('MONTHLY'))
                    totalAmount = totalAmount * 12;
                System.debug('OpportunityHelper: updateOpportunityAmountAndClose: totalAmount post spt check ' + totalAmount);
            }
            System.debug('OpportunityHelper: closeOpportunityAsync: totalAmount ' + totalAmount);
            Opportunity opp = new  Opportunity();
            opp.Id = opportunityId;
            opp.Amount = totalAmount;
            System.debug('OpportunityHelper: updateOpportunityAmountAndClose: updating purchase drivers ' + opportunityId);
            update opp;
        }
        catch (Exception ex) {
            System.debug('OpportunityHelper: updateOpportunityAmountAndClose: Error updating Opportunity '+ex.getMessage());
        }

        try {
            Opportunity opp = new  Opportunity();
            opp.Id = opportunityId;
            opp.StageName = 'Closes';
            update opp;
        }
        catch (Exception ex) {
            System.debug('OpportunityHelper: updateOpportunityAmountAndClose: Error updating stsgr '+ex.getMessage());
        }
        
    }
}