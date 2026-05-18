@isTest(seeAllData=false)
public class LeadTriggerTest {
    
    ///////
    @testsetup
    static void setup(){
        Trigger_Switch__c objLeadSwitch = new Trigger_Switch__c();
        objLeadSwitch.Name = 'LeadTrigger';
        objLeadSwitch.Trigger_Function__c = true;
        insert objLeadSwitch;
        
        D40_PH_Mapping__c d40 = new D40_PH_Mapping__c();
        d40.Solution_Name__c = 'test';
        insert d40;
        
        Product_Group__c pg = new Product_Group__c();
        pg.name = 'test';
        pg.name__c = 'test';
        insert pg;
        
        //Create test records
        Product_Hierarchy__c ph_PM = TestGenerateData_Q2C.createProductHierarchy(0, 0, 0, 0, 'DPHierarchy', 'DPSegment', 'DPGroup', pg.id);
        
        system.debug('new product hierarchy: ' + ph_pm.Business_Unit__c + ', ' + ph_pm.solution_Area__c + ', ' + ph_pm.level2__c + ', ' + ph_pm.level3__c);
            
        TestGenerateData.createState('LeadTriggerState', 'LeadTriggerState', 
                                     TestGenerateData.createCountryNull('LeadTriggerCountry').Id);
        
        Country__c ctry = new Country__c(Name = 'United States', active__c = true, Global_Geographic_Region__c = 'NAM', Sales_Region_lvl1__c = 'NAM', sales_region_lvl2__c = 'US');
        insert ctry;
        State__c s = new State__c(name = 'Oklahoma', val__c = 'OK', country__c = ctry.id); 
        insert s;
        
        ctry = new Country__c(Name = 'United Kingdom', active__c = true, Global_Geographic_Region__c = 'EMEA', Sales_Region_lvl1__c = 'UKI', sales_region_lvl2__c = 'UKI');
        insert ctry;
        ctry = new Country__c(Name = 'Germany', active__c = true, Global_Geographic_Region__c = 'EMEA', Sales_Region_lvl1__c = 'CENTRAL', sales_region_lvl2__c = 'CENTRAL');
        insert ctry;
        ctry = new Country__c(Name = 'Canada', active__c = true, Global_Geographic_Region__c = 'NAM', Sales_Region_lvl1__c = 'NAM', sales_region_lvl2__c = 'CANADA');
        insert ctry;        
        ctry = new Country__c(Name = 'Algeria', active__c = true, Global_Geographic_Region__c = 'EMEA', Sales_Region_lvl1__c = 'TEEAM', sales_region_lvl2__c = 'AFRICA');
        insert ctry;          
        ctry = new Country__c(Name = 'Albania', active__c = true, Global_Geographic_Region__c = 'EMEA', Sales_Region_lvl1__c = 'TEEAM', sales_region_lvl2__c = 'CEE');
        insert ctry;          
    }
    
    static testmethod void validateMethods(){
        Lead objLead = TestGenerateData.createLead('objLead1', 'new1', 'QUEST_LeadTriggerTest@test.com.invalid1');
        objLead.Last_Integrated_By__c = 'Cognism';
        objLead.Zip_Postal_Code__c = '12345';
        objLead.State = 'LeadTriggerState';
        objLead.Country = 'LeadTriggerCountry';
        objLead.Phone = '012345678900';
        objLead.MobilePhone = '012345678900';
        objLead.RecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName()
            .get('Marketing_Lead_Record_Type').getRecordTypeId();
        objLead.ownerId = UserInfo.getUserId();
        
        test.starttest();
        
        Insert objLead;
        
        id taskRTId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Quest_Lead_Response_Task').getRecordTypeId();
        task t1 = new Task(MQL_Type__c = 'Sales Rep', whoId = objLead.id, recordtypeId = taskRTId, ownerid = UserInfo.getUserId(), lead__c = objLead.id, status = 'New');
        insert t1;  
        
        Lead_action__c la = new lead_action__c(lead__c = objLead.id);
        insert la;
        
        database.leadConvert lc = new database.leadConvert();        
        lc.setLeadId(objLead.id);        
        leadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];        
        lc.setConvertedStatus(convertStatus.MasterLabel);        
        Database.LeadConvertResult lcr = Database.convertLead(lc);
        
        id newContactId = lcr.getContactId();
        
        test.stoptest();
        
        System.assertEquals(lcr != null, true);
     
        la = [select id, lead__c, contact__c from lead_action__c where id = :la.id limit 1];
        system.assert(la.lead__c == objLead.Id && la.contact__c == newContactId, 'lead action should be moved to contact');
        
        t1 = [select id, whoid, lead__c, contact__c, status from task where id = :t1.id limit 1];
        system.assert(t1.lead__c == objLead.Id && t1.contact__c == newContactId && t1.whoid == newContactId, 'wrong task fields: ' + t1.whoid + ' ' + t1.contact__c );
        system.assert(t1.status == 'Oppty Created', 'status should be updated');
    }

    static testmethod void validateMethods_Trial(){
        Lead objLead = TestGenerateData.createLead('objLead1', 'new1', 'QUEST_LeadTriggerTest@test.com.invalid1');
        objLead.Last_Integrated_By__c = 'Cognism';
        objLead.Zip_Postal_Code__c = '12345';
        objLead.State = 'LeadTriggerState';
        objLead.Country = 'LeadTriggerCountry';
        objLead.Phone = '012345678900';
        objLead.MobilePhone = '012345678900';
        objLead.RecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName()
            .get('Trial').getRecordTypeId();
        objLead.ownerId = UserInfo.getUserId();
        
        test.starttest();
        
        Insert objLead;
        
        id taskRTId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Quest_Lead_Response_Task').getRecordTypeId();
        task t1 = new Task(MQL_Type__c = 'Sales Rep', whoId = objLead.id, recordtypeId = taskRTId, ownerid = UserInfo.getUserId(), lead__c = objLead.id, status = 'New');
        insert t1;  
        
        Lead_action__c la = new lead_action__c(lead__c = objLead.id);
        insert la;
        
        database.leadConvert lc = new database.leadConvert();        
        lc.setLeadId(objLead.id);        
        leadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];        
        lc.setConvertedStatus(convertStatus.MasterLabel);        
        Database.LeadConvertResult lcr = Database.convertLead(lc);
        
        id newContactId = lcr.getContactId();
        
        test.stoptest();
        
        System.assertEquals(lcr != null, true);
     
        la = [select id, lead__c, contact__c from lead_action__c where id = :la.id limit 1];
        system.assert(la.lead__c == objLead.Id && la.contact__c == newContactId, 'lead action should be moved to contact');
        
        t1 = [select id, whoid, lead__c, contact__c, status from task where id = :t1.id limit 1];
        system.assert(t1.lead__c == objLead.Id && t1.contact__c == newContactId && t1.whoid == newContactId, 'wrong task fields: ' + t1.whoid + ' ' + t1.contact__c );
        system.assert(t1.status == 'Oppty Created', 'status should be updated');
    }
        
    static testmethod void validateMethods2(){
        Lead objLead = TestGenerateData.createLead('objLead1', 'new1', 'QUEST_LeadTriggerTest@test.com.invalid1');
        objLead.Last_Integrated_By__c = 'Cognism';
        objLead.Zip_Postal_Code__c = '12345';
        objLead.State = 'LeadTriggerState';
        objLead.Country = 'LeadTriggerCountry';
        objLead.Phone = '012345678900';
        objLead.MobilePhone = '012345678900';
        objLead.RecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName()
            .get('Partner_Registration_Lead_Record_Type').getRecordTypeId();
        objLead.ownerId = UserInfo.getUserId();
        
        test.starttest();
        
        Insert objLead;
        
        id taskRTId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Quest_Lead_Response_Task').getRecordTypeId();
        task t1 = new Task(MQL_Type__c = 'Sales Rep', whoId = objLead.id, recordtypeId = taskRTId, ownerid = UserInfo.getUserId(), lead__c = objLead.id, status = 'New');
        insert t1;  
        
        Lead_action__c la = new lead_action__c(lead__c = objLead.id);
        insert la;
        
        database.leadConvert lc = new database.leadConvert();        
        lc.setLeadId(objLead.id);        
        leadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];        
        lc.setConvertedStatus(convertStatus.MasterLabel);        
        Database.LeadConvertResult lcr = Database.convertLead(lc);
        
        id newContactId = lcr.getContactId();
        
        test.stoptest();
        
        System.assertEquals(lcr != null, true);
     
        la = [select id, lead__c, contact__c from lead_action__c where id = :la.id limit 1];
        system.assert(la.lead__c == objLead.Id && la.contact__c == newContactId, 'lead action should be moved to contact');
        
        t1 = [select id, whoid, lead__c, contact__c, status from task where id = :t1.id limit 1];
        system.assert(t1.lead__c == objLead.Id && t1.contact__c == newContactId && t1.whoid == newContactId, 'wrong task fields: ' + t1.whoid + ' ' + t1.contact__c );
        system.assert(t1.status == 'New', 'status should NOT be updated, not a marketing lead');
    }
    
    static testmethod void validateMDM(){
        Account ac= TestGenerateData.createAccount();
        ac.MDM_ID__c= 'Test-MDM-234561';
        update ac;
       // List<Lead> leadListToInsert = new List<Lead>();
        	string count='1';
            Lead objLead = TestGenerateData.createLead('objLead'+count, 'new'+count, 
                                                       'QUEST_LeadTriggerTest@test.com.invalid'+count);
            objLead.Last_Integrated_By__c = 'Cognism';
            objLead.PostalCode = '11967';
            objLead.State = 'LeadTriggerState';
            objLead.Country = 'LeadTriggerCountry';
            objLead.Phone = count+'012345678900';
            objLead.MobilePhone = count+'012345678900';
        	objLead.Street = '5 Test Street';
        	objLead.Company ='Test Lead';
        	objLead.City = 'Shirley';
        //Company, street, city, country, zip and phone are required for updating Lead status to 'EDQ Qualification'. For US and Canada, state value cannot be null.: []
            //leadListToInsert.add(objLead);
            objLead.RecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName()
            .get('Default_Lead_Record_Type').getRecordTypeId();
        test.starttest();
        Insert objLead;
        objLead.Status= 'EDQ Qualification';
        update objLead;
        objLead.MDM_Account_Id__c='Test-MDM-234561';
        update objLead;
         test.stoptest();
    }//mdm

    //IMPartner lead insert - In the reseller view custom settigs mappings I don't see entries for leads only accounts & contacts
    //  but based on those the lead should be populated with standard address fields so we need to populate custom ones.
    static testmethod void test_IMPartner(){
		User u = [select id from user where name = 'IS DataSync' limit 1];
		lead ld = null;
        state__c ok = [select id, name from state__c where name = 'Oklahoma' limit 1];
        country__c usa = [select id, name from country__c where name = 'United States' limit 1];
		country__c uk = [select id, name from country__c where name = 'United Kingdom' limit 1];
        country__c de = [select id, name from country__c where name = 'Germany' limit 1];
        
        test.starttest();
        
        system.runas(u) {        
            ld = new Lead(FirstName = 'FirstName', LastName = 'LastName', Company = 'test1', Email = 'Someone@somewhere.com.invalid', Phone = '012345678900', 
	            Last_Integrated_By__c = '', 
                RecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('Default_Lead_Record_Type').getRecordTypeId(),	
                street = '123 main',
                city = 'Edmond',
                State = '',
                postalcode = '',
                Country = 'United Kingdom',
                LeadSource = 'Deal Registration');	// deal reg leads come in with lead source then workflow sets the record type later.
            
            Insert ld;
            
            ld = [select id, createdby.name, recordtype.developername, street, Street__c, City, City__c, State, State__c, State__r.name,
                  Country, Country__c, Country__r.name, PostalCode, Zip_Postal_Code__c, CurrencyIsoCode, country__r.Global_Geographic_Region__c
                  from lead where id = :ld.id];      

            system.assert(ld.street__c != null && ld.street__c == ld.Street, 'custom street should match standard field');
            system.assert(ld.City__c != null && ld.City__c == ld.City, 'custom city should match standard field');
            system.assert(ld.Country__c != null && ld.Country__c == uk.id, 'custom country should match standard field');
			system.assert(ld.CurrencyIsoCode == 'USD', 'Currency is USD');
                        
            //Update standard again as if updating from IM Partner
            ld.state = 'Oklahoma';
            ld.country = 'United States';
            ld.Zip_Postal_Code__c = '73034';
            update ld;
            
            ld = [select id, createdby.name, recordtype.developername, street, Street__c, City, City__c, State, State__c, State__r.name,
                  Country, Country__c, Country__r.name, PostalCode, Zip_Postal_Code__c, CurrencyIsoCode, country__r.Global_Geographic_Region__c
                  from lead where id = :ld.id];      

            system.assert(ld.street__c != null && ld.street__c == ld.Street, 'custom street should match standard field');
            system.assert(ld.City__c != null && ld.City__c == ld.City, 'custom city should match standard field');
            system.assert(ld.state__c != null && ld.state__c == ok.id, 'custom state should match standard field');
            system.assert(ld.Country__c != null && ld.Country__c == usa.id, 'custom country should match standard field');
			system.assert(ld.CurrencyIsoCode == 'USD', 'Currency is USD');	//Always usd for deal reg

            //Update custom as if updating via UI
            ld.state__c = null;
            ld.country__c = de.id;
            update ld;
            
            ld = [select id, createdby.name, recordtype.developername, street, Street__c, City, City__c, State, State__c, State__r.name,
                  Country, Country__c, Country__r.name, PostalCode, Zip_Postal_Code__c, CurrencyIsoCode, country__r.Global_Geographic_Region__c
                  from lead where id = :ld.id];      

            system.assert(ld.street__c != null && ld.street__c == ld.Street, 'custom street should match standard field');
            system.assert(ld.City__c != null && ld.City__c == ld.City, 'custom city should match standard field');
            system.assert(ld.state__c == null && ld.state == null, 'custom & standard state should be cleared out');
            system.assert(ld.Country__c != null && ld.Country__c == de.id && ld.country == de.name, 'custom & standard country should be updated to new value');
			system.assert(ld.CurrencyIsoCode == 'USD', 'Currency is USD');	//always usd for deal reg
            
            test.stoptest();
        }

    }
    
    //Deal Reg: TEEAM - Not CEE should be USD
    static testmethod void test_IMPartner2(){
		User u = [select id from user where name = 'IS DataSync' limit 1];
		lead ld = null;
        
        test.starttest();
        
        system.runas(u) {        
            ld = new Lead(FirstName = 'FirstName', LastName = 'LastName', Company = 'test1', Email = 'Someone@somewhere.com.invalid', Phone = '012345678900', 
	            Last_Integrated_By__c = '', 
                RecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('Default_Lead_Record_Type').getRecordTypeId(),	
                street = '123 main',
                city = 'Edmond',
                State = '',
                postalcode = '',
                Country = 'Algeria',
                LeadSource = 'Deal Registration');	// deal reg leads come in with lead source then workflow sets the record type later.
            
            Insert ld;
            
            ld = [select id, CurrencyIsoCode from lead where id = :ld.id];      

			system.assert(ld.CurrencyIsoCode == 'USD', 'Currency is USD');
                        
            test.stoptest();
        }

    }
    
    //Deal Reg: TEEAM - CEE should be EUR
    static testmethod void test_IMPartner3(){
		User u = [select id from user where name = 'IS DataSync' limit 1];
		lead ld = null;
        
        test.starttest();
        
        system.runas(u) {        
            ld = new Lead(FirstName = 'FirstName', LastName = 'LastName', Company = 'test1', Email = 'Someone@somewhere.com.invalid', Phone = '012345678900', 
	            Last_Integrated_By__c = '', 
                RecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('Default_Lead_Record_Type').getRecordTypeId(),	
                street = '123 main',
                city = 'Edmond',
                State = '',
                postalcode = '',
                Country = 'Albania',
                LeadSource = 'Deal Registration');	// deal reg leads come in with lead source then workflow sets the record type later.
            
            Insert ld;
            
            ld = [select id, CurrencyIsoCode from lead where id = :ld.id];      

			system.assert(ld.CurrencyIsoCode == 'EUR', 'Currency is EUR');
                        
            test.stoptest();
        }

    }
    
    
    //Cognism follows IMPartner 
    static testmethod void test_Cognism(){
		lead ld = null;
        state__c ok = [select id, name from state__c where name = 'Oklahoma' limit 1];
        country__c usa = [select id, name from country__c where name = 'United States' limit 1];
		country__c uk = [select id, name from country__c where name = 'United Kingdom' limit 1];
        country__c de = [select id, name from country__c where name = 'Germany' limit 1];
        
        test.starttest();
        
        ld = new Lead(FirstName = 'FirstName', LastName = 'LastName', Company = 'test1', Email = 'Someone@somewhere.com.invalid', Phone = '012345678900', 
                      Last_Integrated_By__c = 'Cognism', 
                      RecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('Default_Lead_Record_Type').getRecordTypeId(),
                      street = '123 main',
                      city = 'Edmond',
                      State = 'Oklahoma',
                      postalcode = '73034',
                      Country = 'United States');
        
        Insert ld;
        
        ld = [select id, createdby.name, recordtype.developername, street, Street__c, City, City__c, State, State__c, State__r.name,
              Country, Country__c, Country__r.name, PostalCode, Zip_Postal_Code__c, CurrencyIsoCode, country__r.Global_Geographic_Region__c
              from lead where id = :ld.id];      
        
        system.assert(ld.street__c != null && ld.street__c == ld.Street, 'custom street should match standard field');
        system.assert(ld.City__c != null && ld.City__c == ld.City, 'custom city should match standard field');
        system.assert(ld.state__c != null && ld.state__c == ok.id, 'custom state should match standard field');
        system.assert(ld.Zip_Postal_Code__c != null && ld.Zip_Postal_Code__c == ld.PostalCode, 'custom zip should match standard field');
        system.assert(ld.Country__c != null && ld.Country__c == usa.id, 'custom country should match standard field');
        system.assert(ld.CurrencyIsoCode == 'USD', 'Currency is USD');
        
        //Update standard fields as if cognism being edited again and integrated to salesforce
        ld.state = '';
        ld.country = 'United Kingdom';
        update ld;
        
        ld = [select id, createdby.name, recordtype.developername, street, Street__c, City, City__c, State, State__c, State__r.name,
              Country, Country__c, Country__r.name, PostalCode, Zip_Postal_Code__c, CurrencyIsoCode, country__r.Global_Geographic_Region__c
              from lead where id = :ld.id];      
        
        system.assert(ld.street__c != null && ld.street__c == ld.Street, 'custom street should match standard field');
        system.assert(ld.City__c != null && ld.City__c == ld.City, 'custom city should match standard field');
        system.assert(ld.state__c == null, 'custom state should be cleared out');
        system.assert(ld.Zip_Postal_Code__c != null && ld.Zip_Postal_Code__c == ld.PostalCode, 'custom zip should match standard field');
        system.assert(ld.Country__c != null && ld.Country__c == uk.id, 'custom country should match standard field');
        system.assert(ld.CurrencyIsoCode == 'USD', 'Currency is unchanged - USD');	// they don't want currency to update, only set on insert
        
        //Update custom fields as if cognism being edited in the UI
        ld.state__c = null;
        ld.country__c = de.id;
        update ld;
        
        ld = [select id, createdby.name, recordtype.developername, street, Street__c, City, City__c, State, State__c, State__r.name,
              Country, Country__c, Country__r.name, PostalCode, Zip_Postal_Code__c, CurrencyIsoCode, country__r.Global_Geographic_Region__c
              from lead where id = :ld.id];      
        
        system.assert(ld.street__c != null && ld.street__c == ld.Street, 'custom street should match standard field');
        system.assert(ld.City__c != null && ld.City__c == ld.City, 'custom city should match standard field');
        system.assert(ld.state__c == null && ld.state == null, 'custom & standard state should be cleared out');
        system.assert(ld.Zip_Postal_Code__c != null && ld.Zip_Postal_Code__c == ld.PostalCode, 'custom zip should match standard field');
        system.assert(ld.Country__c != null && ld.Country__c == de.id && ld.country == de.name, 'custom country & standard field should be updated to new value');
        system.assert(ld.CurrencyIsoCode == 'USD', 'Currency is unchanged - USD');	// they don't want currency to update, only set on insert
        
        test.stoptest();
    }

    //Zoominfo follows IMPartner 
    static testmethod void test_Zoominfo(){
		lead ld = null;
        state__c ok = [select id, name from state__c where name = 'Oklahoma' limit 1];
        country__c usa = [select id, name from country__c where name = 'United States' limit 1];
		country__c uk = [select id, name from country__c where name = 'United Kingdom' limit 1];
        country__c de = [select id, name from country__c where name = 'Germany' limit 1];
        
        test.starttest();
        
        ld = new Lead(FirstName = 'FirstName', LastName = 'LastName', Company = 'test1', Email = 'Someone@somewhere.com.invalid', Phone = '012345678900', 
                      Last_Integrated_By__c = 'Zoominfo', 
                      RecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('Default_Lead_Record_Type').getRecordTypeId(),
                      street = '123 main',
                      city = 'Edmond',
                      State = 'Oklahoma',
                      postalcode = '73034',
                      Country = 'United States');
        
        Insert ld;
        
        ld = [select id, createdby.name, recordtype.developername, street, Street__c, City, City__c, State, State__c, State__r.name,
              Country, Country__c, Country__r.name, PostalCode, Zip_Postal_Code__c, CurrencyIsoCode, country__r.Global_Geographic_Region__c
              from lead where id = :ld.id];      
        
        system.assert(ld.street__c != null && ld.street__c == ld.Street, 'custom street should match standard field');
        system.assert(ld.City__c != null && ld.City__c == ld.City, 'custom city should match standard field');
        system.assert(ld.state__c != null && ld.state__c == ok.id, 'custom state should match standard field');
        system.assert(ld.Zip_Postal_Code__c != null && ld.Zip_Postal_Code__c == ld.PostalCode, 'custom zip should match standard field');
        system.assert(ld.Country__c != null && ld.Country__c == usa.id, 'custom country should match standard field');
        system.assert(ld.CurrencyIsoCode == 'USD', 'Currency is USD');
        
        //Update standard fields as if zoominfo being edited again and integrated to salesforce
        ld.state = '';
        ld.country = 'United Kingdom';
        update ld;
        
        ld = [select id, createdby.name, recordtype.developername, street, Street__c, City, City__c, State, State__c, State__r.name,
              Country, Country__c, Country__r.name, PostalCode, Zip_Postal_Code__c, CurrencyIsoCode, country__r.Global_Geographic_Region__c
              from lead where id = :ld.id];      
        
        system.assert(ld.street__c != null && ld.street__c == ld.Street, 'custom street should match standard field');
        system.assert(ld.City__c != null && ld.City__c == ld.City, 'custom city should match standard field');
        system.assert(ld.state__c == null, 'custom state should be cleared out');
        system.assert(ld.Zip_Postal_Code__c != null && ld.Zip_Postal_Code__c == ld.PostalCode, 'custom zip should match standard field');
        system.assert(ld.Country__c != null && ld.Country__c == uk.id, 'custom country should match standard field');
        system.assert(ld.CurrencyIsoCode == 'USD', 'Currency is unchanged - USD');	// they don't want currency to update, only set on insert
        
        //Update custom fields as if zominfo being edited in the UI
        ld.state__c = null;
        ld.country__c = de.id;
        update ld;
        
        ld = [select id, createdby.name, recordtype.developername, street, Street__c, City, City__c, State, State__c, State__r.name,
              Country, Country__c, Country__r.name, PostalCode, Zip_Postal_Code__c, CurrencyIsoCode, country__r.Global_Geographic_Region__c
              from lead where id = :ld.id];      
        
        system.assert(ld.street__c != null && ld.street__c == ld.Street, 'custom street should match standard field');
        system.assert(ld.City__c != null && ld.City__c == ld.City, 'custom city should match standard field');
        system.assert(ld.state__c == null && ld.state == null, 'custom & standard state should be cleared out');
        system.assert(ld.Zip_Postal_Code__c != null && ld.Zip_Postal_Code__c == ld.PostalCode, 'custom zip should match standard field');
        system.assert(ld.Country__c != null && ld.Country__c == de.id && ld.country == de.name, 'custom country & standard field should be updated to new value');
        system.assert(ld.CurrencyIsoCode == 'USD', 'Currency is unchanged - USD');	// they don't want currency to update, only set on insert
        
        test.stoptest();
    }

    static testmethod void test_currency_std(){
		lead ld = null;
        state__c ok = [select id, name from state__c where name = 'Oklahoma' limit 1];
        country__c usa = [select id, name from country__c where name = 'United States' limit 1];
		country__c uk = [select id, name from country__c where name = 'United Kingdom' limit 1];
        country__c de = [select id, name from country__c where name = 'Germany' limit 1];
        
        test.starttest();
        
        ld = new Lead(FirstName = 'FirstName', LastName = 'LastName', Company = 'test1', Email = 'Someone@somewhere.com.invalid', Phone = '012345678900', 
                      Last_Integrated_By__c = 'Cognism', 	//If setting standard fields, has to be either Cognism or Zoominfo.
                      RecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('Default_Lead_Record_Type').getRecordTypeId(),
                      street = '123 main',
                      city = 'London',
                      State = '',
                      postalcode = '73034',
                      Country = 'United Kingdom');
        
        Insert ld;
        
        system.debug('*** ldw testCurrencyStd, after insert');
            
        ld = [select id, createdby.name, recordtype.developername, street, Street__c, City, City__c, State, State__c, State__r.name,
              Country, Country__c, Country__r.name, PostalCode, Zip_Postal_Code__c, CurrencyIsoCode, country__r.Global_Geographic_Region__c
              from lead where id = :ld.id];      
        
        system.assert(ld.CurrencyIsoCode == 'GBP', 'Currency is GBP');
        
        test.stoptest();        
    }
    
    static testmethod void test_currency_custom(){
		lead ld = null;
        state__c ok = [select id, name from state__c where name = 'Oklahoma' limit 1];
        country__c usa = [select id, name from country__c where name = 'United States' limit 1];
		country__c uk = [select id, name from country__c where name = 'United Kingdom' limit 1];
        country__c de = [select id, name from country__c where name = 'Germany' limit 1];
        
        test.starttest();
        
        ld = new Lead(FirstName = 'FirstName', LastName = 'LastName', Company = 'test1', Email = 'Someone@somewhere.com.invalid', Phone = '012345678900', 
                      Last_Integrated_By__c = '', 
                      RecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('Default_Lead_Record_Type').getRecordTypeId(),
                      street__c = '123 main',
                      city__c = 'Berlin',
                      State__c = null,
                      zip_postal_code__c = '73034',
                      Country__c = de.id);
        
        Insert ld;
        
        ld = [select id, createdby.name, recordtype.developername, street, Street__c, City, City__c, State, State__c, State__r.name,
              Country, Country__c, Country__r.name, PostalCode, Zip_Postal_Code__c, CurrencyIsoCode, country__r.Global_Geographic_Region__c
              from lead where id = :ld.id];      
        
        system.assert(ld.CurrencyIsoCode == 'EUR', 'Currency is EUR');
		
        test.stoptest();        
    }
    
    //Eloqua sets custom fields 
    static testmethod void test_Eloqua(){
		lead ld = null;
        state__c ok = [select id, name, val__c from state__c where name = 'Oklahoma' limit 1];
        country__c usa = [select id, name from country__c where name = 'United States' limit 1];
		country__c uk = [select id, name from country__c where name = 'United Kingdom' limit 1];
        country__c de = [select id, name from country__c where name = 'Germany' limit 1];
        
        test.starttest();
        
        ld = new Lead(FirstName = 'FirstName', LastName = 'LastName', Company = 'test1', Email = 'Someone@somewhere.com.invalid', Phone = '012345678900', 
                      Last_Integrated_By__c = '', 
                      RecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('Default_Lead_Record_Type').getRecordTypeId(),
                      street__c = '123 main',
                      city__c = 'Edmond',
                      State__c = ok.id,
                      Zip_Postal_Code__c = '73034',
                      Country__c = usa.id);
        
        Insert ld;
        
        ld = [select id, createdby.name, recordtype.developername, street, Street__c, City, City__c, State, State__c, State__r.val__c,
              Country, Country__c, Country__r.name, PostalCode, Zip_Postal_Code__c, CurrencyIsoCode, country__r.Global_Geographic_Region__c
              from lead where id = :ld.id];      
        
        system.assert(ld.street != null && ld.street__c == ld.Street, 'standard street should match custom field');
        system.assert(ld.City != null && ld.City__c == ld.City, 'standard city should match custom field');
        system.assert(ld.state != null && ld.state == ok.val__c, 'standard state should match custom field');
        system.assert(ld.PostalCode != null && ld.Zip_Postal_Code__c == ld.PostalCode, 'standard zip should match custom field');
        system.assert(ld.Country != null && ld.Country == usa.name, 'standard country should match custom field');
        system.assert(ld.CurrencyIsoCode == 'USD', 'Currency is USD');
        
        ld.state__c = null;
        ld.country__c = uk.id;
        update ld;
        
        ld = [select id, createdby.name, recordtype.developername, street, Street__c, City, City__c, State, State__c, State__r.val__c,
              Country, Country__c, Country__r.name, PostalCode, Zip_Postal_Code__c, CurrencyIsoCode, country__r.Global_Geographic_Region__c
              from lead where id = :ld.id];      
        
        system.assert(ld.street != null && ld.street__c == ld.Street, 'standard street should match custom field');
        system.assert(ld.City != null && ld.City__c == ld.City, 'standard city should match custom field');
        system.assert(ld.state == null, 'state is blank');
        system.assert(ld.PostalCode != null && ld.Zip_Postal_Code__c == ld.PostalCode, 'standard zip should match custom field');
        system.assert(ld.Country != null && ld.Country == uk.name, 'standard country should match custom field');
        system.assert(ld.CurrencyIsoCode == 'USD', 'Currency is unchanged - USD');	// they don't want currency to update, only set on insert
              
        test.stoptest();
    }

    //fields pull from postal code record which is the real scenario in prod 
    static testmethod void test_PostalCode(){
		lead ld = null;
        state__c ok = [select id, name, val__c from state__c where name = 'Oklahoma' limit 1];
        country__c usa = [select id, name from country__c where name = 'United States' limit 1];
		country__c uk = [select id, name from country__c where name = 'United Kingdom' limit 1];
        country__c de = [select id, name from country__c where name = 'Germany' limit 1];
        
        postal_code__c edmond = new postal_code__c(country__c = usa.id, state_province__c = ok.id, county_district__c = 'Oklahoma', 
                                                   location_name__c = 'Edmond', name = '73034');
        insert edmond;
        
        test.starttest();
        
        ld = new Lead(FirstName = 'FirstName', LastName = 'LastName', Company = 'test1', Email = 'Someone@somewhere.com.invalid', Phone = '012345678900', 
                      Last_Integrated_By__c = '', 
                      RecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('Default_Lead_Record_Type').getRecordTypeId(),
                      street__c = '123 main',
                      Zip_Postal_Code__c = '73034',
                      Country__c = usa.id);
        
        Insert ld;
        
        ld = [select id, createdby.name, recordtype.developername, street, Street__c, City, City__c, State, State__c, State__r.val__c,
              Country, Country__c, Country__r.name, PostalCode, Zip_Postal_Code__c, CurrencyIsoCode, country__r.Global_Geographic_Region__c
              from lead where id = :ld.id];      
        
        system.assert(ld.City__c == edmond.location_name__c, 'city comes from postal code record');
        system.assert(ld.state != null && ld.state == ok.val__c, 'standard state should match custom field');
        system.assert(ld.PostalCode != null && ld.Zip_Postal_Code__c == ld.PostalCode, 'standard zip should match custom field');
        system.assert(ld.Country != null && ld.Country == usa.name, 'standard country should match custom field');
        
        //code coverage only...
        Map<String, State__c> x = CountryStateHelper.stateMapByShortCode;
        Map<Id, State__c> y = CountryStateHelper.getStateMap(usa.id);
        
        test.stoptest();
    }

}