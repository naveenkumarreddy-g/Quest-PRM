@istest
public class SBQuoteConversionBatchTest {
    
     @testSetup
    static void setup(){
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
                new Trigger_Switch__c (Name = 'Contract ', Trigger_Function__c = false)
                };
                    insert triggerSwitch;
        Account acct = SBTestDataFactory.createAccount('Test Account 1', 'Commercial', '123 West St', 'Milpitas', null,'US', 'CA', '95035');
        insert acct;
        Opportunity opp = new Opportunity(Name = 'Test Opp',StageName = '01 - Prospecting',CloseDate = date.today(),ForecastCategoryName = 'Pipeline',AccountId = acct.Id,Competitor_Status__c='No Competition');
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        insert opp;
        Contact cnt = SBTestDataFactory.createContact(acct.Id);
        
        SBQQ__Quote__c quote = SBTestDataFactory.createQuote(acct.Id, opp.Id, cnt.Id); 
        SBQQ__QuoteLine__c quoteLine = SBTestDataFactory.createQuoteLine(quote); 
        Contract con = SBTestDataFactory.createContract(opp.Id,acct.Id,quote.Id,'Draft',12,System.TODAY(),System.TODAY().AddDAYS(180),null,Test.getStandardPricebookId());
        insert con;
    }
    
    @istest
    public static void SBQuoteConversionBatchMethod()
    {
        SB_Quote_Conversion_Job__c sb_quote_conversion_jobObj = new SB_Quote_Conversion_Job__c(
            Name = 'Conversion Job-2021-09-06 20:09:41',
            CurrencyIsoCode = 'USD',
            Status__c = 'COMPLETED',
            Job_Step__c = 'Step 2: Converted Quote Pricing Updates');
        insert sb_quote_conversion_jobObj;
        
        SBQQ__Quote__c quote= Q2CTestDataHelper.getTestQuotes()[0];
        
        SB_Quote_Conversion_Log__c sb_quote_conversion_logObj = new SB_Quote_Conversion_Log__c(
            Name = 'Test',
            CurrencyIsoCode = 'USD',
            Status__c = 'IN PROGRESS',
            Quote__c = quote.id,
            SB_Quote_Conversion_Job__c = sb_quote_conversion_jobObj.id ,
            Job_Step__c = 'Step 1: Channel to Direct Quote Conversion');
        insert sb_quote_conversion_logObj;
        test.startTest();
        SBQuoteConversionBatch sbquote = new SBQuoteConversionBatch('SELECT id from SBQQ__Quote__c',SBQuoteConversionQueueableJob.ACTION_STEP_2);
        database.executeBatch(sbquote, 10);
        test.stopTest();
        
    }
    
    @istest
    public static void SBQuoteConversionBatchMethodElse()
    {
        SB_Quote_Conversion_Job__c sb_quote_conversion_jobObj = new SB_Quote_Conversion_Job__c(
            Name = 'Conversion Job-2021-09-06 20:09:41',
            CurrencyIsoCode = 'USD',
            Status__c = 'COMPLETED',
            Job_Step__c = 'Step 2: Converted Quote Pricing Updates');
        insert sb_quote_conversion_jobObj;
        
        SBQQ__Quote__c quote= Q2CTestDataHelper.getTestQuotes()[0];
        
        SB_Quote_Conversion_Log__c sb_quote_conversion_logObj = new SB_Quote_Conversion_Log__c(
            Name = 'Test',
            CurrencyIsoCode = 'USD',
            Status__c = 'IN PROGRESS',
            Quote__c = quote.id,
            SB_Quote_Conversion_Job__c = sb_quote_conversion_jobObj.id ,
            Job_Step__c = 'Step 1: Channel to Direct Quote Conversion');
        insert sb_quote_conversion_logObj;
        
         Order order = new Order(
            Name = 'TEST_ORDER_NAME',
            AccountId = [SELECT id from Account limit 1][0].id,
            Pricebook2Id = Test.getStandardPricebookId(),
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = quote.Id,
            blng__BillingDayOfMonth__c = '1'
        );

        insert order;
        test.startTest();
        SBQuoteConversionBatch sbquote = new SBQuoteConversionBatch('SELECT id from ORDER',SBQuoteConversionQueueableJob.ACTION_STEP_4);
        database.executeBatch(sbquote, 10);
        test.stopTest();
        
    }

}