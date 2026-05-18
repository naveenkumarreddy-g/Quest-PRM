@IsTest
private class CloudAttachmentServiceBatch_Test {
    @testSetup static void testSetup() {

    }
    @isTest static void testBatch() {
        test.startTest();
        TestingFramework.testSetup();
        TestingFramework.loadData();
        SBQQ__QuoteDocument__c qDoc = TestingFramework.quoteDoc;
        
        System.debug('\n qDoc=='+qDoc);
            CloudAttachmentServiceBatch batchToProcess = new CloudAttachmentServiceBatch();
        Database.executeBatch(batchToProcess);
        
        CloudAttachmentServiceBatch schedCASB = new CloudAttachmentServiceBatch();
        String sch = '0 0 23 * * ?'; 
        system.schedule('Process signed quote document', sch, schedCASB);
        test.stopTest();
    }
}