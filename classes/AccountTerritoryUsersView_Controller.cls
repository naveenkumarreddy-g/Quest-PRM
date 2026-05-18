public class AccountTerritoryUsersView_Controller {

	private static string ruleBased = 'Territory2AssignmentRule';
	private static string named = 'Territory2Manual';
	
	public static List<TerritoryView> territories {get; set;}
	
	@AuraEnabled
	public static list<HeaderActions> getPicklistValues(){

		list<HeaderActions> retMap = new list<HeaderActions>();

		//User
		retMap.add(getPicklist(null, 'user'));

		//Role in Territory
		Schema.DescribeFieldResult fieldResult = UserTerritory2Association.roleInTerritory2.getDescribe();
		retMap.add(getPicklist(fieldResult, 'role'));

		//SRC Deal Registration
		fieldResult = sales_rep_configuration__c.deal_registration__c.getDescribe();
		retMap.add(getPicklist(fieldResult, 'deal'));

		//SRC Comp Type
		fieldResult = sales_rep_configuration__c.comp_type__c.getDescribe();
		retMap.add(getPicklist(fieldResult, 'comp'));

		//Assignment Method 
		retMap.add(getPicklist(null, 'method'));

		//Product
		retMap.add(getPicklist(null, 'prod'));

		//Territory Type (sales team)should be just a list of what is returned for the current territory search, not all.
		// otherwise we get all of the junk

		return retMap;
	}

	private static HeaderActions getPicklist(schema.describeFieldResult fieldResult, string obj) {
		HeaderActions pickListValues = new HeaderActions(obj);
		pickListValues.actions.add(new HeaderAction('All', true, obj));

		if (fieldResult != null) {
			List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();

			for( Schema.PicklistEntry pickListVal : ple){
				pickListValues.actions.add(new HeaderAction(pickListVal.getValue(), false, obj));
			}  
		}
		else if (obj == 'method') {
			pickListValues.actions.add(new HeaderAction('Rule-Based', false, obj));
			pickListValues.actions.add(new HeaderAction('Named Account', false, obj));
		}
		else if (obj == 'prod') {
			List<product_group__c> prodGroups = [select id, name from product_Group__c where isactive__c = true and Organization__c  != null order by name];
			for (product_group__c pg : prodGroups){
				pickListValues.actions.add(new HeaderAction(pg.name, false, obj));
			} 						
		}
		else if (obj == 'user') {
			picklistValues.actions.clear();
			pickListValues.actions.add(new HeaderAction('All', false, obj));
			pickListValues.actions.add(new HeaderAction('Exclude Sharktank', true, obj));
		}
		return picklistValues;
	}

	@AuraEnabled
	public static string removeTerritory(string rowId, id acctId)
	{
		system.debug('removeTerritory with acctId ' + acctId + ' and rowId ' + rowId);
		
		if (string.isblank(rowId) || acctId == null) return 'rowId and acctId must be provided';
		
		try {
			//rowId is set below as territoryId|userId|<1 or 2 depending on assignment method>
			list<string> params = rowId.split(';');
			system.debug('removeTerritory params ' + params);
			
			string method = params[2] == '1' ? ruleBased : named;
			string terrId = params[0];
			
			system.debug('removeTerritory method = ' + method + ' terrId ' + terrId);
			
			string sql = 'select id from objectTerritory2Association ' +
						'where AssociationCause = :method and territory2Id = :terrId ' +
						'and objectId = :acctId';
				
			system.debug('removeTerritory sql = ' + sql);
			
			list<ObjectTerritory2Association> toDel = database.query(sql);
			
			system.debug('removeTerritory found records ' + toDel);
			
			if (toDel != null && toDel.size() > 0) {
				delete toDel;
                
                fixNamedAccountFields(acctId);
                
				return 'Territory-Account association was successfully deleted.';
			} else {
				return 'Could not find record to delete.';
			}
		} catch (Exception ex)
		{
			system.debug('error in removeTerritory: ' + ex.getMessage() + '\r\n\r\n' + ex.getStackTraceString());
			return ex.getmessage();
		}
	}
	
    @future
    public static void fixNamedAccountFields(id acctId) 
    {
        set<id> accountIdset = new set<id>();
        accountIdSet.add(acctId);
        
        NamedAccountAssignmentBatch b = new NamedAccountAssignmentBatch('', accountidset, null, 1);
        List<errorlog__c> errors = b.processAccounts(accountIdSet);
    }
    
	@AuraEnabled
	public static boolean canAddTerritory() {
		//return FeatureManagement.checkPermission('Territory_Management_Tab');
		List<PermissionSetAssignment > pSet = [select id from PermissionSetAssignment  where assigneeId = :userinfo.getuserid() and permissionSet.name = 'Territory_Management_Tab'];
		return !(pset == null || pset.size() == 0);
	}
	
	@AuraEnabled
	public static string addAcctToTerritory(id acctId, id terrId)
	{
		system.debug('in addAcctToTerritory ' + acctid + ' ' + terrId);
	 
		if (acctId == null || terrId == null) return 'Must provide an Account ID and a Territory Id';
		
		try {
			list<objectTerritory2Association> ot = [select id from objectTerritory2Association where objectId = :acctId and territory2Id = :terrId];
			if (ot == null || ot.size() == 0) {
				insert new objectTerritory2Association(objectId = acctId, territory2Id = terrId, AssociationCause = 'Territory2Manual');
				system.debug('saved territory');
                
                fixNamedAccountFields(acctId);
                
				return 'Account has been associated to the selected territory';
			}
			else {
				system.debug('already in territory');
				return 'Account is already associated to the selected territory';
			}
		} catch (Exception ex)
		{
			system.debug('error in addTerritory: ' + ex.getMessage() + '\r\n\r\n' + ex.getStackTraceString());
			return ex.getmessage();
		}
	} 

    @AuraEnabled
    public static string refreshNamedAccountFields(id acctId) {
        system.debug('in refreshNamedAccountFields ' + acctid);
        
        if (acctId == null) return 'Must provide an Account ID';
        
        try {
            fixNamedAccountFields(acctId);
            
            return 'Named Account fields will be refreshed shortly.';
        } catch (Exception ex)
        {
            system.debug('error in addTerritory: ' + ex.getMessage() + '\r\n\r\n' + ex.getStackTraceString());
            return ex.getmessage();
        }
    }
    
	@AuraEnabled
	public static List <TerritoryView> fetchTerritories(id acctId) {
		system.debug('in fetchTerritories with account id ' + acctid);
		getRecords(acctId);
		return territories;
	}
	
	public static void getRecords(id idCurrent) {
		map<id, List<TMRouting_Helper.territory>> acctTerrMap = null;

        string leadMsg = '';
        
		//Lead or account
		if (idCurrent.getSObjectType() == Schema.Lead.getSObjectType()) {

			//Get the account record
			//16809 LDW adding account segment to assignment rules, thus need it for lead territories
			List<lead> leadList = [select id, Zip_Postal_Code__c, State_Name__c, Account_Type_2__c, Country_Name__c,
									Eloqua_Matched_Contact__c, Eloqua_Matched_Contact__r.AccountId, Eloqua_Sales_Range__c, Eloqua_Employee_Range__c,
									Domain_Assignment_Result__c, Domain_Assignment_Match__c, Domain_Assignment_Match__r.name, 
									Eloqua_Num_of_Employees__c, Eloqua_Sales_Volume__c, TM_Multiple_Owner_found__c, Domain__c, industry, industry__c,
                                   Account_Segment__c
							from lead where id = :idCurrent];
            
			system.debug('lead = ' + leadList);

			//Get the territories
			acctTerrMap = TMRouting_Helper.getTerritories(TMRouting_Helper.LEADS_TERR, leadList);

            if (leadList != null && leadList.size() > 0) {
            	if (leadList[0].Eloqua_Matched_Contact__r.AccountId != null) leadMsg = 'Territories were retrieved from Eloqua Matched Contact\'s Account.  See the Eloqua Matching Info tab.';
                else if (leadList[0].Domain_Assignment_Match__c != null && leadList[0].Domain_Assignment_Result__c == 'Named') leadMsg = 'Territories were retrieved from Domain Matched Named Account.  See the Eloqua Matching Info tab.';
                else if (leadList[0].Domain_Assignment_Match__c != null && leadList[0].Domain_Assignment_Result__c == 'Domain Geo') leadMsg = 'Territories were retrieved from Domain Matched Geo Account.  See the Eloqua Matching Info tab.';
                else leadMsg = 'Territories were retrieved based only on the Lead\'s information.';
			}
		}
		else {
			//Get the account record
			List<account> acctList = [select id from account where id = :idCurrent];
			system.debug('account = ' + acctList);

			//Get the territories
			acctTerrMap = TMRouting_Helper.getTerritories(TMRouting_Helper.ACCOUNTS, acctList);
		}
		
		map<id, TMRouting_Helper.territory> terrMap = new map<id, TMRouting_Helper.territory>();
		if (acctTerrMap != null && acctTerrMap.size() > 0)
		{
			for (id k : acctTerrMap.keyset()) {
				for (TMRouting_Helper.territory terr : acctTerrMap.get(k)) {
					terrMap.put(terr.territoryid, terr);
				}
			}
		}

		territories = queryforReps(terrMap);
        
        //Return a message for leads territories
        if (territories != null && territories.size() > 0)
        {
            territories[0].msg = leadMsg;
        }
	}
		
	public static List<TerritoryView> queryforReps(map<id, TMRouting_Helper.territory> terrMap) {
		if(territories != null) return territories;
		
		system.debug('have territories ' + terrMap); 

		List<TerritoryView> returnList = new List<TerritoryView>();
		
		Map<id, list<UserTerritory2Association>> userMap = new map<id, List<UserTerritory2Association>>();
		set<id> userIdSet = new set<id>();
		for (UserTerritory2Association u : [select id, userid, user.name, user.manager.name, Territory2Id, territory2.name, isActive, roleInTerritory2
											from userTerritory2Association where territory2Id in :terrMap.keyset()
										   order by territory2.name])
		{
			if (!userMap.containskey(u.territory2Id)) userMap.put(u.territory2Id, new list<UserTerritory2Association>());
			userMap.get(u.territory2Id).add(u);
			userIdSet.add(u.userId);
		}
		
		system.debug('userMap: ' + userMap);
		system.debug('userIdSet: ' + userIdSet);
		
		//map<string, map<string, string>> userProds = new map<string, map<string, string>>();
		map<string, List<sales_rep_configuration__c>> userProds = new map<string, list<sales_rep_configuration__c>>();
		for (Sales_Rep_Configuration__c s : [select id, name, Sales_Rep_Name__c, Sales_Rep_Name__r.name, rollup_products_primary__c, sales_rep__c,
											comp_type__c, deal_registration__c,
											(select id, territory_id__c, territory_name__c from src_territories__r where territory_id__c in :terrMap.keyset())
											 from sales_rep_configuration__c where sales_rep_name__c in :userIdSet])
		{
			if (s.src_territories__r != null && s.src_territories__r.size() > 0)
			{
				for (src_territory__c t : s.src_territories__r)
				{
					//userProds.put(s.sales_rep_name__c + '|' + t.territory_name__c, new map<string, string>{s.name => s.rollup_products_primary__c});
					string key = s.sales_rep_name__c + '|' + t.territory_name__c;
					if (!userProds.containskey(key)) userProds.put(key, new list<sales_rep_configuration__c>());
						userProds.get(key).add(s);

					system.debug('src key : ' + key);
				}
			}
		}
		
		system.debug('userProds: ' + userProds);
		
		for (id terrId : terrMap.keyset()) {
			TMRouting_Helper.territory ot = terrMap.get(terrId);
			
			if (userMap.get(terrId) == null || userMap.get(terrId).size() == 0) {
				system.debug('adding territory with no user info: ' + ot.territoryName);
				returnList.add(getRecord(ot, null, null));
			}
			else
			{
				for (UserTerritory2Association ut : userMap.get(terrId))
				{
					string key = ut.userId + '|' + ot.territoryName;
					system.debug('have src key ' + key);
					
					if (!userProds.containskey(key) || userProds.get(key) == null) {
						system.debug('adding user without SRC ' + key);
						returnList.add(getRecord(ot, ut, null));
					} else {
						for (sales_rep_configuration__c src : userProds.get(key)) {
							system.debug('adding src ' + src.name);
							returnList.add(getRecord(ot, ut, src));
						}
					}
				}
			}
		}
		
		return returnList;
	}
	
	public static TerritoryView getRecord(TMRouting_Helper.territory ot, userTerritory2Association ut, sales_rep_configuration__c src) {
		
		TerritoryView tv = new TerritoryView();
		tv.terrId = ot.territoryId;
		tv.terrName = ot.territoryName;
		tv.asgnMethod = ot.assignmentType == ruleBased ? 'Rule-Based' : 'Named Account';
		tv.terrType = ot.territoryType;
		tv.rowId = ot.territoryId + ';';	//Need to have a unique rowId otherwise the sort fails

		if (ut != null) {
			tv.userId = ut.userId;
			tv.userName = ut.user.name;
			tv.userRole = ut.roleInTerritory2;
			tv.rowId += ut.userId + ';' + (ot.assignmentType == ruleBased ? '1' : '2') + ';';
			
			if (src != null)
			{
				tv.srcName = src.name;
				tv.srcLink = src.sales_rep__c;
				tv.products = src.rollup_products_primary__c;
				tv.compType = src.comp_type__c;
				tv.dealReg = src.deal_registration__c;
				tv.rowId += src.name;
			}
		} else {
			tv.rowId = ot.territoryId + ';null;' + (ot.assignmentType == ruleBased ? '1' : '2');
		}
		
		tv.highlighted = 'on';
		
		system.debug('adding tv: ' + tv);
		return tv;
	}
	
	public class TerritoryView {
		@AuraEnabled public string rowId {get; set;}
		@AuraEnabled public id terrId {get; set;}
		@AuraEnabled public string terrName {get; set;}
		@AuraEnabled public string terrType {get; set;}
		@AuraEnabled public string asgnMethod {get; set;}
		@AuraEnabled public id userId {get; set;}
		@AuraEnabled public string userName {get; set;}
		@AuraEnabled public string userRole {get; set;}
		@AuraEnabled public id srcId {get; set;}
		@AuraEnabled public string srcName {get; set;}
		@AuraEnabled public string srcLink {get;set;}
		@AuraEnabled public string compType {get;set;}
		@AuraEnabled public string dealReg {get;set;}
		@AuraEnabled public string products {get; set;}
		@AuraEnabled public string highlighted {get;set;}
        @AuraEnabled public string msg {get;set;}
	}
	
	public class HeaderActions {
		@AuraEnabled public string column;
		@AuraEnabled public list<HeaderAction> actions;
		public HeaderActions(string c) {
			column = c;
			actions = new list<HeaderAction>();
			system.debug('new headerActions ' + c);
		}
	}
	public class HeaderAction {
		@AuraEnabled public string label;
		@AuraEnabled public boolean checked;
		@AuraEnabled public string name;
		public HeaderAction(string l, boolean c, string obj) {
			label = l == null ? '' : l;
			checked = c;
			
			//Pattern nonAlphanumeric = Pattern.compile('[^a-zA-Z0-9]');
			//Matcher matcher = nonAlphanumeric.matcher(label);
			//string strippedLabel = matcher.replaceAll('');

			name = obj + '|' + label;	
			system.debug('new headerAction ' + l + ', ' + c + ', ' + name);
		}
	}
}