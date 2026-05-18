/**
* @description       : Test class to controller QSI_ConvertPrestageController.apxc
**/
@isTest
private with sharing class QSI_ConvertPrestageControllerTest {
    @testSetup
    private static void setup() {
        Draft_Revenue_Events__c event = new  Draft_Revenue_Events__c();
        insert event;     
    }
    
    @isTest
    private static void controllerTest() {        
        List<Draft_Revenue_Events__c> listEvents = [SELECT Id FROM Draft_Revenue_Events__c];
        
        Test.startTest();
        Test.setCurrentPage(Page.QSI_ConvertRevProPrestageRecords);
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(listEvents);
        controller.setSelected(listEvents);
        QSI_ConvertPrestageController ext = new QSI_ConvertPrestageController(controller);
        Test.stopTest();
    }
    
    @isTest
    private static void runConvertToStageBatchTest() {        
        List<Draft_Revenue_Events__c> listEvents = [SELECT Id FROM Draft_Revenue_Events__c];
        
        Test.setCurrentPage(Page.QSI_ConvertRevProPrestageRecords);
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(listEvents);
        controller.setSelected(listEvents);
        QSI_ConvertPrestageController ext = new QSI_ConvertPrestageController(controller);
        
        Test.startTest();
        ext.runConvertToStageBatch();      
        Test.stopTest();
        
        ApexClass apexClassBatch = [SELECT Id, Name FROM ApexClass WHERE Name = 'QSI_PrestagesToStageBatch' LIMIT 1];
        List<AsyncApexJob> listApexJobBatchs = [SELECT Id, ApexClassId, Status FROM AsyncApexJob WHERE ApexClassId  = :apexClassBatch.Id];
        
        for(AsyncApexJob apexJobBatch : listApexJobBatchs) {
            System.assertNotEquals('Aborted', apexJobBatch.Status);
            System.assertNotEquals('Failed', apexJobBatch.Status);
        }  
    }  
}