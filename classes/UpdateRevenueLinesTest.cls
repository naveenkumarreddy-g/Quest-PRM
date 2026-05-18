@isTest(SeeAllData=false)
public with sharing class UpdateRevenueLinesTest { 

    public static testMethod void testPage() {
        PageReference pageRef = new PageReference('/apex/UpdateRevenueLinesTest?deprecated=yes');
        Test.setCurrentPage(pageRef);
        UpdateRevenueLines controller = new UpdateRevenueLines();
        System.assertEquals('yes', controller.getDeprecated());
    }

    public static testMethod void testBatch() {

        String query = 'SELECT Id FROM User LIMIT 1';
        Id batchId = Database.executeBatch(new UpdateRevenueLinesBatch(query), 1);

    }
}