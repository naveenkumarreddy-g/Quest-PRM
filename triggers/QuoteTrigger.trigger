trigger QuoteTrigger on SBQQ__Quote__c (before update,after update) {
     if (trigger.isafter && trigger.isupdate){
         SBQuoteHelper.addGenericSKU(trigger.new,trigger.oldmap);
    }

}