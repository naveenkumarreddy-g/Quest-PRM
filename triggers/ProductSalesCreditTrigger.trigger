// Test Class:  ProductSalesCreditTriggerHelper_Test

trigger ProductSalesCreditTrigger on Product_Sales_Credit__c (before insert, after update, after insert, after delete) {

    
    //Can turn on/off trigger in custom settings or other code
    boolean doTriggerLogic = CustomSettings.TriggerSwitch('Product Sales Credit').Trigger_Function__c;
    if (!doTriggerLogic) 
    {
        system.debug('*** ldw leaving product sales credit trigger - trigger switch is off');
        return;
    }
    
    if (trigger.isbefore && trigger.isInsert)
    {
      ProductSalesCreditTriggerHelper.defaultCurrency(trigger.new);  
    }
        
    if (trigger.isafter)
    {
        //bypass validation for integration user
        if (!FeatureManagement.checkPermission('BypassSalesCreditValidation'))
        {
            boolean bRet = false;
            //First do similar validation as is in the VF edit page
            if (trigger.isDelete) 
                bret = ProductSalesCreditTriggerHelper.validate(trigger.oldmap, true);
            else 
                bret = ProductSalesCreditTriggerHelper.validate(trigger.newmap, false);
            
            if (!bret)
            {
                system.debug('*** ldw leaving product sales credit trigger - validation failed');
                return;
            }
        }
        
        //Then update the oppty
        //Which quote?  Inserts & updates use trigger.new but deletes use trigger.old
        Set<Id> quoteIDset = new set<Id>();
        if (trigger.isinsert || trigger.isupdate)
        {
            system.debug('*** ldw sales credit trigger - insert / update');
            for (Product_Sales_Credit__c sc : trigger.new)
            {
                quoteIDset.add(sc.Quote__c); 
            }
        }
        if (trigger.isdelete)
        {
            system.debug('*** ldw sales credit trigger - delete');
            for (Product_Sales_Credit__c sc : trigger.old)
            {
                quoteIDset.add(sc.Quote__c);
            }
        }
        
        if (!ProductSalesCreditTriggerHelper.bStopSingleProcessing == true)
        {
            system.debug('*** ldw sales credit trigger calling processSalesCredits');
            //List<Id> quoteIdList = new List<Id>();
            //quoteIdList.addall(quoteIdSet);
            //ProductSalesCreditTriggerHelper.processSalesCredits(quoteIdList);   <-- call PE instead
            
            //19263 publish this to a PE to process separately
            QuoteLineQueueHelper.handleForecastGroupCreationAsync(quoteIdSet, 'PE-Trigger');
        }
    }
    
}