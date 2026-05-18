trigger updateOracleOrderStatus on Order__e (after insert) {
/*
 * Gokulnath K, 08-01-2019
 * ITQTC-2710 Update Order record from SFDC Event
 * Test Class: updateOracleOrderStatusTest 
 */ 
 system.debug('-GK-input request'+ trigger.new);

    List<Order> updateOrderList = new List<Order>();
    Map<string, Order__e> inputOrderMap = new Map<string, Order__e>();
    
    for(Order__e ordEvent :trigger.new)
      inputOrderMap.put(ordEvent.SiebelRowId__c, ordEvent);
  // system.debug('-GK-Input Order records: '+inputOrderMap); 
    if(inputOrderMap.size() > 0) 
        for(Order ordRecord : [Select Id,Invoice_Number__c,Tracking_Number__c,Ship_Date__c,Status,Siebel_Row_Id__c,Oracle_Order_Number__c from Order where Siebel_Row_Id__c in: inputOrderMap.keySet()]){
            ordRecord.Oracle_Order_Number__c = inputOrderMap.get(ordRecord.Siebel_Row_Id__c).Oracle_Order_Number__c; 
    		ordRecord.Status = inputOrderMap.get(ordRecord.Siebel_Row_Id__c).Status__c; 
            ordRecord.Invoice_Number__c = inputOrderMap.get(ordRecord.Siebel_Row_Id__c).Oracle_Invoice_Number__c;
//            ordRecord.Ship_Date__c = (inputOrderMap.get(ordRecord.Siebel_Row_Id__c).Ship_Date__c == null) ? null : inputOrderMap.get(ordRecord.Siebel_Row_Id__c).Ship_Date__c.date();
			ordRecord.Ship_Date__c = (inputOrderMap.get(ordRecord.Siebel_Row_Id__c).Ship_Date__c == null) ? null : inputOrderMap.get(ordRecord.Siebel_Row_Id__c).Ship_Date__c;
            ordRecord.Tracking_Number__c = inputOrderMap.get(ordRecord.Siebel_Row_Id__c).Oracle_Tracking_Number__c;
            updateOrderList.add(ordRecord);
        }
    
    if(updateOrderList.size()>0)	update updateOrderList;

}