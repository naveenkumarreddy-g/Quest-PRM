public class SalesRep_Config_TriggerHandler{
	
	public static boolean srctriggerflag=false;
	public static void ProcessSRC_Conflict_Records(String action,Map<Id,Sales_Rep_Configuration__c> newMap){
		
		Map<String,String> srctoUser=new Map<String,string>();
		Map<String,String> srcidtoname=new Map<String,String>();
		map<String,String>srcconflicts=new Map<String,String>();
		
		system.debug('trigger Action--'+action);   
		system.debug('Map Values--'+newMap.Values());   
		
		for(Sales_Rep_Configuration__c src: newMap.Values()){
			
			srctoUser.put(src.id,src.Sales_Rep_Name__c);
			srcidtoname.put(src.id,src.name);
			srcconflicts.put(src.id,src.Conflict_Warning__c);
		}
		system.debug('conflicts--'+srcconflicts);
		if(srctoUser.size()>0){
			for(String s:srctoUser.Keyset()){
				
				SRC_Conflict_Checker_Handler.callConflictChecker(action,srctoUser.get(s),s,srcidtoname.get(s),srcconflicts.get(s));
			}
		}
		
	}

	public static void addTerritories(List<Sales_Rep_Configuration__c> triggerNew) {

		List<SRC_Territory__c> toIns = new List<SRC_territory__c>();
		set<id> userIdSet = new set<id>();

		// Get users for the SRCs
		for (sales_rep_configuration__c src : triggerNew)
		{
			userIdSet.add(src.sales_rep_name__c);
		}

		if (userIdSet == null || userIdSet.size() == 0) return;

		// Get territories for users from active model
		map<id, List<UserTerritory2Association>> userMap = new map<id, list<UserTerritory2Association>>();
		for (UserTerritory2Association t : [select userid, territory2id, territory2.name from UserTerritory2Association
						where userId in :userIdSet and territory2.territory2model.state = 'Active']) {
			if (!userMap.containskey(t.userId)) userMap.put(t.userId, new List<UserTerritory2Association>());
			userMap.get(t.userId).add(t);
		}

		if (userMap == null || userMap.size() == 0) return;

		//Create territory records for each of the SRC rep's active territories
		for (Sales_Rep_Configuration__c src : triggerNew)
		{
			List<UserTerritory2Association> terrs;
			if (userMap.containskey(src.sales_rep_name__c)) terrs = userMap.get(src.sales_rep_name__c);
			if (terrs == null) continue;

			for (UserTerritory2Association t : terrs) {
				toIns.add(new src_territory__c(sales_rep_configuration__c = src.id, territory_id__c = t.territory2Id, territory_name__c = t.territory2.name));
			}
		}

		//Insert
		if (toIns != null && toIns.size() > 0)
			insert toIns;
	}

}