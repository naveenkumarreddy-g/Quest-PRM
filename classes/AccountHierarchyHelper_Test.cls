// *********************************************************************************** 
//
//  AccountHierarchyHelper_Test
//    
//  Desciption:
//  This class tests the AccountHierarchyHelper class, which is the main maintenance code
//  for parenting newly cleaned records.  Have to use @isTest(seeAllData=true)  because
//  I cannot create D&B Company records
//
//  History:
//  LDW 2/8/18 Original Version
//
// ***********************************************************************************

@isTest(seeAllData=false) 
public class AccountHierarchyHelper_Test {

    private static id parentId = null;
    private static id childId = null;
    private static id stateId = null;
    private static id countryId = null;
    private static id dupe1DRTid = null;
    private static id dupe1PRTid = null;
    private static id dupe2PRTid = null;

    private static id partnerRT = Schema.Sobjecttype.Account.getRecordTypeInfosByName().get('Partner Account Record Type').getRecordTypeId();
    private static id defaultRT = Schema.Sobjecttype.Account.getRecordTypeInfosByName().get('Default Account Record Type').getRecordTypeId();
        
    
    private static void setup(string currencyCode)
    {
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));             // if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));           // if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', false));    // if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));         // if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));       // Skip contact role validation
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Account_Territory_Assignment', false));
        upsert switches;
                     
        Country__c ctry = testGenerateData_Q2c.createCountry('United states');
        insert ctry;
        countryId = ctry.id;
        
        State__c s = testGenerateData_Q2C.createState('Oklahoma', countryId);    
        insert s;
        stateId = s.id;
        
        Account parent = TestGenerateData_Q2C.createAccount('parent account', '123 main', 'Mustang', stateId, '73064', countryId, 'PARENT100');
        parent.DNBConnect__matchedDuns__c = '12345';
        parent.RecordTypeId = defaultrt;
        insert parent;
        parentId = parent.id;
        
        Account child = TestGenerateData_Q2C.createAccount('child account', '999 main', 'Mustang', stateId, '73064', countryId, 'CHILD100');
        child.DNBConnect__matchedDuns__c = '67890';
        child.D_B_Parent_DUNS__c = '12345';
        child.RecordTypeId = defaultrt;
        insert child;
        childId = child.id;
    }
    
    //D&BParentAccountCreate&Link process builder triggers on an account linking to the D&B company record as before. The PB calls
    //  the FamTreeAutoLink flow and it passes in the record if of the newly cleaned record, and its PARENT DUNS and Parent Business Name
    //  (not the DUNS of the record itself).
    //  
    //FamTreeAutoLink flow calls this code then with the recordId (id of the child record just cleaned) and its PARENT DUNS number.
                    
    private static testmethod void test_findparentid_directRT()
    {
        //Create test records
        setup('USD');

        test.startTest();
        test_findparentid(parentid, defaultRT, childid, defaultRT, parentid);       
        test.stopTest();
    }

    private static testmethod void test_findparentid_partnerRT()
    {
        //Create test records
        setup('USD');
        
        test.startTest();
        test_findparentid(parentid, partnerRT, childid, partnerRT, parentid);       
        test.stopTest();
    }
    
    private static testmethod void test_findparentid_mismatchRT()
    {
        //Create test records
        setup('USD');

        test.startTest();
        test_findparentid(parentid, partnerRT, childid, defaultRT, parentid);       
        test.stopTest();
    }
    
    private static testmethod void test_findparentid_mismatchRT2()
    {
        //Create test records
        setup('USD');

        test.startTest();
        test_findparentid(parentid, defaultRT, childid, partnerRT, parentid);       
        test.stopTest();
    }
    
    private static testmethod void test_findparentid_directRT_w_children()
    {
        //Create test records
        setup('USD');

        Account p = TestGenerateData_Q2C.createAccount('dupe parent account', '123 main', 'Mustang', stateId, '73064', countryId, 'DUPE100');
        p.DNBConnect__matchedDuns__c = '12345';
        p.RecordTypeId = defaultRT;
        p.parentid = parentid;
        insert p;
        
        test.startTest();
        test_findparentid(parentid, defaultRT, childid, defaultRT, parentid);       
        test.stopTest();
    }
    
    private static testmethod void test_findparentid_partnerRT_w_children()
    {
        //Create test records
        setup('USD');

        Account p = TestGenerateData_Q2C.createAccount('dupe parent account', '123 main', 'Mustang', stateId, '73064', countryId, 'DUPE100');
        p.DNBConnect__matchedDuns__c = '12345';
        p.RecordTypeId = partnerRT;
        p.parentid = parentid;
        insert p;
        
        test.startTest();
        test_findparentid(parentid, partnerRT, childid, partnerRT, parentid);       
        test.stopTest();
    }
    
    private static testmethod void test_findparentid_mismatchRT_w_children()
    {
        //Create test records
        setup('USD');

        Account p = TestGenerateData_Q2C.createAccount('dupe parent account', '123 main', 'Mustang', stateId, '73064', countryId, 'DUPE100');
        p.DNBConnect__matchedDuns__c = '12345';
        p.RecordTypeId = defaultRT;
        p.parentid = parentid;
        insert p;
        
        test.startTest();
        test_findparentid(parentid, partnerRT, childid, defaultRT, parentid);       
        test.stopTest();
    }
    
    private static testmethod void test_findparentid_mismatchRT_w_children2()
    {
        //Create test records
        setup('USD');

        Account p = TestGenerateData_Q2C.createAccount('dupe parent account', '123 main', 'Mustang', stateId, '73064', countryId, 'DUPE100');
        p.DNBConnect__matchedDuns__c = '12345';
        p.RecordTypeId = partnerRT;
        p.parentid = parentid;
        insert p;
        
        test.startTest();
        test_findparentid(parentid, defaultRT, childid, partnerRT, parentid);       
        test.stopTest();
    }
    
    private static testmethod void test_findparentid_dupe()
    {
        //Create test records
        setup('USD');

        account c = [select id, D_B_Parent_DUNS__C, D_B_HQ_DUNS__C from account where id = :childId];
        c.D_B_Parent_DUNS__c = 'abcde';
        update c;
        
        Account p = TestGenerateData_Q2C.createAccount('dupe parent account', '123 main', 'Mustang', stateId, '73064', countryId, 'DUPE100');
        p.DNBConnect__matchedDuns__c = '67890';
        p.RecordTypeId = defaultRT;
        p.parentid = parentid;
        insert p;
        
        test.startTest();
        test_findparentid(parentid, defaultRT, childid, defaultRT, parentid);       
        test.stopTest();
    }
    
    private static void test_findParentId(id parentid, id parentrtid, id childid, id childrtid, id parentshouldbe)
    {
        account p = [select id, recordtypeid from account where id = :parentid];
        account c = [select id, recordtypeid from account where id = :childid];
        p.RecordTypeId = parentrtid;
        c.recordtypeid = childrtid;
        update (new list<account>{ p, c });
        
        List<AccountHierarchyHelper.InvocableRequest> requests = new List<AccountHierarchyHelper.InvocableRequest>();
        AccountHierarchyHelper.InvocableRequest req = new AccountHierarchyHelper.InvocableRequest();
        req.acctId = childid;
        req.dunsnum = '12345';
        req.action = 'FindParentId';
        requests.add(req);
        
        List<AccountHierarchyHelper.InvocableResponse> res = AccountHierarchyHelper.InvokeService(requests);
        system.assert(res != null && res.size() == 1 && res[0].data == parentshouldbe, 'parent id is not correct'); 
    }
    
    private static testmethod void test_linkDuplicates()
    {
        //Create test records
        setup('USD');
        
        Account newChild = TestGenerateData_Q2C.createAccount('dupe parent account', '123 main', 'Mustang', stateId, '73064', countryId, 'DUPE100');
        newChild.DNBConnect__matchedDuns__c = '67890';
        newChild.D_B_Parent_DUNS__c = '12345';
        newChild.RecordTypeId = defaultrt;
        newChild.Hierarchy_Status__c = 'Approved';
        newChild.parentid = parentid;
        insert newChild;
        
        test.startTest();

        List<AccountHierarchyHelper.InvocableRequest> requests = new List<AccountHierarchyHelper.InvocableRequest>();
        AccountHierarchyHelper.InvocableRequest req = new AccountHierarchyHelper.InvocableRequest();
        req.acctId = childId;
        req.dunsnum = '12345';
        req.action = 'FindParentId';
        requests.add(req);
        
        //List<AccountHierarchyHelper.InvocableResponse> res = AccountHierarchyHelper.linkDuplicateDuns(requests);
        List<AccountHierarchyHelper.InvocableResponse> res = AccountHierarchyHelper.InvokeService(requests);
        
        test.stopTest();
    }
    
    private static testmethod void test_linkDuplicates_whenApproved()
    {
        //Create test records
        setup('USD');

        Account p = TestGenerateData_Q2C.createAccount('dupe parent account', '123 main', 'Mustang', stateId, '73064', countryId, 'DUPE100');
        p.DNBConnect__matchedDuns__c = '12345';
        p.RecordTypeId = defaultRT;
        p.parentid = parentid;
        p.hierarchy_status__c = 'Approved';
        insert p;
        
        test.startTest();

        List<AccountHierarchyHelper.InvocableRequest> requests = new List<AccountHierarchyHelper.InvocableRequest>();
        AccountHierarchyHelper.InvocableRequest req = new AccountHierarchyHelper.InvocableRequest();
        req.acctId = childid;
        req.dunsnum = '12345';
        req.action = 'FindParentId';
        requests.add(req);
        
        List<AccountHierarchyHelper.InvocableResponse> res = AccountHierarchyHelper.linkDuplicateDuns(requests);
        
        test.stopTest();
    }
    
    private static testmethod void test_findparentid_null()
    {
        //Create test records
        setup('USD');

        test.startTest();
        
        List<AccountHierarchyHelper.InvocableRequest> requests = new List<AccountHierarchyHelper.InvocableRequest>();
        AccountHierarchyHelper.InvocableRequest req = new AccountHierarchyHelper.InvocableRequest();
        req.acctid = null;
        req.dunsnum = '12345';
        req.action = 'FindParentId';
        requests.add(req);
        
        List<AccountHierarchyHelper.InvocableResponse> res = AccountHierarchyHelper.InvokeService(requests);
        system.assert(res != null && res.size() == 1 && res[0].success == false, 'parent id is not correct');        
        
        test.stopTest();
    }
    
    private static testmethod void test_findparentid_null2()
    {
        //Create test records
        setup('USD');

        test.startTest();
        
        List<AccountHierarchyHelper.InvocableRequest> requests = new List<AccountHierarchyHelper.InvocableRequest>();
        AccountHierarchyHelper.InvocableRequest req = new AccountHierarchyHelper.InvocableRequest();
        req.acctid = childid;
        req.dunsnum = '';
        req.action = 'FindParentId';
        requests.add(req);
        
        List<AccountHierarchyHelper.InvocableResponse> res = AccountHierarchyHelper.InvokeService(requests);
        system.assert(res != null && res.size() == 1 && res[0].success == false, 'parent id is not correct');        
        
        test.stopTest();
    }
    
    /* CRMEHMT-1569
    private static testmethod void test_createparentid()
    {
        //Create test records
        setup('USD');

        DNBConnect__D_B_Connect_Company_Profile__c dunsCo = new DNBConnect__D_B_Connect_Company_Profile__c(
            DNBConnect__DUNSNumber__c = '12345',
            DNBConnect__PrimName__c = 'Some Company',
            parent_duns__c = '10000',
			parent_primAddr_streetAddr_line1__c = '123 main',
            parent_primAddr_Local_name__c = 'Edmond',
            parent_primAddr_Region_name__c = 'Oklahoma',
            parent_primAddr_Cntry_name__c = 'United States',
            parent_primAddr_postalCode__c = '73034'
        );
        insert dunsCo;
        
        account a = [select id, DNBConnect__D_B_Connect_Company_Profile__c from account where id = :childId];
        a.DNBConnect__D_B_Connect_Company_Profile__c = dunsCo.id;
        update a;
        
        test.startTest();
        
        List<AccountHierarchyHelper.InvocableRequest> requests = new List<AccountHierarchyHelper.InvocableRequest>();
        AccountHierarchyHelper.InvocableRequest req = new AccountHierarchyHelper.InvocableRequest();
        req.acctId = childid;
        req.dunsnum = '10000';
        req.acctName = 'My new account';
        req.action = 'CreateParentId';
        requests.add(req);
        
        List<AccountHierarchyHelper.InvocableResponse> res = AccountHierarchyHelper.InvokeService(requests);
        
        test.stopTest();
    }
  
    private static testmethod void test_createparentid_noduns()
    {
        //Create test records
        setup('USD');

        test.startTest();
        
        List<AccountHierarchyHelper.InvocableRequest> requests = new List<AccountHierarchyHelper.InvocableRequest>();
        AccountHierarchyHelper.InvocableRequest req = new AccountHierarchyHelper.InvocableRequest();
        req.acctId = childid;
        req.dunsnum = '';
        req.acctName = 'My new account';
        req.action = 'CreateParentId';
        requests.add(req);
        
        List<AccountHierarchyHelper.InvocableResponse> res = AccountHierarchyHelper.InvokeService(requests);
        system.assert(res != null && res.size() == 1 && res[0].success == false, 'create account error');        
        
        test.stopTest();
    }
  	*/
    
    private static testmethod void test_setparentid()
    {
        //Create test records
        setup('USD');

        test.startTest();
        
        List<AccountHierarchyHelper.InvocableRequest> requests = new List<AccountHierarchyHelper.InvocableRequest>();
        AccountHierarchyHelper.InvocableRequest req = new AccountHierarchyHelper.InvocableRequest();
        req.dunsnum = '12345';
        req.acctId = parentid;
        req.action = 'SetParentId';
        requests.add(req);
        
        List<AccountHierarchyHelper.InvocableResponse> res = AccountHierarchyHelper.InvokeService(requests);
        
        Account c = [select id, parentid from account where id = :childid];
        //system.assert(c.parentid == parentid, 'parenting is wrong');
        
        test.stopTest();
    }
    
    private static testmethod void test_circularreference()
    {
        //Create test records
        setup('USD');

        test.startTest();
        
        Account p = [select id, parentid from account where id = :parentid];
        p.parentid = childid;
        update p;
        
        List<AccountHierarchyHelper.InvocableRequest> requests = new List<AccountHierarchyHelper.InvocableRequest>();
        AccountHierarchyHelper.InvocableRequest req = new AccountHierarchyHelper.InvocableRequest();
        req.dunsnum = '12345';
        req.acctId = parentid;
        req.action = 'SetParentId';
        requests.add(req);
        
        List<AccountHierarchyHelper.InvocableResponse> res = AccountHierarchyHelper.InvokeService(requests);
        
        Account c = [select id, parentid, Hierarchy_Parenting_Error__c from account where id = :childid];
        //system.assert(c.parentid == null && c.Hierarchy_Parenting_Error__c != null, 'parenting should have failed');
        
        test.stopTest();
    }

    private static testmethod void test_setparentid_noduns()
    {
        //Create test records
        setup('USD');

        test.startTest();
        
        List<AccountHierarchyHelper.InvocableRequest> requests = new List<AccountHierarchyHelper.InvocableRequest>();
        AccountHierarchyHelper.InvocableRequest req = new AccountHierarchyHelper.InvocableRequest();
        req.dunsnum = '';
        req.acctId = parentid;
        req.action = 'SetParentId';
        requests.add(req);
        
        List<AccountHierarchyHelper.InvocableResponse> res = AccountHierarchyHelper.InvokeService(requests);
        system.assert(res != null && res.size() == 1 && res[0].success == false, 'set parent account error');        
        
        test.stopTest();
    }

    private static testmethod void test_setparentid_noid()
    {
        //Create test records
        setup('USD');

        test.startTest();
        
        List<AccountHierarchyHelper.InvocableRequest> requests = new List<AccountHierarchyHelper.InvocableRequest>();
        AccountHierarchyHelper.InvocableRequest req = new AccountHierarchyHelper.InvocableRequest();
        req.dunsnum = '12345';
        req.acctId = null;
        req.action = 'SetParentId';
        requests.add(req);
        
        List<AccountHierarchyHelper.InvocableResponse> res = AccountHierarchyHelper.InvokeService(requests);
        system.assert(res != null && res.size() == 1 && res[0].success == false, 'set parent account error');        
        
        test.stopTest();
    }
    
    private static testmethod void test_invalidaction()
    {
        //Create test records
        setup('USD');

        test.startTest();
        
        List<AccountHierarchyHelper.InvocableRequest> requests = new List<AccountHierarchyHelper.InvocableRequest>();
        AccountHierarchyHelper.InvocableRequest req = new AccountHierarchyHelper.InvocableRequest();
        req.action = 'HI';
        requests.add(req);
        
        List<AccountHierarchyHelper.InvocableResponse> res = AccountHierarchyHelper.InvokeService(requests);
        system.assert(res != null && res.size() == 1 && res[0].success == false, 'invalid action');        
        
        test.stopTest();
    }    
}