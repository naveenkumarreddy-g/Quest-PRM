@isTest(seealldata = false)
public class Sales_Rep_Search_Controller_Test {
    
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
			countryToIns.add(new country__c(name='France', Global_Geographic_Region__c = 'EMEA', active__c = true));
			countryToIns.add(new country__c(name='United States', Global_Geographic_Region__c = 'NAM', active__c = true));
			insert countryToIns;
			
			List<state__c> stToIns = new List<State__c>();
			stToIns.add(new State__c(Name = 'Oklahoma', Val__c = 'OK', country__c = countryToIns[1].id));
			stToIns.add(new State__c(Name = 'Texas', Val__c = 'TX', country__c = countryToIns[1].id));
			insert stToIns;
			
			List<Product_Group__c> pgIns = new List<Product_Group__c>();
			pgIns.add(new Product_Group__c(Name = 'IM-Group', Name__c = 'IM-Group', Organization__c = 'IM', isActive__c = true));
			pgIns.add(new Product_Group__c(Name = 'PM-Group', Name__c = 'PM-Group', Organization__c = 'MPM', isActive__c = true));
			pgIns.add(new Product_Group__c(Name = 'OI-Group', Name__c = 'OI-Group', Organization__c = 'OI', isActive__c = true));
			insert pgIns;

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
		
            Sales_Rep_Configuration__c srcOk = createSRC(UserInfo.getUserId(), 'Sales Rep', 'Response', newTerr[2].id, newTerr[2].name);
            addProduct(srcOK, pgIns[0], 'ALL', 'ALL');
		}
	}
    
    private static testMethod void test_allMatch()
    {
        Test.StartTest();
        Sales_Rep_Search_Controller src = new Sales_Rep_Search_Controller();

		list<selectOption> grs = src.getGRs();
        list<selectOption> bus = src.getBUs();
        list<selectOption> aos = src.getAssignmentObjects();
        list<selectOption> ats = src.getAccountTypes();
        list<selectOption> rts = src.getRoutingTypes();
        list<selectOption> srs = src.getSalesRoles();
        list<selectOption> cts = src.getCompTypes();
        list<selectOption> drs = src.getDealRegs();
        list<selectOption> ecs = src.getEmployeeCounts();
        list<selectOption> sas = src.getSalesAmounts();
        
        system.debug('grs ' + grs);
        system.debug('bus ' + bus);
        system.debug('aos ' + aos);
        system.debug('ats ' + ats);
        system.debug('rts ' + rts);
        system.debug('srs ' + srs);
        system.debug('cts ' + cts);
        system.debug('drs ' + drs);
        system.debug('ecs ' + ecs);
        system.debug('sas ' + sas);

        src.Clear();
        
        src.selectedBU = new list<string>{'IM'};
        src.pullProducts();
        system.debug('products ' + src.gProductOptionList);
        
        src.selectedPG = new list<string>{src.gProductOptionList[0].getLabel()};
        
        src.selectedGR = 'NAM';
        src.pullCountries();
		system.debug('countries ' + src.gCountriesList);        
        
        src.selectedCtry = src.gCountriesList[1].getLabel();
        src.pullStates();
		system.debug('states ' + src.gStatesList);
        
        src.getSalesReps();
        system.debug('reps ' + src.salesrepoptionlist);
        
        src.getManagers();
        system.debug('mgrs ' + src.ManagerOptionList);
        
        src.selectedState = src.gStatesList[0].getLabel();
        src.selectedat = 'Commercial';
        
        src.selectedAO = new list<string>{aos[0].getLabel()};
        src.selectedRT = new list<string>{rts[0].getLabel()};
        src.selectedDR = drs[0].getLabel();
		src.selectedCT = cts[0].getLabel();
        
        src.runQuery();
        
		List<TMRouting_Helper.territory> terrList = new list<TMRouting_Helper.territory>();
		src.queryForSRC(terrList, 'Commercial');        
    }
    
    private static testMethod void test_BUandPG()
    {
        Test.StartTest();
        Sales_Rep_Search_Controller src = new Sales_Rep_Search_Controller();

		list<selectOption> grs = src.getGRs();
        list<selectOption> bus = src.getBUs();
        list<selectOption> aos = src.getAssignmentObjects();
        list<selectOption> ats = src.getAccountTypes();
        list<selectOption> rts = src.getRoutingTypes();
        list<selectOption> srs = src.getSalesRoles();
        list<selectOption> cts = src.getCompTypes();
        list<selectOption> drs = src.getDealRegs();
        list<selectOption> ecs = src.getEmployeeCounts();
        list<selectOption> sas = src.getSalesAmounts();
        
        system.debug('grs ' + grs);
        system.debug('bus ' + bus);
        system.debug('aos ' + aos);
        system.debug('ats ' + ats);
        system.debug('rts ' + rts);
        system.debug('srs ' + srs);
        system.debug('cts ' + cts);
        system.debug('drs ' + drs);
        system.debug('ecs ' + ecs);
        system.debug('sas ' + sas);

        src.Clear();
        
        src.selectedBU = new list<string>{'IM'};
        system.debug('selectedBU: ' + src.selectedBU);
        
        src.pullProducts();
        system.debug('products ' + src.gProductOptionList);
        
        src.selectedPG = new list<string>{src.gProductOptionList[0].getLabel()};
        
        src.selectedGR = 'NAM';
        src.pullCountries();
		system.debug('countries ' + src.gCountriesList);        
        
        src.selectedCtry = src.gCountriesList[1].getLabel();
        src.pullStates();
		system.debug('states ' + src.gStatesList);
        
        src.getSalesReps();
        system.debug('reps ' + src.salesrepoptionlist);
        
        src.getManagers();
        system.debug('mgrs ' + src.ManagerOptionList);
        
        src.selectedState = src.gStatesList[0].getLabel();
        src.selectedat = 'Commercial';
        
        src.selectedAO = new list<string>{aos[0].getLabel()};
        src.selectedRT = new list<string>{rts[0].getLabel()};
        src.selectedDR = drs[0].getLabel();
		src.selectedCT = cts[0].getLabel();
        
        src.runQuery();
        
		List<TMRouting_Helper.territory> terrList = new list<TMRouting_Helper.territory>();
		src.queryForSRC(terrList, 'Commercial');        
    }

    private static testMethod void test_justBU()
    {
        Test.StartTest();
        Sales_Rep_Search_Controller src = new Sales_Rep_Search_Controller();

		list<selectOption> grs = src.getGRs();
        list<selectOption> bus = src.getBUs();
        list<selectOption> aos = src.getAssignmentObjects();
        list<selectOption> ats = src.getAccountTypes();
        list<selectOption> rts = src.getRoutingTypes();
        list<selectOption> srs = src.getSalesRoles();
        list<selectOption> cts = src.getCompTypes();
        list<selectOption> drs = src.getDealRegs();
        list<selectOption> ecs = src.getEmployeeCounts();
        list<selectOption> sas = src.getSalesAmounts();
        list<selectOption> sgs = src.getAccountSegments();
        
        system.debug('grs ' + grs);
        system.debug('bus ' + bus);
        system.debug('aos ' + aos);
        system.debug('ats ' + ats);
        system.debug('rts ' + rts);
        system.debug('srs ' + srs);
        system.debug('cts ' + cts);
        system.debug('drs ' + drs);
        system.debug('ecs ' + ecs);
        system.debug('sas ' + sas);
        system.debug('sgs ' + sgs);

        src.Clear();
        
        src.selectedBU = new list<string>{'IM'};
        system.debug('selectedBU: ' + src.selectedBU);
        
        src.selectedGR = 'NAM';
        src.pullCountries();
		system.debug('countries ' + src.gCountriesList);        
        
        src.selectedCtry = src.gCountriesList[1].getLabel();
        src.pullStates();
		system.debug('states ' + src.gStatesList);
        
        src.getSalesReps();
        system.debug('reps ' + src.salesrepoptionlist);
        
        src.getManagers();
        system.debug('mgrs ' + src.ManagerOptionList);
        
        src.selectedState = src.gStatesList[0].getLabel();
        src.selectedat = 'Commercial';
        
        src.selectedAO = new list<string>{aos[0].getLabel()};
        src.selectedRT = new list<string>{rts[0].getLabel()};
        src.selectedDR = drs[0].getLabel();
		src.selectedCT = cts[0].getLabel();
        
        src.selectedAS = sgs[0].getLabel();
        
        src.runQuery();
        
		List<TMRouting_Helper.territory> terrList = new list<TMRouting_Helper.territory>();
		src.queryForSRC(terrList, 'Commercial');        
    }
       
    private static testMethod void test_blankAT()
    {
        Test.StartTest();
        Sales_Rep_Search_Controller src = new Sales_Rep_Search_Controller();

        src.selectedGR = 'NAM';
        src.selectedCtry = 'United States';
        src.selectedState = 'Oklahoma';
        src.selectedat = '';
        src.selectedas = 'Strategic';
        
        src.runQuery();
        
		List<TMRouting_Helper.territory> terrList = new list<TMRouting_Helper.territory>();
		src.queryForSRC(terrList, '');        
    }    
   	// ****************************************************************
   	
	private static Sales_Rep_Configuration__c createSRC(Id userid, string mqlType, string assignmentType, id territoryId, string territory)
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
	private static void addProduct(Sales_Rep_Configuration__c src, product_group__c pg, string prodInt, string piPrimary)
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