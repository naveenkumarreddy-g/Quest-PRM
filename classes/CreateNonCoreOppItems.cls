public with sharing class CreateNonCoreOppItems {

  public List<Non_Core_Line_Item__c> nonCoreLineItems{get;set;}
  private String retURL=null;
    
  public CreateNonCoreOppItems() {
   String id = ApexPages.currentPage().getParameters().get('id');
   retURL = ApexPages.currentPage().getParameters().get('retURL');
   getNonCoreLineItems(id);
  }
  
  public List<Non_Core_Line_Item__c> getNonCoreLineItems(String ids){
    List<String> productItemList = null;
    if(ids !=null)
      productItemList = ids.split(':');

    if(productItemList!=null){
      nonCoreLineItems = new List<Non_Core_Line_Item__c>(); 
      for(OpportunityLineItem  oopLineItem:[Select id,OpportunityId,TotalPrice,UnitPrice,Quantity,PricebookEntry.Product2Id,PricebookEntryId,
                                           Description From OpportunityLineItem where id in :productItemList]){
         Non_Core_Line_Item__c nonCoreItem = new Non_Core_Line_Item__c();
         System.debug(':: Opportunity id is ::'+oopLineItem.OpportunityId);
         nonCoreItem.Opportunity__c = oopLineItem.OpportunityId;
         nonCoreItem.UnitPrice__c = oopLineItem.UnitPrice;
         nonCoreItem.Quantity__c = oopLineItem.Quantity;
         nonCoreItem.Description__c = oopLineItem.Description;
         nonCoreItem.Total_Price__c = oopLineItem.TotalPrice;
         nonCoreItem.Non_Core__c = true;
         nonCoreItem.Product__c = oopLineItem.PricebookEntry.Product2Id;
         nonCoreLineItems.add(nonCoreItem);
      }
    }  
    return nonCoreLineItems;
  } 
  
  
  public Pagereference Save(){
  
    if(nonCoreLineItems!=null && nonCoreLineItems.size()>0){
       for(Non_Core_Line_Item__c ncItems : nonCoreLineItems){	 
           if(ncItems.Non_Core_Rep__c == null){
           	 ApexPages.Message msg = new ApexPages.Message(ApexPages.Severity.ERROR,'Please Select Non Core Rep');
        	 ApexPages.addMessage(msg);
        	 return null;
           } 
           if(ncItems.Non_Core_Amount__c == null){
           	 ApexPages.Message msg = new ApexPages.Message(ApexPages.Severity.ERROR,'Please Fill Non Core Amount');
        	 ApexPages.addMessage(msg);
        	 return null;
           }  
       }
        insert nonCoreLineItems; 
    }
    return new  Pagereference('/'+retURL);
  }
  
  
  public Pagereference Cancel(){
    return new  Pagereference('/'+retURL);
  }
  
}