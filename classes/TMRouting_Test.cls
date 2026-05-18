@isTest(seeAllData=false)
public class TMRouting_Test{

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
			switches.add(TestGenerateData_Q2C.createTriggerSwitch('LeadTrigger', true));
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

			List<Country__c> countryToIns = new List<Country__c>();        
			countryToIns.add(new country__c(name='France', active__c = true));
			countryToIns.add(new country__c(name='United States', active__c = true));
			insert countryToIns;
			
			List<state__c> stToIns = new List<State__c>();
			stToIns.add(new State__c(Name = 'Oklahoma', Val__c = 'OK', country__c = countryToIns[1].id));
			stToIns.add(new State__c(Name = 'Texas', Val__c = 'TX', country__c = countryToIns[1].id));
			insert stToIns;
			
			List<Product_Group__c> pgIns = new List<Product_Group__c>();
			pgIns.add(new Product_Group__c(Name = 'IM-Group', Name__c = 'IM-Group', isActive__c = true));
			pgIns.add(new Product_Group__c(Name = 'PM-Group', Name__c = 'PM-Group', isActive__c = true));
			pgIns.add(new Product_Group__c(Name = 'OI-Group', Name__c = 'OI-Group', isActive__c = true));
			insert pgIns;

			List<Product_Interest__c> piIns = new List<Product_Interest__c>();
			piIns.add(new Product_Interest__c(Name = 'IM-Int1', Name__C = 'IM-Int1', Product_Group__c = pgIns[0].id));
			piIns.add(new Product_Interest__c(Name = 'IM-Int2', Name__C = 'IM-Int2', Product_Group__c = pgIns[0].id));
			piIns.add(new Product_Interest__c(Name = 'ALL', Name__C = 'ALL', Product_Group__c = pgIns[0].id));
			piIns.add(new Product_Interest__c(Name = 'PM-Int1', Name__C = 'PM-Int1', Product_Group__c = pgIns[1].id));
			piIns.add(new Product_Interest__c(Name = 'PM-Int2', Name__C = 'PM-Int2', Product_Group__c = pgIns[1].id));
			piIns.add(new Product_Interest__c(Name = 'ALL', Name__C = 'ALL', Product_Group__c = pgIns[1].id));
			piIns.add(new Product_Interest__c(Name = 'OI-Int1', Name__C = 'OI-Int1', Product_Group__c = pgIns[2].id));
			piIns.add(new Product_Interest__c(Name = 'OI-Int2', Name__C = 'OI-Int2', Product_Group__c = pgIns[2].id));
			piIns.add(new Product_Interest__c(Name = 'ALL', Name__C = 'ALL', Product_Group__c = pgIns[2].id));
			insert piIns;
			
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
			
            id taskRTId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Quest_Lead_Response_Task').getRecordTypeId();
            task t = new Task(Product_Group__c = pgIns[0].id, Product_Interest__c = piIns[0].id, MQL_Type__c = 'Sales Rep', whoId = l.id, recordtypeId = taskRTId);
            insert t;
		}

	}
	
	// *****************************************************************

	private static void testAssignLead(string prodGroup, string prodInt, string prodPrimary, string country, string state, string mql, string assignObj, string territory, boolean shouldMatch, boolean shouldBeMultiple)
	{
		//Get source data
		Product_Group__c pg = [select id, name from product_Group__c where name = :prodGroup limit 1];
		Product_Interest__c pi = [select id, name from product_interest__c where name = :prodInt limit 1];
		Country__c c = [select id from country__c where name = :country limit 1];
		State__c s = [select id from state__c where name = :state limit 1];
		Territory2 t = [select id, name from territory2 where name = :territory limit 1];
        
		Sales_Rep_Configuration__c srcOk = createSRC(UserInfo.getUserId(), mql, assignObj, t.id, t.name);
		addProduct(srcOK, pg, pi.name, prodPrimary);

		system.debug('*** ldw test1 ************* src ' + srcOK);

        lead l = [select id from lead where firstname = 'LeadRoutingTest' limit 1];
        Task k = [select id, Product_Group__c, product_interest__c, MQL_Type__c from Task where whoId = :l.id];

        k.product_group__c = pg.id;
        k.product_interest__c = pi.id;
        k.mql_type__c = mql;
        update k;
        
		Test.StartTest();
		
		system.debug('***************************************************');
		
		l = [select id, routing_type__c, product_group__c, product_group__r.name,
						product_interest__c, product_interest__r.name,
						Eloqua_Matched_Contact__c, Eloqua_Matched_Contact__r.AccountId, eloqua_employee_range__c, eloqua_sales_range__c,
						country_name__c, zip_postal_code__c, state_name__c, account_type_2__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c 
             from lead where id = :l.id limit 1];
		
		system.debug('*** ldw runGeoTest l = ' + l);
		
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;
		
		l.Product_Group__c = pg.id;  
		l.Product_Interest__c = pi.id;  
		l.routing_type__c = mql;
        l.run_assignment__c = true;
		update l;
		
        test.stoptest();
        
		l = [select id, ownerid, tm_multiple_owner_found__c from lead where id = :l.id limit 1];
		
		srcOK = [select id, name from sales_rep_configuration__c where id = :srcOK.id limit 1];
		system.debug('owner is ' + l.ownerid + ', mult field is ' + l.TM_Multiple_Owner_found__c);
		
		if (shouldMatch)
		{
			system.assert(l.ownerid == UserInfo.getUserId(), 'Owner should be the SRC rep'); 
			system.assert(l.TM_Multiple_Owner_found__c != null && l.TM_Multiple_Owner_found__c.contains(srcOK.name));        
		}
		else if (shouldBeMultiple)
		{
			system.assert(l.ownerid == TMRouting.UNASSIGNED_QUEUE, 'Should be unassigned queue'); 
			system.assert(l.TM_Multiple_Owner_found__c.contains(srcOK.name));        
		}
		else
		{
			system.assert(l.ownerid != UserInfo.getUserId(), 'Owner not match'); 
			system.assert(l.TM_Multiple_Owner_found__c == null || !l.TM_Multiple_Owner_found__c.contains(srcOK.name));        
		}
	}

	private static testmethod void test_Response_NamedContact_noMatchTerritory()
	{
		testAssignLead('IM-Group', 'IM-Int1', '', 'United States', 'Oklahoma', 'Sales Rep', 'Lead', 'TestNode-IM-USA-TX', false, false);
	}
	
	private static testmethod void test_Response_NamedContact_noMatchMQL()
	{
		testAssignLead('IM-Group', 'IM-Int1', '', 'United States', 'Oklahoma', 'Renewals', 'Lead', 'TestNode-IM-USA-OK', false, false);
	}

    private static testmethod void test_assignLead() {
        Lead l = [select id, run_assignment__c, firstname, lastname, company, country__c, state__c, zip_postal_code__c from lead where firstname = 'LeadRoutingTest'];
		system.debug('*** ldw test1 lead id ' + l.id);

		test.starttest();
        
        l.run_assignment__c = true;
        update l;

        test.stoptest();
    }
        
   	// ****************************************************************
   	
	public static Sales_Rep_Configuration__c createSRC(Id userid, string mqlType, string assignmentType, id territoryId, string territory)
	{
		Sales_Rep_Configuration__c sr = new Sales_Rep_Configuration__c();
		sr.Sales_Rep_Name__c = userid;
		sr.Assignment_Object__c = assignmentType;
		sr.MQL_Type__c = mqlType;
		insert sr;

		src_territory__c t = new src_territory__c(sales_rep_configuration__c = sr.id, territory_id__c = territoryId, territory_name__c = territory);
		insert t;

		return sr;
	}
	public static void addProduct(Sales_Rep_Configuration__c src, product_group__c pg, string prodInt, string piPrimary)
	{
		User_Mapping_Product__c um = new User_Mapping_Product__c();
		um.Product_Interests__c = prodInt;
		um.PI_Primary__c = piPrimary;
		um.Sales_Rep_Configuration__c = src.id;
		um.user__c = src.Sales_Rep_Name__c;
		um.Product_Group__c = pg.Id;
		insert um;

		system.debug('*** ldw adding user mapping product ' + prodInt + ', ' + piPrimary + ', ' + src.id + ', ' + src.Sales_Rep_Name__c + ', ' + pg.id + ', ' + pg.name);
	}       

}