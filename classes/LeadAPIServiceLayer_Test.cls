@isTest(seealldata=false)
public class LeadAPIServiceLayer_Test {  

    ////////////// 
    @TestSetup
    static void setupData(){

        insert new ServerUrl__c(Name='LeadAPIBadDataCheck',ServerUrl__c='https://sfqx-warden-4425b3dd12e4.herokuapp.com/api/detect/',APIKey__c='86d97ba2e46b3fe69bd36ab47d990b12f28bc64a911bf48d331481924a20dec6');
                
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('LeadTrigger', true));	
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CaseTrigger', true));	
		upsert switches;
        
        DomainToAccountTypeMap__c dt = new DomainToAccountTypeMap__c(domain__c = 'quest.gov', name = 'quest.gov', account_type__c = LeadAPIDomain.AT_SLED);
        insert dt;
        dt = new DomainToAccountTypeMap__c(domain__c = 'quest.mil', name = 'quest.mil', account_type__c = LeadAPIDomain.AT_FED_GOV);
        insert dt;
        
        List<Country__c> countryToIns = new List<Country__c>();        
        countryToIns.add(new country__c(name='United States', Country_Code__c = 'US', active__c = true));
        insert countryToIns;
        
        List<state__c> stToIns = new List<State__c>();
        stToIns.add(new State__c(Name = 'Oklahoma', Val__c = 'OK', country__c = countryToIns[0].id));
        stToIns.add(new State__c(Name = 'Texas', Val__c = 'TX', country__c = countryToIns[0].id));
        insert stToIns;
        
        Account acc = new Account(Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', country__c = countryToIns[0].id, state__c = stToIns[0].id);
        insert acc;
        
        Contact con = new Contact(email = 'linnaekw@yopmail.com', firstname = 'Test', lastname = 'Contact', job_title__c = 'IT Developer', 
                                  phone = '405-555-1212', email_opt_in__c = true, accountid = acc.id);
        insert con;
        
        List<Product_Group__c> pgIns = new List<Product_Group__c>();
        pgIns.add(new Product_Group__c(Name = 'IM-Group', Name__c = 'IM-Group', isActive__c = true));
        pgIns.add(new Product_Group__c(Name = 'PM-Group', Name__c = 'PM-Group', isActive__c = true));
        pgIns.add(new Product_Group__c(Name = 'OI-Group', Name__c = 'OI-Group', isActive__c = true));
        insert pgIns;
        
        product_group__c pg = pgIns[0];
        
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
        
        List<Product_Hierarchy__c> phList = new List<Product_Hierarchy__c>();
        phList.add(TestGenerateData_Q2C.createProductHierarchy(0, 0, 0, 0, 'DPHierarchy', 'DPSegment', 'DPGroup', pg.id));
        phList.add(TestGenerateData_Q2C.createProductHierarchy(1, 0, 0, 0, 'OIHierarchy', 'OISegment', 'OIGroup', pg.id));
        phList.add(TestGenerateData_Q2C.createProductHierarchy(2, 0, 0, 0, 'IMHierarchy', 'IMSegment', 'IMGroup', pg.id));
        phList.add(TestGenerateData_Q2C.createProductHierarchy(3, 0, 0, 0, 'PMHierarchy', 'PMSegment', 'P<Group', pg.id));
        insert phList;

        Product2 product = new Product2(name='AAA-BBB-PB',family='License', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = phList[0].Id,SBQQ__ChargeType__c = 'One-Time');
        insert product;
        
        Campaign c1 = new Campaign();
		c1.name = 'test1';
		insert c1;
        
        campaign c2 = new Campaign();
		c2.name = 'test2';
		insert c2;
        
        campaign c3 = new Campaign();
		c3.name = 'Invalid Campaign';
		insert c3;
        
        c3 = new Campaign();
		c3.name = 'Hardfails';
		insert c3;
        
        Lead l = new lead(company = 'quest software', firstname = 'Linnae', lastname = 'Wright', email = 'linnaekw@gmail.com', 
                          country__c = countryToIns[0].id, state__c = stToIns[0].id, campaign__c = c3.id,
                          product_group__c = pgins[0].id, product_hierarchy__c = phList[0].id, product_interest__c = piIns[0].id,
                          recordtypeid = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get(LeadAPIDomain.MKTG_LEAD_RT).getRecordTypeId());
        insert l;
        Lead_Action__c la = new lead_action__c(lead__c = l.id, product_interest__c = piIns[0].id, asset_code__c = 'asset code');
        insert la;
        
        campaignMember cm = new campaignMember(leadid = l.id, campaignid = c1.id);
        insert cm;
        
        Lead l2 = new lead(company = 'quest software', firstname = 'Linnae2', lastname = 'Wright2', email = 'linnaekw@gmail.com', 
                          country__c = countryToIns[0].id, state__c = stToIns[0].id, 
                          recordtypeid = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get(LeadAPIDomain.DEFAULT_LEAD_RT).getRecordTypeId());
        insert l2;
        
    }

    /**************************************************************************
    *                    Lead Search Tests
    ***************************************************************************/
    @isTest 
    static void testSearch_RequiredFields() {
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/getLead';
        RestContext.request.httpMethod = 'GET';

        Test.startTest();
        
        LeadAPI.getLead();
        
        Test.stopTest();

        Integration_Log__c log = [SELECT Id, Type__c FROM Integration_Log__c LIMIT 1];

        System.assertEquals('Quest API: Leads', log.Type__c, 'logType__c');
        System.assertEquals(400, RestContext.response.statusCode, 'status code = 400');
    }

    @isTest 
    static void testSearch_ByEmail() {

        List<Lead> leads = [SELECT Id, Email from lead];
        Lead l = leads[0];
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/getLead';
        RestContext.request.params.put('email',l.email);
        RestContext.request.httpMethod = 'GET';

        Test.startTest();
        
        LeadAPI.getLead();
        
        Test.stopTest();

        System.debug('JSON Response => ' + RestContext.response.responseBody.toString());
        
        LeadAPIDomain.ResponseDto ret = (LeadAPIDomain.ResponseDto) JSON.deserialize(RestContext.response.responseBody.toString(),LeadAPIDomain.ResponseDto.class);
        
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');
        system.assertEquals(ret.leadId, l.id,'lead Id matches expected result');
    }

    @isTest 
    static void testSearch_ById() {

        List<Lead> leads = [SELECT Id, Email from lead];
        Lead l = leads[0];
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/getLead';
        RestContext.request.params.put('leadId',l.Id);
        RestContext.request.httpMethod = 'GET';

        Test.startTest();
        
        LeadAPI.getLead();
        
        Test.stopTest();

        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        System.debug('JSON Response => ' + RestContext.response.responseBody.toString());
        
        LeadAPIDomain.ResponseDto ret = (LeadAPIDomain.ResponseDto) JSON.deserialize(RestContext.response.responseBody.toString(),LeadAPIDomain.ResponseDto.class);
        
        system.assertEquals(ret.email, l.email,'lead Email matches expected result');
    }

    @isTest 
    static void testSearch_ById_ServiceLayer() {

        List<Lead> leads = [SELECT Id, Email from lead];
        Lead l = leads[0];
        
        Test.startTest();

        LeadAPIDomain.ResponseDto ret = LeadAPIServiceLayer.searchForLeadById(l.id);
        
        Test.stopTest();

        system.assertEquals(ret.email, l.email,'lead Email matches expected result');
    }

    @isTest 
    static void testSearch_ById_ServiceLayer_Error() {

        List<Lead> leads = [SELECT Id, Email from lead];
        Lead l = leads[0];
        
        Test.startTest();

        try {
            LeadAPIDomain.ResponseDto ret = LeadAPIServiceLayer.searchForLeadById(null);
        } catch (Exception ex)
        {
        	system.assert(true, 'should have thrown an error');    
        }
        
        Test.stopTest();
    }
    
    @isTest 
    static void testSearch_ByEmail_ServiceLayer() {

        List<Lead> leads = [SELECT Id, Email from lead];
        Lead l = leads[0];
        
        Test.startTest();
        
        LeadAPIDomain.ResponseDto ret = LeadAPIServiceLayer.searchForLeadByEmail(l.email);
        
        Test.stopTest();

        system.assertEquals(ret.leadId, l.id,'lead Id matches expected result');
    }
    
    @isTest 
    static void testSearch_ByEmail_ServiceLayer_Error() {

        List<Lead> leads = [SELECT Id, Email from lead];
        Lead l = leads[0];
        
        Test.startTest();

        try {
            LeadAPIDomain.ResponseDto ret = LeadAPIServiceLayer.searchForLeadByEmail(l.Email + '\';');
        } catch (Exception ex)
        {
        	system.assert(true, 'should have thrown an error');    
        }
        
        Test.stopTest();
    }
    
    /**************************************************************************
    *                    Sales Lead Create Tests
    ***************************************************************************/

    @isTest 
    static void testInsertSalesLead_Pass() {
        System.debug('testInsertSalesLead_Pass');

        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
		Product_Interest__c pi = [select id, product_group__c from product_interest__c where product_group__c = :pgId limit 1];
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        country__c c = [select id from country__c where name = 'United States' limit 1];
        state__c s = [select id from state__c where name = 'Oklahoma' limit 1];
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@quest.com', 'Linnae', 'Wright', c.id, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, pi.id, 'Default_Lead_Record_Type');
        System.debug('UpsertDto=>' + ins);
		ins.preAssignmentOwnerId = userInfo.getUserId();
        ins.autoMQL = true;
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, ownerid from lead where email = 'linnae.wright@quest.com'];
        system.assert(l != null, 'lead was created');
        system.assert(l.ownerId == userInfo.getUserId(), 'owner was passed in');

        List<Lead_action__c> la = [select id from lead_action__c where lead__c = :l.id];
        system.assert(la == null || la.size() == 0, 'no lead action was created');
        
        campaignMember cm = [select id from campaignMember where leadid = :l.id and campaignId = :camp.id];
        system.assert(cm != null, 'campaign member was created');
    }        

    @isTest 
    static void testInsertSalesLead_DQFail() {
        System.debug('testInsertSalesLead_DQFail');

        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
		Product_Interest__c pi = [select id, product_group__c from product_interest__c where product_group__c = :pgId limit 1];
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        country__c c = [select id from country__c where name = 'United States' limit 1];
        state__c s = [select id from state__c where name = 'Oklahoma' limit 1];
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@yopmail.com', 'Linnae', 'Wright', c.id, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, pi.id, 'Default_Lead_Record_Type');
        System.debug('UpsertDto=>' + ins);
		ins.preAssignmentOwnerId = userInfo.getUserId();
        ins.autoMQL = true;
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(200,RestContext.response.statusCode, 'should be DQ Fail, status code = 200');

        List<lead> leadList = [select id, ownerid from lead where email = 'linnae.wright@yopmail.com'];
        system.assert(leadList == null || leadList.size() == 0, 'no lead should have been created');
    }        

    @isTest 
    static void testInsertSalesLead_NoPI() {
        System.debug('testInsertSalesLead_NoPI');

        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        country__c c = [select id from country__c where name = 'United States' limit 1];
        state__c s = [select id from state__c where name = 'Oklahoma' limit 1];
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@quest.com', 'Linnae', 'Wright', c.id, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, null, 'Default_Lead_Record_Type');
        System.debug('UpsertDto=>' + ins);
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, ownerid from lead where email = 'linnae.wright@quest.com'];
        system.assert(l != null, 'lead was created');
        system.assert(l.ownerId == LeadAPIDomain.UNASSIGNED_QUEUE, 'owner should be dapi on a new lead where owner not passed in');

        List<Lead_action__c> la = [select id from lead_action__c where lead__c = :l.id];
        system.assert(la == null || la.size() == 0, 'no lead action was created');
        
        campaignMember cm = [select id from campaignMember where leadid = :l.id and campaignId = :camp.id];
        system.assert(cm != null, 'campaign member was created');
    }        

    @isTest 
    static void testInsertSalesLead_NoPG() {
        System.debug('testInsertSalesLead_NoPG');

        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        Product_Interest__c pi = [select id, product_group__c from product_interest__c where product_Group__c = :pgId limit 1];
        
        country__c c = [select id from country__c where name = 'United States' limit 1];
        state__c s = [select id from state__c where name = 'Oklahoma' limit 1];
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@quest.com', 'Linnae', 'Wright', c.id, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, null, pi.id, 'Default_Lead_Record_Type');
        System.debug('UpsertDto=>' + ins);
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, product_group__c, ownerid from lead where email = 'linnae.wright@quest.com'];
        system.assert(l != null, 'lead was created');
        system.assert(l.ownerId == LeadAPIDomain.UNASSIGNED_QUEUE, 'owner should be dapi on a new lead where owner not passed in');
        system.assert(l.product_group__c == pgid, 'Product Group should default from PI');

        List<Lead_action__c> la = [select id from lead_action__c where lead__c = :l.id];
        system.assert(la == null || la.size() == 0, 'no lead action was created');
        
        campaignMember cm = [select id from campaignMember where leadid = :l.id and campaignId = :camp.id];
        system.assert(cm != null, 'campaign member was created');
    }        

    @isTest 
    static void testInsertSalesLead_Australia() {
        System.debug('testInsertSalesLead_Australia');

        string cName = 'Australia';
        string cCode = 'AUS';
        string sName = 'New South Wales';
        string sCode = 'NSW';
        string sZip = '2000';
        
        country__c c = new country__c(name = cName, Country_Code__c = cCode, active__c = true);
        insert c;
        state__c s = new State__c(Name = sName, Val__c = sCode, country__c = c.id);
        insert s;
        
        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@quest.com', 'Linnae', 'Wright', null, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, null, 'Default_Lead_Record_Type');
        ins.countryCode = cName;
        ins.stateId = null;
        ins.zip = null;
        
        System.debug('UpsertDto=>' + ins);
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, State_Name__c, Zip_Postal_Code__c from lead where email = 'linnae.wright@quest.com'];
        system.assert(l.State_Name__c == sName, 'state is correct');
        system.assert(l.Zip_Postal_Code__c == sZip, 'zip is correct');
    }        
    
    @isTest 
    static void testInsertSalesLead_Canada() {
        System.debug('testInsertSalesLead_Canada');

        string cName = 'Canada';
        string cCode = 'CA';
        string sName = 'Quebec';
        string sCode = 'QC';
        string sZip = 'G1A 0B1';
        
        country__c c = new country__c(name = cName, Country_Code__c = cCode, active__c = true);
        insert c;
        state__c s = new State__c(Name = sName, Val__c = sCode, country__c = c.id);
        insert s;
        
        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@quest.com', 'Linnae', 'Wright', null, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, null, 'Default_Lead_Record_Type');
        ins.countryCode = cName;
        ins.stateId = '';
        ins.zip = '';
        
        System.debug('UpsertDto=>' + ins);
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, State_Name__c, Zip_Postal_Code__c from lead where email = 'linnae.wright@quest.com'];
        system.assert(l.State_Name__c == sName, 'state is correct');
        system.assert(l.Zip_Postal_Code__c == sZip, 'zip is correct');
    }        
    
    @isTest 
    static void testInsertSalesLead_China() {
        System.debug('testInsertSalesLead_China');

        string cName = 'China';
        string cCode = 'CH';
        string sName = 'Beijing';
        string sCode = 'BE';
        string sZip = '100004';
        
        country__c c = new country__c(name = cName, Country_Code__c = cCode, active__c = true);
        insert c;
        state__c s = new State__c(Name = sName, Val__c = sCode, country__c = c.id);
        insert s;
        
        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@quest.com', 'Linnae', 'Wright', null, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, null, 'Default_Lead_Record_Type');
        ins.countryCode = cName;
        
        System.debug('UpsertDto=>' + ins);
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, State_Name__c, Zip_Postal_Code__c from lead where email = 'linnae.wright@quest.com'];
        system.assert(l.State_Name__c == sName, 'state is correct');
        system.assert(l.Zip_Postal_Code__c == sZip, 'zip is correct');
    }        
    
    @isTest 
    static void testInsertSalesLead_India() {
        System.debug('testInsertSalesLead_India');

        string cName = 'India';
        string cCode = 'IN';
        string sName = 'Karnataka';
        string sCode = 'KA';
        string sZip = '560002';
        
        country__c c = new country__c(name = cName, Country_Code__c = cCode, active__c = true);
        insert c;
        state__c s = new State__c(Name = sName, Val__c = sCode, country__c = c.id);
        insert s;
        
        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@quest.com', 'Linnae', 'Wright', null, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, null, 'Default_Lead_Record_Type');
        ins.countryCode = cName;
        
        System.debug('UpsertDto=>' + ins);
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, State_Name__c, Zip_Postal_Code__c from lead where email = 'linnae.wright@quest.com'];
        system.assert(l.State_Name__c == sName, 'state is correct');
        system.assert(l.Zip_Postal_Code__c == sZip, 'zip is correct');
    }        
    
    @isTest 
    static void testInsertSalesLead_Mexico() {
        System.debug('testInsertSalesLead_Mexico');

        string cName = 'Mexico';
        string cCode = 'MX';
        string sName = 'Distrito Federal';
        string sCode = 'DF';
        string sZip = '00810';
        
        country__c c = new country__c(name = cName, Country_Code__c = cCode, active__c = true);
        insert c;
        state__c s = new State__c(Name = sName, Val__c = sCode, country__c = c.id);
        insert s;
        
        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@quest.com', 'Linnae', 'Wright', null, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, null, 'Default_Lead_Record_Type');
        ins.countryCode = cName;
        
        System.debug('UpsertDto=>' + ins);
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, State_Name__c, Zip_Postal_Code__c from lead where email = 'linnae.wright@quest.com'];
        system.assert(l.State_Name__c == sName, 'state is correct');
        system.assert(l.Zip_Postal_Code__c == sZip, 'zip is correct');
    }        
    
    @isTest 
    static void testInsertSalesLead_Germany() {
        System.debug('testInsertSalesLead_Germany');

        string cName = 'Germany';
        string cCode = 'DE';
        string sName = 'Berlin';
        string sCode = 'BE';
        string sZip = '10115';
        
        country__c c = new country__c(name = cName, Country_Code__c = cCode, active__c = true);
        insert c;
        state__c s = new State__c(Name = sName, Val__c = sCode, country__c = c.id);
        insert s;
        
        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@quest.com', 'Linnae', 'Wright', null, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, null, 'Default_Lead_Record_Type');
        ins.countryCode = cName;
        
        System.debug('UpsertDto=>' + ins);
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, State_Name__c, Zip_Postal_Code__c from lead where email = 'linnae.wright@quest.com'];
        system.assert(l.State_Name__c == sName, 'state is correct');
        system.assert(l.Zip_Postal_Code__c == sZip, 'zip is correct');
    }        
    
    @isTest 
    static void testInsertSalesLead_UK() {
        System.debug('testInsertSalesLead_UK');

        string cName = 'United Kingdom';
        string cCode = 'UK';
        string sZip = 'N1 0AN';
        
        country__c c = new country__c(name = cName, Country_Code__c = cCode, active__c = true);
        insert c;
        
        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@quest.com', 'Linnae', 'Wright', null, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, null, 'Default_Lead_Record_Type');
        ins.countryCode = cName;
        
        System.debug('UpsertDto=>' + ins);
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, State_Name__c, Zip_Postal_Code__c from lead where email = 'linnae.wright@quest.com'];
        system.assert(l.Zip_Postal_Code__c == sZip, 'zip is correct');
    }        
    
    @isTest 
    static void testInsertSalesLead_France() {
        System.debug('testInsertSalesLead_France');

        string cName = 'France';
        string cCode = 'FR';
        string sName = 'Île-de-France';
        string sCode = 'IF';
        
        country__c c = new country__c(name = cName, Country_Code__c = cCode, active__c = true);
        insert c;
        state__c s = new State__c(Name = sName, Val__c = sCode, country__c = c.id);
        insert s;
        
        system.debug('c.id = ' + c.id + ', c.name ' + c.name);
        system.debug('s.id = ' + s.id + ', s.name ' + s.name + ', s.country ' + s.country__c);
        
        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@quest.com', 'Linnae', 'Wright', null, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, null, 'Default_Lead_Record_Type');
        ins.countryCode = cName;
        
        System.debug('UpsertDto=>' + ins);
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, state__c, Zip_Postal_Code__c from lead where email = 'linnae.wright@quest.com'];
        system.assert(l.state__c == s.id, 'state is correct');
    }        
    
    @isTest 
    static void testInsertSalesLead_USCA() {
        System.debug('testInsertSalesLead_USCA');

        string cName = 'United States';
        string cCode = 'US';
        string sName = 'California';
        string sCode = 'CA';
        string sZip = '95814';
        
        country__c c = new country__c(name = cName, Country_Code__c = cCode, active__c = true);
        insert c;
        state__c s = new State__c(Name = sName, Val__c = sCode, country__c = c.id);
        insert s;
        
        system.debug('c.id = ' + c.id + ', c.name ' + c.name);
        system.debug('s.id = ' + s.id + ', s.name ' + s.name + ', s.country ' + s.country__c);
        
        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@quest.com', 'Linnae', 'Wright', null, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, null, 'Default_Lead_Record_Type');
        ins.countryId = c.id;
        ins.stateId = s.id;
        
        System.debug('UpsertDto=>' + ins);
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, state__c, Zip_Postal_Code__c from lead where email = 'linnae.wright@quest.com'];
        system.assert(l.zip_postal_code__c == sZip, 'zip is correct');
    }        
    
    @isTest 
    static void testInsertSalesLead_USPA() {
        System.debug('testInsertSalesLead_USPA');

        string cName = 'United States';
        string cCode = 'US';
        string sName = 'Pennsylvania';
        string sCode = 'PA';
        string sZip = '17101';
        
        country__c c = new country__c(name = cName, Country_Code__c = cCode, active__c = true);
        insert c;
        state__c s = new State__c(Name = sName, Val__c = sCode, country__c = c.id);
        insert s;
        
        system.debug('c.id = ' + c.id + ', c.name ' + c.name);
        system.debug('s.id = ' + s.id + ', s.name ' + s.name + ', s.country ' + s.country__c);
        
        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@quest.com', 'Linnae', 'Wright', null, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, null, 'Default_Lead_Record_Type');
        ins.countryCode = cName;
        ins.stateName = sName;
        
        System.debug('UpsertDto=>' + ins);
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, state__c, Zip_Postal_Code__c from lead where email = 'linnae.wright@quest.com'];
        system.assert(l.zip_postal_code__c == sZip, 'zip is correct');
    }        
    
    @isTest 
    static void testInsertSalesLead_USTX() {
        System.debug('testInsertSalesLead_USTX');

        string cName = 'United States';
        string cCode = 'US';
        string sName = 'Texas';
        string sCode = 'TX';
        string sZip = '78701';
        
        country__c c = new country__c(name = cName, Country_Code__c = cCode, active__c = true);
        insert c;
        state__c s = new State__c(Name = sName, Val__c = sCode, country__c = c.id);
        insert s;
        
        system.debug('c.id = ' + c.id + ', c.name ' + c.name);
        system.debug('s.id = ' + s.id + ', s.name ' + s.name + ', s.country ' + s.country__c);
        
        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@quest.com', 'Linnae', 'Wright', null, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, null, 'Default_Lead_Record_Type');
        ins.countryCode = cName;
        ins.stateName = sName;
        
        System.debug('UpsertDto=>' + ins);
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, state__c, Zip_Postal_Code__c from lead where email = 'linnae.wright@quest.com'];
        system.assert(l.zip_postal_code__c == sZip, 'zip is correct');
    }        
    
    /**************************************************************************
    *                    Lead Create Tests
    ***************************************************************************/

    @isTest 
    static void testInsertLead_MissingRecordType() {
        System.debug('testInsertLead_MissingRecordType');

        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
		Product_Interest__c pi = [select id, product_group__c from product_interest__c where product_group__c = :pgId limit 1];
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('');
        System.debug('UpsertDto=>' + ins);

        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        Integration_Log__c log = [SELECT Id, Type__c FROM Integration_Log__c LIMIT 1];

        System.assertEquals('Quest API: Leads', log.Type__c, 'logType__c');
        System.assertEquals(400, RestContext.response.statusCode, 'status code = 400');
    }
    
    @isTest 
    static void testInsertLead_MissingFields() {
        System.debug('testInsertLead_MissingFields');

        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
		Product_Interest__c pi = [select id, product_group__c from product_interest__c where product_group__c = :pgId limit 1];
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('Marketing_Lead_Record_Type');
        System.debug('UpsertDto=>' + ins);

        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        Integration_Log__c log = [SELECT Id, Type__c FROM Integration_Log__c LIMIT 1];

        System.assertEquals('Quest API: Leads', log.Type__c, 'logType__c');
        System.assertEquals(400, RestContext.response.statusCode, 'status code = 400');
    }    

    @isTest 
    static void testInsertLead_BadData_Country() {
        System.debug('testInsertLead_BadData_Country');

        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
		Product_Interest__c pi = [select id, product_group__c from product_interest__c where product_group__c = :pgId limit 1];
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        country__c c = new country__c(name = 'BadCountry', country_code__c = 'BCX', Active__c = false);
        insert c;
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@somewhere.com', 'Linnae', 'Wright', c.id, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, pi.id, 'Marketing_Lead_Record_Type');
        System.debug('UpsertDto=>' + ins);

        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(200,RestContext.response.statusCode, 'status code = 200');	// <-- bad data code, 201 is success
    }   
    
    @isTest 
    static void testInsertLead_BadData_Dupe() {
        System.debug('testInsertLead_BadData_Dupe');

		lead l = [select id, company, firstname, lastname, email, country__c, state__c, product_group__c, 
                  		product_hierarchy__c, product_interest__c, recordtypeid, campaign__c
                 from lead where email = 'linnaekw@gmail.com' limit 1];
                                             
        LeadAPIDomain.UpsertDto ins = getUpsertDto(l.email, l.firstname, l.lastname, l.country__c, l.company,
                                                   date.today(), 'Event', 'asset name', 'asset code', l.campaign__c,
                                                   l.product_hierarchy__c, l.product_group__c, l.product_interest__c, 'Marketing_Lead_Record_Type');
        System.debug('UpsertDto=>' + ins);

        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(200,RestContext.response.statusCode, 'status code = 200');	// <-- bad data code, 201 is success
    }      
    
    @isTest 
    static void testInsertMktgLead_Pass() {
        System.debug('testInsertLead_Pass');

        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
		Product_Interest__c pi = [select id, product_group__c from product_interest__c where product_group__c = :pgId limit 1];
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        country__c c = [select id from country__c where name = 'United States' limit 1];
        state__c s = [select id from state__c where name = 'Oklahoma' limit 1];
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@quest.com', 'Linnae', 'Wright', c.id, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, pi.id, 'Marketing_Lead_Record_Type');
        System.debug('UpsertDto=>' + ins);
		ins.preAssignmentOwnerId = userInfo.getUserId();
        ins.autoMQL = true;
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, ownerid from lead where email = 'linnae.wright@quest.com'];
        system.assert(l != null, 'lead was created');
        system.assert(l.ownerId == LeadAPIDomain.UNASSIGNED_QUEUE, 'owner should be dapi on a new lead where owner not passed in');

        Lead_action__c la = [select id from lead_action__c where lead__c = :l.id];
        system.assert(la != null, 'lead action was created');
        
        campaignMember cm = [select id from campaignMember where leadid = :l.id and campaignId = :camp.id];
        system.assert(cm != null, 'campaign member was created');
    }        

    @isTest 
    static void testInsertMktgLead_AcctType() {
        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
		Product_Interest__c pi = [select id, product_group__c from product_interest__c where product_group__c = :pgId limit 1];
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        country__c c = [select id from country__c where name = 'United States' limit 1];
        state__c s = [select id from state__c where name = 'Oklahoma' limit 1];
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@quest.gov', 'Linnae', 'Wright', c.id, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, pi.id, 'Marketing_Lead_Record_Type');
        System.debug('UpsertDto=>' + ins);

        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, account_Type_2__c from lead where email = 'linnae.wright@quest.gov'];
        system.assert(l != null, 'lead was created');
        system.assert(l.account_type_2__c == LeadAPIDomain.AT_SLED , 'acct type is sled');

        Lead_action__c la = [select id from lead_action__c where lead__c = :l.id];
        system.assert(la != null, 'lead action was created');
        
        campaignMember cm = [select id from campaignMember where leadid = :l.id and campaignId = :camp.id];
        system.assert(cm != null, 'campaign member was created');
    }     
    
    @isTest 
    static void testInsertMktgLead_AcctTypeEDU() {
        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
		Product_Interest__c pi = [select id, product_group__c from product_interest__c where product_group__c = :pgId limit 1];
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        country__c c = [select id from country__c where name = 'United States' limit 1];
        state__c s = [select id from state__c where name = 'Oklahoma' limit 1];
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@quest.edu', 'Linnae', 'Wright', c.id, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, pi.id, 'Marketing_Lead_Record_Type');
        System.debug('UpsertDto=>' + ins);

        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, account_Type_2__c from lead where email = 'linnae.wright@quest.edu'];
        system.assert(l != null, 'lead was created');
        system.assert(l.account_type_2__c == LeadAPIDomain.AT_EDU, 'acct type is edu');
    }   
    
    @isTest 
    static void testInsertMktgLead_ServiceLayer() {

        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
		Product_Interest__c pi = [select id, product_group__c from product_interest__c where product_group__c = :pgId limit 1];
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        country__c c = [select id from country__c where name = 'United States' limit 1];
        state__c s = [select id from state__c where name = 'Oklahoma' limit 1];
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@quest.mil', 'Linnae', 'Wright', c.id, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, pi.id, 'Marketing_Lead_Record_Type');
        System.debug('UpsertDto=>' + ins);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPIDomain.ResponseDto ret = LeadAPIServiceLayer.upsertLead(ins);
        
        Test.stopTest();

        system.assert(ret.leadId != null, 'lead was created');
        system.assertEquals(ret.accountType, LeadAPIDomain.AT_FED_GOV, 'acct type matches');
    }    

    
    @isTest 
    static void testInsertLead_ServiceLayer_Error() {

        Test.startTest();
        
        try {
            LeadAPIDomain.ResponseDto ret = LeadAPIServiceLayer.upsertLead(null);
        } catch (Exception ex)
        {
        	system.assert(true, 'should have thrown an error');    
        }
        
        Test.stopTest();
    }   
    
    /**************************************************************************
    *                    Trial Lead Tests
    ***************************************************************************/

    @isTest 
    static void testInsertLead_Trial() {
        System.debug('testInsertLead_Trial');

        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
		Product_Interest__c pi = [select id, product_group__c from product_interest__c where product_group__c = :pgId limit 1];
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        country__c c = [select id from country__c where name = 'United States' limit 1];
        state__c s = [select id from state__c where name = 'Oklahoma' limit 1];
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto('linnae.wright@quest.com', 'Linnae', 'Wright', c.id, 'Quest Software',
                                                   date.today(), 'Event', 'asset name', 'asset code', camp.name,
                                                   ph.id, pg.id, pi.id, '');
        ins.IsTrialLead = true;
        ins.CountryCode = 'US';
        ins.StateName = 'Oklahoma';
        System.debug('UpsertDto=>' + ins);

        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, ownerid from lead where email = 'linnae.wright@quest.com'];
        system.assert(l != null, 'lead was created');
        system.assert(l.ownerId == LeadAPIDomain.UNASSIGNED_QUEUE, 'owner should be dapi on a new lead where owner not passed in');

        for (lead_action__c la : [select id from lead_action__c where lead__c = :l.id])
        	system.assert(false, 'lead action should not be created for leads flagged as "is trial"');
        
        campaignMember cm = [select id from campaignMember where leadid = :l.id and campaignId = :camp.id];
        system.assert(cm != null, 'campaign member was created');
    } 
    
    static testmethod void testInsertLead_TrialModel() {
        System.debug('testInsertLead_TrialModel');
        
        test.startTest();
        
        LeadAPIModels.TrialLeadModel lm = new LeadAPIModels.TrialLeadModel();
        lm.assetCode = 'test';
        lm.assetComments = 'test';
        lm.leadId = 'test';
        lm.leadPassThru = 'test';
        lm.tacticCode = 'test';
    
        LeadAPIModels.LeadApiAddress addr = new LeadAPIModels.LeadApiAddress();
        addr.City = 'test';
        addr.Country = 'test'; 
        addr.PostalCode = 'test'; 
        addr.StateProvince = 'test';
        addr.Street = 'test';
        
        LeadAPIModels.LeadApiContact con = new LeadAPIModels.LeadApiContact();
        con.CompanyName = 'test';
        con.Email = 'test';
        con.FirstName = 'test';
        con.LastName = 'test';
        con.JobTitle = 'test';
        con.OptIn = true;
        con.Phone = 'test';
        con.Address = addr;
        con.AccountId = '12345';
        
        LeadAPIModels.LeadApiInfo inf = new LeadAPIModels.LeadApiInfo();
        inf.AssetCode = 'test';
        inf.TacticCode = 'test';
        inf.TrialDuration = 1;
        inf.LeadPassThru = 'test';
        
        LeadAPIModels.LeadApiError err = new LeadAPIModels.LeadApiError('test', 'test');
        LeadAPIModels.LeadAPIError err2 = new LeadAPIModels.LeadAPIError();
        
        LeadAPIModels.RequestModel req = new LeadAPIModels.RequestModel();
        req.TransRefId = 'Test';
        req.SourcePlatform = 'Test';
		req.Contact = con;
		req.LeadInfo = inf;     
        
        LeadAPIModels.ResponseModel ret = new LeadAPIModels.ResponseModel();
        ret.ContactId = 'Test';
        ret.ResponseId = 'Test';
        ret.Status = 1;
        ret.Success = true;
        ret.errors = new List<LeadAPIModels.LeadAPIError>();
        
        Test.stopTest();

    } 
     
    static testmethod void testInsertLead_Trial_error() {
        Test.startTest();

        leadapiservicelayer.createLeadForTrial(null, null, null);
        
        Test.stopTest();
    } 
    
    private static testmethod void test_trial2() {

        account a = [select id, name, street__c, city__c, state__c, state__r.name, country__c, country__r.name, zip_postal_code__c from account where Name = 'Test'];
        contact c = [select id, email, firstname, lastname, job_title__c, phone, email_opt_in__c, role__c, culture__c, Siebel_Row_Id__c from contact where name = 'Test Contact'];
        
        system.debug(a);
        system.debug(c);
        
		SSSubscriptionServiceModels.RequestModel req = new SSSubscriptionServiceModels.RequestModel();
		SSAccountModel acct = new SSAccountModel(a);
        
        acct.address = new SSAddressModel();
        acct.address.streetAddress = a.Street__c;
        acct.address.city = a.City__c;
        acct.address.stateProvince = a.State__r.Name;
        acct.address.country = a.Country__r.Name;
        acct.address.postalCode = a.Zip_Postal_Code__c;
        
		req.contact = new SSContactModel(c);
        req.account = new SSAccountModel(a);
        req.leadInfo = new LeadAPIModels.TrialLeadModel();
        req.products = new List<SSCCProductModel>();
        
        SSCCProductModel p = new SSCCProductModel();
        p.sku = 'AAA-BBB-PB';
        req.products.add(p);
        
        Test.startTest();

        LeadAPIModels.ResponseModel ret = LeadAPIServiceLayer.createLeadForTrial(req, acct, new list<product2>());
        

		LeadAPIDomain.ResponseDto resp = new LeadAPIDomain.ResponseDto();        
        ret = LeadAPIServiceLayer.convertTrailAPIResponse(resp);
                                                            
        Test.stopTest();
    }

    /**************************************************************************
    *                    Lead Update Tests
    ***************************************************************************/

    @isTest 
    static void testUpdateMktgLead_Pass() {
        System.debug('testInsertLead_Pass');

        string sEmail = 'linnaekw@gmail.com';
        
        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
		Product_Interest__c pi = [select id, product_group__c from product_interest__c where product_group__c = :pgId limit 1];
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        country__c c = [select id from country__c where name = 'United States' limit 1];
        state__c s = [select id from state__c where name = 'Oklahoma' limit 1];
        campaign camp = [select id, name from campaign where name = 'test2' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto(sEmail, 'Linnae', 'Wright', c.id, 'Quest Software',
                                                   date.today(), 'Event', 'some other asset name', 'some other asset code', camp.name,
                                                   ph.id, pg.id, pi.id, 'Marketing_Lead_Record_Type');
        System.debug('UpsertDto=>' + ins);

        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, asset_code__c, asset_name__c from lead where email = :sEmail and recordtype.developername = 'Marketing_Lead_Record_Type'];
        system.assert(l != null, 'existing lead was updated, only one found');
        system.assert(l.asset_name__c == 'some other asset name', 'lead asset name was changed: ' + l.asset_name__c);
        system.assert(l.asset_code__c == 'some other asset code', 'lead asset code was changed: ' + l.asset_code__c);

        list<Lead_action__c> laList = [select id from lead_action__c where lead__c = :l.id];
        system.assert(laList != null && laList.size() == 2, 'lead action was created');
        
        list<campaignMember> cmList = [select id from campaignMember where leadid = :l.id];
        system.assert(cmList != null && cmList.size() == 2, 'campaign member was created');
    }        

    @isTest 
    static void testUpdateMktgLead_DupeCampaignType() {
        System.debug('testInsertLead_Pass');

        string sEmail = 'linnaekw@gmail.com';
        
        product_hierarchy__c ph = [select id, assignment_sales_team__c from product_hierarchy__c limit 1];
        id pgId = ph.Assignment_Sales_Team__c;
        
		Product_Interest__c pi = [select id, product_group__c from product_interest__c where product_group__c = :pgId limit 1];
        product_group__c pg = [select id from product_group__c where id = :pgId limit 1];
        
        country__c c = [select id from country__c where name = 'United States' limit 1];
        state__c s = [select id from state__c where name = 'Oklahoma' limit 1];
        campaign camp = [select id, name from campaign where name = 'test1' limit 1];
        
        LeadAPIDomain.UpsertDto ins = getUpsertDto(sEmail, 'Linnae', 'Wright', c.id, 'Quest Software',
                                                   date.today(), 'Event', 'some other asset name', 'some other asset code', camp.name,
                                                   ph.id, pg.id, pi.id, 'Marketing_Lead_Record_Type');
        System.debug('UpsertDto=>' + ins);

        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/lead/upsertLead';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(ins,true));
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        LeadAPI.upsertLead();
        
        Test.stopTest();

        //Verify results
        system.assertEquals(201,RestContext.response.statusCode, 'status code = 201');

        Lead l = [select id, asset_code__c, asset_name__c from lead where email = :sEmail and recordtype.developername = 'Marketing_Lead_Record_Type'];
        system.assert(l != null, 'existing lead was updated, only one found');
        system.assert(l.asset_name__c == 'some other asset name', 'lead asset name was updated');
        system.assert(l.asset_code__c == 'some other asset code', 'lead asset code was updated');

        list<Lead_action__c> laList = [select id from lead_action__c where lead__c = :l.id];
        system.assert(laList != null && laList.size() == 2, 'lead action was created');
        
        list<campaignMember> cmList = [select id from campaignMember where leadid = :l.id];
        system.assert(cmList != null && cmList.size() == 1, 'campaign member already existed');
    }        
    
    private static testmethod void test_flowInvocable() {
        List<LeadAPIServiceLayer.InvocableRequest> reqList = new List<LeadAPIServiceLayer.InvocableRequest>();
        LeadAPIServiceLayer.InvocableRequest req = new LeadAPIServiceLayer.InvocableRequest();
        
        country__c usa = [select id from country__c where name = 'United States' limit 1];
        product_group__c pg = [select id from product_group__c limit 1];
        product_interest__c pi = [select id from product_interest__c where product_group__c = :pg.id limit 1];
        
        req.email = 'linnaekw@yopmail.com';	//This suceeds with "banned" email because we skip DQ
        req.firstName = 'Cake';
        req.lastName = 'Lady';
        req.phone = '';
        req.countryID = usa.id;
        req.countryCode = '';
        req.street = '123 main street';
        req.city = 'Edmond';
        req.stateID = '';
        req.stateName = 'Oklahoma';
        req.zip = '73034';
        req.company = 'Cakes R Us';
        req.industry = '';
        req.cmsid = '';
        req.leadSource = '';
        req.campaignName = 'Invalid Campaign';
        req.campaignId = null;
        req.productInterestID = pi.id;
        req.productGroupID = pg.id;
        req.productHierarchyID = null;
        req.comments = 'Comments here';
        req.recordType = 'Default_Lead_Record_Type';
        req.mdmAccountId = '';	
        req.accountType = 'Commercial';	
        req.routingType = 'Sales Rep';	
		req.type = 'MQL';	
        
        reqList.add(req);
        
        test.starttest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        List<LeadAPIServiceLayer.InvocableResponse> resp = LeadAPIServiceLayer.InvokeService(reqList);
        
        test.stoptest();

        system.assert(resp[0].success == true, 'Shouldnt have failed');
    }
    
    private static testmethod void test_flowInvocable_error() {
        List<LeadAPIServiceLayer.InvocableRequest> reqList = new List<LeadAPIServiceLayer.InvocableRequest>();
        LeadAPIServiceLayer.InvocableRequest req = new LeadAPIServiceLayer.InvocableRequest();
        reqList.add(req);
        
        test.starttest();
        
        List<LeadAPIServiceLayer.InvocableResponse> resp = LeadAPIServiceLayer.InvokeService(reqList);
        
        test.stoptest();

        system.assert(resp[0].success == false, 'Should fail');
    }
    
    private static testmethod void test_caseAPI() {

        Account a = [select id from account limit 1];
        contact c = [select id from contact limit 1];
        
        List<Support_Product__c> supportProducts = SCP_TestDataFactory.createSupportProducts();
        List<Case> cases = SCP_TestDataFactory.getTechnicalSupportCases(a.Id, c.Id, 'API Test Case', 'Test Case Created In API', 'en_US', 'web', 'Level 1', 1, true);
        Case cse = [SELECT Id, OwnerId FROM Case LIMIT 1];

        SCP_CaseAPIDomain.CaseCreateDto req = new SCP_CaseAPIDomain.CaseCreateDto();
        
        test.starttest();
        
		LeadAPIModels.ResponseModel ret = LeadAPIServiceLayer.createLeadForCaseAPI(cse.id, req); 
    
        test.stoptest();
    }
    
    private static testmethod void test_caseAPI_error() {

        Case cse = new case(suppliedname = 'Some Person');
        insert cse;

        SCP_CaseAPIDomain.CaseCreateDto req = new SCP_CaseAPIDomain.CaseCreateDto();
        
        test.starttest();
        
		LeadAPIModels.ResponseModel ret = LeadAPIServiceLayer.createLeadForCaseAPI(cse.id, req); 
    
        test.stoptest();
    }
    
    /*********************************************************
     * END Test Methods
     ********************************************************/

    private static LeadAPIDomain.UpsertDto getUpsertDto(string rt) {
        LeadAPIDomain.UpsertDto ret = new LeadAPIDomain.UpsertDto();
        
        ret.recordType = rt;
        
        return ret;
    }

    private static LeadAPIDomain.UpsertDto getUpsertDto(string email, string fn, string ln, id ctry, string comp,
                                                       date reg, string ls, string an, string ac, string camp, id phId, id pgId, id piId, string rt)
    {
        LeadAPIDomain.UpsertDto ret = new LeadAPIDomain.UpsertDto();
        
        ret.recordType = rt;
		ret.email = email;
        ret.firstName = fn;
        ret.lastName = ln;
        ret.countryId = ctry;
        ret.company = comp;
        ret.registrationDate = reg;
        ret.leadSource = ls;
        ret.assetName = an;
        ret.assetCode = ac;
        ret.campaignName = camp;
        ret.productInterestId = piId;
        ret.productGroupId = pgId;
        ret.productHierarchyId = phId;
        ret.recordType = rt;

        return ret;
    }
}