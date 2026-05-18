/**
* @description       : Test class to controller QSI_RollbackPrestageController.apxc
**/
@isTest
private with sharing class QSI_RollbackPrestageControllerTest {
    @testSetup
    private static void setup() {
        Draft_Revenue_Events__c event = new  Draft_Revenue_Events__c();
        insert event;     
    }
    
    @isTest
    private static void controllerTest() {        
        List<Draft_Revenue_Events__c> listEvents = [SELECT Id FROM Draft_Revenue_Events__c];
        
        Test.startTest();
        Test.setCurrentPage(Page.QSI_RollbackRevProPrestageRecords);
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(listEvents);
        controller.setSelected(listEvents);
        QSI_RollbackPrestageController ext = new QSI_RollbackPrestageController(controller);
        Test.stopTest();
    }
    
    @isTest
    private static void rollBackSelectedTest() {        
        List<Draft_Revenue_Events__c> listEvents = [SELECT Id FROM Draft_Revenue_Events__c];
        
        Test.setCurrentPage(Page.QSI_RollbackRevProPrestageRecords);
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(listEvents);
        controller.setSelected(listEvents);
        QSI_RollbackPrestageController ext = new QSI_RollbackPrestageController(controller);
        
        Test.startTest();
        ext.rollBackSelected();      
        Test.stopTest();  
    }  
}