@isTest(seealldata=false)
public class CaseTriggerHandler_Test {

    @TestSetup
    static void setupData(){

        SCP_TestDataFactory.createTriggerSwitches();
        SCP_TestDataFactory.createServerUrls();
        List<Support_Product__c> supportProducts = SCP_TestDataFactory.createSupportProducts();
        
        List<Account> accounts = SCP_TestDataFactory.getAccounts('Test Account', 2, true);
        Account acct = accounts[0];
        
        SCP_TestDataFactory.getContacts(acct.Id, 'Test', 'Contact', 'caseHandlerTest.requestor@email.trash', '800111222', 1, true);
        TestGenerateData.createContact(null, 'NoAcc', 'Contact2', 'fakeEail@email.com');
    }

    @isTest
    public static void testRelatedContactAndAccount_Valid()
    {
        Contact con = [SELECT Id, AccountId FROM Contact WHERE AccountId != null];
        Contact con2 = [SELECT Id FROM Contact WHERE AccountId = null];

        test.startTest();
        
        Case rec = new case(accountId = con.AccountId, contactid = con.id, recordtypeid = Schema.Sobjecttype.Case.getRecordTypeInfosByName().get('Support Admin').getRecordTypeId());
        insert rec;
        
        //Update
        rec.contactid = con2.id;
        try {
            update rec;
        } catch (Exception ex)
        {
            system.assert(ex.getMessage().contains('Account and Contact must be related'));
        }
        
        test.stopTest();
        
    }

    @isTest
    public static void testRelatedContactAndAccount_InValid()
    {   
        Contact con = [SELECT Id, AccountId FROM Contact WHERE AccountId != null];
        Account acc = [SELECT Id FROM Account WHERE Id != :con.AccountId];
        
        test.startTest();
        
        Case rec = new case(accountId = acc.id, contactid = con.id, recordtypeid = Schema.Sobjecttype.Case.getRecordTypeInfosByName().get('Support Admin').getRecordTypeId());
        try {
            insert rec;
        } catch (Exception ex)
        {
            system.assert(ex.getMessage().contains('Account and Contact must be related'));
        }
        
        test.stopTest();
    }    

    @isTest
    public static void checkEntitlement_Insert()
    {
        Contact con = [SELECT Id, AccountId FROM Contact WHERE AccountId != null];
        Support_Product__c sp = [SELECT Id FROM Support_Product__c LIMIT 1];

        List<Case> cases = SCP_TestDataFactory.getTechnicalSupportCases(con.AccountId, con.Id, 'API Test Case', 'Test Case Created In API', 'en_US', 'web', 'Level 1', 5, false);
        Case cse = cases[0];
        cse.SCP_Support_Product__c = sp.Id;

        Integer statusCode = 200;
        String status = 'Complete';
        SCP_SingleRequestCalloutMock entitlementCheckResponse = new SCP_SingleRequestCalloutMock(statusCode,status,'',null);

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, entitlementCheckResponse);
            insert cse;
        
        test.stopTest();

        cse = [SELECT Id, SCP_Entitlement_Last_Checked__c FROM Case WHERE Id = :cse.Id];
        System.assert(cse.SCP_Entitlement_Last_Checked__c != null, 'Entitlement was checked');
    }

    @isTest
    public static void checkEntitlement_Update()
    {
        Contact con = [SELECT Id, AccountId FROM Contact WHERE AccountId != null];

        
        Trigger_Switch__c ts = new Trigger_Switch__c(Name='CaseTrigger', Trigger_Function__c=false);
        insert ts;

        List<Case> cases = SCP_TestDataFactory.getTechnicalSupportCases(con.AccountId, con.Id, 'API Test Case', 'Test Case Created In API', 'en_US', 'web', 'Level 1', 5, true);

        delete ts;
        
        Case cse = [SELECT Id, SCP_Support_Product__c FROM Case WHERE Id = :cases[0].Id];

        Support_Product__c sp = [SELECT Id FROM Support_Product__c WHERE Id != :cse.SCP_Support_Product__c LIMIT 1];
        /*List<Support_Product_Attribute__c> attributes = [SELECT Id, Support_Product__c, Type__c FROM Support_Product_Attribute__c WHERE Support_Product__c = :sp.Id];
        // get one of each type of support product attribute
        Support_Product_Attribute__c subproduct;
        Support_Product_Attribute__c module;

        for(Support_Product_Attribute__c attr : attributes) {
            if(attr.Type__c == SCP_CaseApiDomain.SUBPRODUCT) {
                subproduct = attr;
            }
            else {
                module = attr;
            }
        }*/

        Support_Product_Version__c version = [SELECT Id FROM Support_Product_Version__c WHERE Support_Product__c = :sp.Id LIMIT 1];

        Integer statusCode = 200;
        String status = 'Complete';
        SCP_SingleRequestCalloutMock entitlementCheckResponse = new SCP_SingleRequestCalloutMock(statusCode,status,'',null);

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, entitlementCheckResponse);

            cse.SCP_Support_Product__c = sp.Id;
            //cse.Support_Product_Version__c = version.Id;
            //cse.Support_Sub_Product__c = subproduct.Id;
            //cse.Support_Sub_Product_Module__c = module.Id;
            update cse;
			cse.Support_Product_Version__c = version.Id;
       	 	update cse;
        
        test.stopTest();

        cse = [SELECT Id, SCP_Entitlement_Last_Checked__c FROM Case WHERE Id = :cse.Id];
        System.assert(cse.SCP_Entitlement_Last_Checked__c != null, 'Entitlement was checked');
    }

    @isTest
    public static void checkEntitlement_ReOpen()
    {
        Contact con = [SELECT Id, AccountId FROM Contact WHERE AccountId != null];

        
        Trigger_Switch__c ts = new Trigger_Switch__c(Name='CaseTrigger', Trigger_Function__c=false);
        insert ts;

        List<Case> cases = SCP_TestDataFactory.getTechnicalSupportCases(con.AccountId, con.Id, 'API Test Case', 'Test Case Created In API', 'en_US', 'web', 'Level 1', 5, true);

        delete ts;
        
        Case cse = [SELECT Id, SCP_Support_Product__c FROM Case WHERE Id = :cases[0].Id];

        Support_Product__c sp = [SELECT Id FROM Support_Product__c WHERE Id != :cse.SCP_Support_Product__c LIMIT 1];
        /*List<Support_Product_Attribute__c> attributes = [SELECT Id, Support_Product__c, Type__c FROM Support_Product_Attribute__c WHERE Support_Product__c = :sp.Id];
        // get one of each type of support product attribute
        Support_Product_Attribute__c subproduct;
        Support_Product_Attribute__c module;

        for(Support_Product_Attribute__c attr : attributes) {
            if(attr.Type__c == SCP_CaseApiDomain.SUBPRODUCT) {
                subproduct = attr;
            }
            else {
                module = attr;
            }
        }*/

        Support_Product_Version__c version = [SELECT Id FROM Support_Product_Version__c WHERE Support_Product__c = :sp.Id LIMIT 1];

        cse.SCP_Support_Product__c = sp.Id;
        cse.Support_Product_Version__c = version.Id;
        //cse.Support_Sub_Product__c = subproduct.Id;
        //cse.Support_Sub_Product_Module__c = module.Id;
        cse.Resolution__c = 'Closing so I can reopen';
        cse.SCP_Root_Cause__c = 'Customer Closed';
        cse.Status = CaseTriggerHandler.STATUS_CLOSED;

        //Update products and clsoe case
        update cse;

        cse = [SELECT Id, SCP_Entitlement_Last_Checked__c FROM Case WHERE Id = :cse.Id];
        System.assertEquals(null, cse.SCP_Entitlement_Last_Checked__c, 'Entitlement last checked should have been nulled by flow');

        Integer statusCode = 200;
        String status = 'Complete';
        SCP_SingleRequestCalloutMock entitlementCheckResponse = new SCP_SingleRequestCalloutMock(statusCode,status,'',null);

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, entitlementCheckResponse);
            //Reopen case
            cse.Status = CaseTriggerHandler.STATUS_NEW;
            update cse;
            
        
        test.stopTest();

        cse = [SELECT Id, SCP_Entitlement_Last_Checked__c FROM Case WHERE Id = :cse.Id];
        System.assert(cse.SCP_Entitlement_Last_Checked__c != null, 'Entitlement was checked');
    }

    @isTest
    public static void setSupportProductBusinessUnit()
    {
        Contact con = [SELECT Id, AccountId FROM Contact WHERE AccountId != null];

        List<Case> cases = SCP_TestDataFactory.getTechnicalSupportCases(con.AccountId, con.Id, 'Support Product Business Unit Test Case', 'Test Case', 'en_US', 'web', 'Level 1', 5, false);
        Case cse = cases[0];
        
        System.assertEquals(null, cse.SCP_Support_Product_Business_Unit__c, 'Support Product Business Unit should not be populated here');
        
        Support_Product__c sp = [SELECT Id, product_group__c FROM Support_Product__c WHERE Id =: cse.SCP_Support_Product__c];
        /*List<Support_Product_Attribute__c> attributes = [SELECT Id, Support_Product__c, Type__c FROM Support_Product_Attribute__c WHERE Support_Product__c = :sp.Id];
        // get one of each type of support product attribute
        
        Support_Product_Attribute__c subproduct;
        Support_Product_Attribute__c module;

        for(Support_Product_Attribute__c attr : attributes) {
            if(attr.Type__c == SCP_CaseApiDomain.SUBPRODUCT) {
                subproduct = attr;
            }
            else {
                module = attr;
            }
        }*/

        Support_Product_Version__c version = [SELECT Id FROM Support_Product_Version__c WHERE Support_Product__c = :sp.Id LIMIT 1];


        cse.SCP_Support_Product__c = sp.Id;
        cse.Support_Product_Version__c = version.Id;
        //cse.Support_Sub_Product__c = subproduct.Id;
        //cse.Support_Sub_Product_Module__c = module.Id;
        
        Support_Product__c sp2 = [SELECT Id, Product_Group__c FROM Support_Product__c WHERE Id != :sp.Id AND Product_Group__c != :sp.Product_Group__c LIMIT 1];
		/*attributes = [SELECT Id, Support_Product__c, Type__c FROM Support_Product_Attribute__c WHERE Support_Product__c = :sp2.Id];

        for(Support_Product_Attribute__c attr : attributes) {
            if(attr.Type__c == SCP_CaseApiDomain.SUBPRODUCT) {
                subproduct = attr;
            }
            else {
                module = attr;
            }
        }*/

        version = [SELECT Id FROM Support_Product_Version__c WHERE Support_Product__c = :sp.Id LIMIT 1];

        Test.startTest();

        insert cse;

        cse = [SELECT Id, SCP_Support_Product__c, SCP_Support_Product_Business_Unit__c FROM Case WHERE Id = :cse.Id];

        System.assertEquals(sp.Product_Group__c, cse.SCP_Support_Product_Business_Unit__c, 'Support Product Business unit was not updated correctly');

        cse.SCP_Support_Product__c = sp2.Id;
        cse.Support_Product_Version__c = version.Id;
        //cse.Support_Sub_Product__c = subproduct.Id;
        //cse.Support_Sub_Product_Module__c = module.Id;
        update cse;

        test.stopTest();
        
        cse = [SELECT Id, SCP_Support_Product__c, SCP_Support_Product_Business_Unit__c FROM Case WHERE Id = :cse.Id];
        System.assertEquals(sp2.Product_Group__c, cse.SCP_Support_Product_Business_Unit__c, 'Support Product Business unit was not updated correctly');

    }
}