@isTest(seeAllData=false)
public class TMRouting_Helper_Test{

	//////    
	@testsetup
	private static void setup()
	{
		User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
		System.runAs (thisUser) {
			
			List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('TaskBeforeSwitch', false));
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('TaskAfterSwitch', false));
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('Activity_Territory_Assignment', false));
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('LeadTrigger', false));
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpptyPartner', false));
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));			// if false then exit
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', false));	// if true then exit
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));			// if false then exist
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('CPQQuoteTrigger', true));
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', true));
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('TransferSRCResponseTrigger', false));
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingLocationTrigger', false));
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingProductTrigger', false));
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('Lead_Account_Group_Assignment', false));
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('Lead_Territory_Assignment', false));
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('MergeLogicInResponseTrigger', false));
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('CampaignMemberLogicInResponseTrigger', false));
            switches.add(TestGenerateData_Q2C.createTriggerSwitch('Account_Territory_Assignment', false));
			upsert switches;
			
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
			criteriaToInsert.add(new ObjectTerritory2AssignmentRuleItem(RuleId = ruleToIns[0].id, Field='Account.BillingCountry', Operation = 'equals', SortOrder = 1, Value = 'United States' ));
			criteriaToInsert.add(new ObjectTerritory2AssignmentRuleItem(RuleId = ruleToIns[1].id, Field='Account.BillingState', Operation = 'equals', SortOrder = 2, Value = 'OK,Oklahoma' ));
			criteriaToInsert.add(new ObjectTerritory2AssignmentRuleItem(RuleId = ruleToIns[2].id, Field='Account.BillingState', Operation = 'equals', SortOrder = 2, Value = 'TX,Texas' ));
			insert criteriaToInsert;
	
			List<RuleTerritory2Association> ruleXref = new List<RuleTerritory2Association>();
			ruleXref.add(new RuleTerritory2Association(RuleId = ruleToIns[0].id, Territory2Id = newTerr[1].id, isInherited = true));//usa
			ruleXref.add(new RuleTerritory2Association(RuleId = ruleToIns[0].id, Territory2Id = newTerr[4].id, isInherited = true));//usa
			
			ruleXref.add(new RuleTerritory2Association(RuleId = ruleToIns[1].id, Territory2Id = newTerr[2].id));//ok
			ruleXref.add(new RuleTerritory2Association(RuleId = ruleToIns[2].id, Territory2Id = newTerr[3].id));//tx
			insert ruleXref;
			
			List<UserTerritory2Association> userXref = new List<UserTerritory2Association>();
			userXref.add(new UserTerritory2Association(UserId = thisUser.id, Territory2Id = newTerr[1].id));
			userXref.add(new UserTerritory2Association(UserId = thisUser.id, Territory2Id = newTerr[2].id));
			userXref.add(new UserTerritory2Association(UserId = thisUser.id, Territory2Id = newTerr[3].id));
			userXref.add(new UserTerritory2Association(UserId = thisUser.id, Territory2Id = newTerr[4].id));
			insert userXref;

			List<Country__c> countryToIns = new List<Country__c>();        
			countryToIns.add(new country__c(name='France', active__c = true));
			countryToIns.add(new country__c(name='United States', active__c = true));
			insert countryToIns;
			
			List<state__c> stToIns = new List<State__c>();
			stToIns.add(new State__c(Name = 'Oklahoma', Val__c = 'OK', country__c = countryToIns[1].id));
			stToIns.add(new State__c(Name = 'Texas', Val__c = 'TX', country__c = countryToIns[1].id));
			insert stToIns;
			
			Account a = TestGenerateData.createAccount('LeadRoutingTest', 'Commercial', null, 'United States', 'Oklahoma', '10000', '');
			a.billingcity = 'Nicetown';
			update a;
			
			ObjectTerritory2Association link = new ObjectTerritory2Association(ObjectId = a.id, Territory2Id = newTerr[2].id, AssociationCause = 'Territory2Manual' );
			insert link;

			a = [select id, name, type, billingcity, billingstate, billingcountry, billingpostalcode from account where id = :a.id limit 1];
			link = [select id, objectid, object.name, territory2id, territory2.name, associationcause from ObjectTerritory2Association where objectId = :a.id limit 1];
			system.debug('test setup - account = ' + a);
			system.debug('test setup - link = ' + link.object.name + ', ' + link.territory2.name + ', ' + link.AssociationCause);
			
			contact cont = TestGenerateData.createContact(a.id, countryToIns[1].id, stToIns[0].id);

			Lead l = new Lead(FirstName = 'LeadRoutingTest', LastName = 'Nice', Company = 'Someplace Pleasant', Country__c = countryToIns[1].id, State__c = stToIns[0].id, City__c = 'Nicetown', Zip_Postal_Code__c = '10000');
			insert l;
           
		}

	}
	
	// *****************************************************************

	private static testmethod void test_Account()
	{
		Account a = [select id, name, type, billingstate, billingpostalcode, billingcountry from account where name = 'LeadRoutingTest' limit 1];
		
		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        Map<id, List<TMRouting_Helper.territory>> ret = TMRouting_Helper.getTerritories(TMRouting_Helper.ACCOUNTS, new List <Account>{a});
		
		test.stoptest(); 
	}	

	private static testmethod void test_Lead()
	{
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       Account_Type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c, Industry__c, Industry, Account_Segment__c
                  from Lead where firstname = 'LeadRoutingTest' limit 1];		
        
		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        Map<id, List<TMRouting_Helper.territory>> ret = TMRouting_Helper.getTerritories(TMRouting_Helper.LEADS, new List <Lead>{l});
		
		test.stoptest(); 
	}	    
    
    private static testmethod void test_TerritorySearch()
	{
		Account a = new account(name = 'test', type = 'Commercial', billingstate = 'Oklahoma', billingcountry = 'United States');
		
		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        Map<id, List<TMRouting_Helper.territory>> ret = TMRouting_Helper.getTerritories(TMRouting_Helper.TERR_SEARCH, new List <Account>{a});
		
		test.stoptest(); 
	}	
    
    private static testmethod void test_Other()
	{
		Account a = new account(name = 'test', type = 'Commercial', billingstate = 'Oklahoma', billingcountry = 'United States');
		
		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        Map<id, List<TMRouting_Helper.territory>> ret = TMRouting_Helper.getTerritories('SOMETHING_ELSE', new List <Account>{a});
		
        TMRouting_Helper.assignee a1 = new TMRouting_Helper.assignee(null, null, '', '', '', '', null);
        TMRouting_Helper.assignee a3 = new TMRouting_Helper.assignee(null, null, '', '', '', null);
        TMRouting_Helper.assignee a2 = new TMRouting_Helper.assignee(null, '', '', '', null);
        TMRouting_Helper.territory t = new TMRouting_Helper.territory('', null, '', '');
        list<TMRouting_Helper.territory> terrList = new list<TMRouting_Helper.territory>();
        terrList.add(t);
        TMRouting_Helper.assignmentRule ar2 = new TMRouting_Helper.assignmentRule(null, '', null, '', '', null, '', 0, terrList);
        TMRouting_Helper.assignmentRule ar3 = new TMRouting_Helper.assignmentRule(new User_Mapping_Product__c(), '', null, '', null, terrList);
        TMRouting_Helper.assignmentRule ar4 = new TMRouting_Helper.assignmentRule(ar3, '', null, '', null, terrList);
		test.stoptest(); 
	}	    
    
    private static testmethod void test_EloquaMatchedContact()
	{
		Account a = [select id, name, type, billingstate, billingpostalcode, billingcountry from account where name = 'LeadRoutingTest' limit 1];
		Contact c = [select id from contact where accountid = :a.id];
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       Account_Type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c, Industry__c, Industry, Account_Segment__c
                  from Lead where firstname = 'LeadRoutingTest' limit 1];		
        l.eloqua_matched_contact__c = c.id;
        update l;
        
		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        Map<id, List<TMRouting_Helper.territory>> ret = TMRouting_Helper.getTerritories(TMRouting_Helper.LEADS, new List <Lead>{l});
            
		test.stoptest(); 
	}	    
}