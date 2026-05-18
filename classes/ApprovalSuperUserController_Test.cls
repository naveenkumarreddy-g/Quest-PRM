@isTest(seealldata = false)
public class ApprovalSuperUserController_Test {

    private static sbaa__approval__c approval = null;
    
    private static void createQuote()
    {
        id rtDefault = Schema.SObjectType.Account.RecordTypeInfosByName.get('Default Account Record Type').RecordTypeId;
        
        Account enduser = new Account(Name = 'end user account', Type = 'Commercial', RecordTypeId = rtDefault);
        insert enduser;
        
        TestGenerateData.createTriggerSwitch('OpportunityHandler', true);           // if true then exit
        TestGenerateData.createTriggerSwitch('Product Sales Credit', true);         // if false then exit
        TestGenerateData.createTriggerSwitch('OpportunityHandlerLineItem', false);  // if true then exit
        TestGenerateData.createTriggerSwitch('Contact_Role_Validation', false);
        
        
        Contact c = TestGenerateData.createContact(enduser.Id);
        
        Opportunity o = TestGenerateData.createopportunity(enduser.id);
        o.rvpe__IsDealRegistration__c = false;    //True, False
        update o;
        
        Pricebook2 pb = new Pricebook2(name='US PRICE LIST', CurrencyIsoCode = 'USD', isActive=True, hidden__c = true);
        insert pb;
        
        D40_PH_Mapping__c d = new D40_PH_Mapping__c();
        d.Solution_Name__c = 'test';
        insert d;
        
        Product_Group__c pg = new Product_Group__c();
        pg.name = 'test';
        pg.name__c = 'test';    // <-- in q2cdev2 this is filled in automatically but in DEVPOC it's not, and throwing a required field error
        insert pg;
        
        Product_Hierarchy__c ph = new Product_Hierarchy__c();
        ph.name = 'test';
        ph.D40_Value__c = d.Id;
        ph.Business_Unit__c = 'Information Management'; //Filters solution area
        ph.Solution_Area__c = 'Database Management';  //Filters product family
        ph.Level2__c = 'Toad Oracle';           //Product Family, filters product interest
        ph.Level3__c = 'Toad for Oracle';       //Product Interest
        ph.Product_Group__c = pg.Id;
        ph.Segment__c = 'test';
        insert ph;
        
        //License, Maintenance, Professional Services, Subscription
        //A, B, C, D, E, F, G
        Product2 prdA = new Product2();
        prdA.Name = 'TestProduct';
        prdA.ProductCode = 'HOMESRCH' ;
        prdA.isActive = true;
        prdA.Product_Class__c = 'A';
        prdA.Product_Hierarchy__c = ph.id;
        insert prdA;

        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe1;
        
        SBQQ__Quote__c q = new SBQQ__Quote__c();
        q.sbqq__opportunity2__c = o.id;
        q.SBQQ__Account__c = enduser.id;
        q.sbqq__partner__c = enduser.id;
        q.SBQQ__Distributor__c = enduser.id;
        q.SBQQ__StartDate__c = Date.today();
        q.SBQQ__PricebookId__c = pb.id;
        q.SBQQ__PrimaryContact__c = c.id;

        q.sbqq__status__c = 'Draft';
        q.Bill_To_Account__c = enduser.id;
        q.Bill_To_Contact__c = c.id;
        q.Ship_To_Account__c=enduser.id;
        q.Ship_To_Contact__c = c.id;
        q.End_User_Account__c = enduser.id;
        q.End_User_Contact__c = c.id;
        insert q;
        
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = q.id;
        ql.SBQQ__Product__c = prdA.id;
        ql.SBQQ__Quantity__c = 1;
        insert ql;
        
        User u = testGenerateData.createSalesOpUser();
        
        sbaa__Approver__c v = new sbaa__Approver__c();
        v.name = 'Test Approver';
        v.sbaa__User__c = u.id;
        insert v;
        
        SBAA__Approval__c app = new SBAA__Approval__c();
        app.cpq_quote__c = q.id;
        app.sbaa__approvalstep__c = 1;
        app.sbaa__status__c = 'Requested';
        app.sbaa__recordfield__c = 'CPQ_Quote__c';
        app.ownerid = u.id;
        app.sbaa__assignedto__c = u.id;
        insert app;
        
        approval = app;
    }
    
    private static testmethod void test_superuser()
    {
        //Create test records
        Profile pf = [Select id from Profile where  name = 'Quest Sales Rep' LIMIT 1];
        
        user superU = new User();
        superU.firstName = 'Linnae';
        superU.LastName = 'Wright';
        superU.Alias = 'lwright';
        superU.Email = 'linnaekw-test@gmail.com';
        superU.UserName='linnaekw-test@gmail.com' ;
        superU.ProfileId = pf.id;
        superU.CommunityNickname = superU.firstname+'_'+superU.lastName;
        superU.EmailEncodingKey ='ISO-8859-1';
        superU.LanguageLocaleKey = 'en_US';
        superU.TimeZoneSidKey = 'America/Indiana/Indianapolis'; //MDEAN'America/Indianapolis';
        superU.LocaleSidKey = 'en_US';
        insert superU;
        
        PermissionSet ps = new permissionSet(Name = 'Advanced_Approval_Super_User', Label = 'Advanced Approval Super User');
        insert ps;
        CustomPermission cp = [select id from customPermission where DeveloperName = 'Advanced_Approval_Super_User'];
        SetupEntityAccess se = new SetupEntityAccess(setupentityid = cp.id, parentid = ps.id);
        insert se;
        insert new PermissionSetAssignment(AssigneeId = superU.id, PermissionSetId = ps.Id );

        pf = [Select id from Profile where  name = 'System Administrator' LIMIT 1];
        
        user admin = new User();
        admin.firstName = 'Linnae2';
        admin.LastName = 'Admin';
        admin.Alias = 'ladmin';
        admin.Email = 'someone_testing@quest.com';
        admin.UserName='someone_testing@quest.com' ;
        admin.ProfileId = pf.id;
        admin.CommunityNickname = admin.firstname+'_'+admin.lastName;
        admin.EmailEncodingKey ='ISO-8859-1';
        admin.LanguageLocaleKey = 'en_US';
        admin.TimeZoneSidKey = 'America/Indiana/Indianapolis'; //MDEAN'America/Indianapolis';
        admin.LocaleSidKey = 'en_US';
        admin.Siebel_UserName__c = '';
        insert admin;
        
        system.runas(admin)
        {
            createQuote();
            system.debug('*** ldw approval id ' + approval.Id);
        }
        
        ApprovalSuperUserController cont;
        PageReference ref;
        
        system.runas(superU)
        {
            test.startTest();
            
            //Call the page 
            Test.setCurrentPageReference(new PageReference('Page.Approval_SuperUser'));
            ApexPages.currentpage().getParameters().put('id', approval.Id);      
            Apexpages.StandardController sc = new Apexpages.StandardController(approval);
            cont = new ApprovalSuperUserController(sc);   
            
            ref = cont.onSubmit();
            
            test.stopTest();
        }
        
        //Check for errors        
        string errorMsg = cont.errorMsg;
        system.debug('*** ldw page messages = ' + errorMsg);
        system.assert(errorMsg == '', 'Should have no page messages');
        
        //Requery for the approval record
        sbaa__approval__c tmp = [select id, sbaa__status__c, sbaa__ApprovedBy__c, sbaa__CommentsLong__c, sbaa__AssignedTo__c 
                                 from sbaa__approval__c where id = :approval.id];
        system.debug('*** ldw approval status = ' + tmp.sbaa__Status__c);
        system.debug('*** ldw assigned to = ' + tmp.sbaa__AssignedTo__c);
        system.assert(tmp.sbaa__AssignedTo__c == superU.id, 'Approval Assigned To should have changed to super user.');
        
        system.debug('*** ldw ref ' + ref.geturl());
        system.assert(ref.getUrl().toLowerCase().contains('sbaa__approve'), 'User should have been redirected to Approal page.');
    }    
    
    private static testmethod void test_notsuperuser()
    {
        //Create test records
        Profile pf = [Select id from Profile where  name = 'Quest Sales Rep' LIMIT 1];
        
        user superU = new User();
        superU.firstName = 'Linnae';
        superU.LastName = 'Wright';
        superU.Alias = 'lwright';
        superU.Email = 'linnaekw_test@gmail.com';
        superU.UserName='linnaekw_test@gmail.com' ;
        superU.ProfileId = pf.id;
        superU.CommunityNickname = superU.firstname+'_'+superU.lastName;
        superU.EmailEncodingKey ='ISO-8859-1';
        superU.LanguageLocaleKey = 'en_US';
        superU.TimeZoneSidKey = 'America/Indiana/Indianapolis'; //MDEAN'America/Indianapolis';
        superU.LocaleSidKey = 'en_US';
        insert superU;
        
        pf = [Select id from Profile where  name = 'System Administrator' LIMIT 1];
        
        user admin = new User();
        admin.firstName = 'Linnae2';
        admin.LastName = 'Admin';
        admin.Alias = 'ladmin';
        admin.Email = 'someone_tester@quest.com';
        admin.UserName='someone_tester@quest.com' ;
        admin.ProfileId = pf.id;
        admin.CommunityNickname = admin.firstname+'_'+admin.lastName;
        admin.EmailEncodingKey ='ISO-8859-1';
        admin.LanguageLocaleKey = 'en_US';
        admin.TimeZoneSidKey = 'America/Indiana/Indianapolis'; //MDEAN'America/Indianapolis';
        admin.LocaleSidKey = 'en_US';
        admin.Siebel_UserName__c = '';
        insert admin;
        
        system.runas(admin)
        {
            createQuote();
            system.debug('*** ldw approval id ' + approval.Id);
        }
        
        ApprovalSuperUserController cont;
        PageReference ref;
        
        system.runas(superU)
        {
            test.startTest();
            
            //Call the page 
            Test.setCurrentPageReference(new PageReference('Page.Approval_SuperUser'));
            ApexPages.currentpage().getParameters().put('id', approval.Id);      
            Apexpages.StandardController sc = new Apexpages.StandardController(approval);
            cont = new ApprovalSuperUserController(sc);   
            
            ref = cont.onSubmit();
            
            test.stopTest();
        }
        
        //Check for errors        
        string errorMsg = cont.errorMsg;
        system.debug('*** ldw page messages = ' + errorMsg);
        system.assert(errorMsg.contains('Approval Super Users'), 'Should have the page messages');
        system.assert(ref == null, 'User should not be redirected anywhere');
 
    }
}