@isTest
public class SBQuoteDocumentGeneratorServiceTest {
    public static testMethod void test1()
    {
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
        //do request
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();

        req.requestURI = '/services/apexrest/api/v1/quote/generateDocumentForRequest';  
        req.addParameter('quoteDocGenerateRequestId', obDOC.Id);

        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;
        SBQuoteDocumentGeneratorService.quoteGenerateDocumentForReqId();
    }
    
    public static testMethod void test2()
    {
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();

        req.requestURI = '/services/apexrest/api/v1/quote/generateDocumentForRequest';  
        req.addParameter('quoteDocGenerateRequestId', '');

        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;
        SBQuoteDocumentGeneratorService.quoteGenerateDocumentForReqId();
    }
}