@isTest
public class SBSyncPriceBatchMissingPBECreatorTest
{
    public static testMethod void test1()
    {
        //Create Product
        Product2 pro = new Product2(Name = 'iPhone X', Family = 'Mobile');
        Insert pro;
         
        //Instantiate the Pricebook2 record with StandardPricebookId
        Pricebook2 standardPricebook = new Pricebook2(
            Id = Test.getStandardPricebookId(),
            IsActive = true
        );
        Update standardPricebook;
        
        
        Price_Job_Batch__c obPJB = new Price_Job_Batch__c();
        obPJB.Status__c = 'COMPLETED';
        obPJB.Apex_Batch_Id__c = 'sdfsdf34324';
        obPJB.Pricebook_Ids__c = standardPricebook.Id;
        obPJB.Product_Ids__c = pro.Id;
        insert obPJB;
        
        List<String> productIds = new List<String>();
        productIds.add(pro.Id);
        List<String> pricebookIds = new List<String>();
        pricebookIds.add(standardPricebook.Id);
        
        SBSyncPriceBatchMissingPBECreator c = new SBSyncPriceBatchMissingPBECreator(productIds,pricebookIds,obPJB.Id);
        Database.executeBatch(c);
        
    }
    
    public static testMethod void test2()
    {
        //Create Product
        Product2 pro = new Product2(Name = 'iPhone X', Family = 'Mobile');
        Insert pro;
         
        //Instantiate the Pricebook2 record with StandardPricebookId
        Pricebook2 standardPricebook = new Pricebook2(
            Id = Test.getStandardPricebookId(),
            IsActive = true
        );
        Update standardPricebook;
        
        PricebookEntry pbe = new PricebookEntry(
        	Product2Id = pro.Id,
            Pricebook2Id = standardPricebook.Id,
            IsActive = false,
            UnitPrice = 0
        );
        insert pbe;
        
        Price_Job_Batch__c obPJB = new Price_Job_Batch__c();
        obPJB.Status__c = 'COMPLETED';
        obPJB.Apex_Batch_Id__c = 'sdfsdf34324';
        obPJB.Pricebook_Ids__c = standardPricebook.Id;
        obPJB.Product_Ids__c = pro.Id;
        insert obPJB;
        
        List<String> productIds = new List<String>();
        productIds.add(pro.Id);
        List<String> pricebookIds = new List<String>();
        pricebookIds.add(standardPricebook.Id);
        
        SBSyncPriceBatchMissingPBECreator c = new SBSyncPriceBatchMissingPBECreator(productIds,pricebookIds,obPJB.Id);
        Database.executeBatch(c);
        
    }
}