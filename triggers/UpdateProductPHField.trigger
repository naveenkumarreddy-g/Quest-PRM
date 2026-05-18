trigger UpdateProductPHField on Product_Hierarchy__c (after update) {
    //Test class name: Test_UpdateProductFieldsBatchable
//GK: 11-03-2018, Added for Q2C
    List<Product_Hierarchy__c> prodHierarchy_list = Trigger.new;   
    Set<Id> phId = new Set<ID>();
    system.debug('Total number of Product Hierarchy records: ' + prodHierarchy_list.size());
    system.debug('Skip Product Hierarchy Trigger Switch: '+ CustomSettings.TriggerSwitch('SkipProductHierarchyTrigger').Trigger_Function__c);
    if(CustomSettings.TriggerSwitch('SkipProductHierarchyTrigger').Trigger_Function__c==true)
        return; 
    if(trigger.IsAfter && trigger.IsUpdate){
        system.debug('OldMap: '+ trigger.oldMap);
    	system.debug('NewMap: '+ trigger.newMap);
        for(Product_Hierarchy__c ph : prodHierarchy_list)
            if (ph.Business_Unit__c != trigger.oldMap.get(ph.Id).Business_Unit__c || ph.Solution_Area__c != trigger.oldMap.get(ph.Id).Solution_Area__c || ph.Level2__c != trigger.oldMap.get(ph.Id).Level2__c || ph.Level3__c != trigger.oldMap.get(ph.Id).Level3__c){
        		phId.add(ph.Id);
            }
        system.debug('PH Count : '+phid.size());
        if(phId.size()>0)
        	UpdatePHFieldsInProducts.createBatch(phId); //, ph.Business_Unit__c, ph.Solution_Area__c, ph.Level2__c, ph.Level3__c);       
    }
}