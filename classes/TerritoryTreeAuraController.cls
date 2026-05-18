public class TerritoryTreeAuraController {
	
	public class option {
		@AuraEnabled public string label;
		@AuraEnabled public string status;
		@AuraEnabled public string id;
		
		public option(string name, string status, string id) {
			this.label = name;
			if (!string.isblank(status)) this.label += ' (' + status + ')';
			this.status = status;
			this.id = id;
			
			system.debug('adding ' + name + ', ' + status + ', ' + id);
			system.debug('this ' + this);
		}
	}
	
	@AuraEnabled
	public static List<option> getTerritoryModels() {
		list<option> ret = new list<option>();
		
		ret.add(new option('-- Select a Territory Model --', null, null));
		
		for (Territory2Model m : [select id, name, state from Territory2Model where State in ('Active', 'Planning') order by name]) {
			system.debug('Territory Model List: ' + m.name);
			
			ret.add(new option(m.name, m.state, m.id));
		}
		return ret;
	}
	
	@AuraEnabled
	public static List<option> getUserRoles() {
		list<option> ret = new list<option>();
		ret.add(new option('', '', ''));

		Schema.DescribeFieldResult fieldResult = UserTerritory2Association.RoleInTerritory2.getDescribe();
		List<Schema.PicklistEntry> picklist = fieldResult.getPicklistValues();
		for (Schema.PicklistEntry s:picklist){
			ret.add(new option(s.getLabel(), '', s.getLabel()));
		}
		
		return ret;
	}
	
	public class Response {
		@AuraEnabled public String modelName;
		@AuraEnabled public List<item> items;
		
		public Response() { }
		public Response(String modelName, List<item> items) {
			this.modelName = modelName;
			this.items = items;
		}
	}
	
	@AuraEnabled
	public static Response getTerritoryTree(id territoryId){
		Response ret = new Response();
		
		//ID TerritoryID = '0MA8I00000000gCWAQ';	// '0MA8I00000000aJWAQ';	//ApexPages.currentPage().getParameters().get('territoryid');
		
		if (territoryId == null) return ret;
		
		String TerritoryName = [Select id, Name From Territory2Model where id =: TerritoryID].Name;
		system.debug('Territory Model: ' + TerritoryName);
		ret.modelName = territoryName;
		
		//Map to store final hierarchy
		map <id, item> items = new map <id, item>();
		
		//Map to store parent territory and list of children
		map<id, List<Territory2>> terrMapByParentId = new Map<Id, List<Territory2>>();
		
		//Query and add root nodes, build map of parent id & child territories
		for (Territory2 terr : [Select Id, Name , parentTerritory2Id, territory2type.MasterLabel
								From Territory2 Where Territory2ModelId =: TerritoryID order by name]) 
		{
			if (terr.parentTerritory2Id == null) {
				system.debug('adding top node ' + terr.name);
				items.put(terr.Id, new item(terr.id, terr.ParentTerritory2Id, terr.name, terr.Territory2Type.MasterLabel, true, null));
			}
			else {
				if (!terrMapByParentId.containskey(terr.ParentTerritory2Id))                            
					terrMapByParentId.put(terr.ParentTerritory2Id, new List<Territory2>());
				terrMapByParentId.get(terr.ParentTerritory2Id).add(terr);
			}
		}
		
		for (item rootNode : items.values())
		{
			rootNode.items = getChildNodes(rootNode.itemId, terrMapByParentId, 0);
		}
		
		ret.items = new list<item>(items.values());
		return ret;
	}
	
	private static List<item> getChildNodes(id parentId, map<id, List<Territory2>> terrMapByParentId, integer level) {
		List<item> ret = new list<item>();
		
		if (terrMapByParentId.containskey(parentId))
		{
			for (Territory2 terr : terrMapByParentId.get(parentId)) {
				system.debug('adding child node ' + terr.name + ' to level ' + level);
				item newNode = new item(terr.id, terr.ParentTerritory2Id, terr.name, terr.Territory2Type.MasterLabel, true, null);
				newNode.items = getChildNodes(terr.id, terrMapbyParentId, level+1);
				ret.add(newNode);
			}
		}
		
		return ret;
	}
	
	
	//Item Wrapper Class
	public class item{
		@AuraEnabled
		public Id itemId { get; set; }
		@AuraEnabled
		public Id parentId { get; set; }
		@AuraEnabled
		public String label {get; set;}
		@AuraEnabled
		public String type {get; set;}
		@AuraEnabled
		public String name {get; set; }
		@AuraEnabled
		public Boolean expanded {get; set;}
		@AuraEnabled
		public List<item> items {get; set;}
		@auraEnabled
		public List<TerrRule> rules {get; set;}
		@AuraEnabled
		public List<TerrUser> users {get; set;}
		
		public item(Id itemId, Id parentId, String name, String type, Boolean expanded, List<item> items){
			this.itemId = itemId;
			this.parentId = parentId;
			this.label = name;
			this.type = type;
			this.name = itemId;
			this.expanded = expanded;
			this.items = items;
		}
		public item(Territory2 terr, boolean expanded, list<item> items)
		{
			this.itemId = terr.id;
			this.parentId = terr.ParentTerritory2Id;
			this.label = terr.name;
			this.type = terr.Territory2Type.MasterLabel;
			this.name = terr.id;
			this.expanded = expanded;
			this.items = items;
		}
	}
	
	public class TerrUser {
        @AuraEnabled public string Id {get;set;}
		@AuraEnabled public string name {get;set;}
		@AuraEnabled public string role {get;set;}
		@auraEnabled public string userId;
		
		public TerrUser(string Id, string name, string role, string userId) {
			this.Id = Id;
			this.name = name;
			this.role = role;
			this.userId = userId;
		}
	}
	public class TerrRule {
		@AuraEnabled public string name {get;set;}
		@AuraEnabled public string rule {get;set;}
		@AuraEnabled public boolean inherited {get;set;}

		public TerrRule(string name, string rule, boolean inherited) {
			this.name = name;
			this.rule = rule;
			this.inherited = inherited;
		}
	}
	
	public class Territory {
		@AuraEnabled
		public string id { get; set; }
		@AuraEnabled
		public string name { get; set; }
		@AuraEnabled
		public List<TerrUser> users { get; set; }
		@AuraEnabled
		public List<TerrRule> rules { get; set; }
		
		public territory(Territory2 terr) {
			this.id = terr.id;
			this.name = terr.name;
			//addUsers(terr);
			//addRules(terr);
			
			system.debug('Territory Detail - Name: ' + this.name);
			//system.debug('Territory Detail - Users: ' + this.users);
			//system.debug('Territory Detail - Rules: ' + this.rules);
		}
	}
	
	//get node information based on Subject click
	@AuraEnabled
	public static Territory getTerritoryDetails(Id recordId){
		Territory2 terr = [Select Id, Name , parentTerritory2Id, parentTerritory2.parentTerritory2Id,
							parentTerritory2.parentTerritory2.parentTerritory2Id,
							parentTerritory2.parentTerritory2.parentTerritory2.parentTerritory2Id,
							parentTerritory2.parentTerritory2.parentTerritory2.parentTerritory2.parentTerritory2Id,
						   (select id, userId, user.name, user.isactive, IsActive, RoleInTerritory2 from UserTerritory2Associations)
						   From Territory2 Where id = :recordId limit 1];

		system.debug('have territory ' + terr.name + ' with id ' + terr.id);

		set<id> terrIdSet = new set<id>();

		id parentId = terr.parentTerritory2Id;
		system.debug('parent id ' + parentId);
		if (parentId != null) terrIdSet.add(parentId);
		
		parentId = terr.parentTerritory2.parentTerritory2Id;
		system.debug('parent id ' + parentId);
		if (parentId != null) terrIdSet.add(parentId);
		
		parentId = terr.parentTerritory2.parentTerritory2.parentTerritory2Id;
		system.debug('parent id ' + parentId);
		if (parentId != null) terrIdSet.add(parentId);
		
		parentId = terr.parentTerritory2.parentTerritory2.parentTerritory2.parentTerritory2Id;
		system.debug('parent id ' + parentId);
		if (parentId != null) terrIdSet.add(parentId);
		
		parentId = terr.parentTerritory2.parentTerritory2.parentTerritory2.parentTerritory2.parentTerritory2Id;
		system.debug('parent id ' + parentId);
		if (parentId != null) terrIdSet.add(parentId);
		
		Territory t = new Territory(terr);
		t.users = addUsers(terr.UserTerritory2Associations);
		
		//ObjectTerritory2Association has the isActive flag, is the list of rules for territory model, child is rule item
		//RuleTerritory2Association has the isInherited flag, links rule id (id of record above) to territory id

		//Get parent rules
		List<RuleTerritory2Association> theRules = [select ruleId, rule.masterLabel, rule.isActive, rule.booleanFilter, IsInherited, 
											territory2Id, territory2.name 
											from RuleTerritory2Association
											where rule.isActive = true
											and (Territory2Id = :recordId 
											  or (Territory2Id in :terrIdSet and isInherited = true))];
		if (theRules != null && theRules.size() > 0) t.rules = addRules(recordId, theRules);

		return t;
	}
	
	public static List<TerrUser> addUsers(list<userTerritory2Association> theList) {
		List<TerrUser> ret = new List<TerrUser>();
		
		if (theList != null) {
			for (UserTerritory2Association u : theList) {
				system.debug('addUsers: ' + u.user.name);
				ret.add(new TerrUser(u.Id, u.user.name, u.RoleInTerritory2, u.userId));
			}
		}
		
		return ret;
	}
	
	private static List<TerrRule> addRules(id terrId, list<RuleTerritory2Association> theList) {
		List<TerrRule> ret = new List<TerrRule>();
		
		if (theList != null && theList.size() > 0)
		{
			map<id, RuleTerritory2Association> ruleMap = new map<id, ruleTerritory2Association>();
			for (RuleTerritory2Association r : theList) {
				system.debug('addRules - ruleId ' + r.ruleId);
				ruleMap.put(r.ruleId, r);
			}
			
			if (ruleMap != null && ruleMap.size() > 0) {
				for (ObjectTerritory2AssignmentRule r : [select id, masterLabel, booleanFilter, 
														(select field, operation, value, sortOrder from ObjectTerritory2AssignmentRuleItems order by sortOrder)
														from ObjectTerritory2AssignmentRule
														where isActive = true and id in :ruleMap.keyset()]) 
				{
					system.debug('working on rule ' + r.masterLabel);
					
					string sql = getAssignmentRuleSQL(r);    
					boolean inherited = ruleMap.get(r.id).isInherited; //technically apply to children, only want this true if it's a parent rule flagged to inherit not this territory's rule flagged to inherit
					id ruleTerrId = ruleMap.get(r.id).territory2Id;
					ret.add(new TerrRule(r.masterLabel, sql, inherited && ruleTerrId == terrId ? false : inherited));
				}
				
			}
		}

		return ret;
	}
	
	public static string getAssignmentRuleSQL(ObjectTerritory2AssignmentRule r)
	{
		system.debug('getAssignmentRuleSQL : working on rule ' + r.masterLabel);
		
		List<string> numList = new list<string>();
		List<string> valueList = new list<string>();
		
		for (ObjectTerritory2AssignmentRuleItem c : r.ObjectTerritory2AssignmentRuleItems){
			numList.add('{' + (c.sortOrder - 1) + '}');
			if (c.value == null || c.value == '')
				valueList.add(c.field + ' ' + c.operation + ' NULL');
			else
				valueList.add(c.field + ' ' + c.operation + ' ' + string.join(c.value.split(','), ', '));
		}
		
		system.debug('getAssignmentRuleSQL : numList = ' + numList);
		system.debug('getAssignmentRuleSQL : valueList = ' + valueList);
		
		string sSQL = '';
		if (numList != null && numList.size() > 0) {
			string filter = r.booleanFilter;
			if (string.isblank(filter)) {
				sSQL = '(' + string.join(numList, ') \r\nAND (') + ')';
			}
			else
			{
				sSQL = filter.replaceall('\\d+', '({$0})');
				system.debug('sSQL before ' + sSQL);
				
				integer i = 1;
				do {
					sSQL = sSQL.replace('{' + i + '}', '{' + (i-1) + '}'); 
					system.debug('sSQL after ' + sSQL);
					if (sSQL.contains('{' + (i+1) + '}')) i++;
					else i=0;
				} while (i > 0);
			}
			sSQL = string.format(sSQL, valueList);
		}

		system.debug('getAssignmentRuleSQL : sSQL = ' + sSQL);

		return sSQL;
	}
	
	//updateTerritoryUser
	@AuraEnabled
	public static void updateTerritoryUser(string recordId, string userId, string role, string terrId) {

		system.debug('updateTerritoryUser : recordId ' + recordId + ', userId ' + userId + ', role ' + role + ', terrId ' + terrId);

		try {
			if (recordId == null || recordId == '')
			{
				system.debug('inserting new territory user');

				//Add
				UserTerritory2Association newRec = new UserTerritory2Association(userId = userId, RoleInTerritory2 = role, Territory2Id = terrId);
				insert newRec;
			}
			else {
				system.debug('updating territory user');

				//Update
				UserTerritory2Association rec = [select id, userid, RoleInTerritory2, Territory2Id from UserTerritory2Association where id = :recordId limit 1];
				if (rec.userId != userId) {
					//cannot update user, have to delete then re-add
					UserTerritory2Association newRec = new UserTerritory2Association(userId = userId, RoleInTerritory2 = role, Territory2Id = rec.Territory2Id);
					insert newRec;
					delete rec;
				} else if (rec.RoleInTerritory2 != role) {
					rec.RoleInTerritory2 = role;
					update rec;
				}
			}
		}
		catch (Exception ex)
		{
			system.debug(ex.getMessage());
		}
		
		
	}

	//removeTerritoryUser
	@AuraEnabled
	public static void removeTerritoryUser(string recordId) {

		system.debug('removeTerritoryUser : recordId ' + recordId);

		try {
			//Delete
			UserTerritory2Association rec = [select id, userid, RoleInTerritory2, Territory2Id from UserTerritory2Association where id = :recordId limit 1];
			delete rec;
		}
		catch (Exception ex)
		{
			system.debug(ex.getMessage());
		}
		
		
	}	
	
	public static void printItems(List<item> items)
	{
		for (item i : items) {
			system.debug('itemId = ' + i.itemId + ', parentId = ' + i.parentID + 
						 ', label = ' + i.label + ', type = ' + i.type + ', name = ' + i.name);
			printItems(i.items);        
		}
	}
	
}