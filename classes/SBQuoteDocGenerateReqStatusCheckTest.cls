@istest
public class SBQuoteDocGenerateReqStatusCheckTest {
    
     @testSetup static void setup() {
         
         VatApi.TEST_ENABLED = true;
        VatApi.TEST_SUCCESS = true;

         insert new Credentials__c(
            VAT_API_TOKEN__c='1F9D977C-A976-4423-A570-F107F327013D',
            VAT_API_URL__c='https://stage-api.quest.com/api/sfdc/getVATs'
        );
        
        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
            new Trigger_Switch__c(Name='OpportunityHandlerLineItem', Trigger_Function__c=false),
            new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'Product Sales Credit', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'LeadTrigger', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'OpptyPartner ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Oppty Forecast Product ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =false)
        };
        insert triggerSwitch;
		executionflowutility.doNotFireQuoteTrigger=true;
        Pricebook2 pricebook = new Pricebook2(Name = 'Pricebook', isActive = true);
        insert pricebook;

        D40_PH_Mapping__c d = new D40_PH_Mapping__c(Solution_Name__c = 'test');
        insert d;
        
        Product_Group__c pg = new Product_Group__c(Name = 'test', name__c = 'test');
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
        ph.Assignment_Sales_Team__c=pg.id;
        insert ph;
         
          blng__BillingRule__c billingRule = new blng__BillingRule__c();
        billingRule.Name = 'test blng rule';
        billingRule.blng__InitialBillingTrigger__c = 'Order Product Activation Date';
        billingRule.blng__PartialPeriodTreatment__c = 'Separate';
        billingRule.blng__GenerateInvoices__c = 'Yes';
        billingRule.blng__Active__c = true;
        insert billingRule;
         
          blng__RevenueRecognitionRule__c revenueRecognitionRule = new blng__RevenueRecognitionRule__c();
        revenueRecognitionRule.Name = 'someName';
        revenueRecognitionRule.blng__CreateRevenueSchedule__c = 'No';
        insert revenueRecognitionRule;
         
          blng__TaxRule__c taxRule = new blng__TaxRule__c();
        taxRule.Name = 'some Name';
        insert taxRule;

        Product2 product = new Product2(name='AAA-BBB-PB',family='License', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'One-Time',
                                       blng__BillingRule__c = billingRule.Id,blng__RevenueRecognitionRule__c = revenueRecognitionRule.id,blng__TaxRule__c = taxRule.Id,Tenant_Group__c = 'testgroup');
        insert product;

        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = product.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = product.Id, Isactive=true, UnitPrice=100);       //USD
        insert pe1; 

        //GK Start
        
        
        Account acc = new Account(Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
        insert acc;

        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acc.Id;
         con.email='test@quest.com';
        insert con;

        
        Opportunity opp = new Opportunity(Name = 'Test', StageName = '01 - Prospect', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id, Competitor_Status__c='No Competition');
        OpportunityTriggerHandler.skipTriggerProcessing = false;

        insert opp;

        SBQQ__Quote__c q = new SBQQ__Quote__c (
            SBQQ__PricebookId__c = pricebook.id,
            Quote_Name__c = 'TestOrderQuote',
            Siebel_Row_Id__c='OrderQuote',
            Quote_Number__c = 'TestOrderQuote',
            Revision__c= 1, 
            SBQQ__Primary__c = true,
            SBQQ__Account__c = acc.Id,
            SBQQ__Opportunity2__c= opp.Id,
            Bill_To_Account__c=acc.id,
            Ship_To_Account__c=acc.id,
            Active__c=true,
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
            End_User_Account__c = acc.id,
            End_User_Contact__c = con.id,
            Business_Unit__c='One Identity'
        );
        insert q;
         
         
         SB_Quote_Doc_Generate_Req__c sb_quote_doc_generate_reqObj = new SB_Quote_Doc_Generate_Req__c(
             CurrencyIsoCode = 'USD',
             Quote__c = q.id,
             Doc_Generator_Job_Status__c = SBQuoteDocumentGeneratorHelper.JOB_STATUS_DRAFT,
             Doc_Generator_Job_Message__c = 'Unable to update TAX Information on the quote',
             SFDC_Language_Code__c = 'en_US',
             Language__c = 'English - United States',
             Process_Date__c =date.newInstance(2021,01,19));
         insert sb_quote_doc_generate_reqObj;
         sb_quote_doc_generate_reqObj.Quote_Document_Id__c=sb_quote_doc_generate_reqObj.id;
         update sb_quote_doc_generate_reqObj;
         
         SBQQ__QuoteTemplate__c qstTemp = new   SBQQ__QuoteTemplate__c(Name = 'One Identity');
        insert qstTemp;
        BUbasedTemplateMap__c setting = new BUbasedTemplateMap__c();
        setting.Name = qstTemp.Name;
        setting.Template_Id__c = qstTemp.Id;
        insert setting;
         
         
        

    }
    @istest    
    public static  void docGenerateReqStatusCheckTest(){
         VatApi.TEST_ENABLED = true;
        VatApi.TEST_SUCCESS = true;

		String CRON_EXP = '0 0 0 15 3 ? *';
        document doc= new Document();
        doc.Body = Blob.valueOf('Some Text');
        doc.ContentType = 'application/pdf';
        doc.DeveloperName = 'my_document';
        doc.IsPublic = true;
        doc.Name = 'My Document';
        doc.FolderId = UserInfo.getUserId();
        insert doc;
        
        SBQQ__QuoteDocument__c sqd = new SBQQ__QuoteDocument__c();
        sqd.name = 'test';
        sqd.SBQQ__Version__c =1;
        sqd.SBQQ__DocumentId__c = doc.id;
        sqd.SBQQ__Quote__c = [Select id from SBQQ__Quote__c limit 1][0].Id;
        insert sqd;
       // SBQuoteDocGenerateReqStatusCheck.docGenerateReqStatusCheck();
            
        Test.setMock(HttpCalloutMock.class, new SBQuoteDocMockTest());
      
        //SBQuoteDocumentGeneratorHelper.runGenerateBatch();
        
        
        SB_Quote_Doc_Generate_Req__c sb_quote_doc_generate_reqObj=[SELECT id,Doc_Generator_Job_Id__c,Quote_Document_Id__c from SB_Quote_Doc_Generate_Req__c limit 1];
       
        SBQuoteDocumentGeneratorHelper.generateQuoteDocumentForReqs(new List<String>{sb_quote_doc_generate_reqObj.id});
     //  SBQuoteDocGenerateReqStatusCheck.sendEmailsToReqIds(new Set<String>{sb_quote_doc_generate_reqObj.id},new Map<String, String>{sb_quote_doc_generate_reqObj.id=>sb_quote_doc_generate_reqObj.Quote_Document_Id__c});
        Test.startTest();
       // SBQuoteDocumentGeneratorHelper.runGenerateBatch();
        /*
         SBQuoteDocGenerateReqStatusCheck sh = new SBQuoteDocGenerateReqStatusCheck();
        string jobid2=system.schedule('SBQuoteDocGenerateReqStatusCheckTest', CRON_EXP, sh);
            */
        List<String> jobReqList = new List<String>();
        jobReqList.add(sb_quote_doc_generate_reqObj.Id);
        SBQuoteDocGenerateReqStatusCheck batch = new SBQuoteDocGenerateReqStatusCheck(jobReqList);
        	 Id batchId=Database.executeBatch(batch, 3);
        sb_quote_doc_generate_reqObj.Doc_Generator_Job_Id__c=batchId;
        update sb_quote_doc_generate_reqObj;
		Test.stopTest();
         SBQuoteDocGenerateReqStatusCheck batch1 = new SBQuoteDocGenerateReqStatusCheck(jobReqList);
        	Database.executeBatch(batch1, 3);
       
        
	}
    
     @istest    
    public static  void docGenerateReqStatusCheck2Test(){
         VatApi.TEST_ENABLED = true;
        VatApi.TEST_SUCCESS = true;

		String CRON_EXP = '0 0 0 15 3 ? *';
        
        SBQQ__QuoteDocument__c sqd = new SBQQ__QuoteDocument__c();
        sqd.name = 'test';
        sqd.SBQQ__Version__c =1;
        sqd.SBQQ__DocumentId__c = 'test11111';
        sqd.SBQQ__Quote__c = [Select id from SBQQ__Quote__c limit 1][0].Id;
        insert sqd;
        sqd.SBQQ__DocumentId__c =sqd.id;
        update sqd;
        
        SBQQ__Quote__c squote = [select id,Business_Unit__c from SBQQ__Quote__c limit 1];
        squote.Business_Unit__c ='Quest';
        update squote;
       // SBQuoteDocGenerateReqStatusCheck.docGenerateReqStatusCheck();
            
        Test.setMock(HttpCalloutMock.class, new SBQuoteDocMockTest());
       // SBQuoteDocumentGeneratorHelper.runGenerateBatch();
        
        
         SB_Quote_Doc_Generate_Req__c sb_quote_doc_generate_reqObj=[SELECT id,Doc_Generator_Job_Id__c,Quote_Document_Id__c from SB_Quote_Doc_Generate_Req__c limit 1];
       Test.startTest();
        //SBQuoteDocumentGeneratorHelper.generateQuoteDocumentForReqs(new List<String>{sb_quote_doc_generate_reqObj.id});
        SBQuoteDocGenerateReqStatusCheck.sendEmailsToReqIds(new Set<String>{sb_quote_doc_generate_reqObj.id},new Map<String, String>{sb_quote_doc_generate_reqObj.id=>sb_quote_doc_generate_reqObj.Quote_Document_Id__c});
        
      
                                           
		Test.stopTest();
		
        
	}
    
    @isTest
    public static void fakeTestCoverageTest(){
    //    SBQuoteDocGenerateReqStatusCheck.fakeTestCoverage();
    }
    
     @istest    
    public static  void docGenerateReqStatusCheckelseTest(){
         VatApi.TEST_ENABLED = true;
        VatApi.TEST_SUCCESS = true;
        contact con =[Select email from contact where email='test@quest.com' limit 1];
        con.email=null;
        update con;
        
        SBQQ__QuoteDocument__c sqd = new SBQQ__QuoteDocument__c();
        sqd.name = 'test';
        sqd.SBQQ__Version__c =1;
        sqd.SBQQ__Quote__c = [Select id from SBQQ__Quote__c limit 1][0].Id;
        insert sqd;
        Test.setMock(HttpCalloutMock.class, new SBQuoteDocMockTest());
        SB_Quote_Doc_Generate_Req__c sb_quote_doc_generate_reqObj=[SELECT id,Doc_Generator_Job_Id__c,Quote_Document_Id__c from SB_Quote_Doc_Generate_Req__c limit 1];
       
        SBQuoteDocumentGeneratorHelper.generateQuoteDocumentForReqs(new List<String>{sb_quote_doc_generate_reqObj.id});
     Test.startTest();
       
        List<String> jobReqList = new List<String>();
        jobReqList.add(sb_quote_doc_generate_reqObj.Id);
        SBQuoteDocGenerateReqStatusCheck batch = new SBQuoteDocGenerateReqStatusCheck(jobReqList);
        	 Id batchId=Database.executeBatch(batch, 3);
        sb_quote_doc_generate_reqObj.Doc_Generator_Job_Id__c=batchId;
        update sb_quote_doc_generate_reqObj;
		Test.stopTest();
         SBQuoteDocGenerateReqStatusCheck batch1 = new SBQuoteDocGenerateReqStatusCheck(jobReqList);
        	Database.executeBatch(batch1, 3);
       
        
	}
    
    
     @istest    
    public static  void docGenerateReqStatusCheckelse2Test(){
         VatApi.TEST_ENABLED = true;
        VatApi.TEST_SUCCESS = true;
        contact con =[Select email from contact where email='test@quest.com' limit 1];
        con.email=null;
        update con;
        
        SBQQ__QuoteDocument__c sqd = new SBQQ__QuoteDocument__c();
        sqd.name = 'test';
        sqd.SBQQ__Version__c =1;
        sqd.SBQQ__Quote__c = [Select id from SBQQ__Quote__c limit 1][0].Id;
        insert sqd;
        Test.setMock(HttpCalloutMock.class, new SBQuoteDocMockTest());
        SB_Quote_Doc_Generate_Req__c sb_quote_doc_generate_reqObj=[SELECT id,Doc_Generator_Job_Id__c,Quote_Document_Id__c from SB_Quote_Doc_Generate_Req__c limit 1];
       
        SBQuoteDocumentGeneratorHelper.generateQuoteDocumentForReqs(new List<String>{sb_quote_doc_generate_reqObj.id});
     Test.startTest();
       
        List<String> jobReqList = new List<String>();
        jobReqList.add(sb_quote_doc_generate_reqObj.Id);
        SBQuoteDocGenerateReqStatusCheck batch = new SBQuoteDocGenerateReqStatusCheck(jobReqList);
        	 Id batchId=Database.executeBatch(batch, 3);
		Test.stopTest();
       
        
	}
    
    public static testmethod void testing_emailtemplatesubstitute_Quest()
    {
        test.starttest();

        string body = '{{CompanyName}}<br>' +
            '{{CompanyNameFooter}}<br>' +
            '{{CompanyNameFooter2}}<br>' +
            '{{CompanyUrl}}<br>' +
            '{{logoImageSrc}}<br>' +
            '{{FBID}}<br>' +
            '{{LinkedInId}}<br>' +
            '{{TwitterId}}<br>' +
            '{{InstagramId}}<br>';
        system.debug('body: ' + body);
        
        string ret = SBQuoteDocGenerateReqStatusCheck.emailBodyBasedOnCompany(body,SBRenewalNotificationBatch.QUEST_COMPANY);
        system.debug('ret: ' + ret);
        
        test.stoptest();

        system.assert(ret.contains(SBRenewalNotificationBatch.QUEST_COMPANY), 'Missing quest company');
    }
   
    public static testmethod void testing_emailtemplatesubstitute_oi1()
    {
        test.starttest();

        string body = '{{CompanyName}}<br>' +
            '{{CompanyNameFooter}}<br>' +
            '{{CompanyNameFooter2}}<br>' +
            '{{CompanyUrl}}<br>' +
            '{{logoImageSrc}}<br>' +
            '{{FBID}}<br>' +
            '{{LinkedInId}}<br>' +
            '{{TwitterId}}<br>' +
            '{{InstagramId}}<br>';
        system.debug('body: ' + body);
        
        string ret = SBQuoteDocGenerateReqStatusCheck.emailBodyBasedOnCompany(body,SBRenewalNotificationBatch.OI_COMPANY);
        system.debug('ret: ' + ret);
        
        test.stoptest();

        system.assert(ret.contains(SBRenewalNotificationBatch.OI_COMPANY), 'Missing OI company');
    }
    
    public static testmethod void testing_emailtemplatesubstitute_oi2()
    {
        test.starttest();

        string body = '{{CompanyName}}<br>' +
            '{{CompanyNameFooter}}<br>' +
            '{{CompanyNameFooter2}}<br>' +
            '{{CompanyUrl}}<br>' +
            '{{logoImageSrc}}<br>' +
            '{{FBID}}<br>' +
            '{{LinkedInId}}<br>' +
            '{{TwitterId}}<br>' +
            '{{InstagramId}}<br>';
        system.debug('body: ' + body);
        
        string ret = SBQuoteDocGenerateReqStatusCheck.emailBodyBasedOnCompany(body,SBRenewalNotificationBatch.OI_COMPANY_NOSP);
        system.debug('ret: ' + ret);
        
        test.stoptest();

        system.assert(ret.contains(SBRenewalNotificationBatch.OI_COMPANY), 'Missing oi company');
    }
}