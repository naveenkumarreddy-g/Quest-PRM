/* 
####################################
Developer Name : Rajesh Thumu
Description: This class is get the territory names and call the conflict checker class.
ITSM#/Project Name: DSG427903-SRC CONFLICT CHECKER.
Test Class Name: TMRouting_Test
Referenced in : ProductConfigController,LocationConfigController,NamedAccountController,UMP Trigger,UML Trigger,UNA Trigger.  
Reviewed By:
####################################
*/

Public class SRC_Conflict_Checker_Handler{
	public static boolean srctriggerflag=false;
	public static List<String>Territorynames=new List<String>();
	public static  SRC_Conflict_Checker cw=new SRC_Conflict_Checker();
	
	public static void callConflictChecker(String action,String userid,String srcid,String srcname,String cws){
	
		//instead of territories associated to user, get territories associated to src
		for (src_territory__c t : [select id, territory_name__c, territory_id__c from src_territory__c where sales_rep_configuration__c = :srcId])
		{
			TerritoryNames.add(t.territory_name__c);
		}
		system.debug('territories--'+Territorynames);
		
		if(Territorynames.size()>0){
			cw.Find_Matching_SRC(Territorynames,srcname,userid,action,cws);
			system.debug('results--'+cw.productmatches);
		}  
	}
}