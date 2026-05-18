trigger OpptyForecastGroup on Opportunity_Forecast_Group__c (before insert, before update, after insert, after update, after delete) {
    system.debug('HEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEERE 1');
    if (executionFlowUtility.doNotFireTrigger == true) return;

    //Can turn on/off trigger in custom settings or other code
    boolean doTriggerLogic = CustomSettings.TriggerSwitch('Oppty Forecast Product').Trigger_Function__c;
    if (!doTriggerLogic) 
    {
        system.debug('*** ldw leaving oppty forecast product trigger - trigger switch is off');
        return;
    }

    if (trigger.isbefore && trigger.isinsert)
    {
        system.debug('HEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEERE');
        OpptyForecastGroupHelper.defaultSalesRep(trigger.new);    
        OpptyForecastGroupHelper.defaultCurrency(trigger.new);    
    }
    
    if (trigger.isbefore && (trigger.isinsert || trigger.isupdate))
    {
        //ITQTC-4948 - need to calculate USD amount and default currency to oppty currency
    	//OpptyForecastGroupHelper.defaultCurrency(trigger.new);    
    	OpptyForecastGroupHelper.onBeforeInsertUpdate(trigger.isInsert, trigger.isUpdate, trigger.new, trigger.oldmap);
    }

    //Update the oppty totals (amount, maint amount, license amount, service amount) plus the BU field at the oppty header.
    //The only fields impacting these updates are:  
    //		sales credit team - we only sum up the Core amounts
    //		product category - license/maint/pso determines which oppty amount to change
    //		amount - $ changes here change the oppty $
    //		product BU - changes BU field at oppty header
    if (trigger.isafter)
    {
        if (trigger.isinsert) 
        {
            OpptyForecastGroupHelper.processForecastGroups(trigger.new);
        }
        else if (trigger.isdelete)
        {
            OpptyForecastGroupHelper.processForecastGroups(trigger.old);
        }
        else
        {
         	//On update check for changes to the fields listed above.
         	List<Opportunity_Forecast_Group__c> toUpd = new List<Opportunity_Forecast_Group__c>();
            for(Opportunity_forecast_group__c g : trigger.new)
            {
                Opportunity_Forecast_Group__c oldG = trigger.oldmap.get(g.id);
                
                if ((OpptyForecastGroupHelper.fieldChange(g.sales_rep__c, oldG.sales_rep__c)) || 
                    (OpptyForecastGroupHelper.fieldChange(g.Sales_Credit_Team__c, oldG.Sales_Credit_Team__c)) ||
                    (OpptyForecastGroupHelper.fieldChange(g.Product_Category__c, oldG.Product_Category__c)) ||
                    (OpptyForecastGroupHelper.fieldChange(g.Amount__c, oldG.Amount__c)) ||
                    (OpptyForecastGroupHelper.fieldChange(g.Business_Unit__c, oldG.Business_Unit__c)))
                { 
                    toUpd.add(g);
                }
            }
            
            //Update oppty amounts
            if (toUpd != null && toUpd.size() > 0)
                OpptyForecastGroupHelper.processForecastGroups(toUpd);
        }
    }
    
}