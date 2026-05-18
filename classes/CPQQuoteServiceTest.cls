@isTest
private class CPQQuoteServiceTest {
	
	@testSetup static void setup() {

		insert new Credentials__c(
	        VAT_API_TOKEN__c='1F9D977C-A976-4423-A570-F107F327013D',
	        VAT_API_URL__c='https://stage-api.quest.com/api/sfdc/getVATs',
	        TAX_API_Key__c='96389B62-0723-491B-8F25-8FDCAF965745',
            Tax_Password__c='TAX_WEB_SERVICE',
            TAX_URL__c='https://stage-api.quest.com/tax/R12UAT?api_key=',
            Tax_UserName__c='DSG$569a'
        );

        Trigger_Switch__c  bUtil1 = new Trigger_Switch__c (Name='OpportunityHandler ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil2 = new Trigger_Switch__c (Name='TaskBeforeSwitch ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil3 = new Trigger_Switch__c (Name='TaskAfterSwitch ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil4 = new Trigger_Switch__c (Name='Activity_Territory_Assignment ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil5 = new Trigger_Switch__c(Name='Product Sales Credit',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil6 = new Trigger_Switch__c(Name='LeadTrigger',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil7 = new Trigger_Switch__c (Name='OpptyPartner',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil8 = new Trigger_Switch__c (Name='Contact_Role_Validation',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil9 = new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =false);

        Trigger_Switch__c  bUtil10 = new Trigger_Switch__c (Name='ComplianceTrigger', Trigger_Function__c = false);

        List<ServerUrl__c> sus = new List<ServerUrl__c>();
        ServerUrl__c su = new ServerUrl__c(Name='SendCloudFiles', ServerUrl__c='https://testing.com', ClientId__c = 'AAAAAA');
        ServerUrl__c su1 = new ServerUrl__c(Name='Webportal_CloudAttachment', ServerUrl__c='https://testing.com/encryptionservice', ClientId__c = 'AAAAAA');
        ServerUrl__c su2 = new ServerUrl__c(Name='AmazonCloudAttachmentUploadURL', ServerUrl__c='https://testing.com/cloudfiles/upload/', ClientId__c = 'AAAAAA');
        sus.add(su);
        sus.add(su1);
        sus.add(su2);
        insert sus;

        insert new List<Trigger_Switch__c>{bUtil1,bUtil2,bUtil3,bUtil4,bUtil5,bUtil6, bUtil7, bUtil8,bUtil9, bUtil10};


        Country__c c1 = new Country__c(Name='United States',Active__c=true);
        insert c1;
        
        Account a =new Account(Name='TestAccount',City__c='Plano',Phone='235-345-4564',Zip_Postal_Code__c='75043',Siebel_Row_Id__c='1-AX4BC4',Country__c=c1.id);
        insert a;
 
        Contact con = new Contact(FirstName='test', LastName='test', AccountId = a.Id);
        insert con;  

        Opportunity opp=new Opportunity(Name='TestOpp',StageName='01 - Prospecting',CloseDate=System.today(),ForecastCategoryName='Pipeline',AccountId=a.id);
        insert opp;


        Pricebook2 pb = new Pricebook2(Name='Custom Pricebook', isActive=true);
        insert pb;
            
        SBQQ__Quote__c q = new SBQQ__Quote__c (
            Quote_Name__c = 'TestQuote123Test',
            Siebel_Row_Id__c='VatTest',
            Quote_Number__c = 'TestQuote123Test',
            Revision__c= 1, 
            SBQQ__Primary__c = true,
            SBQQ__Opportunity2__c= opp.Id,
            Bill_To_Account__c=a.id,
            Ship_To_Account__c=a.id,
            Active__c=true,
            Business_Unit__c = 'Quest',
            Status_Siebel__c='draft',
            ApprovalStatus__c='Approved',
            Estimated_Tax__c=null,
            Oracle_VAT_Status__c='',
            Ship_To_Tax_Area_Id__c='',
            Bill_To_Oracle_Customer__c='',
            VAT_Registration_Number__c='',
            Doc_Cloud_Upload_Status__c=false,
            SBQQ__StartDate__c=Date.today(),
            SBQQ__PrimaryContact__c = con.id,
            SBQQ__Status__c = 'Draft',
            Bill_To_Contact__c = con.id,
            Ship_To_Contact__c = con.id,
            End_User_Account__c = a.id,
            End_User_Contact__c = con.id
        );
        insert q;

        SBQQ__Quote__c q1 = new SBQQ__Quote__c (
            Quote_Name__c = 'TestQuoteNoLines',
            Siebel_Row_Id__c='NoLineTest',
            Quote_Number__c = 'TestQuoteNoLines',
            Revision__c= 1, 
            SBQQ__Primary__c = true,
            SBQQ__Opportunity2__c= opp.Id,
            Bill_To_Account__c=a.id,
            Ship_To_Account__c=a.id,
            Active__c=true,
            Business_Unit__c = 'Quest',
            Status_Siebel__c='draft',
            ApprovalStatus__c='Approved',
            Estimated_Tax__c=null,
            Oracle_VAT_Status__c='',
            Ship_To_Tax_Area_Id__c='',
            Bill_To_Oracle_Customer__c='',
            VAT_Registration_Number__c='',
            Doc_Cloud_Upload_Status__c=false,
            SBQQ__StartDate__c=Date.today(),
            SBQQ__PrimaryContact__c = con.id,
            SBQQ__Status__c = 'Draft',
            Bill_To_Contact__c = con.id,
            Ship_To_Contact__c = con.id,
            End_User_Account__c = a.id,
            End_User_Contact__c = con.id
        );
        insert q1;

             
        Product_Group__c pg = new Product_Group__c();
        pg.name = 'TOAD DATA HUB';
        pg.name__c = 'TOAD DATA HUB';
        insert pg;

        Product_Hierarchy__c ph = new Product_Hierarchy__c();
        ph.name = 'test';
        ph.Business_Unit__c = 'Information Management';
        ph.Solution_Area__c = 'Database Management';
        ph.Level2__c = 'Toad Data Point';
        ph.Level3__c = 'Toad for Data Analysts';
        ph.Product_Group__c = pg.Id;
        ph.Segment__c = 'test';
        ph.Assignment_Sales_Team__c=pg.id;
        insert ph;

        Product2 product = new Product2(name='AAA-BBB-PB',family='LICENSE/MAINTENANCE', SBQQ__SubscriptionTerm__c = 12, Product_Class__c = 'A', Product_Hierarchy__c = ph.id);
        insert product;

        SBQQ__QuoteLine__c line = new SBQQ__QuoteLine__c (SBQQ__Quote__c=q.Id,SBQQ__Product__c=product.Id, SBQQ__PricingMethod__c='List',SBQQ__Number__c = 1, SBQQ__Quantity__c=1);
        insert line;
    }

	
    static testMethod void testVatUpdateSuccess() {

    	VatApi.TEST_ENABLED = true;
    	VatApi.TEST_SUCCESS = true;

		
    	List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        //System.assertEquals(1, quotes.size(), 'Quote could not be found for test "testVatUpdateSuccess"');

        if (quotes.size()==1) {
        	SBQQ__Quote__c quote = quotes[0];

        	
			Test.startTest();

        	CPQQuoteService.Response res = CPQQuoteService.VATUpdate(quote.Id);

        	Test.stopTest();

        	System.assertEquals(true, res.success);
        	System.assertEquals(true, res.updated);
            /*
        	SBQQ__Quote__c nquote = [SELECT Id,VAT_Registration_Number__c,VAT_Registration__c FROM SBQQ__Quote__c WHERE Id=:quote.Id LIMIT 1];
        	
        	System.assert(quotes != null);
        	System.assertEquals('QQ123456789', nquote.VAT_Registration__c);
            */
       	}
    }

	
    static testMethod void testVatUpdateFail() {

    	VatApi.TEST_ENABLED = true;
    	VatApi.TEST_SUCCESS = false;

    	List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        System.assertEquals(1, quotes.size(), 'Quote could not be found for test "testVatUpdateSuccess"');

        if (quotes.size()==1) {
        	SBQQ__Quote__c quote = quotes[0];

        	CPQQuoteService.Response res = CPQQuoteService.VATUpdate(quote.Id);

        	System.assertEquals(false, VatApi.TEST_SUCCESS);
        	System.assertEquals(false, res.success);
       	}

    }

    static testMethod void testTaxUpdateSuccess() {

    	TaxApi.TEST_ENABLED = true;
    	TaxApi.TEST_SUCCESS = true;

    	List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        
        if (quotes.size()==1) {
        	SBQQ__Quote__c quote = quotes[0];

        	Test.startTest();

        	CPQQuoteService.Response res = CPQQuoteService.TaxUpdate(quote.Id);

        	Test.stopTest();

        	System.assertEquals(true, res.success);
        	System.assertEquals(true, res.updated);
        }
    }

    static testMethod void testTaxUpdateFail() {

    	TaxApi.TEST_ENABLED = true;
    	TaxApi.TEST_SUCCESS = false;

    	List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        
        if (quotes.size()==1) {
        	SBQQ__Quote__c quote = quotes[0];

        	Test.startTest();

        	CPQQuoteService.Response res = CPQQuoteService.TaxUpdate(quote.Id);

        	Test.stopTest();

        	System.assertEquals(false, res.success);
        }
    }


    static testMethod void testSubmitForProcessing() {

        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        
        if (quotes.size()==1) {
        	SBQQ__Quote__c quote = quotes[0];

            Test.startTest();

        	CPQQuoteService.Response res = CPQQuoteService.SubmitForProcessing(quote.Id);

        	Test.stopTest();

        	System.assertEquals(true, res.success);
        }

    }

    static testMethod void testSubmitForProcessing_CalcMessage() {

        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        
        if (quotes.size()==1) {
        	SBQQ__Quote__c quote = quotes[0];

            sbqq__recordjob__c rj = new sbqq__recordjob__c(SBQQ__IsRead__c = false, SBQQ__JobId__c = 'abcde', SBQQ__RecordId__c = quote.id + '::QuoteCalculator');
            insert rj;
            
            Test.startTest();

        	CPQQuoteService.Response res = CPQQuoteService.SubmitForProcessing(quote.Id);

        	Test.stopTest();

        	System.assertEquals(false, res.success);
            system.assert(res.message != null && res.message.contains('Recalculating'), 'error message doesnt say recalculating');
        }

    }
    
    static testMethod void testCalculateTaxInvokableSuccess() {

    	TaxApi.TEST_ENABLED = true;
    	TaxApi.TEST_SUCCESS = true;

    	List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        
        if (quotes.size()==1) {
        	SBQQ__Quote__c quote = quotes[0];

        	Test.startTest();
            
            List<CPQQuoteService.InvocableRequest> requests = new List<CPQQuoteService.InvocableRequest>();
            CPQQuoteService.InvocableRequest req = new CPQQuoteService.InvocableRequest();
            req.quoteId = quote.Id;
            req.action = 'CalculateTax';
            requests.add(req);

        	List<CPQQuoteService.InvocableResponse> res = CPQQuoteService.InvokeService(requests);
            System.debug(LoggingLevel.DEBUG, 'res == ' + res);
        	Test.stopTest();

        	// System.assertEquals(true, res[0].success);
        }
    } 
    
    static testMethod void testCalculateTaxInvokableBTSTNull() {

    	TaxApi.TEST_ENABLED = true;
    	TaxApi.TEST_SUCCESS = true;

    	List<SBQQ__Quote__c> quotes = [SELECT Id,Bill_To_Account__c,SBQQ__Opportunity2__c,Ship_To_Account__c,Bill_To_Location__c,Ship_To_Location__c FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        

        	Test.startTest();

        
        if (quotes.size()==1) {
        	SBQQ__Quote__c quote = quotes[0];
            
           List<Opportunity> opt = [select Id,Bill_To_Account__c,Ship_To_Account__c,Bill_To_Location__c,Ship_To_Location__c from opportunity where id =: quote.SBQQ__Opportunity2__c];
            Opportunity op = opt[0];
            op.Bill_To_Account__c=null;
                op.Ship_To_Account__c=null;
            op.Bill_To_Location__c=null;
            op.Ship_To_Location__c=null;
                update op;
            quote.Bill_To_Account__c=null;
            quote.Ship_To_Account__c=null;
            quote.Bill_To_Location__c=null;
            quote.Ship_To_Location__c=null;
			update quote;
            system.debug('GKq: Quote: '+quote);
            system.debug('GKo: oppty: ' +op);


            
            List<CPQQuoteService.InvocableRequest> requests = new List<CPQQuoteService.InvocableRequest>();
            CPQQuoteService.InvocableRequest req = new CPQQuoteService.InvocableRequest();
            req.quoteId = quote.Id;
            req.action = 'CalculateTax';
            requests.add(req);

        	List<CPQQuoteService.InvocableResponse> res = CPQQuoteService.InvokeService(requests);
            System.debug(LoggingLevel.DEBUG, 'res == ' + res);
        	Test.stopTest();

        //	System.assertEquals(true, res[0].success);
        }
    }

    static testMethod void testCalculateTaxInvokableNoQuoteLines() {

    	TaxApi.TEST_ENABLED = true;
    	TaxApi.TEST_SUCCESS = true;

    	List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'NoLineTest' LIMIT 1];
        
        if (quotes.size()==1) {
        	SBQQ__Quote__c quote = quotes[0];

        	Test.startTest();
            
            List<CPQQuoteService.InvocableRequest> requests = new List<CPQQuoteService.InvocableRequest>();
            CPQQuoteService.InvocableRequest req = new CPQQuoteService.InvocableRequest();
            req.quoteId = quote.Id;
            req.action = 'CalculateTax';
            requests.add(req);

        	List<CPQQuoteService.InvocableResponse> res = CPQQuoteService.InvokeService(requests);
        	Test.stopTest();

            System.assertEquals(false, res[0].success);
         //   System.assertEquals('There are no quote lines on this quote, please add quote lines before calculating the tax', res[0].message);
            
        }
    }


    static testMethod void testGetVatInvokableSuccess() {

    	VatApi.TEST_ENABLED = true;
    	VatApi.TEST_SUCCESS = true;

    	List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        
        if (quotes.size()==1) {
        	SBQQ__Quote__c quote = quotes[0];

        	Test.startTest();
            
            List<CPQQuoteService.InvocableRequest> requests = new List<CPQQuoteService.InvocableRequest>();
            CPQQuoteService.InvocableRequest req = new CPQQuoteService.InvocableRequest();
            req.quoteId = quote.Id;
            req.action = 'GetVAT';
            requests.add(req);

        	List<CPQQuoteService.InvocableResponse> res = CPQQuoteService.InvokeService(requests);
            System.debug(LoggingLevel.DEBUG, 'res == ' + res);
        	Test.stopTest();

      //  	System.assertEquals(true, res[0].success);
        }
    } 

    static testMethod void testPreApprovalActionsInvokableSuccess() {

    	List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        
        if (quotes.size()==1) {
        	SBQQ__Quote__c quote = quotes[0];

        	Test.startTest();
            
            List<CPQQuoteService.InvocableRequest> requests = new List<CPQQuoteService.InvocableRequest>();
            CPQQuoteService.InvocableRequest req = new CPQQuoteService.InvocableRequest();
            req.quoteId = quote.Id;
            req.action = 'PreApprovalActions';
            requests.add(req);

        	List<CPQQuoteService.InvocableResponse> res = CPQQuoteService.InvokeService(requests);
            System.debug(LoggingLevel.DEBUG, 'res == ' + res);
        	Test.stopTest();

        	System.assertEquals(true, res[0].success);
        }
    }

    static testMethod void testPreApprovalActionsInvokableSuccess_Compliance() {

    	List<SBQQ__Quote__c> quotes = [SELECT Id, end_user_account__c FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        
        if (quotes.size()==1) {
        	SBQQ__Quote__c quote = quotes[0];

        	Test.startTest();
            
            Compliance__c audit = new Compliance__c(recordtypeid = Schema.SObjectType.Compliance__c.getRecordTypeInfosByName().get('Compliance Audit').getRecordTypeId(), 
                                                    account__c = quote.End_User_Account__c, Nomination_Notes__c	 = 'Audit for top account', Primary_Nominating_BU__c = 'IM', Project_Phase__c = 'Completed');
            insert audit;
            
            account_rollup__c r = new account_rollup__c();
            r.Aggregate_Num_Compliance_Audits__c = 1;
            r.Num_Compliance_Audits__c = 1;
            r.Account__c = quote.End_User_Account__c;
            insert r;
                
            List<CPQQuoteService.InvocableRequest> requests = new List<CPQQuoteService.InvocableRequest>();
            CPQQuoteService.InvocableRequest req = new CPQQuoteService.InvocableRequest();
            req.quoteId = quote.Id;
            req.action = 'PreApprovalActions';
            requests.add(req);

        	List<CPQQuoteService.InvocableResponse> res = CPQQuoteService.InvokeService(requests);
            System.debug(LoggingLevel.DEBUG, 'res == ' + res);
        	Test.stopTest();

        	System.assertEquals(true, res[0].success);
        }
    }
    
    static testMethod void testPreApprovalActionsInvokableSuccess_ComplianceHierarchy() {

    	List<SBQQ__Quote__c> quotes = [SELECT Id, end_user_account__c FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        
        if (quotes.size()==1) {
        	SBQQ__Quote__c quote = quotes[0];

        	Test.startTest();
            
            Compliance__c audit = new Compliance__c(recordtypeid = Schema.SObjectType.Compliance__c.getRecordTypeInfosByName().get('Compliance Audit').getRecordTypeId(), 
                                                    account__c = quote.End_User_Account__c, Nomination_Notes__c	 = 'Audit for top account', 
                                                    Primary_Nominating_BU__c = 'IM', Project_Phase__c = 'Approved',
                                                    Compliance_Manager__c = userinfo.getuserid());
            insert audit;
            
            account_rollup__c r = new account_rollup__c();
            r.Aggregate_Num_Compliance_Audits__c = 1;
            r.Num_Compliance_Audits__c = 1;
            r.Account__c = quote.End_User_Account__c;
            insert r;
            
            InSituCah__Ultimate_Parent__c i = new InSituCah__Ultimate_Parent__c();
            insert i;
            
            Account eu = new account(id = quote.End_User_Account__c, InSituCah__Ultimate_Parent__c = i.id);
            update eu;
            
            List<CPQQuoteService.InvocableRequest> requests = new List<CPQQuoteService.InvocableRequest>();
            CPQQuoteService.InvocableRequest req = new CPQQuoteService.InvocableRequest();
            req.quoteId = quote.Id;
            req.action = 'PreApprovalActions';
            requests.add(req);

        	List<CPQQuoteService.InvocableResponse> res = CPQQuoteService.InvokeService(requests);
            System.debug(LoggingLevel.DEBUG, 'res == ' + res);
        	Test.stopTest();

        	System.assertEquals(true, res[0].success);
        }
    }
    
    static testMethod void testSubmitForProcessingInvokableSuccess() {

    	List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        
        if (quotes.size()==1) {
        	SBQQ__Quote__c quote = quotes[0];

        	Test.startTest();
            
            List<CPQQuoteService.InvocableRequest> requests = new List<CPQQuoteService.InvocableRequest>();
            CPQQuoteService.InvocableRequest req = new CPQQuoteService.InvocableRequest();
            req.quoteId = quote.Id;
            req.action = 'SubmitForProcessing';
            requests.add(req);

        	List<CPQQuoteService.InvocableResponse> res = CPQQuoteService.InvokeService(requests);
            System.debug(LoggingLevel.DEBUG, 'res == ' + res);
        	Test.stopTest();

        	System.assertEquals(true, res[0].success);
        }
    }
    
    static testMethod void testSubmitQuoteForProcessingInvokableSuccess() {

    	List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        
        if (quotes.size()==1) {
        	SBQQ__Quote__c quote = quotes[0];

        	Test.startTest();
            /*List<Folder> folderList = [SELECT Id, Name From Folder WHERE Name = 'My Personal Documents'];
            Document doc = new Document();
            doc.Name = 'Test File';
            doc.Type = 'pdf';
            doc.Body = Blob.valueOf('Test File');
            doc.FolderId = folderList[0].Id;
            insert doc;*/
            List<CPQQuoteService.InvocableRequest> requests = new List<CPQQuoteService.InvocableRequest>();
            CPQQuoteService.InvocableRequest req = new CPQQuoteService.InvocableRequest();
            req.quoteId = quote.Id;
            //req.documentId = doc.Id;
            req.documentId = quote.Id;
            req.action = 'SubmitQuoteDocumentForProcessing';
            requests.add(req);
			Test.setMock(HttpCalloutMock.class, new CPQ_CloudAttachment_Mock());
        	List<CPQQuoteService.InvocableResponse> res = CPQQuoteService.InvokeService(requests);
            System.debug(LoggingLevel.DEBUG, 'res == ' + res);
        	Test.stopTest();

        	System.assertEquals(true, res[0].success);
        }
    }
	
    static testMethod void testInvokableFailed() {

        Test.startTest();
        
        List<CPQQuoteService.InvocableRequest> requests = new List<CPQQuoteService.InvocableRequest>();
        CPQQuoteService.InvocableRequest req = new CPQQuoteService.InvocableRequest();
        req.action = 'ShouldNotExist';
        requests.add(req);

        List<CPQQuoteService.InvocableResponse> res = CPQQuoteService.InvokeService(requests);
        System.debug(LoggingLevel.DEBUG, 'res == ' + res);
        Test.stopTest();

        System.assertEquals(false, res[0].success);
    }
    
   
	
}