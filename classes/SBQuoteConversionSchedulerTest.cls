@isTest
public class SBQuoteConversionSchedulerTest {

     @testSetup
    private static void testController() {
        Q2CTestDataHelper.testSetup();
    }
	
    @isTest
    public static void SBQuoteConversionSchedulerMethod()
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
        
        
        Test.startTest();
        SBQuoteConversionScheduler SBQuoteConversionSchedulerObj = new SBQuoteConversionScheduler();
        SBQuoteConversionSchedulerObj.ActionType =  SBQuoteConversionQueueableJob.ACTION_STEP_3;
        SBQuoteConversionSchedulerObj.executedQuoteIds = new List<String>();
        SBQuoteConversionSchedulerObj.renewalContractStartDate = system.today();
        SBQuoteConversionSchedulerObj.renewalContractEndDate = system.today().addyears(1);
        SBQuoteConversionSchedulerObj.createdDate = system.today();
        SBQuoteConversionSchedulerObj.limitCount = 10;
        SBQuoteConversionSchedulerObj.maxRecordsProcess = 1000;
        
		String sch = '0 0 23 * * ?'; system.schedule('Test Check', sch, SBQuoteConversionSchedulerObj); 
 
        Test.stopTest();
    }
    @isTest
    public static void SBQuoteConversionSchedulerAction2()
    {
        Test.startTest();
        SBQuoteConversionScheduler SBQuoteConversionSchedulerObj = new SBQuoteConversionScheduler();
        SBQuoteConversionSchedulerObj.ActionType =  SBQuoteConversionQueueableJob.ACTION_STEP_2;
        SBQuoteConversionSchedulerObj.executedQuoteIds = new List<String>();
        SBQuoteConversionSchedulerObj.renewalContractStartDate = system.today();
        SBQuoteConversionSchedulerObj.renewalContractEndDate = system.today().addyears(1);
        SBQuoteConversionSchedulerObj.createdDate = system.today();
        SBQuoteConversionSchedulerObj.limitCount = 10;
        SBQuoteConversionSchedulerObj.maxRecordsProcess = 1000;
        
		String sch = '0 0 23 * * ?'; system.schedule('Test Check', sch, SBQuoteConversionSchedulerObj); 
 
        Test.stopTest();
    }
    
    @isTest
    public static void SBQuoteConversionSchedulerAction1()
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
        
        Test.startTest();
        SBQuoteConversionQueueableJob SBQuoteConversionQueueableJobObj = new SBQuoteConversionQueueableJob();
            SBQuoteConversionQueueableJobObj.executedQuoteIds = new List<String>();
            SBQuoteConversionQueueableJobObj.renewalContractStartDate = system.today();
            SBQuoteConversionQueueableJobObj.renewalContractEndDate = system.today().addyears(1);
            SBQuoteConversionQueueableJobObj.createdDate = system.today();
            SBQuoteConversionQueueableJobObj.ActionType = SBQuoteConversionQueueableJob.ACTION_STEP_1;
            SBQuoteConversionQueueableJobObj.limitCount = 10;
            SBQuoteConversionQueueableJobObj.maxRecordsProcess = 1000;
            System.enqueueJob(SBQuoteConversionQueueableJobObj);
 
        Test.stopTest();
    }
    
    /*
    @isTest
    public static void SBQuoteConversionSchedulerAction3()
    {
        SB_Quote_Conversion_Job__c sb_quote_conversion_jobObj = new SB_Quote_Conversion_Job__c(
            Name = 'Conversion Job-2021-09-06 20:09:41',
            CurrencyIsoCode = 'USD',
            Status__c = 'COMPLETED',
            Job_Step__c = 'Step 2: Converted Quote Pricing Updates');
        insert sb_quote_conversion_jobObj;
        
        account acc = Q2CTestDataHelper.getTestAccount();
        opportunity opp = Q2CTestDataHelper.getTestOpportunity();
        contact con = Q2CTestDataHelper.getTestContact();
        
        SBQQ__Quote__c quote= Q2CTestDataHelper.getTestQuotes()[0];
        Trigger_Switch__c trig = new Trigger_Switch__c (Name = 'Contract ', Trigger_Function__c = false);
        insert trig;
        
        Contract cont = SBTestDataFactory.createContract(opp.Id,acc.Id,quote.Id,'Draft',12,System.TODAY(),System.TODAY().AddDAYS(180),null,Test.getStandardPricebookId());
        cont.Non_Automatic_Renewal__c= true;
        insert cont;
        
        opp.SBQQ__RenewedContract__c = cont.id;
        update opp;
        
        SB_Quote_Conversion_Log__c sb_quote_conversion_logObj = new SB_Quote_Conversion_Log__c(
            Name = 'Test',
            CurrencyIsoCode = 'USD',
            Status__c = 'IN PROGRESS',
            Quote__c = quote.id,
            SB_Quote_Conversion_Job__c = sb_quote_conversion_jobObj.id ,
            Job_Step__c = 'Step 1: Channel to Direct Quote Conversion');
        insert sb_quote_conversion_logObj;
        
        SBQQ__Quote__c quote1 =SBTestDataFactory.createQuote(acc.Id, opp.Id, con.Id); 
        quote1.SBQQ__Type__c ='Renewal';
        quote1.SBQQ__Status__c = 'Draft';
        quote1.SBQQ__Ordered__c = false;
        update quote1;
        
        Test.startTest();
        SBQuoteConversionQueueableJob SBQuoteConversionQueueableJobObj = new SBQuoteConversionQueueableJob();
            SBQuoteConversionQueueableJobObj.executedQuoteIds = new List<String>();
            SBQuoteConversionQueueableJobObj.renewalContractStartDate = system.today();
            SBQuoteConversionQueueableJobObj.renewalContractEndDate = system.today().addyears(1);
            SBQuoteConversionQueueableJobObj.createdDate = system.today();
            SBQuoteConversionQueueableJobObj.ActionType = SBQuoteConversionQueueableJob.ACTION_STEP_1;
            SBQuoteConversionQueueableJobObj.limitCount = 10;
            SBQuoteConversionQueueableJobObj.maxRecordsProcess = 1000;
            System.enqueueJob(SBQuoteConversionQueueableJobObj);
 
        Test.stopTest();
    }
    */
}