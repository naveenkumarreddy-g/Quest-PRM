/**
 * @description       : 
 * @author            : Yurii Pinchuk
 * @group             : 
 * @last modified on  : 02-16-2021
 * @last modified by  : Yurii Pinchuk
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   02-16-2021   Yurii Pinchuk   Initial Version
**/

@isTest
private with sharing class QSI_ScheduleRecordsCreatingTest {
    @testSetup
    static void setup() {
        // todo: create Assignment records
    }
 
    @isTest
   static void testRunBatch() {
        Test.startTest();
        QSI_ScheduleRecordsCreating createRevProRecords = new QSI_ScheduleRecordsCreating();
        createRevProRecords.execute(null);
        Test.stopTest();
        
        ApexClass apexClass = [SELECT Id, Name FROM ApexClass WHERE Name = 'QSI_PrestageBatch' LIMIT 1];    
    
        List<AsyncApexJob> listAsyncApexJobs = [SELECT Id, ApexClassID FROM AsyncApexJob WHERE ApexClassID =: apexClass.Id LIMIT 1];
        
        System.assertEquals(1, listAsyncApexJobs.size());  

        // todo: check if Stage and Prestege records were created
    } 
}