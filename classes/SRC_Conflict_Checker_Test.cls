@istest(SeeALLData=false)
public class SRC_Conflict_Checker_Test {

	static id theSRC = null;
	static id theCountry = null;
	static id theState = null;
	static id theUser = null;
	
	@testsetup
	private static void setup()
	{
		Profile pf = [Select id from Profile where  name = 'System Administrator' LIMIT 1];
	 
		user u = new User();
		u.firstName = 'test1';
		u.LastName = 'test2';
		u.Alias = '12';
		u.Email = 'someone@somewhere.com.invalid';
		u.UserName='someone@somewhere.com.invalid' ;
		u.ProfileId = pf.id;
		u.CommunityNickname = u.firstname+'_'+u.lastName;
		u.EmailEncodingKey ='ISO-8859-1';
		u.LanguageLocaleKey = 'en_US';
		u.TimeZoneSidKey = 'America/Indiana/Indianapolis'; //MDEAN'America/Indianapolis';
		u.LocaleSidKey = 'en_US';  
		u.Siebel_UserName__c = 'testUser';      
		insert u;
		
		system.runas(u){
			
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
		switches.add(TestGenerateData_Q2C.createTriggerSwitch('TransferSRCResponseTrigger', true));		//activate 
		switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingLocationTrigger', false));
		switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingProductTrigger', false));
		switches.add(TestGenerateData_Q2C.createTriggerSwitch('Lead_Account_Group_Assignment', false));
		switches.add(TestGenerateData_Q2C.createTriggerSwitch('Lead_Territory_Assignment', false));
		switches.add(TestGenerateData_Q2C.createTriggerSwitch('MergeLogicInResponseTrigger', false));
		switches.add(TestGenerateData_Q2C.createTriggerSwitch('CampaignMemberLogicInResponseTrigger', false));
		upsert switches;
		
		Country__c c = new country__c(name='United States', active__c = true);
		insert c;
		
		list<Territory2Type> lstterritoryType   = [SELECT id, DeveloperName from Territory2Type limit 1];
		Territory2Model terrModel = [select id, name from territory2model where state = 'Active' limit 1];
		Territory2 objTerr = new Territory2(DeveloperName = 'TestTerritory1', Territory2ModelId=terrModel.Id, Name='TestTerritory1',  Territory2TypeId=lstterritoryType[0].Id);
		insert objTerr;
		UserTerritory2Association association = new UserTerritory2Association( Territory2Id = objTerr.Id, UserId = u.id);
		insert association;
		
		system.debug('*** ldw setup found territory ' + objTerr.name);
		
		Product_Group__c pg = TestGenerateData.createProductGroup('Test ProdGroup');  
		system.debug('*** ldw setup  **************** pg = ' + pg);
		
		Product_Group__c pg2 = TestGenerateData.createProductGroup('Test ProdGroup2');
		system.debug('*** ldw setup  **************** pg2 = ' + pg2);
			
		State__c s1 = TestGenerateData.createState('Oklahoma', 'OK', c.id);
		system.debug('*** ldw setup  **************** country = ' + c + ', state = ' + s1);
		
		State__c s2 = TestGenerateData.createState('Texas', 'TX', c.id);
		system.debug('*** ldw setup  **************** country = ' + c + ', state = ' + s2);
		
		SalesRep_Config_TriggerHandler.srctriggerflag = true;
		
		//Create SRC
		Sales_Rep_Configuration__c src1 = createSRC(u.id, 'Sales Rep', 'Response');
		addProduct(src1, pg.id, 'ALL', 'ALL');   		//Sales_Rep_Configuration__c src, string prodGroup, string prodInt, string piPrimary
		addProduct(src1, pg2.id, 'ALL', 'ALL');   		

		//Create SRC
		Sales_Rep_Configuration__c src2 = createSRC(u.id, 'Sales Rep', 'Response');
		addProduct(src2, pg.id, 'ALL', 'ALL');   		//Sales_Rep_Configuration__c src, string prodGroup, string prodInt, string piPrimary
		
		SalesRep_Config_TriggerHandler.srctriggerflag = false;
			
		}
	}
	
	// *******************************************************************

	private static Sales_Rep_Configuration__c createSRC(Id userid, string mqlType, string assignmentType)
	{
		Sales_Rep_Configuration__c sr = new Sales_Rep_Configuration__c();
		sr.Sales_Rep_Name__c = userid;
		sr.Assignment_Object__c = assignmentType;
		sr.MQL_Type__c = mqlType;
		insert sr;
		system.debug('created src ' + sr.name + ', user ' + sr.sales_rep_name__c + ', running user ' + userinfo.getUserId());
		return sr;
	}
	private static void addProduct(Sales_Rep_Configuration__c src, id pgId, string prodInt, string piPrimary)
	{
		User_Mapping_Product__c um = new User_Mapping_Product__c();
		um.Product_Interests__c = prodInt;
		um.PI_Primary__c = piPrimary;
		um.Sales_Rep_Configuration__c = src.id;
		um.user__c = src.Sales_Rep_Name__c;
		um.Product_Group__c = pgId;
		insert um;

		system.debug('*** ldw adding user mapping product ' + prodInt + ', ' + piPrimary + ', ' + src.id + ', ' + src.Sales_Rep_Name__c + ', ' + pgid);
	}       

   
	// *****************************************************************
	private static testMethod void test_allMatch()
	{
		Product_Group__c pg = [select id from product_group__c where name = 'Test ProdGroup' limit 1]; 
		
		//Create SRC
		Sales_Rep_Configuration__c src1 = [select id, name, Sales_Rep_Name__c, Sales_Rep_name__r.Siebel_UserName__c, mql_type__c
										   from sales_rep_configuration__c 
										   where sales_rep_name__r.siebel_Username__c = 'testUser' limit 1];

		test.startTest();
		
		system.debug('src1.name = ' + src1.name + ', src1.rep + '+ src1.Sales_Rep_Name__c);
		
		system.debug('*** ldw **************************************************************');
		
		SalesRep_Config_TriggerHandler.srctriggerflag = false;
		
		src1.Conflict_Warning__c = 'None';
		update src1;
		
		test.stoptest();
		
	}
	
	private static testMethod void test_allNull()
	{
		Product_Group__c pg = [select id from product_group__c where name = 'Test ProdGroup' limit 1]; 
		
		//Create SRC
		Sales_Rep_Configuration__c src1 = [select id, name, Sales_Rep_Name__c, Sales_Rep_name__r.Siebel_UserName__c, mql_type__c
										   from sales_rep_configuration__c 
										   where sales_rep_name__r.Siebel_UserName__c = 'testUser' limit 1];

		src1.Assignment_Object__c = 'Response';
		src1.MQL_Type__c = '';
		src1.Conflict_Warning__c = 'None';
	   	update src1; 

		//Create SRC
		Sales_Rep_Configuration__c src2 = createSRC(src1.Sales_Rep_Name__c, '', 'Response');
		addProduct(src2, pg.id, 'ProdInt 1', 'ALL');   		//Sales_Rep_Configuration__c src, string prodGroup, string prodInt, string piPrimary

		test.startTest();
		
		system.debug('src1.name = ' + src1.name + ', src2.name = ' + src2.name + ', src1.rep + '+ src1.Sales_Rep_Name__c + ', src2.rep ' + src2.sales_rep_name__c);
		
		system.debug('*** ldw **************************************************************');
		
		SalesRep_Config_TriggerHandler.srctriggerflag = false;
		
		src1.Conflict_Warning__c = 'None';
		update src1;
		
		test.stoptest();
		
	}
   
	private static testMethod void test_conflictmsg()
	{
		Product_Group__c pg = [select id from product_group__c where name = 'Test ProdGroup' limit 1]; 
		
		SalesRep_Config_TriggerHandler.srctriggerflag = true;

		Sales_Rep_Configuration__c src3 = [select id, name, Sales_Rep_Name__c, Sales_Rep_name__r.Siebel_UserName__c, mql_type__c
										   from sales_rep_configuration__c 
										   where sales_rep_name__r.Siebel_UserName__c = 'testUser' limit 1];
		
		//Create SRC
		Sales_Rep_Configuration__c src1 = [select id, name, Sales_Rep_Name__c, Sales_Rep_name__r.Siebel_UserName__c, mql_type__c
										   from sales_rep_configuration__c 
										   where sales_rep_name__r.Siebel_UserName__c = 'testUser' limit 1];

		src1.Assignment_Object__c = 'Response';
		src1.MQL_Type__c = '';
	   	update src1; 

		//Create SRC
		Sales_Rep_Configuration__c src2 = createSRC(src1.Sales_Rep_Name__c, '', 'Response');
		addProduct(src2, pg.id, 'ProdInt 1', 'ALL');   		//Sales_Rep_Configuration__c src, string prodGroup, string prodInt, string piPrimary

		test.startTest();
		
		SalesRep_Config_TriggerHandler.srctriggerflag = false;
		
		system.debug('src1.name = ' + src1.name + ', src2.name = ' + src2.name + ', src1.rep + '+ src1.Sales_Rep_Name__c + ', src2.rep ' + src2.sales_rep_name__c);
		
		system.debug('*** ldw **************************************************************');
		
		SalesRep_Config_TriggerHandler.srctriggerflag = false;
		
		src1.Conflict_Warning__c = src3.name;
		update src1;
		
		test.stoptest();
		
	}    
}