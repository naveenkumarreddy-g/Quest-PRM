/**
* @description       : Test class to controller QSI_CreatePrestageController.apxc
**/
@isTest
private with sharing class QSI_CreatePrestageControllerTest {
    @testSetup
    private static void setup() {
        Draft_Revenue_Events__c event = new  Draft_Revenue_Events__c();
        insert event;    
        
        pse__Region__c testRegion = new pse__Region__c();
        testRegion.Name = 'Test Region';
        insert testRegion;

        pse__Proj__c testParentProject = new pse__Proj__c();
        testParentProject.Name = 'Parent Project';
        testParentProject.pse__Region__c = testRegion.Id;
        insert testParentProject;

        Schema.DescribeFieldResult legalEntityOpts = SBQQ__Quote__c.ShipToLegalEntity__c.getDescribe();
        List<Schema.PicklistEntry> legalOptionsPle = legalEntityOpts.getPicklistValues();
        String legalOptionSelected = legalOptionsPle[0].getValue();

        executionflowutility.doNotFireQuoteTrigger=true;
        SBQQ__Quote__c testQuote = new SBQQ__Quote__c();
        testQuote.ShipToLegalEntity__c = legalOptionSelected;
        insert testQuote;

        Schema.DescribeFieldResult stageNames = Opportunity.StageName.getDescribe();
        List<Schema.PicklistEntry> oppStagePle = stageNames.getPicklistValues();
        String oppStageSelected = oppStagePle[0].getValue();

        OpportunityTriggerHandler.skipTriggerProcessing = true;
        Opportunity testOpp = new Opportunity();
        testOpp.SBQQ__PrimaryQuote__c = testQuote.Id;
        testOpp.Name = 'Test Opportunity';
        testOpp.StageName = oppStageSelected;
        testOpp.CloseDate = System.today();
        insert testOpp;
        
        Schema.DescribeFieldResult projectCategoryOpts = pse__Proj__c.QSI_Project_Category__c.getDescribe();
        List<Schema.PicklistEntry> projCategoriesPle = projectCategoryOpts.getPicklistValues();
        String projectCategorySelected = projCategoriesPle[0].getValue();

        pse__Proj__c testProject = new pse__Proj__c();
        testProject.Name = 'Main Project';
        testProject.pse__Region__c = testRegion.Id;
        testProject.pse__Parent_Project__c = testParentProject.Id;
        testProject.QSI_Project_Category__c = projectCategorySelected;
        testProject.pse__Opportunity__c = testOpp.Id;
        insert testProject;
    }
    
    @isTest
    private static void runConvertToStageBatchTest() {  
        List<Draft_Revenue_Events__c> listEvents = [SELECT Id FROM Draft_Revenue_Events__c];
        
        Test.setCurrentPage(Page.QSI_CreateRevProPrestageRecords);
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(listEvents);
        QSI_CreatePrestageController ext = new QSI_CreatePrestageController(controller);
        
        Test.startTest();
        ext.runCreatePrestageBatch();      
        Test.stopTest();
        
        ApexClass apexClassBatch = [SELECT Id, Name FROM ApexClass WHERE Name = 'QSI_PrestageBatch' LIMIT 1];
        List<AsyncApexJob> listApexJobBatchs = [SELECT Id, ApexClassId, Status FROM AsyncApexJob WHERE ApexClassId  = :apexClassBatch.Id];
        
        for(AsyncApexJob apexJobBatch : listApexJobBatchs) {
            System.assertNotEquals('Aborted', apexJobBatch.Status);
            System.assertNotEquals('Failed', apexJobBatch.Status);
        }  
    }  

    @isTest
    private static void testGetLegalEntities(){
        Schema.DescribeFieldResult fieldResult = SBQQ__Quote__c.ShipToLegalEntity__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        
        List<Draft_Revenue_Events__c> listEvents = [SELECT Id FROM Draft_Revenue_Events__c];
        Test.setCurrentPage(Page.QSI_CreateRevProPrestageRecords);
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(listEvents);
        QSI_CreatePrestageController controllerInstance = new QSI_CreatePrestageController(controller);
        List<SelectOption> legalEntitiesOptions = controllerInstance.getLegalEntities();

        System.assertEquals(ple.size(), legalEntitiesOptions.size()-1);
    }

    @isTest
    private static void testGetProjectCategories(){
        Schema.DescribeFieldResult fieldResult = pse__Proj__c.QSI_Project_Category__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        
        List<Draft_Revenue_Events__c> listEvents = [SELECT Id FROM Draft_Revenue_Events__c];
        Test.setCurrentPage(Page.QSI_CreateRevProPrestageRecords);
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(listEvents);
        QSI_CreatePrestageController controllerInstance = new QSI_CreatePrestageController(controller);
        List<SelectOption> projectCategoriesOptions = controllerInstance.getProjectCategories();

        System.assertEquals(ple.size(), projectCategoriesOptions.size()-1);
    }

    @isTest
    private static void testGenerateEvents(){
        List<Draft_Revenue_Events__c> listEvents = [SELECT Id FROM Draft_Revenue_Events__c];
        Test.setCurrentPage(Page.QSI_CreateRevProPrestageRecords);
        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(listEvents);
        QSI_CreatePrestageController controllerInstance = new QSI_CreatePrestageController(controller);
       
        pse__Proj__c testProject = new pse__Proj__c();
        testProject = [
            SELECT Id, pse__Region__c, pse__Parent_Project__c FROM pse__Proj__c
            WHERE pse__Parent_Project__c != null LIMIT 1
        ];

        controllerInstance.project = testProject;

        Schema.DescribeFieldResult projectCategoryOpts = pse__Proj__c.QSI_Project_Category__c.getDescribe();
        List<Schema.PicklistEntry> projCategoriesPle = projectCategoryOpts.getPicklistValues();
        String projectCategorySelected = projCategoriesPle[0].getValue();

        controllerInstance.chosenCategory = projectCategorySelected;

        Schema.DescribeFieldResult legalEntityOpts = SBQQ__Quote__c.ShipToLegalEntity__c.getDescribe();
        List<Schema.PicklistEntry> legalOptionsPle = legalEntityOpts.getPicklistValues();
        String legalOptionSelected = legalOptionsPle[0].getValue();

        controllerInstance.chosenEntity = legalOptionSelected;

        Pagereference pageRef = controllerInstance.generateEvents();
        System.assertNotEquals(null, pageRef);
    }
}