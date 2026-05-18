trigger ProductHeirarchy on Product_Hierarchy__c (before insert, before update) 
{

	List<Product_Hierarchy__c> prod_list = Trigger.new;
	
	List<String> pi_set = new List<String>();
	
	for(Product_Hierarchy__c ph:prod_list)
	{
		pi_set.add(ph.Level3__c); 
	}
	Map<String, D40_PH_Mapping__c> pi_d40_map = new Map<String, D40_PH_Mapping__c>();
	
	for(D40_PH_Mapping__c d40e:[select id, Product_Interest__c, name from D40_PH_Mapping__c where Product_Interest__c in :pi_set])
	{
		
		pi_d40_map.put(d40e.Product_Interest__c,d40e);
	}
	
	if(trigger.isUpdate){
			for(Product_Hierarchy__c ph:prod_list)
			{
				
				ph.D40_Value__c = pi_d40_map.get(ph.Level3__c)==null?Trigger.oldMap.get(ph.id).D40_Value__c:pi_d40_map.get(ph.Level3__c).id;
			}
	}
 if(trigger.isInsert){
		 	for(Product_Hierarchy__c ph:prod_list)
			{
				
				ph.D40_Value__c = pi_d40_map.get(ph.Level3__c)==null? null :pi_d40_map.get(ph.Level3__c).id;
			}
   }
 
}