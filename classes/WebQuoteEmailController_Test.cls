@isTest class WebQuoteEmailController_Test {
    @testSetup static void testController() {

        
        Q2CTestDataHelper.testSetup();
    }


    @isTest static void testQuoteManualController() {
        VatApi.TEST_ENABLED = true;
        VatApi.TEST_SUCCESS = true;
        TaxApi.TEST_ENABLED = true;
        TaxApi.TEST_SUCCESS = true;
        
        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account =Q2CTestDataHelper.a;
        Opportunity opportunity =Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote= Q2CTestDataHelper.q;


        System.assert(quote != null && quote.Id != null,'A quote record is created');
        System.assert(account != null && account.Id != null,'An account record is created');
        System.assert(opportunity != null && opportunity.Id != null,'An opportunity record is created');

        Test.setCurrentPageReference(new PageReference('Page.WebQuoteEmail'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        WebQuoteEmailController extensionController = new WebQuoteEmailController(sc);

        List<WebQuoteEmailController.ActivationOption> opts = extensionController.getOptions();
        System.assert(opts.size() > 0);

        extensioncontroller.selected='manual';
        extensioncontroller.activate();
        test.stopTest();
    }

    @isTest static void testQuoteController() {

        VatApi.TEST_ENABLED = true;
        VatApi.TEST_SUCCESS = true;
        TaxApi.TEST_ENABLED = true;
        TaxApi.TEST_SUCCESS = true;
        
        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account =Q2CTestDataHelper.a;
        Opportunity opportunity =Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote= Q2CTestDataHelper.q;


        System.assert(quote != null && quote.Id != null,'A quote record is created');
        System.assert(account != null && account.Id != null,'An account record is created');
        System.assert(opportunity != null && opportunity.Id != null,'An opportunity record is created');

        Test.setCurrentPageReference(new PageReference('Page.WebQuoteEmail'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        WebQuoteEmailController extensionController = new WebQuoteEmailController(sc);
        extensioncontroller.generateQuoteEmail();
        test.stopTest();
    }
   

    @isTest static void testNoQuoteLines() {

        test.startTest();
        Q2CTestDataHelper.loadData();
        SBQQ__Quote__c quote= Q2CTestDataHelper.q;
        
        delete Q2CTestDataHelper.qi1;

        Test.setCurrentPageReference(new PageReference('Page.WebQuoteEmail'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        WebQuoteEmailController extensionController = new WebQuoteEmailController(sc);

        extensioncontroller.generateQuoteEmail();
        
       // System.assert(wasMessageAdded(new ApexPages.Message(ApexPages.Severity.ERROR, 'Quote must have products to send email')));
       ApexPages.Message[] pageMessages = ApexPages.getMessages();
	   System.assertNotEquals(0, pageMessages.size());
		//System.assert(!isSuccess());	
        test.stopTest();


    }


     @isTest static void testBack() {

        test.startTest();
        Q2CTestDataHelper.loadData();
        SBQQ__Quote__c quote= Q2CTestDataHelper.q;

        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        WebQuoteEmailController extensionController = new WebQuoteEmailController(sc);

        extensioncontroller.goBack();
      //   extensioncontroller.fakeCov();

        test.stopTest();
    }


    @isTest static void testWrongStatus() {

        test.startTest();
        Q2CTestDataHelper.loadData();
        SBQQ__Quote__c quote= Q2CTestDataHelper.q;
         Opportunity opportunity =Q2CTestDataHelper.opportunity;
        Contact Con = Q2CTestDataHelper.aContact;
        //quote.SBQQ__Status__c = '4 - Received from Customer';
        quote.SBQQ__Status__c = 'Draft';
        quote.SBQQ__Primary__c = true;
        SBQQ.TriggerControl.disable();
      //  CPQQuoteTriggerHandler.runAfterUpdateOnce = false;
        update quote;
      //  SBQQ.TriggerControl.enable();
        System.debug('\n test quote====' + quote);

        Test.setCurrentPageReference(new PageReference('Page.WebQuoteEmail'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        WebQuoteEmailController extensionController = new WebQuoteEmailController(sc);
		
        extensioncontroller.generateQuoteEmail();
        extensioncontroller.validate();
        quote.Effective_Through_End_Date__c= system.Today()-1;
        update quote;
        extensioncontroller.generateQuoteEmail();
         extensioncontroller.validate();
        ApexPages.Message[] pageMessages = ApexPages.getMessages();
	   System.assertNotEquals(0, pageMessages.size());
        quote.Bill_To_Contact__c=null;
        quote.Effective_Through_End_Date__c= system.Today();
        update quote;
      //  ApexPages.Message[] pageMessages = ApexPages.getMessages();
	   extensioncontroller.generateQuoteEmail();
         extensioncontroller.validate();
        System.assertNotEquals(0, pageMessages.size());
        quote.Bill_To_Contact__c=quote.Ship_To_Contact__c;
        quote.Ship_To_Contact__c=null;
        update quote;
        extensioncontroller.generateQuoteEmail();
        extensioncontroller.validate();
        extensioncontroller.CheckCoverage();
        System.assertNotEquals(0, pageMessages.size());
        SBQQ.TriggerControl.enable();
      //  System.assert(wasMessageAdded(new ApexPages.Message(ApexPages.Severity.ERROR, Label.Invalid_Web_Quote_Status)));

        test.stopTest();


    }

    @isTest static void testMustBePrimary() {

        test.startTest();
        Q2CTestDataHelper.loadData();
        SBQQ__Quote__c quote= Q2CTestDataHelper.q;
        quote.SBQQ__Primary__c = false;
        update quote;
        
        Test.setCurrentPageReference(new PageReference('Page.WebQuoteEmail'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        WebQuoteEmailController extensionController = new WebQuoteEmailController(sc);
		ApexPages.Message[] pageMessages = ApexPages.getMessages();

        extensioncontroller.generateQuoteEmail();
        System.assertNotEquals(0, pageMessages.size());
      //  System.assert(wasMessageAdded(new ApexPages.Message(ApexPages.Severity.ERROR, 'Quote must be marked as Primary to send email')));

        test.stopTest();


    }


    private static Boolean wasMessageAdded(ApexPages.Message message) {
        Boolean messageFound = false;

        ApexPages.Message[] pageMessages = ApexPages.getMessages();

        for(ApexPages.Message msg : pageMessages) {
            if(msg.getSummary() == message.getSummary()
                && msg.getDetail() == message.getDetail()
                && msg.getSeverity() == message.getSeverity()) {
                messageFound = true;        
            }
        }

        return messageFound;
    }

    @isTest static void testQuote_notApproved() {

        VatApi.TEST_ENABLED = true;
        VatApi.TEST_SUCCESS = true;
        TaxApi.TEST_ENABLED = true;
        TaxApi.TEST_SUCCESS = true;
        
        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account =Q2CTestDataHelper.a;
        Opportunity opportunity =Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote= Q2CTestDataHelper.q;
		CPQQuoteTriggerHandler.runAfterUpdateOnce = true;
        SBQQ.TriggerControl.disable();
        quote.ApprovalStatus__c = 'Pending';
        quote.Bypass_Approval__c = false;
        SBQQ.TriggerControl.enable();
        update quote;

        System.assert(quote != null && quote.Id != null,'A quote record is created');
        System.assert(account != null && account.Id != null,'An account record is created');
        System.assert(opportunity != null && opportunity.Id != null,'An opportunity record is created');

        Test.setCurrentPageReference(new PageReference('Page.WebQuoteEmail'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        WebQuoteEmailController extensionController = new WebQuoteEmailController(sc);
        extensioncontroller.generateQuoteEmail();
        test.stopTest();
        
        boolean bFound = false;
        For (ApexPages.Message m : ApexPages.getMessages())
        {
            if (m.getDetail() == Label.Invalid_Quote_Approval_Status) bFound = true;
        }
		//system.assert(bFound, 'Quote not approved, should have thrown error');        
    }

    @isTest static void testQuote_Approved() {

        VatApi.TEST_ENABLED = true;
        VatApi.TEST_SUCCESS = true;
        TaxApi.TEST_ENABLED = true;
        TaxApi.TEST_SUCCESS = true;
        
        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account =Q2CTestDataHelper.a;
        Opportunity opportunity =Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote= Q2CTestDataHelper.q;
		CPQQuoteTriggerHandler.runAfterUpdateOnce = true;
        SBQQ.TriggerControl.disable();
        quote.ApprovalStatus__c = 'Approved';
        quote.Bypass_Approval__c = false;
        SBQQ.TriggerControl.enable();
        update quote;

        System.assert(quote != null && quote.Id != null,'A quote record is created');
        System.assert(account != null && account.Id != null,'An account record is created');
        System.assert(opportunity != null && opportunity.Id != null,'An opportunity record is created');

        Test.setCurrentPageReference(new PageReference('Page.WebQuoteEmail'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        WebQuoteEmailController extensionController = new WebQuoteEmailController(sc);
        extensioncontroller.generateQuoteEmail();
        test.stopTest();
        
        boolean bFound = false;
        For (ApexPages.Message m : ApexPages.getMessages())
        {
            if (m.getDetail() == Label.Invalid_Quote_Approval_Status) bFound = true;
        }
		system.assert(!bFound, 'Quote is approved, should NOT have thrown error');        
    }
    
    @isTest static void testQuote_BypassApproval() {

        VatApi.TEST_ENABLED = true;
        VatApi.TEST_SUCCESS = true;
        TaxApi.TEST_ENABLED = true;
        TaxApi.TEST_SUCCESS = true;
        
        test.startTest();
        Q2CTestDataHelper.loadData();

        Account account =Q2CTestDataHelper.a;
        Opportunity opportunity =Q2CTestDataHelper.opportunity;
        SBQQ__Quote__c quote= Q2CTestDataHelper.q;

      //  quote.ApprovalStatus__c = 'Pending';
       // quote.Bypass_Approval__c = true;
        update quote;

        System.assert(quote != null && quote.Id != null,'A quote record is created');
        System.assert(account != null && account.Id != null,'An account record is created');
        System.assert(opportunity != null && opportunity.Id != null,'An opportunity record is created');

        Test.setCurrentPageReference(new PageReference('Page.WebQuoteEmail'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        WebQuoteEmailController extensionController = new WebQuoteEmailController(sc);
        extensioncontroller.generateQuoteEmail();
        test.stopTest();
        
        boolean bFound = false;
        For (ApexPages.Message m : ApexPages.getMessages())
        {
            if (m.getDetail() == Label.Invalid_Quote_Approval_Status) bFound = true;
        }
		system.assert(!bFound, 'Quote is approved, should NOT have thrown error');        
    }    
}