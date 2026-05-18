@isTest(seeAllData=true)
public class LeadAssignmentHandler_Test {
    
    ////
	//@testsetup	<-- need seeAllData = true in order to get territories to assign to a test account, in order to test geo domain assigmment.  Means no testSetup.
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
            
            Sales_Rep_Configuration__c srcOk = TMRouting_Test.createSRC(UserInfo.getUserId(), '', 'Lead', newTerr[4].id, newTerr[4].name);
			TMRouting_Test.addProduct(srcOK, pgIns[0], piIns[0].name, '');
            
            Account a = TestGenerateData.createAccount('LeadRoutingTest', 'Commercial', null, 'United States', 'Oklahoma', '10000', '');
			a.billingcity = 'Nicetown';
            a.website = 'www.gmailleadassignmenthandlertest.com';
			update a;

			contact cont = TestGenerateData.createContact(a.id, countryToIns[1].id, stToIns[0].id);

			Lead l = new Lead(FirstName = 'LeadRoutingTest', LastName = 'Nice', Company = 'Someplace Pleasant', 
                              Country__c = countryToIns[1].id, State__c = stToIns[0].id, City__c = 'Nicetown', Zip_Postal_Code__c = '10000',
                             Product_Group__c = pgIns[0].id, Product_Interest__c = piIns[0].id, Routing_Type__c = 'Sales Rep', ownerid = TMRouting.UNASSIGNED_QUEUE,
                             product_family__c = 'some family', source_info_link__c = 'www.cnn.com', registration_date__c = System.today(), 
                              asset_name__c = 'some asset', asset_code__c = 'some asset code', leadSource = 'Download - Trial');
			insert l;
           
            id taskRTId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Quest_Lead_Response_Task').getRecordTypeId();
            task t = new Task(Product_Group__c = pgIns[0].id, Product_Interest__c = piIns[0].id, MQL_Type__c = 'Sales Rep', 
                              whoId = l.id, recordtypeId = taskRTId, ownerid = TMRouting.UNASSIGNED_QUEUE,
                             product_family__c = 'some family', source_info_link__c = 'www.cnn.com', registration_date__c = System.today(), 
                              asset_name__c = 'some asset', asset_code__c = 'some asset code', lead_source__c = 'Download - Trial');
            insert t;          
            
            DNBConnect__D_B_Connect_Company_Profile__c d = new DNBConnect__D_B_Connect_Company_Profile__c(DNBConnect__PrimName__c = 'Some Name', PrimIndustCode_usSicV4__c = '0101', DNBConnect__DUNSNumber__c = 'linnaedkw');
            insert d;            
		}

	}
	
	// *****************************************************************
	//                  INVOCABLE - REASSIGNMENTS
	// *****************************************************************

    private static testmethod void test_InvocableError()
	{
        setup();
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       account_type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c
                  from Lead where firstname = 'LeadRoutingTest' limit 1];		

		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        
        LeadAssignmentHandler.InvocableRequest req = new LeadAssignmentHandler.InvocableRequest();
        req.leadId = l.id;
        req.action = 'AssignLeadXX';
        List<LeadAssignmentHandler.InvocableResponse> resp = LeadAssignmentHandler.InvokeService(new List<LeadAssignmentHandler.InvocableRequest>{req});
        
		test.stoptest(); 
        
        system.assert(resp[0].success == false, 'should have failed');
	}	
    
    private static testmethod void test_InvocableNoLeadId()
	{
        setup();
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       account_type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c
                  from Lead where firstname = 'LeadRoutingTest' limit 1];		

		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        
        LeadAssignmentHandler.InvocableRequest req = new LeadAssignmentHandler.InvocableRequest();
        req.leadId = null;
        req.action = 'AssignLead';
        List<LeadAssignmentHandler.InvocableResponse> resp = LeadAssignmentHandler.InvokeService(new List<LeadAssignmentHandler.InvocableRequest>{req});
        
		test.stoptest(); 
        
        system.assert(resp[0].success == false, 'should have failed');
	}    
        
    private static testmethod void test_Redo_EloquaMatchedContact1()
	{
        setup();
        
		Account a = [select id, name, type, billingstate, billingpostalcode, billingcountry from account where name = 'LeadRoutingTest' limit 1];
		Contact c = [select id from contact where accountid = :a.id];
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       account_type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c,
                  (select id from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
                  from Lead where firstname = 'LeadRoutingTest' limit 1];		
        
		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;
        
        l.eloqua_matched_contact__c = c.id;
        update l;
		
        system.debug('******************************************');
        
        LeadAssignmentHandler.InvocableRequest req = new LeadAssignmentHandler.InvocableRequest();
        req.leadId = l.id;
        req.action = 'AssignLead';
        List<LeadAssignmentHandler.InvocableResponse> resp = LeadAssignmentHandler.InvokeService(new List<LeadAssignmentHandler.InvocableRequest>{req});
        
        test.stoptest(); 
        
        system.assert(resp[0].success == true, 'should have been successful');
        system.assert(resp[0].reassign == false, 'should not be set to reassign');
        
        l = [select id, domain_assignment_result__c,TM_Multiple_Owner_found__c, run_assignment__c, ownerId,
             (select id, ownerid, domain_assignment_result__c, last_assignment_message__c from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
             from lead where id = :l.id limit 1];
        system.assert(l.domain_assignment_result__c == 'Skip', 'supposed to be a eloqua contact assignment');
        system.assert(l.tasks[0].domain_assignment_result__c == 'Skip', 'supposed to be a eloqua contact assignment');
        system.assert(l.ownerid == l.tasks[0].ownerid, 'Task owner should be lead owner');
	}
    
    // ***********************************************************
    //                 TASK BASED ASSIGNMENTS
    // ***********************************************************
    
    private static testmethod void test_Task_EloquaMatchedContact()
	{
        setup();
        
		Account a = [select id, name, type, billingstate, billingpostalcode, billingcountry from account where name = 'LeadRoutingTest' limit 1];
		Contact c = [select id from contact where accountid = :a.id];
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       account_type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c,
                  (select id from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
                  from Lead where firstname = 'LeadRoutingTest' limit 1];		
        
		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;
        
        l.eloqua_matched_contact__c = c.id;
        update l;
		
        system.debug('******************************************');
        
        set<id> leadIdSet = new set<id>{l.id};
        set<id> taskIdSet = new set<id>{l.tasks[0].id};
		LeadAssignmentHandler.doTaskAssignment(taskIdSet);
        
        test.stoptest(); 
        
        l = [select id, domain_assignment_result__c,TM_Multiple_Owner_found__c, run_assignment__c, ownerId,
             (select id, ownerid, domain_assignment_result__c, last_assignment_message__c from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
             from lead where id = :l.id limit 1];
        system.assert(l.domain_assignment_result__c == 'Skip', 'supposed to be a eloqua contact assignment');
        system.assert(l.tasks[0].domain_assignment_result__c == 'Skip', 'supposed to be a eloqua contact assignment');
        system.assert(l.ownerid == l.tasks[0].ownerid, 'Task owner should be lead owner');
	}
    
	private static testmethod void test_Task_NamedDomain_Inv()
	{
        setup();
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       account_type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c,
                  (select id from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
                  from Lead where firstname = 'LeadRoutingTest' limit 1];			
        
		Account a = [select id from account where name = 'LeadRoutingTest' limit 1];
        Territory2 t = [select id from territory2 where name = 'TestNode-PM-USA' limit 1];
        ObjectTerritory2Association link = new ObjectTerritory2Association(ObjectId = a.id, Territory2Id = t.id, AssociationCause = 'Territory2Manual' );
        insert link;
        
		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        l.Email = 'linnaekw@gmailleadassignmenthandlertest.com';
        update l;
		
        system.debug('******************************************');
        
        LeadAssignmentHandler.InvocableRequest req = new LeadAssignmentHandler.InvocableRequest();
        req.leadId = l.id;
        req.action = 'AssignLead';
        List<LeadAssignmentHandler.InvocableResponse> resp = LeadAssignmentHandler.InvokeService(new List<LeadAssignmentHandler.InvocableRequest>{req});
        
        test.stoptest(); 
        
        system.assert(resp[0].success == true, 'should have been successful');
        system.assert(resp[0].reassign == false, 'should not be set to reassign');
               
        l = [select id, domain_assignment_result__c,TM_Multiple_Owner_found__c, run_assignment__c, ownerId,
             (select id, ownerid, domain_assignment_result__c, last_assignment_message__c from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
             from lead where id = :l.id limit 1];
        system.assert(l.domain_assignment_result__c == 'Named', 'supposed to be a named domain assignment');
        system.assert(l.TM_Multiple_Owner_found__c.startswith('Domain Match (Named)'), 'tm owner message is wrong');
        system.assert(l.tasks[0].domain_assignment_result__c == 'Named', 'supposed to be a named domain assignment');
        system.assert(l.tasks[0].last_assignment_message__c.startswith('Domain Match (Named)'), 'tm owner message is wrong');
        system.assert(l.ownerid == l.tasks[0].ownerid, 'Task owner should be lead owner');        
	}

    private static testmethod void test_Task_NamedButWrongProd_Inv()
	{
        setup();
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       account_type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c,
                  (select id from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
                  from Lead where firstname = 'LeadRoutingTest' limit 1];	
        
		Account a = [select id from account where name = 'LeadRoutingTest' limit 1];
        Territory2 t = [select id from territory2 where name = 'TestNode-PM-USA' limit 1];
        ObjectTerritory2Association link = new ObjectTerritory2Association(ObjectId = a.id, Territory2Id = t.id, AssociationCause = 'Territory2Manual' );
        insert link;
        
        Product_Group__c pg = [select id from product_group__c where Name = 'PM-Group' limit 1];
        
        task tsk = [select id, product_group__c from task where whoId = :l.id limit 1];
        tsk.Product_Group__c = pg.id;
        update tsk;
        
        l.product_group__c = pg.id;
        update l;
        
		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        l.Email = 'linnaekw@gmailleadassignmenthandlertest.com';
        update l;
		
        system.debug('******************************************');
        
        LeadAssignmentHandler.InvocableRequest req = new LeadAssignmentHandler.InvocableRequest();
        req.leadId = l.id;
        req.action = 'AssignLead';
        List<LeadAssignmentHandler.InvocableResponse> resp = LeadAssignmentHandler.InvokeService(new List<LeadAssignmentHandler.InvocableRequest>{req});
        
        test.stoptest(); 
        
        system.assert(resp[0].success == true, 'should have been successful');
        //system.assert(resp[0].reassign == true, 'should be set to reassign'); 	<-- it's looking at lead status not task status, i'm not updating lead if task needs second pass
        
        l = [select id, domain_assignment_result__c,TM_Multiple_Owner_found__c, run_assignment__c, ownerId,
             (select id, ownerid, domain_assignment_result__c, last_assignment_message__c from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
             from lead where id = :l.id limit 1];
        system.assert(l.tasks[0].domain_assignment_result__c == 'Try Domain Geo', 'supposed to be try domain geo');	// task gets updated not lead
        system.assert(l.tasks[0].last_assignment_message__c.startswith('No named domain match'), 'tm owner message is wrong');
        system.assert(l.tasks[0].ownerid == TMRouting.UNASSIGNED_QUEUE, 'Lead owner should still be unassigned');
        system.assert(l.ownerid == l.tasks[0].ownerid, 'Task owner should be lead owner');              
	}    

    private static testmethod void test_Task_DomainGeoMatch_Inv()
	{
        setup();
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       account_type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c,
                  (select id from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
                  from Lead where firstname = 'LeadRoutingTest' limit 1];		
        
		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        l.Email = 'linnaekw@gmailleadassignmenthandlertest.com';
        update l;
		
        l.tasks[0].Domain_Assignment_Result__c = 'Try Domain Geo';
        l.tasks[0].Domain_Assignment_Match__c = null;
        l.tasks[0].last_assignment_message__c = 'No named domain match, queued for geo domain assignment.';
        l.tasks[0].OwnerId = TMRouting.UNASSIGNED_QUEUE;	//reset the owner
        update l.tasks[0];
        
        DNBConnect__D_B_Connect_Company_Profile__c d = [select id from DNBConnect__D_B_Connect_Company_Profile__c where DNBConnect__PrimName__c = 'Some Name' limit 1];
		Account a = [select id, D_B_Domestic_Ultimate_Account2__c  from account where name = 'LeadRoutingTest' limit 1];
        a.D_B_Domestic_Ultimate_Account2__c  = d.id;
        update a;        
        
        /* <-- need see all data = true otherwise test accounts don't get territory assignments
		list<objectTerritory2Association> terrList = [select objectId, territory2Id, territory2.Name, AssociationCause, 
							territory2.territory2model.name, territory2.territory2model.state, 
							Territory2.Territory2Type.MasterLabel 
							from objectTerritory2Association 
							where objectId = :a.id
							and territory2.territory2model.state = 'Active'];
		system.debug(terrList);        
		*/
        
        system.debug('******************************************');
        
        LeadAssignmentHandler.InvocableRequest req = new LeadAssignmentHandler.InvocableRequest();
        req.leadId = l.id;
        req.action = 'AssignLead';
        List<LeadAssignmentHandler.InvocableResponse> resp = LeadAssignmentHandler.InvokeService(new List<LeadAssignmentHandler.InvocableRequest>{req});
        
        test.stoptest(); 
        
        system.assert(resp[0].success == true, 'should have been successful');
        system.assert(resp[0].reassign == false, 'should not be set to reassign'); 
        
        l = [select id, domain_assignment_result__c,TM_Multiple_Owner_found__c, run_assignment__c, ownerId,
             (select id, ownerid, domain_assignment_result__c, last_assignment_message__c from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
             from lead where id = :l.id limit 1];
        system.assert(l.domain_assignment_result__c == 'Domain Geo', 'supposed to be a domain geo assignment');
        system.assert(l.TM_Multiple_Owner_found__c.startswith('Domain Match (Geo)'), 'tm owner message is wrong');
        system.assert(l.tasks[0].domain_assignment_result__c == 'Domain Geo', 'supposed to be a domain geo assignment');
        system.assert(l.tasks[0].last_assignment_message__c.startswith('Domain Match (Geo)'), 'tm owner message is wrong');
        system.assert(l.ownerid == UserInfo.getUserId(), 'Lead owner should be assigned to SRC rep');
        system.assert(l.ownerid == l.tasks[0].ownerid, 'Task owner should be lead owner'); 
        
	}

    private static testmethod void test_Task_NotNamedTryGeo()
	{
        setup();
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       account_type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c,
                  (select id from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
                  from Lead where firstname = 'LeadRoutingTest' limit 1];		
        
		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        l.Email = 'linnaekw@gmailleadassignmenthandlertest.com';
        update l;
		
        system.debug('******************************************');
        
        set<id> leadIdSet = new set<id>{l.id};
        set<id> taskIdSet = new set<id>{l.tasks[0].id};
		LeadAssignmentHandler.doTaskAssignment(taskIdSet);
        
        test.stoptest(); 
        
        l = [select id, domain_assignment_result__c,TM_Multiple_Owner_found__c, run_assignment__c, ownerId,
             (select id, ownerid, domain_assignment_result__c, last_assignment_message__c from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
             from lead where id = :l.id limit 1];
        system.assert(l.tasks[0].domain_assignment_result__c == 'Try Domain Geo', 'supposed to be a try domain geo');	// lead doesn't get updated only task
        system.assert(l.tasks[0].last_assignment_message__c.startswith('No named domain match'), 'tm owner message is wrong');
        system.assert(l.ownerid == TMRouting.UNASSIGNED_QUEUE, 'Lead owner should still be unassigned');
        system.assert(l.ownerid == l.tasks[0].ownerid, 'Task owner should be lead owner');  
	}

    private static testmethod void test_Task_NotNamedTryGeo_pass2()
	{
        setup();
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       account_type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c,
                  (select id, domain_assignment_result__c from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
                  from Lead where firstname = 'LeadRoutingTest' limit 1];		
        
		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        l.Email = 'linnaekw@gmailleadassignmenthandlertest.com';
        update l;

        l.tasks[0].domain_assignment_result__c = 'Try Domain Geo';	// pick up after first pass in test above.  won't find domain so will assign immediately as geo
		update l.tasks[0];
        
        system.debug('******************************************');
        
        set<id> leadIdSet = new set<id>{l.id};
        set<id> taskIdSet = new set<id>{l.tasks[0].id};
		LeadAssignmentHandler.doTaskAssignment(taskIdSet);
        
        test.stoptest(); 
        
        l = [select id, domain_assignment_result__c,TM_Multiple_Owner_found__c, run_assignment__c, ownerId,
             (select id, ownerid, domain_assignment_result__c, last_assignment_message__c from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
             from lead where id = :l.id limit 1];
        system.assert(l.tasks[0].domain_assignment_result__c == 'Geo', 'supposed to be set for assignment');	// only task set, not lead
        system.assert(l.ownerid == UserInfo.getUserId(), 'Lead owner should be assigned to SRC rep');
        system.assert(l.ownerid == l.tasks[0].ownerid, 'Task owner should be lead owner');  
	}
      
    private static testmethod void test_Task_DomainGeoWrongProduct()
	{
        setup();
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       account_type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c,
                  (select id from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
                  from Lead where firstname = 'LeadRoutingTest' limit 1];		
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        l.Email = 'linnaekw@gmailleadassignmenthandlertest.com';
        update l;
		
        Product_Group__c pg = [select id from product_group__c where Name = 'PM-Group' limit 1];
        l.tasks[0].Product_Group__c = pg.id;
        l.tasks[0].Domain_Assignment_Result__c = 'Try Domain Geo';
        l.tasks[0].Domain_Assignment_Match__c = null;
        l.tasks[0].last_assignment_message__c = 'No named domain match, queued for geo domain assignment.';
        l.tasks[0].OwnerId = TMRouting.UNASSIGNED_QUEUE;	//reset the owner
        update l.tasks[0];
        
        l.product_group__c = pg.id;
        update l;
        
        DNBConnect__D_B_Connect_Company_Profile__c d = [select id from DNBConnect__D_B_Connect_Company_Profile__c where DNBConnect__PrimName__c = 'Some Name' limit 1];
		Account a = [select id, D_B_Domestic_Ultimate_Account2__c  from account where name = 'LeadRoutingTest' limit 1];
        a.D_B_Domestic_Ultimate_Account2__c  = d.id;
        update a;        
        
		test.starttest();
        
        system.debug('**************************************');
        
        set<id> leadIdSet = new set<id>{l.id};
        set<id> taskIdSet = new set<id>{l.tasks[0].id};
		LeadAssignmentHandler.doTaskAssignment(taskIdSet);
        
        test.stoptest(); 
        
        l = [select id, domain_assignment_result__c,TM_Multiple_Owner_found__c, run_assignment__c, ownerId,
             (select id, ownerid, domain_assignment_result__c, last_assignment_message__c from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
             from lead where id = :l.id limit 1];
        system.assert(l.tasks[0].domain_assignment_result__c == 'Try Geo', 'supposed to be a named domain assignment');	// on task not lead
        system.assert(l.tasks[0].last_assignment_message__c.startswith('No geo domain match'), 'tm owner message is wrong');
        system.assert(l.ownerid == TMRouting.UNASSIGNED_QUEUE, 'Lead owner should be unassigned');
        system.assert(l.ownerid == l.tasks[0].ownerid, 'Task owner should be lead owner'); 
        
	}

    private static testmethod void test_Task_NoDomainMatchBasicGeo()
	{
        setup();
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       account_type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c,
                  (select id from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
                  from Lead where firstname = 'LeadRoutingTest' limit 1];		
        
		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        l.Email = 'linnaekw@gmailx.com';
        update l;

        l.tasks[0].Domain_Assignment_Result__c = 'Try Domain Geo';
        l.tasks[0].Domain_Assignment_Match__c = null;
        l.tasks[0].last_assignment_message__c = 'No named domain match, queued for geo domain assignment.';
        l.tasks[0].OwnerId = TMRouting.UNASSIGNED_QUEUE;	//reset the owner
		update l.tasks[0];
        
        system.debug('**************************************');
        
        set<id> leadIdSet = new set<id>{l.id};
        set<id> taskIdSet = new set<id>{l.tasks[0].id};
		LeadAssignmentHandler.doTaskAssignment(taskIdSet);
        
        test.stoptest(); 
        
        l = [select id, domain_assignment_result__c,TM_Multiple_Owner_found__c, run_assignment__c, ownerId,
             (select id, ownerid, domain_assignment_result__c, last_assignment_message__c from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
             from lead where id = :l.id limit 1];
        system.assert(l.domain_assignment_result__c == 'Geo', 'supposed to be a geo assignment');
        system.assert(l.TM_Multiple_Owner_found__c.startswith('GeoRep'), 'tm owner message is wrong');
        system.assert(l.tasks[0].domain_assignment_result__c == 'Geo', 'supposed to be a geo assignment');
        system.assert(l.tasks[0].last_assignment_message__c.startswith('GeoRep'), 'tm owner message is wrong');
        system.assert(l.ownerid == userInfo.getUserId(), 'Lead owner should be SRC Rep');
        system.assert(l.ownerid == l.tasks[0].ownerid, 'Task owner should be lead owner'); 
        
	}

    private static testmethod void test_Task_NoDomainMatchBasicGeo_MismatchProductInfo()
	{
        setup();
        
        system.debug('**************************************');
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                      account_type_2__c, Country_Name__c, 
                      eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
                      Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c,
                      product_group__c, product_interest__c, product_family__c, Source_Info_Link__c,
                      routing_type__c, registration_date__c, asset_name__c, asset_code__c, LeadSource,
                  (select id, product_group__c, Product_Interest__c, Product_Family__c, Link_Source__c,
                        MQL_Type__c, Registration_Date__c, Asset_Name__c, Asset_Code__c, Lead_Source__c,
                  		Domain_Assignment_Result__c, last_assignment_message__c, ownerId 
                   	from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
                  from Lead where firstname = 'LeadRoutingTest' limit 1];		
        
        product_group__c otherPG = [select id, (select id from product_interests__r) from product_group__c where Name = 'PM-Group' limit 1];

		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        l.Email = 'linnaekw@gmailx.com';
        l.product_group__c = otherPG.id;
        l.Product_Interest__c = otherPg.product_interests__r[0].id;
        l.product_family__c = 'some other family';
        l.source_info_link__c = 'www.facebook.com';
        l.routing_type__c = 'Renewals';
        l.registration_date__c = System.today() + 10;
        l.asset_name__c = 'some other asset name';
        l.asset_code__c = 'some other asset code';
        l.leadsource = 'White Papers';
        update l;

        l.tasks[0].Domain_Assignment_Result__c = 'Try Domain Geo';
        l.tasks[0].Domain_Assignment_Match__c = null;
        l.tasks[0].last_assignment_message__c = 'No named domain match, queued for geo domain assignment.';
        l.tasks[0].OwnerId = TMRouting.UNASSIGNED_QUEUE;	//reset the owner
		update l.tasks[0];
        
        system.assert(l.product_group__c != l.tasks[0].product_group__c, 'product group should not match');
        system.assert(l.product_interest__c != l.tasks[0].Product_Interest__c, 'product interest should not match');
        system.assert(l.product_family__c != l.tasks[0].Product_Family__c, 'product family should not match');
        system.assert(l.Source_Info_Link__c != l.tasks[0].Link_Source__c, 'source info link should not match');
        system.assert(l.routing_type__c != l.tasks[0].MQL_Type__c, 'routing type should not match');
        system.assert(l.registration_date__c != l.tasks[0].Registration_Date__c, 'registration date should not match');
        system.assert(l.asset_name__c != l.tasks[0].Asset_Name__c, 'asset name should not match');
        system.assert(l.asset_code__c != l.tasks[0].Asset_Code__c, 'asset code should not match');
        system.assert(l.LeadSource != l.tasks[0].Lead_Source__c, 'lead source should not match');
        
        set<id> leadIdSet = new set<id>{l.id};
        set<id> taskIdSet = new set<id>{l.tasks[0].id};
		LeadAssignmentHandler.doTaskAssignment(taskIdSet);
        
        test.stoptest(); 
        
        l = [select id, ownerId, Zip_Postal_Code__c, State_Name__c, 
                 account_type_2__c, Country_Name__c, 
                 eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
                 Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c,TM_Multiple_Owner_found__c, last_assignment_message__c,
                 product_group__c, product_interest__c, product_family__c, Source_Info_Link__c,
                 routing_type__c, registration_date__c, asset_name__c, asset_code__c, LeadSource,
                 (select id, product_group__c, Product_Interest__c, Product_Family__c, Link_Source__c,
                  		MQL_Type__c, Registration_Date__c, Asset_Name__c, Asset_Code__c, Lead_Source__c,
                  		Domain_Assignment_Result__c, last_assignment_message__c, ownerId
                  	from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
             from lead where id = :l.id limit 1];
        
        task t = l.tasks[0];
        
        system.assert(l.domain_assignment_result__c == 'Geo', 'supposed to be a geo assignment');
        system.assert(l.TM_Multiple_Owner_found__c.startswith('GeoRep'), 'tm owner message is wrong');
        system.assert(t.domain_assignment_result__c == 'Geo', 'supposed to be a geo assignment');
        system.assert(t.last_assignment_message__c.startswith('GeoRep'), 'tm owner message is wrong');
        system.assert(l.ownerid == userInfo.getUserId(), 'Lead owner should be SRC Rep');
        system.assert(l.ownerid == t.ownerid, 'Task owner should be lead owner'); 
    
        //Lead should reflect the first task assigned
        system.assert(l.product_group__c == t.product_group__c, 'product group should match: ' + l.Product_Group__c + ' ' + t.product_group__c);
        system.assert(l.product_interest__c == t.Product_Interest__c, 'product interest should match: ' + l.Product_Interest__c + ' ' + t.Product_Interest__c);
        system.assert(l.product_family__c == t.Product_Family__c, 'product family should match: ' + l.Product_Family__c + ' ' + t.Product_Family__c);
        system.assert(l.Source_Info_Link__c == t.Link_Source__c, 'source info link should match: ' + l.Source_Info_Link__c + ' ' + t.Link_Source__c);
        system.assert(l.routing_type__c == t.MQL_Type__c, 'routing type should match: ' + l.routing_type__c + ' ' + t.MQL_Type__c);
        system.assert(l.registration_date__c == t.Registration_Date__c, 'registration date should match: ' + l.Registration_Date__c + ' ' + t.Registration_Date__c);
        system.assert(l.asset_name__c == t.Asset_Name__c, 'asset name should match: ' + l.Asset_Name__c + ' ' + t.Asset_Name__c);
        system.assert(l.asset_code__c == t.Asset_Code__c, 'asset code should match: ' + l.Asset_Code__c + ' ' + t.Asset_Code__c);
        system.assert(l.LeadSource == t.Lead_Source__c, 'lead source should match: ' + l.LeadSource + ' ' + t.Lead_Source__c);
    }

    private static testmethod void test_Task_NoDomainMatchBasicGeoEloquaFields()
	{
        setup();
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       account_type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c,
                  (select id from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
                  from Lead where firstname = 'LeadRoutingTest' limit 1];		
        
		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        l.Email = 'linnaekw@gmailleadassignmenthandlertest.com';
        l.Eloqua_Num_of_Employees__c = 1000;
        l.Eloqua_Sales_Volume__c = 500000;
        update l;

        l.tasks[0].Domain_Assignment_Result__c = 'Try Domain Geo';
        l.tasks[0].Domain_Assignment_Match__c = null;
        l.tasks[0].last_assignment_message__c = 'No named domain match, queued for geo domain assignment.';
        l.tasks[0].OwnerId = TMRouting.UNASSIGNED_QUEUE;	//reset the owner
		update l.tasks[0];
        
        system.debug('**************************************');
        
        set<id> leadIdSet = new set<id>{l.id};
        set<id> taskIdSet = new set<id>{l.tasks[0].id};
		LeadAssignmentHandler.doTaskAssignment(taskIdSet);
        
        test.stoptest(); 
        
        l = [select id, domain_assignment_result__c,TM_Multiple_Owner_found__c, run_assignment__c, ownerId,
             (select id, ownerid, domain_assignment_result__c, last_assignment_message__c from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
             from lead where id = :l.id limit 1];
        system.assert(l.domain_assignment_result__c == 'Geo', 'supposed to be a geo assignment');
        system.assert(l.TM_Multiple_Owner_found__c.startswith('GeoRep'), 'tm owner message is wrong');
        system.assert(l.tasks[0].domain_assignment_result__c == 'Geo', 'supposed to be a geo assignment');
        system.assert(l.tasks[0].last_assignment_message__c.startswith('GeoRep'), 'tm owner message is wrong');
        system.assert(l.ownerid == userInfo.getUserId(), 'Lead owner should be SRC Rep');
        system.assert(l.ownerid == l.tasks[0].ownerid, 'Task owner should be lead owner'); 
	}

    private static testmethod void test_Task_SecondTask()
	{
        setup();
        
        User u = [select id from user where profile.name = 'Quest Sales Rep' and isactive = true limit 1];
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, account_type_2__c, Country_Name__c, 
                  	product_group__c, product_interest__c,
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
					Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c,
                  (select id, ownerid, domain_assignment_result__c, last_assignment_message__c from tasks where recordtype.developername = 'Quest_Lead_Response_Task')
                  from Lead where firstname = 'LeadRoutingTest' limit 1];		
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        l.Email = 'linnaekw@gmailx.com';
        l.OwnerId = u.id;	//already assigned once
        l.Eloqua_Num_of_Employees__c = 1000;
        l.Eloqua_Sales_Volume__c = 500000;
        update l;
        
        l.tasks[0].ownerid = u.id;
        update l.tasks[0];
        
		test.starttest();

        system.debug('**************************************');
        
        id taskRTId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Quest_Lead_Response_Task').getRecordTypeId();
        task t = new Task(Product_Group__c = l.product_group__c, Product_Interest__c = l.Product_Interest__c, MQL_Type__c = 'Sales Rep', 
                          whoId = l.id, recordtypeId = taskRTId, ownerid = TMRouting.UNASSIGNED_QUEUE, 
                          Domain_Assignment_Result__c = 'Try Geo', Run_Activity_Assignment__c = true);
        insert t;   
        
        test.stoptest(); 
        
        l = [select id, domain_assignment_result__c,TM_Multiple_Owner_found__c, run_assignment__c, ownerId,
             (select id, ownerid, owner.name, domain_assignment_result__c, Last_Assignment_Message__c, createddate from tasks where recordtype.developername = 'Quest_Lead_Response_Task' order by id)
             from lead where id = :l.id limit 1];
        system.debug(l.tasks[0]);
        system.debug(l.tasks[1]);
        system.assert(l.tasks[1].domain_assignment_result__c == 'Geo', 'supposed to be a geo assignment');	//<-- doesn't get updated on subsequent task
        system.assert(l.tasks[1].Last_Assignment_Message__c.startswith('GeoRep'), 'tm owner message is wrong');
        system.assert(l.ownerid == u.id, 'Lead owner is unchanged');
        system.assert(l.ownerid == l.tasks[0].ownerid, 'Task owner 1 should be lead owner'); 
        system.assert(l.tasks[1].ownerId == userInfo.getUserId(), 'Task owner 2 should be SRC Rep'); 
	}
    
    // ************************************************************** 
    //              LEAD BASED ASSIGNMENTS
    // ************************************************************** 
    
    private static testmethod void test_Lead_EloquaMatchedContact()
	{
        setup();
        
		Account a = [select id, name, type, billingstate, billingpostalcode, billingcountry, D_B_Domestic_Ultimate_Account2__c from account where name = 'LeadRoutingTest' limit 1];
		Contact c = [select id from contact where accountid = :a.id];
        
        DNBConnect__D_B_Connect_Company_Profile__c d = [select id from DNBConnect__D_B_Connect_Company_Profile__c where DNBConnect__PrimName__c = 'Some Name' limit 1];
        a.D_B_Domestic_Ultimate_Account2__c  = d.id;
        update a; 

        Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       account_type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c
                  from Lead where firstname = 'LeadRoutingTest' limit 1];		
        
		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;
        
        l.eloqua_matched_contact__c = c.id;
        update l;
		
        task tsk = [select id, product_group__c from task where whoId = :l.id limit 1];
        delete tsk;
        
        system.debug('******************************************');
        
		l.Run_Assignment__c = true;
        update l;
        
        test.stoptest(); 
        
        l = [select id, domain_assignment_result__c,TM_Multiple_Owner_found__c, run_assignment__c, ownerId
             from lead where id = :l.id limit 1];
        system.assert(l.domain_assignment_result__c == 'Skip', 'supposed to be a eloqua contact assignment');
	}

	private static testmethod void test_Lead_NamedDomain()
	{
        setup();
        
		Account a = [select id, name, type, billingstate, billingpostalcode, billingcountry, D_B_Domestic_Ultimate_Account2__c from account where name = 'LeadRoutingTest' limit 1];
		Contact c = [select id from contact where accountid = :a.id];
        
        DNBConnect__D_B_Connect_Company_Profile__c d = [select id from DNBConnect__D_B_Connect_Company_Profile__c where DNBConnect__PrimName__c = 'Some Name' limit 1];
        a.D_B_Domestic_Ultimate_Account2__c  = d.id;
        update a; 
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       account_type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c
                  from Lead where firstname = 'LeadRoutingTest' limit 1];			
        
        Territory2 t = [select id from territory2 where name = 'TestNode-PM-USA' limit 1];
        ObjectTerritory2Association link = new ObjectTerritory2Association(ObjectId = a.id, Territory2Id = t.id, AssociationCause = 'Territory2Manual' );
        insert link;
		
        task tsk = [select id, product_group__c from task where whoId = :l.id limit 1];
        delete tsk;
        
		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        l.Email = 'linnaekw@gmailleadassignmenthandlertest.com';
        update l;
		
        system.debug('******************************************');
        
        LeadAssignmentHandler.InvocableRequest req = new LeadAssignmentHandler.InvocableRequest();
        req.leadId = l.id;
        req.action = 'AssignLead';
        List<LeadAssignmentHandler.InvocableResponse> resp = LeadAssignmentHandler.InvokeService(new List<LeadAssignmentHandler.InvocableRequest>{req});
        
        test.stoptest(); 
        
        system.assert(resp[0].success == true, 'should have been successful');
        system.assert(resp[0].reassign == false, 'should not be set to reassign');
               
        l = [select id, domain_assignment_result__c,TM_Multiple_Owner_found__c, run_assignment__c, ownerId
             from lead where id = :l.id limit 1];
        system.assert(l.domain_assignment_result__c == 'Named', 'supposed to be a named domain assignment');
        system.assert(l.TM_Multiple_Owner_found__c.startswith('Domain Match (Named)'), 'tm owner message is wrong');
	}

    private static testmethod void test_Lead_NotNamedTryDomainGeo()
	{
        setup();
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       account_type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c
                  from Lead where firstname = 'LeadRoutingTest' limit 1];		
        
        task tsk = [select id, product_group__c from task where whoId = :l.id limit 1];
        delete tsk;
        
		test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        l.Email = 'linnaekw@gmailleadassignmenthandlertest.com';
        update l;
		
        system.debug('******************************************');
        
        LeadAssignmentHandler.InvocableRequest req = new LeadAssignmentHandler.InvocableRequest();
        req.leadId = l.id;
        req.action = 'AssignLead';
        List<LeadAssignmentHandler.InvocableResponse> resp = LeadAssignmentHandler.InvokeService(new List<LeadAssignmentHandler.InvocableRequest>{req});
        
        test.stoptest(); 
        
        system.assert(resp[0].success == true, 'should have been successful');
        system.assert(resp[0].reassign == true, 'should be set to reassign');
        
        l = [select id, domain_assignment_result__c,TM_Multiple_Owner_found__c, run_assignment__c, ownerId
             from lead where id = :l.id limit 1];
        system.assert(l.domain_assignment_result__c == 'Try Domain Geo', 'supposed to be a try domain geo');	// lead doesn't get updated only task
        system.assert(l.TM_Multiple_Owner_found__c.startswith('No named domain match'), 'tm owner message is wrong');
        system.assert(l.ownerid == TMRouting.UNASSIGNED_QUEUE, 'Lead owner should still be unassigned');
	}

    private static testmethod void test_Lead_DomainGeo()
	{
        setup();
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       account_type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c, TM_Multiple_Owner_found__c
                  from Lead where firstname = 'LeadRoutingTest' limit 1];		
        
        task tsk = [select id, product_group__c from task where whoId = :l.id limit 1];
        delete tsk;
        
        test.starttest();
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        l.Domain_Assignment_Result__c = 'Try Domain Geo';
        l.Domain_Assignment_Match__c = null;
        l.TM_Multiple_Owner_found__c = 'No named domain match, queued for geo domain assignment.';
        l.OwnerId = TMRouting.UNASSIGNED_QUEUE;	//reset the owner
        l.Email = 'linnaekw@gmailleadassignmenthandlertest.com';
        update l;
		
        DNBConnect__D_B_Connect_Company_Profile__c d = [select id from DNBConnect__D_B_Connect_Company_Profile__c where DNBConnect__PrimName__c = 'Some Name' limit 1];
		Account a = [select id, D_B_Domestic_Ultimate_Account2__c  from account where name = 'LeadRoutingTest' limit 1];
        a.D_B_Domestic_Ultimate_Account2__c  = d.id;
        update a;        
        
        /* <-- need see all data = true otherwise test accounts don't get territory assignments
		list<objectTerritory2Association> terrList = [select objectId, territory2Id, territory2.Name, AssociationCause, 
							territory2.territory2model.name, territory2.territory2model.state, 
							Territory2.Territory2Type.MasterLabel 
							from objectTerritory2Association 
							where objectId = :a.id
							and territory2.territory2model.state = 'Active'];
		system.debug(terrList);        
		*/
        
        system.debug('******************************************');
        
        LeadAssignmentHandler.InvocableRequest req = new LeadAssignmentHandler.InvocableRequest();
        req.leadId = l.id;
        req.action = 'AssignLead';
        List<LeadAssignmentHandler.InvocableResponse> resp = LeadAssignmentHandler.InvokeService(new List<LeadAssignmentHandler.InvocableRequest>{req});
        
        test.stoptest(); 
        
        system.assert(resp[0].success == true, 'should have been successful');
        system.assert(resp[0].reassign == false, 'should not be set to reassign');
        
        l = [select id, domain_assignment_result__c,TM_Multiple_Owner_found__c, run_assignment__c, ownerId
             from lead where id = :l.id limit 1];
        system.assert(l.domain_assignment_result__c == 'Domain Geo', 'supposed to be a domain geo assignment');
        system.assert(l.TM_Multiple_Owner_found__c.startswith('Domain Match (Geo)'), 'tm owner message is wrong');
        system.assert(l.ownerid == UserInfo.getUserId(), 'Lead owner should be assigned to SRC rep');
        
	}

    private static testmethod void test_Lead_TryGeo()
	{
        setup();
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       account_type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c, TM_Multiple_Owner_found__c, product_group__c
                  from Lead where firstname = 'LeadRoutingTest' limit 1];		
        
        task tsk = [select id, product_group__c from task where whoId = :l.id limit 1];
        delete tsk;
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        Product_Group__c pg = [select id from product_group__c where Name = 'PM-Group' limit 1];
        l.Product_Group__c = pg.id;
        l.Domain_Assignment_Result__c = 'Try Domain Geo';
        l.Domain_Assignment_Match__c = null;
        l.TM_Multiple_Owner_found__c = 'No named domain match, queued for geo domain assignment.';
        l.OwnerId = TMRouting.UNASSIGNED_QUEUE;	//reset the owner
        l.product_group__c = pg.id;
        l.Email = 'linnaekw@gmailleadassignmenthandlertest.com';
        update l;
		
        DNBConnect__D_B_Connect_Company_Profile__c d = [select id from DNBConnect__D_B_Connect_Company_Profile__c where DNBConnect__PrimName__c = 'Some Name' limit 1];
		Account a = [select id, D_B_Domestic_Ultimate_Account2__c  from account where name = 'LeadRoutingTest' limit 1];
        a.D_B_Domestic_Ultimate_Account2__c  = d.id;
        update a;        
        
		test.starttest();
        
        system.debug('******************************************');
        
        LeadAssignmentHandler.InvocableRequest req = new LeadAssignmentHandler.InvocableRequest();
        req.leadId = l.id;
        req.action = 'AssignLead';
        List<LeadAssignmentHandler.InvocableResponse> resp = LeadAssignmentHandler.InvokeService(new List<LeadAssignmentHandler.InvocableRequest>{req});
        
        test.stoptest(); 
        
        system.assert(resp[0].success == true, 'should have been successful');
        system.assert(resp[0].reassign == true, 'should be set to reassign');
        
        l = [select id, domain_assignment_result__c,TM_Multiple_Owner_found__c, run_assignment__c, ownerId
             from lead where id = :l.id limit 1];
        system.assert(l.domain_assignment_result__c == 'Try Geo', 'supposed to be a named domain assignment');	// on task not lead
        system.assert(l.TM_Multiple_Owner_found__c.startswith('No geo domain match'), 'tm owner message is wrong');
        system.assert(l.ownerid == TMRouting.UNASSIGNED_QUEUE, 'Lead owner should be unassigned');
        
	}

    private static testmethod void test_Lead_Geo()
	{
        setup();
        
		Lead l = [select id, Zip_Postal_Code__c, State_Name__c, 
                       account_type_2__c, Country_Name__c, 
                  	eloqua_matched_contact__c, eloqua_matched_contact__r.accountid, eloqua_employee_range__c, eloqua_sales_range__c, 
						Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c, TM_Multiple_Owner_found__c
                  from Lead where firstname = 'LeadRoutingTest' limit 1];		
        
        task tsk = [select id, product_group__c from task where whoId = :l.id limit 1];
        delete tsk;
        
		executionFlowUtility.doNotFireResponseTrigger = false;
		TMRouting_Helper.USE_TEST_TERRITORIES = true;

        l.Email = 'linnaekw@gmailleadassignmenthandlertest.com';
        l.Eloqua_Num_of_Employees__c = 1000;
        l.Eloqua_Sales_Volume__c = 500000;
        l.Domain_Assignment_Result__c = 'Try Domain Geo';
        l.Domain_Assignment_Match__c = null;
        l.TM_Multiple_Owner_found__c = 'No named domain match, queued for geo domain assignment.';
        l.OwnerId = TMRouting.UNASSIGNED_QUEUE;	//reset the owner
		update l;
        
		test.starttest();
        
        system.debug('******************************************');
        
        LeadAssignmentHandler.InvocableRequest req = new LeadAssignmentHandler.InvocableRequest();
        req.leadId = l.id;
        req.action = 'AssignLead';
        List<LeadAssignmentHandler.InvocableResponse> resp = LeadAssignmentHandler.InvokeService(new List<LeadAssignmentHandler.InvocableRequest>{req});
        
        test.stoptest(); 
        
        system.assert(resp[0].success == true, 'should have been successful');
        system.assert(resp[0].reassign == false, 'should not be set to reassign');
        
        l = [select id, domain_assignment_result__c,TM_Multiple_Owner_found__c, run_assignment__c, ownerId
             from lead where id = :l.id limit 1];
        system.assert(l.domain_assignment_result__c == 'Geo', 'supposed to be a geo assignment');
        system.assert(l.TM_Multiple_Owner_found__c.startswith('GeoRep'), 'tm owner message is wrong');
        system.assert(l.ownerid == userInfo.getUserId(), 'Lead owner should be SRC Rep');
	}
    
}