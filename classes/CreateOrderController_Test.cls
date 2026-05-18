@isTest class CreateOrderController_Test {
    ////
    @testSetup static void testController() {
        Q2CTestDataHelper.testSetup();
    }
    @isTest static void testQuoteController() {

        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account = Q2CTestDataHelper.a;
        Opportunity opportunity = Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote = Q2CTestDataHelper.q;

		sbqq__quote__c q = [select id, end_user_contact__c, end_user_account__c, bill_to_account__c, bill_to_contact__c, ship_to_account__c, ship_to_contact__c,
                            (select id from sbqq__lineitems__r)
                            from sbqq__quote__c where id = :quote.id];
        
        User u = TestGenerateData.getUser();
        Product_sales_Credit__c psc = new Product_Sales_Credit__c();
        psc.Sales_Credit_User__c = u.id;
        psc.Quote_Line__c = q.sbqq__lineitems__r[0].id;
        psc.Sales_Credit_Team__c = 'Non-Core';
        psc.Sales_Credit_Split__c = 100.0;
        psc.Rep_Type__c = 'Account Manager';
        insert psc;
        
		Contact c = [select id, email, phone from contact where id = :q.End_User_Contact__c];        
        c.email = 'linnakw@gmail.com';
        c.phone = '4055551212';        
        update c;
        
        quote.SBQQ__Status__c='5 - Pending Order Creation';
        quote.TaxCalculated__c=true;
        update quote;

        OrderTriggerHandler.runAfterInsertOnce = false;

        Test.setCurrentPageReference(new PageReference('Page.CreateOrder'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        CreateOrderController extensionController = new CreateOrderController(sc);
        extensioncontroller.generateOrder();
        extensioncontroller.goBack();

        test.stopTest();
    }
    
    @isTest static void testQuoteControllerValidationTax() {

        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account = Q2CTestDataHelper.a;
        Opportunity opportunity = Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote = Q2CTestDataHelper.q;
        
		sbqq__quote__c q = [select id, end_user_contact__c, end_user_account__c, bill_to_account__c, bill_to_contact__c, ship_to_account__c, ship_to_contact__c,
                            (select id from sbqq__lineitems__r)
                            from sbqq__quote__c where id = :quote.id];
		Contact c = [select id, email, phone from contact where id = :q.End_User_Contact__c];        
        c.email = 'linnakw@gmail.com';
        c.phone = '4055551212';        
        update c;
               
        quote.SBQQ__Status__c='5 - Pending Order Creation';
        update quote;

        Test.setCurrentPageReference(new PageReference('Page.CreateOrder'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        CreateOrderController extensionController = new CreateOrderController(sc);
        extensioncontroller.generateOrder();
        extensioncontroller.goBack();

        test.stopTest();
    }
    
    /*
    @isTest static void testQuoteControllerValidationNoSalesCredit() {

        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account = Q2CTestDataHelper.a;
        Opportunity opportunity = Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote = Q2CTestDataHelper.q;

		sbqq__quote__c q = [select id, end_user_contact__c, (select id from product_sales_credits__r) from sbqq__quote__c where id = :quote.id];
		Contact c = [select id, email, phone from contact where id = :q.End_User_Contact__c];        
        c.email = 'linnakw@gmail.com';
        c.phone = '4055551212';        
        update c;
        
		delete q.product_sales_credits__r;
        
        quote.SBQQ__Status__c='5 - Pending Order Creation';
        quote.TaxCalculated__c=true;
        //quote.SBQQ__Ordered__c =true;
        update quote;
        
        try{
            Test.setCurrentPageReference(new PageReference('Page.CreateOrder'));
            ApexPages.StandardController sc = new ApexPages.StandardController(quote);
            CreateOrderController extensionController = new CreateOrderController(sc);
            extensioncontroller.generateOrder();
        } catch (Exception ex)
        {
        }
        test.stopTest();
    }
    */
    
    @isTest static void testQuoteControllerValidationLocationAccountMismatch() {

        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account = Q2CTestDataHelper.a;
        Opportunity opportunity = Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote = Q2CTestDataHelper.q;

		sbqq__quote__c q = [select id, end_user_contact__c, end_user_account__c, bill_to_account__c, bill_to_contact__c, ship_to_account__c, ship_to_contact__c
                            from sbqq__quote__c where id = :quote.id];
		Contact c = [select id, email, phone from contact where id = :q.End_User_Contact__c];        
        c.email = 'linnakw@gmail.com';
        c.phone = '4055551212';        
        update c;
        
        Account a2 = new account(name = 'other account');
        insert a2;
        q.bill_to_account__c = a2.id;
        update q;

        quote.SBQQ__Status__c='5 - Pending Order Creation';
        quote.TaxCalculated__c=true;

        //quote.SBQQ__Ordered__c =true;
        update quote;
        
        Test.setCurrentPageReference(new PageReference('Page.CreateOrder'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        CreateOrderController extensionController = new CreateOrderController(sc);
        
        try{
            extensioncontroller.generateOrder();
        } catch (Exception ex)
        {
        }
        
        q.Bill_To_Account__c = account.id;
        q.ship_to_account__c = a2.id;
        update q;
        
        try{
            extensioncontroller.generateOrder();
        } catch (Exception ex)
        {
        }
        
        test.stopTest();
    }
    
    @isTest static void testQuoteControllerValidationContactAccountMismatch_otheraccount() {

        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account = Q2CTestDataHelper.a;
        Opportunity opportunity = Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote = Q2CTestDataHelper.q;
       

		sbqq__quote__c q = [select id, end_user_contact__c, bill_to_contact__c, ship_to_contact__c
                            from sbqq__quote__c where id = :quote.id];
		Contact c = [select id, email, phone from contact where id = :q.End_User_Contact__c];        
        c.email = 'linnakw@gmail.com';
        c.phone = '4055551212';        
        update c;
        
		Contact c2 = new contact(firstname = 'Other', lastname = 'Contact', phone = '4055551221');
		insert c2;
        
        system.debug('*** ldw test contacts are ' + [select id, name, accountid from contact where id = :c.id or id = :c2.id]);
        
        quote.SBQQ__Status__c='5 - Pending Order Creation';
        quote.TaxCalculated__c=true;

        //quote.SBQQ__Ordered__c =true;
        update quote;
        
        Test.setCurrentPageReference(new PageReference('Page.CreateOrder'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        CreateOrderController extensionController = new CreateOrderController(sc);
        
        q.end_user_contact__c = c2.id;
        update q;
        
        try{
            extensioncontroller.generateOrder();
        } catch (Exception ex)
        {
        }
        
        List<Apexpages.Message> msgs = ApexPages.getMessages();
        system.debug('*** ldw page messages = ' + msgs);
        system.assert(hasPageMessage(msgs, 'End User Contact must belong'), 'Should have errored out on end user');
        
        q.end_user_contact__c = c.id;
        q.Bill_To_Contact__c = c2.id;
        update q;
        
        try{
            extensioncontroller.generateOrder();
        } catch (Exception ex)
        {
        }

        msgs = ApexPages.getMessages();
        system.debug('*** ldw page messages = ' + msgs);
        system.assert(hasPageMessage(msgs, 'Bill To Contact must belong'), 'Should have errored out on bill to');
        
        q.Bill_To_Contact__c = c.id;
        q.Ship_To_Contact__c = c2.id;
        update q;
        
        try{
            extensioncontroller.generateOrder();
        } catch (Exception ex)
        {
        }

        msgs = ApexPages.getMessages();
        system.debug('*** ldw page messages = ' + msgs);
        system.assert(hasPageMessage(msgs, 'Ship To Contact must belong'), 'Should have errored out on ship to');
        
        test.stopTest();
    }
    /*
    @isTest static void testQuoteControllerValidationContactAccountMismatch_indirectaccount() {

        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account = Q2CTestDataHelper.a;
        Opportunity opportunity = Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote = Q2CTestDataHelper.q;
       
		Account otherAccount = new account(name='Other Account', phone = '4055551212');
        insert otherAccount;
        
		sbqq__quote__c q = [select id, end_user_contact__c, bill_to_contact__c, ship_to_contact__c
                            from sbqq__quote__c where id = :quote.id];
		Contact c = [select id, email, phone from contact where id = :q.End_User_Contact__c];        
        c.email = 'linnakw@gmail.com';
        c.phone = '4055551212';        
        update c;
        
		Contact c2 = new contact(firstname = 'Other', lastname = 'Contact', phone = '4055551221', email='someone@somewhere.com', accountid = otherAccount.id);
		insert c2;
        
        AccountContactRelation ar = new AccountContactRelation(contactid = c2.id, accountid = account.id);
        insert ar;
        
        system.debug('*** ldw test contacts are ' + [select id, name, accountid from contact where id = :c.id or id = :c2.id]);
        
        quote.SBQQ__Status__c='5 - Pending Order Creation';
        quote.TaxCalculated__c=true;

        //quote.SBQQ__Ordered__c =true;
        update quote;
        
        Test.setCurrentPageReference(new PageReference('Page.CreateOrder'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        CreateOrderController extensionController = new CreateOrderController(sc);
        
        q.end_user_contact__c = c2.id;
        update q;
        
        try{
            extensioncontroller.generateOrder();
        } catch (Exception ex)
        {
        }
        
        List<Apexpages.Message> msgs = ApexPages.getMessages();
        system.debug('*** ldw page messages = ' + msgs);
        system.assert(!hasPageMessage(msgs, 'End User Contact must belong'), 'No error on end user');

        
        q.end_user_contact__c = c.id;
        q.Bill_To_Contact__c = c2.id;
        update q;
        
        try{
            extensioncontroller.generateOrder();
        } catch (Exception ex)
        {
        }

        msgs = ApexPages.getMessages();
        system.debug('*** ldw page messages = ' + msgs);
        system.assert(!hasPageMessage(msgs, 'Bill To Contact must belong'), 'no error on end user');
        
        q.Bill_To_Contact__c = c.id;
        q.Ship_To_Contact__c = c2.id;
        update q;
        
        try{
            extensioncontroller.generateOrder();
        } catch (Exception ex)
        {
        }

        msgs = ApexPages.getMessages();
        system.debug('*** ldw page messages = ' + msgs);
        system.assert(!hasPageMessage(msgs, 'Ship To Contact must belong'), 'no error on end user');
        
        test.stopTest();
    }
    
    @isTest static void testQuoteControllerValidationContactAccountMismatch_directaccount() {

        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account = Q2CTestDataHelper.a;
        Opportunity opportunity = Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote = Q2CTestDataHelper.q;
       
		sbqq__quote__c q = [select id, end_user_contact__c, bill_to_contact__c, ship_to_contact__c
                            from sbqq__quote__c where id = :quote.id];
		Contact c = [select id, email, phone from contact where id = :q.End_User_Contact__c];        
        c.email = 'linnakw@gmail.com';
        c.phone = '4055551212';        
        update c;
        
		Contact c2 = new contact(firstname = 'Other', lastname = 'Contact', phone = '4055551221', email='someone@somewhere.com', accountid = account.id);
		insert c2;
        
        system.debug('*** ldw test contacts are ' + [select id, name, accountid from contact where id = :c.id or id = :c2.id]);
        
        quote.SBQQ__Status__c='5 - Pending Order Creation';
        quote.TaxCalculated__c=true;

        //quote.SBQQ__Ordered__c =true;
        update quote;
        
        Test.setCurrentPageReference(new PageReference('Page.CreateOrder'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        CreateOrderController extensionController = new CreateOrderController(sc);
        
        q.end_user_contact__c = c2.id;
        update q;
        
        try{
            extensioncontroller.generateOrder();
        } catch (Exception ex)
        {
        }
        
        List<Apexpages.Message> msgs = ApexPages.getMessages();
        system.debug('*** ldw page messages = ' + msgs);
        system.assert(!hasPageMessage(msgs, 'End User Contact must belong'), 'No error on end user');

        
        q.end_user_contact__c = c.id;
        q.Bill_To_Contact__c = c2.id;
        update q;
        
        try{
            extensioncontroller.generateOrder();
        } catch (Exception ex)
        {
        }

        msgs = ApexPages.getMessages();
        system.debug('*** ldw page messages = ' + msgs);
        system.assert(!hasPageMessage(msgs, 'Bill To Contact must belong'), 'no error on end user');
        
        q.Bill_To_Contact__c = c.id;
        q.Ship_To_Contact__c = c2.id;
        update q;
        
        try{
            extensioncontroller.generateOrder();
        } catch (Exception ex)
        {
        }

        msgs = ApexPages.getMessages();
        system.debug('*** ldw page messages = ' + msgs);
        system.assert(!hasPageMessage(msgs, 'Ship To Contact must belong'), 'no error on end user');
        
        test.stopTest();
    }
    */
    private static boolean hasPageMessage(List<ApexPages.Message> msgs, string lookFor)
    {
        for (apexpages.message m : msgs)
        {
            if (m.getDetail().contains(lookFor))
                return true;
        }
        
        return false;
    }
    
    @isTest static void testQuoteControllerValidationContactPhoneEmailMissing() {

        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account = Q2CTestDataHelper.a;
        Opportunity opportunity = Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote = Q2CTestDataHelper.q;

		sbqq__quote__c q = [select id, end_user_contact__c, bill_to_contact__c, ship_to_contact__c
                            from sbqq__quote__c where id = :quote.id];
		Contact c = [select id, accountid, email, phone from contact where id = :q.End_User_Contact__c];        

        Contact c2 = new contact(firstname = 'Other', lastname = 'Contact', phone = '4055551221', accountid = c.accountid);
		insert c2;
        
		Contact c3 = new contact(firstname = 'Other2', lastname = 'Contact2', phone = '4055551221', accountid = c.accountid);
		insert c3;
        
        quote.SBQQ__Status__c='5 - Pending Order Creation';
        quote.TaxCalculated__c=true;

        //quote.SBQQ__Ordered__c =true;
        update quote;
        
        Test.setCurrentPageReference(new PageReference('Page.CreateOrder'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        CreateOrderController extensionController = new CreateOrderController(sc);
        
        try{
            extensioncontroller.generateOrder();
        } catch (Exception ex)
        {
        }

        c.email = 'linnakw@gmail.com';
        c.phone = '4055551212';        
        update c;
        
        q.Bill_To_Contact__c = c2.id;
        update q;
        
        try{
            extensioncontroller.generateOrder();
        } catch (Exception ex)
        {
        }
        
        q.Bill_To_Contact__c = c.id;
        q.Ship_To_Contact__c = c3.id;
        update q;
        
        try{
            extensioncontroller.generateOrder();
        } catch (Exception ex)
        {
        }
        
        test.stopTest();
    }
    
    @isTest static void testQuoteControllerValidationOrderApproved() {

        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account = Q2CTestDataHelper.a;
        Opportunity opportunity = Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote = Q2CTestDataHelper.q;
        
		sbqq__quote__c q = [select id, end_user_contact__c, end_user_account__c, bill_to_account__c, bill_to_contact__c, ship_to_account__c, ship_to_contact__c,
                            (select id from sbqq__lineitems__r)
                            from sbqq__quote__c where id = :quote.id];
		Contact c = [select id, email, phone from contact where id = :q.End_User_Contact__c];        
        c.email = 'linnakw@gmail.com';
        c.phone = '4055551212';        
        update c;
                
        quote.SBQQ__Status__c='5 - Pending Order Creation';
        quote.ApprovalStatus__c='Pending';
        quote.TaxCalculated__c=true;
        //quote.SBQQ__Ordered__c =true;
        update quote;

        Test.setCurrentPageReference(new PageReference('Page.CreateOrder'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        CreateOrderController extensionController = new CreateOrderController(sc);
        extensioncontroller.generateOrder();
        extensioncontroller.goBack();

        test.stopTest();
    }

    @isTest static void testQuoteControllerValidationOrderApprovalBypassed() {

        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account = Q2CTestDataHelper.a;
        Opportunity opportunity = Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote = Q2CTestDataHelper.q;
        
		sbqq__quote__c q = [select id, end_user_contact__c, end_user_account__c, bill_to_account__c, bill_to_contact__c, ship_to_account__c, ship_to_contact__c,
                            (select id from sbqq__lineitems__r)
                            from sbqq__quote__c where id = :quote.id];
		Contact c = [select id, email, phone from contact where id = :q.End_User_Contact__c];        
        c.email = 'linnakw@gmail.com';
        c.phone = '4055551212';        
        update c;
        
        quote.SBQQ__Status__c = '5 - Pending Order Creation';
        quote.ApprovalStatus__c = 'Pending';
        quote.TaxCalculated__c = true;
        
        quote.Bypass_Approval__c = true;
        quote.Bypass_Approval_Date__c = Date.today();
        quote.Bypass_Approval_User__c = UserInfo.GetUserId();
        
        update quote;

        q = [select id, sbqq__status__c, bypass_approval__c, approved__c from sbqq__quote__c where id = :quote.id limit 1];
        system.debug('*** ldw CreateOrderController_Test checking approved flag ' + q);
        
        Test.setCurrentPageReference(new PageReference('Page.CreateOrder'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        CreateOrderController extensionController = new CreateOrderController(sc);
        extensioncontroller.generateOrder();
        extensioncontroller.goBack();

        test.stopTest();
        
        For (ApexPages.Message m : ApexPages.getMessages())
        {
			system.assert(m.getDetail() != Label.Order_Creation_Quote_Approved_Status_Require, 'Quote should be approved');            
        }
    }
    
    @isTest static void testQuoteControllerValidationOrderNotApproved() {

        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account = Q2CTestDataHelper.a;
        Opportunity opportunity = Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote = Q2CTestDataHelper.q;
        
		sbqq__quote__c q = [select id, end_user_contact__c, end_user_account__c, bill_to_account__c, bill_to_contact__c, ship_to_account__c, ship_to_contact__c,
                            (select id from sbqq__lineitems__r)
                            from sbqq__quote__c where id = :quote.id];
		Contact c = [select id, email, phone from contact where id = :q.End_User_Contact__c];        
        c.email = 'linnakw@gmail.com';
        c.phone = '4055551212';        
        update c;
        
        quote.SBQQ__Status__c = '5 - Pending Order Creation';
        quote.ApprovalStatus__c = 'Pending';
        quote.TaxCalculated__c = true;
        
        update quote;

        q = [select id, sbqq__status__c, bypass_approval__c, approved__c from sbqq__quote__c where id = :quote.id limit 1];
        system.debug('*** ldw CreateOrderController_Test checking approved flag ' + q);
        
        Test.setCurrentPageReference(new PageReference('Page.CreateOrder'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        CreateOrderController extensionController = new CreateOrderController(sc);
        extensioncontroller.generateOrder();
        extensioncontroller.goBack();

        test.stopTest();
        
        boolean bFound = false;
        For (ApexPages.Message m : ApexPages.getMessages())
        {
            if (m.getDetail() == Label.Order_Creation_Quote_Approved_Status_Require) bFound = true;
        }

        system.assert(bFound, 'Should have an error about approval status');            
    }
        
    @isTest static void testOrderCreationWithoutPaymentTerms() {

        Q2CTestDataHelper.loadData();

        //SBQQ__Quote__c quote = Q2CTestDataHelper.q;

        Test.startTest();
        // has to be approved first
        SBQQ__Quote__c quote = [SELECT Id, SBQQ__Status__c, ApprovalStatus__c, Bill_To_Account__r.Status__c, Ship_To_Account__r.Status__c, End_User_Account__r.Status__c, SBQQ__Ordered__c, SBQQ__Primary__c, SBQQ__LineItemCount__c, TaxCalculated__c, SBQQ__PaymentTerms__c FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = '3000-Test' LIMIT 1];        

		sbqq__quote__c q = [select id, end_user_contact__c, end_user_account__c, bill_to_account__c, bill_to_contact__c, ship_to_account__c, ship_to_contact__c,
                            (select id from sbqq__lineitems__r)
                            from sbqq__quote__c where id = :quote.id];
		Contact c = [select id, email, phone from contact where id = :q.End_User_Contact__c];        
        c.email = 'linnakw@gmail.com';
        c.phone = '4055551212';        
        update c;
        
        quote.ApprovalStatus__c = 'Approved';
        quote.TaxCalculated__c = true;
        update quote;
        
        quote = [SELECT Id, SBQQ__Status__c, ApprovalStatus__c, Bill_To_Account__r.Status__c, Ship_To_Account__r.Status__c, End_User_Account__r.Status__c, SBQQ__Ordered__c, SBQQ__Primary__c, SBQQ__LineItemCount__c, TaxCalculated__c, SBQQ__PaymentTerms__c FROM SBQQ__Quote__c WHERE Id =:quote.Id LIMIT 1];
        quote.SBQQ__Status__c = '5 - Pending Order Creation';
        quote.SBQQ__PaymentTerms__c = '';
        update quote;

        System.debug(LoggingLevel.DEBUG, 'CreateOrderController_Text.testOrderCreationWithoutPaymentTerms :: quote = ' + quote);
        Test.setCurrentPageReference(new PageReference('Page.CreateOrder'));
        ApexPages.currentPage().getParameters().put('Id', quote.Id);
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        CreateOrderController extensionController = new CreateOrderController(sc);
        extensioncontroller.generateOrder();
        extensioncontroller.goBack();
        Test.stopTest();
    }


    @isTest static void testOrderCreationFromHoldStatusWithPerm() {

        test.startTest();
        Q2CTestDataHelper.loadData();

        SBQQ__Quote__c quote = Q2CTestDataHelper.q;
        
		sbqq__quote__c q = [select id, end_user_contact__c, end_user_account__c, bill_to_account__c, bill_to_contact__c, ship_to_account__c, ship_to_contact__c,
                            (select id from sbqq__lineitems__r)
                            from sbqq__quote__c where id = :quote.id];
		Contact c = [select id, email, phone from contact where id = :q.End_User_Contact__c];        
        c.email = 'linnakw@gmail.com';
        c.phone = '4055551212';        
        update c;
        
        quote.SBQQ__Status__c = '9 - Under OM Review';
        quote.ApprovalStatus__c='Approved';
        quote.TaxCalculated__c=true;
        
        update quote;

        OrderTriggerHandler.runAfterInsertOnce = false;
        
        Test.setCurrentPageReference(new PageReference('Page.CreateOrder'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        CreateOrderController extensionController = new CreateOrderController(sc);
        extensioncontroller.generateOrder();
        extensioncontroller.goBack();

        test.stopTest();
    }

    @isTest static void testOrderCreationFromHoldStatusWithoutPerm() {

        Profile pf = [Select id from Profile where  name = 'Quest Sales Rep' LIMIT 1];
        
        user u = new User();
        u.firstName = 'Super';
        u.LastName = 'Mario';
        u.Alias = 'smari';
        u.Email = 'super.mario@quest.com';
        u.UserName='super.mario@quest.com' ;
        u.ProfileId = pf.id;
        u.CommunityNickname = u.firstname+'_'+u.lastName;
        u.EmailEncodingKey ='ISO-8859-1';
        u.LanguageLocaleKey = 'en_US';
        u.TimeZoneSidKey = 'America/New_York';
        u.LocaleSidKey = 'en_US';
        u.Siebel_UserName__c = 'tester';


        test.startTest();

        Q2CTestDataHelper.loadData();

        SBQQ__Quote__c quote = Q2CTestDataHelper.q;
        
		sbqq__quote__c q = [select id, end_user_contact__c, end_user_account__c, bill_to_account__c, bill_to_contact__c, ship_to_account__c, ship_to_contact__c,
                            (select id from sbqq__lineitems__r)
                            from sbqq__quote__c where id = :quote.id];
		Contact c = [select id, email, phone from contact where id = :q.End_User_Contact__c];        
        c.email = 'linnakw@gmail.com';
        c.phone = '4055551212';        
        update c;
        
        quote.SBQQ__Status__c = '9 - Under OM Review';
        quote.ApprovalStatus__c='Approved';
        quote.TaxCalculated__c=true;        
        update quote;

        OrderTriggerHandler.runAfterInsertOnce = false;
        
        System.runAs(u) {
            Test.setCurrentPageReference(new PageReference('Page.CreateOrder'));
            ApexPages.StandardController sc = new ApexPages.StandardController(quote);
            CreateOrderController extensionController = new CreateOrderController(sc);
            extensioncontroller.generateOrder();
            extensioncontroller.goBack();
        }
        test.stopTest();
    } 
    @isTest static void testQuoteControllerwithoutPrimary() {

        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account = Q2CTestDataHelper.a;
        Opportunity opportunity = Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote = Q2CTestDataHelper.q;
        
		sbqq__quote__c q = [select id, end_user_contact__c, end_user_account__c, bill_to_account__c, bill_to_contact__c, ship_to_account__c, ship_to_contact__c,
                            (select id from sbqq__lineitems__r)
                            from sbqq__quote__c where id = :quote.id];
		Contact c = [select id, email, phone from contact where id = :q.End_User_Contact__c];        
        c.email = 'linnakw@gmail.com';
        c.phone = '4055551212';        
        update c;
        
        quote.SBQQ__Status__c='5 - Pending Order Creation';
        quote.SBQQ__Primary__c = FALSE;
       // quote.End_User_Contact__r.Email = 'testtest@test.com';
        update quote;

        Test.setCurrentPageReference(new PageReference('Page.CreateOrder'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        CreateOrderController extensionController = new CreateOrderController(sc);
        extensioncontroller.generateOrder();
        extensioncontroller.goBack();

        test.stopTest();
    }
	/*
    @isTest static void testQuoteControllerValidationMisc() {

        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account = Q2CTestDataHelper.a;
        Opportunity opportunity = Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote = Q2CTestDataHelper.q;

		sbqq__quote__c q = [select id, end_user_contact__c, end_user_account__c, bill_to_account__c, bill_to_contact__c, ship_to_account__c, ship_to_contact__c,
                            (select id from sbqq__lineitems__r)
                            from sbqq__quote__c where id = :quote.id];
		Contact c = [select id, email, phone from contact where id = :q.End_User_Contact__c];        
        c.email = 'linnakw@gmail.com';
        c.phone = '4055551212';        
        update c;

        quote.SBQQ__Status__c='5 - Pending Order Creation';
		quote.taxcalculated__c = false;
        
        //quote.SBQQ__Ordered__c =true;
        update quote;
        
        Test.setCurrentPageReference(new PageReference('Page.CreateOrder'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        CreateOrderController extensionController = new CreateOrderController(sc);
        
        try{
            extensioncontroller.generateOrder();
        } catch (Exception ex)
        {
        }

        quote.TaxCalculated__c=true;
        string oldPT = quote.payment_Terms__c;
		quote.payment_Terms__c = null;
		update quote;
        
        try{
            extensioncontroller.generateOrder();
        } catch (Exception ex)
        {
        }

        quote.payment_terms__c = oldPT;
        update quote;
        
        delete quote.sbqq__lineitems__r;

        try{
            extensioncontroller.generateOrder();
        } catch (Exception ex)
        {
        }
    }
    */
    @isTest static void testQuoteController_calculation() {

        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account = Q2CTestDataHelper.a;
        Opportunity opportunity = Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote = Q2CTestDataHelper.q;

		sbqq__quote__c q = [select id, end_user_contact__c, end_user_account__c, bill_to_account__c, bill_to_contact__c, ship_to_account__c, ship_to_contact__c,
                            (select id from sbqq__lineitems__r)
                            from sbqq__quote__c where id = :quote.id];
        
        User u = TestGenerateData.getUser();
        Product_sales_Credit__c psc = new Product_Sales_Credit__c();
        psc.Sales_Credit_User__c = u.id;
        psc.Quote_Line__c = q.sbqq__lineitems__r[0].id;
        psc.Sales_Credit_Team__c = 'Non-Core';
        psc.Sales_Credit_Split__c = 100.0;
        psc.Rep_Type__c = 'Account Manager';
        insert psc;
    
        sbqq__recordjob__c rj = new sbqq__recordjob__c(SBQQ__IsRead__c = false, SBQQ__JobId__c = 'abcde', SBQQ__RecordId__c = quote.id + '::QuoteCalculator');
        insert rj;
    
		Contact c = [select id, email, phone from contact where id = :q.End_User_Contact__c];        
        c.email = 'linnakw@gmail.com';
        c.phone = '4055551212';        
        update c;
        
        quote.SBQQ__Status__c='5 - Pending Order Creation';
        quote.TaxCalculated__c=true;
        update quote;

        OrderTriggerHandler.runAfterInsertOnce = false;

        Test.setCurrentPageReference(new PageReference('Page.CreateOrder'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        CreateOrderController ex = new CreateOrderController(sc);
        ex.generateOrder();
        ex.goBack();

        test.stopTest();
        
        boolean b = false;
        for(Apexpages.Message msg : ApexPages.getMessages()){
            if (msg.getDetail().contains('Recalculating')) b = true;
        }
        system.assert(b, 'Should have sent recalculating message');
        
    }

}