@isTest
public class SBPriceJobsGridControllerTest {
    
    @testSetup static void setup() 
    {
        Pricebook2 standardPricebook = new Pricebook2(
            //Id = Test.getStandardPricebookId(),
            IsActive = true,
            name='testpricebook'
        );
        insert standardPricebook;
        Price_Job__c price_jobObj = new Price_Job__c(
            CurrencyIsoCode = 'USD',Effective_Start_Date__c=system.today() ,
            Effective_End_Date__c=Date.valueOf('2099-12-12'),
        	Source_Price_Book__c=standardPricebook.id);
        insert price_jobObj;
        
        Price_Job_Batch__c price_job_batchObj = new Price_Job_Batch__c(
            CurrencyIsoCode = 'USD',Job_Id__c=price_jobObj.id);
        insert price_job_batchObj;
        
        Pricebook_Entry_Stage__c pricebook_entry_stageObj = new Pricebook_Entry_Stage__c(
            CurrencyIsoCode = 'USD',
            Action__c = 'Create',
            Effective_Start_Date__c = Date.valueOf('2020-12-01'),
            Is_Uploaded__c = true,
            Price_Book__c = standardPricebook.id,
            Price_Job__c = price_jobObj.id,
           // Pricebook_Entry__c = '01u1400000gOhhuAAC',
            //Product__c = '01t30000002MzwCAAS',
            Status__c = 'Published',
            price__c = 7337);
        insert pricebook_entry_stageObj;
        
    }
    @istest
    Public static void getCurrentJobsTest()
    {
        
        test.startTest();
        String ExampleString=SBPriceJobsGridController.getCurrentJobs(System.today());
        Test.stopTest();
    }
    
    @istest
    Public static void getJobByIdTest()
    {
        
        test.startTest();
        Price_Job__c pj = [SELECT Id FROM Price_Job__c LIMIT 1];
        String ExampleString=SBPriceJobsGridController.getJobById(pj.Id);
        Test.stopTest();
    }
    
     @istest
    Public static void getBatchesOfJobTest()
    {
        Price_Job__c pj = [SELECT Id FROM Price_Job__c LIMIT 1];
                           
        test.startTest();
        String ExampleString=SBPriceJobsGridController.getBatchesOfJob(pj.id);
        Test.stopTest();
    }
    
     @istest
    Public static void publishPriceJobTest()
    {
        Price_Job__c pj = [SELECT Id FROM Price_Job__c LIMIT 1]; 
                           
        test.startTest();
        String ExampleString=SBPriceJobsGridController.publishPriceJob(pj.id,True, false);
        Test.stopTest();
    }
    
      @istest
    Public static void queryPricebookEntriesStageTest()
    {
        Price_Job__c pj = [SELECT Id FROM Price_Job__c LIMIT 1]; 
                           
        test.startTest();
       List<Pricebook_Entry_Stage__c > ListPrice=SBPriceJobsGridController.queryPricebookEntriesStage(pj.id);
        Test.stopTest();
    }
    
    
    

}