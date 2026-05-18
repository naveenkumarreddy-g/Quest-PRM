@isTest(seealldata=false)
public class TerritoryTreeAuraController_Test {

		@testsetup
	private static void setup()
	{
		User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
		System.runAs (thisUser) {
			
			Territory2Model m = [select id from Territory2Model where State = 'Active' limit 1];
			List<Territory2Type> terriType   = [SELECT id, DeveloperName from Territory2Type LIMIT 1];
	
			List<territory2> newTerr = new list<territory2>();
			newTerr.add(new Territory2(DeveloperName = 'TestNode', Territory2ModelId=m.Id, Name='TestNode', Territory2TypeId=terriType[0].Id));
			newTerr.add(new Territory2(DeveloperName = 'TestNodeIM', Territory2ModelId=m.Id, Name='TestNode-IM-USA', Territory2TypeId=terriType[0].Id));
			newTerr.add(new Territory2(DeveloperName = 'TestNodeIMOK', Territory2ModelId=m.Id, Name='TestNode-IM-USA-OK', Territory2TypeId=terriType[0].Id));
			newTerr.add(new Territory2(DeveloperName = 'TestNodeIMTX', Territory2ModelId=m.Id, Name='TestNode-IM-USA-TX', Territory2TypeId=terriType[0].Id));
			newTerr.add(new Territory2(DeveloperName = 'TestNodePM', Territory2ModelId=m.Id, Name='TestNode-PM-USA', Territory2TypeId=terriType[0].Id));
			insert newTerr;
			
			newTerr[1].ParentTerritory2Id = newTerr[0].id;
			newTerr[2].ParentTerritory2Id = newTerr[1].id;
			newTerr[3].ParentTerritory2Id = newTerr[1].id;
			newTerr[4].ParentTerritory2Id = newTerr[0].id;
			update newTerr;
			
			system.debug([select developername, parentTerritory2.developername from territory2 where developername like 'TestNode%']);

			List<ObjectTerritory2AssignmentRule> ruleToIns = new List<ObjectTerritory2AssignmentRule>();
			ruleToIns.add(new ObjectTerritory2AssignmentRule(Territory2ModelId = m.id, DeveloperName = 'USA', MasterLabel = 'USA', ObjectType = 'Account', IsActive = true));
			ruleToIns.add(new ObjectTerritory2AssignmentRule(Territory2ModelId = m.id, DeveloperName = 'USAOK', MasterLabel = 'USA-OK', ObjectType = 'Account', IsActive = true));
			ruleToIns.add(new ObjectTerritory2AssignmentRule(Territory2ModelId = m.id, DeveloperName = 'USATX', MasterLabel = 'USA-TX', ObjectType = 'Account', IsActive = true));
			insert ruleToIns;
	
			List<ObjectTerritory2AssignmentRuleItem> criteriaToInsert = new list<ObjectTerritory2AssignmentRuleItem>();
			criteriaToInsert.add(new ObjectTerritory2AssignmentRuleItem(RuleId = ruleToIns[0].id, Field='Account.BillingCountry', Operation = 'notEqual', SortOrder = 1, Value = '' ));
			criteriaToInsert.add(new ObjectTerritory2AssignmentRuleItem(RuleId = ruleToIns[0].id, Field='Account.BillingCountry', Operation = 'equals', SortOrder = 2, Value = 'United States' ));
			criteriaToInsert.add(new ObjectTerritory2AssignmentRuleItem(RuleId = ruleToIns[1].id, Field='Account.BillingCountry', Operation = 'equals', SortOrder = 1, Value = 'United States' ));
			criteriaToInsert.add(new ObjectTerritory2AssignmentRuleItem(RuleId = ruleToIns[1].id, Field='Account.BillingState', Operation = 'equals', SortOrder = 2, Value = 'OK,Oklahoma' ));
			criteriaToInsert.add(new ObjectTerritory2AssignmentRuleItem(RuleId = ruleToIns[2].id, Field='Account.BillingCountry', Operation = 'equals', SortOrder = 1, Value = 'United States' ));
			criteriaToInsert.add(new ObjectTerritory2AssignmentRuleItem(RuleId = ruleToIns[2].id, Field='Account.BillingState', Operation = 'equals', SortOrder = 2, Value = 'TX,Texas' ));
			insert criteriaToInsert;
	
			List<RuleTerritory2Association> ruleXref = new List<RuleTerritory2Association>();
			ruleXref.add(new RuleTerritory2Association(RuleId = ruleToIns[0].id, Territory2Id = newTerr[1].id));//usa
			ruleXref.add(new RuleTerritory2Association(RuleId = ruleToIns[0].id, Territory2Id = newTerr[2].id));//usa
			ruleXref.add(new RuleTerritory2Association(RuleId = ruleToIns[0].id, Territory2Id = newTerr[3].id));//usa
			ruleXref.add(new RuleTerritory2Association(RuleId = ruleToIns[0].id, Territory2Id = newTerr[4].id));//usa
			
			ruleXref.add(new RuleTerritory2Association(RuleId = ruleToIns[1].id, Territory2Id = newTerr[3].id));//ok
			ruleXref.add(new RuleTerritory2Association(RuleId = ruleToIns[2].id, Territory2Id = newTerr[4].id));//tx
			insert ruleXref;
			
			List<UserTerritory2Association> userXref = new List<UserTerritory2Association>();
			userXref.add(new UserTerritory2Association(UserId = thisUser.id, Territory2Id = newTerr[1].id));
			userXref.add(new UserTerritory2Association(UserId = thisUser.id, Territory2Id = newTerr[2].id));
			userXref.add(new UserTerritory2Association(UserId = thisUser.id, Territory2Id = newTerr[3].id));
			userXref.add(new UserTerritory2Association(UserId = thisUser.id, Territory2Id = newTerr[4].id));
			insert userXref;
			
			ruleToIns[1].booleanFilter = '1 AND 2';
			ruleToIns[2].booleanFilter = '1 OR 2';
			update ruleToIns;
		}
	}

	private static testmethod void test1() {
		
		test.startTest();
		
		TerritoryTreeAuraController.getTerritoryModels();
		TerritoryTreeAuraController.getUserRoles();
		
		Territory2Model m = [select id from Territory2Model where state = 'Active' limit 1];
		Territory2 nOK = [select id from Territory2 where developerName = 'TestNodeIMOK' limit 1];
		Territory2 nTX = [select id from Territory2 where developerName = 'TestNodeIMTX' limit 1];
		
		TerritoryTreeAuraController.getTerritoryTree(m.id);
		TerritoryTreeAuraController.getTerritoryDetails(nOK.id);
		TerritoryTreeAuraController.getTerritoryDetails(nTX.id);
		
		//Add user
		User u = [select id from user where isactive = true and profile.name = 'Quest Sales Rep' limit 1];
		UserTerritory2Association xref = [select id from UserTerritory2Association where territory2Id = :nOK.id limit 1];
		TerritoryTreeAuraController.updateTerritoryUser(null, u.id, '', nOK.id);
		
		//Edit user
		TerritoryTreeAuraController.updateTerritoryUser(xref.id, userinfo.getUserId(), '', nOK.id);
		
		//Delete user
		TerritoryTreeAuraController.removeTerritoryUser(xref.id);
		
		test.stopTest();
	}
		
}