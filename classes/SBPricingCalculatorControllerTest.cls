@isTest
public class SBPricingCalculatorControllerTest
{
    @testSetup static void setup() 
     {
   
        //Instantiate the Pricebook2 record with StandardPricebookId
        Pricebook2 standardPricebook = new Pricebook2(
            Id = Test.getStandardPricebookId(),
            IsActive = true
        );
        Update standardPricebook;
        
        Product2 prod = new Product2(Name = 'SLA: Bronze', IsActive = true);
        insert prod;
        
        PricebookEntry pbe=new PricebookEntry(unitprice=0.01,Product2Id=prod.Id, Pricebook2Id=standardPricebook.Id, IsActive= true); 
        insert pbe;  
        
       
    }
    
     public static testMethod void test1()
    {
        Pricebook2 pricebookid = [SELECT Id FROM Pricebook2 LIMIT 1];
        Product2 prod          = [SELECT Id FROM Product2 LIMIT 1];
           Price_Job__c price_jobObj = new Price_Job__c(
            CurrencyIsoCode = 'USD',Effective_Start_Date__c=system.today() ,
            Effective_End_Date__c=Date.valueOf('2099-12-12'),
        	Source_Price_Book__c=pricebookid.id,Status__c ='IN PROGRESS');
        insert price_jobObj;
        
         Price_Job_Batch__c price_job_batchObj = new Price_Job_Batch__c(
            CurrencyIsoCode = 'USD',Job_Id__c=price_jobObj.id,
        	Pricebook_Ids__c=pricebookid.id,Product_Ids__c=prod.id);
        insert price_job_batchObj;
        
       
         
         PricebookEntry pricebookentryObj = [Select id from PricebookEntry limit 1];
        
         Pricebook_Entry_Stage__c pricebook_entry_stageObj = new Pricebook_Entry_Stage__c(
            CurrencyIsoCode = 'USD',
            Action__c = 'Create',
            Effective_Start_Date__c = Date.valueOf('2020-12-01'),
            Is_Uploaded__c = true,
            Price_Book__c = pricebookid.id,
            Price_Job__c = price_jobObj.id,
            Pricebook_Entry__c = pricebookentryObj.id,
            Product__c = prod.id,
            Status__c = 'Staged',
            price__c = 7337);
        insert pricebook_entry_stageObj;
        Map<string,string> responsemap= SBPricingCalculatorController.getPrices(pricebookid.Id,pricebookid.Id,prod.Id,System.today());
       
    }
     public static testMethod void test2()
    {
        Pricebook2 pricebookid = [SELECT Id FROM Pricebook2 LIMIT 1];
        Product2 prod          = [SELECT Id FROM Product2 LIMIT 1];
       
         Map<string,string> responsemap=SBPricingCalculatorController.getSourcePrice(pricebookid.Id,prod.Id,System.today());
    }
}