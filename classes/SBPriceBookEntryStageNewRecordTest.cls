@isTest
public class SBPriceBookEntryStageNewRecordTest {
    
    @testSetup
    static void setup(){
        Product2 prod = SBSSTestUtils.createProduct();
        SBPriceBookEntryStageNewRecord.createRecord(Date.today(), 0, prod.Id, Test.getStandardPricebookId());
    }
    
    @isTest
    static void getAllListIdTest(){
        SBPriceBookEntryStageNewRecord.getAllListId();
    }
    
    @isTest
    static void hasDuplicatesTest(){
        Product2 prod = [SELECT Id FROM Product2 WHERE Name = :SBSSTestUtils.TEST_PRODUCT_NAME LIMIT 1];
        SBPriceBookEntryStageNewRecord.hasDuplicates(Date.today(), 0, prod.Id, Test.getStandardPricebookId());
    }
    
    @isTest
    static void createRecordTest(){
        Product2 prod = [SELECT Id FROM Product2 WHERE Name = :SBSSTestUtils.TEST_PRODUCT_NAME LIMIT 1];
        SBPriceBookEntryStageNewRecord.createRecord(Date.today(), 0, prod.Id, Test.getStandardPricebookId());
        //SBPriceBookEntryStageNewRecord.testCoverage();
    }
    
}