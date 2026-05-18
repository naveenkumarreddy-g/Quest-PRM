@isTest
public class SBQuoteDocumentGeneratorHelperTest
{
    public static testMethod void test1()
    {
     VatApi.TEST_ENABLED = true;
        VatApi.TEST_SUCCESS = true;

         insert new Credentials__c(
            VAT_API_TOKEN__c='1F9D977C-A976-4423-A570-F107F327013D',
            VAT_API_URL__c='https://stage-api.quest.com/api/sfdc/getVATs',
            TAX_API_Key__c='96389B62-0723-491B-8F25-8FDCAF965745',
            Tax_Password__c='TAX_WEB_SERVICE',
            TAX_URL__c='https://stage-api.quest.com/tax/R12UAT?api_key=',
            Tax_UserName__c='DSG$569a'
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
            new Trigger_Switch__c (Name = 'QuoteLineTrigger ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = true),
            new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = true)
            };
                insert triggerSwitch;
                
        SBQQ__QuoteTemplate__c qstTemp = new   SBQQ__QuoteTemplate__c(Name = 'Quest');
        insert qstTemp;
        BUbasedTemplateMap__c setting = new BUbasedTemplateMap__c();
        setting.Name = qstTemp.Name;
        setting.Template_Id__c = qstTemp.Id;
        insert setting;
        
        Account acct = SBTestDataFactory.createAccount('Test Account 1', 'Commercial', '123 West St', 'Milpitas', null,'US', 'CA', '95035');
        insert acct;
        System.debug('opp:acct >>'+ acct.Id);
        Opportunity opp = new Opportunity(Name = 'Test Opp',StageName = '01 - Prospecting',CloseDate = date.today(),ForecastCategoryName = 'Pipeline',AccountId = acct.Id,Competitor_Status__c='No Competition');
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        insert opp;
        System.debug('opp:OpportunityTriggerHandler >>'+ opp);
        Contact cnt = SBTestDataFactory.createContact(acct.Id);
        SBQQ__Quote__c quote = SBTestDataFactory.createQuote(acct.Id, opp.Id, cnt.Id); 
        SBQQ__QuoteLine__c quoteLine = SBTestDataFactory.createQuoteLine(quote); 
        System.debug('quote >>'+ quote);
        Contract con = SBTestDataFactory.createContract(opp.Id,acct.Id,quote.Id,'Draft',12,System.TODAY(),System.TODAY().AddDAYS(180),null,Test.getStandardPricebookId());
        insert con;
        System.debug('con >>'+ con);
        
        SB_Quote_Doc_Generate_Req__c obDOC = new SB_Quote_Doc_Generate_Req__c();
        obDOC.Quote__c = quote.Id;
        obDOC.Language__c = 'Spanish - Spain';
        obDOC.Doc_Generator_Job_Status__c = 'IN PROGRESS';
        obDOC.Doc_Generator_Job_Message__c = 'Teststs';
        obDOC.Quote_Number__c = 'testtt';
        insert obDOC;
        
        List<SB_Quote_Doc_Generate_Req__c> reqs = [SELECT Id, Quote__c,Quote_Number__c, Quote__r.SBQQ__Status__c, SFDC_Language_Code__c, Language__c, Ignore_TAX_Errors__c , 
                                                   Ignore_VAT_Errors__c, Quote__r.Owner_Name__c, Quote__r.Owner.Name, Quote__r.Effective_Through_End_Date__c, Quote__r.Bypass_Approval_User__c    
                                                   FROM SB_Quote_Doc_Generate_Req__c];
        List<String> reqIds = new List<String>();
        reqIds.add(obDOC.Id);
        
        VatApi.TEST_ENABLED = true;
        VatApi.TEST_SUCCESS = true;

        VatApi vapi = new VatApi();
        
        TaxApi.TEST_ENABLED = true;
        TaxApi.TEST_SUCCESS = true;

        TaxApi tapi = new TaxApi();
        
        Test.StartTest();
        Test.setMock(HttpCalloutMock.class, new SBmockCallout());
        SBQuoteDocumentGeneratorHelper.runGenerateBatch();
        SBQuoteDocumentGeneratorHelper.updateSBQuoteDocGenReqWithData(reqs);
       // SBQuoteDocumentGeneratorHelper.scheduleDocGenertorReqCheck();
        VatApi.Response res = vapi.getVatByQuoteId(quote.Id);
        SBQuoteDocumentGeneratorHelper.updateTaxAndVat(reqs);
        SBQuoteDocumentGeneratorHelper.generateQuoteDocumentForReqs(reqIds);
        SBQuoteDocumentGeneratorHelper.generateQuoteDocumentForQuote(String.valueOf(obDOC.Id),String.valueOf(quote.Id),'Spanish - Spain');
        
        quote.SBQQ__Status__c = 'Draft';
        update quote;
        obDOC.Quote__r = [Select Id,SBQQ__Status__c From SBQQ__Quote__c Where Id=: quote.Id];
          List<SB_Quote_Doc_Generate_Req__c> reqss = [SELECT Id, Quote__c,Quote_Number__c, Quote__r.SBQQ__Status__c, SFDC_Language_Code__c, Language__c, Ignore_TAX_Errors__c , 
                                                   Ignore_VAT_Errors__c, Quote__r.Owner_Name__c, Quote__r.Owner.Name, Quote__r.Effective_Through_End_Date__c, Quote__r.Bypass_Approval_User__c    
                                                   FROM SB_Quote_Doc_Generate_Req__c];
        SBQuoteDocumentGeneratorHelper.updateTaxAndVat(reqss);
       //  SBQuoteDocumentGeneratorHelper.fakeTestCoverage();
        Test.StopTest();
    }
}