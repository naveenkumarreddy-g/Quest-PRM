public with sharing class PopulateD40Table {
	
	
	public static void populateD40()
	{
		
		
		//List<D40_PH_Mapping__c> d40_list_ford = [select id from D40_PH_Mapping__c];
		
		//delete d40_list_ford;
		
		List<D40_PIPG_MAPPING__c> d40_temp_list = [SELECT D40_Value__c, Lead_Product_Group__c, Product_Hierarchy_Group__c, Product_Interest__c FROM D40_PIPG_MAPPING__c];
		
		//Set<D40_PH_Mapping__c> d40_temp_list = new Set<D40_PH_Mapping__c>();
		
		List<String> product_interest_list = new List<String>();
		List<String> product_hierarcy_group_list = new List<String>();
		List<String> product_lead_group_list = new List<String>();
		
		for(D40_PIPG_MAPPING__c d40_temp:d40_temp_list )
		{
			product_interest_list.add(d40_temp.Product_Interest__c);
			product_hierarcy_group_list.add(d40_temp.Product_Hierarchy_Group__c);		
			product_lead_group_list.add(d40_temp.Lead_Product_Group__c);	
			
		}
		
		Map<String, id> pi_string_to_id = new Map<String, id>();
		List<Product_Interest__c> product_interest_list_e = [select id, name from PRODUCT_INTEREST__C where name in:product_interest_list];
		
		for(Product_Interest__c pi: product_interest_list_e)
		{
			pi_string_to_id.put(pi.name, pi.id);
		}
		
		Map<String, id> phg_string_to_id = new Map<String, id>();
		List<Product_Hierarchy__c> product_hierarcy_group_list_e = [select id, name from Product_Hierarchy__c where name in:product_hierarcy_group_list];
		
		for(Product_Hierarchy__c pi: product_hierarcy_group_list_e)
		{
			phg_string_to_id.put(pi.name, pi.id);
		}
		
		Map<String, id> plg_string_to_id = new Map<String, id>();
		List<Product_Group__c> product_lead_group_list_e = [select id, name from Product_Group__c where name in:product_lead_group_list];
		
		for(Product_Group__c pi: product_lead_group_list_e)
		{
			plg_string_to_id.put(pi.name, pi.id);
		}
		
		List<D40_PH_Mapping__c> d40_set = new List<D40_PH_Mapping__c>();
		
		for(D40_PIPG_MAPPING__c d40_temp:d40_temp_list )
		{
			D40_PH_Mapping__c d40 = new D40_PH_Mapping__c();
			d40.name = d40_temp.D40_Value__c;
			d40.Def_Product_Group_del__c = plg_string_to_id.get(d40_temp.Lead_Product_Group__c);
			d40.Def_Product_Interest__c = pi_string_to_id.get(d40_temp.Product_Interest__c);
			d40.Product_Hierarchy__c = phg_string_to_id.get(d40_temp.Product_Hierarchy_Group__c);
			
			d40_set.add(d40);
			
			
		}
		
		insert d40_set;
		
	}
	

}