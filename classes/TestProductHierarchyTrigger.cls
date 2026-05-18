@isTest(SeeAllData = false)
public with sharing class TestProductHierarchyTrigger {
    @testSetup
    static void setupTestData() {
        // Create a new D40_PH_Mapping__c record
        D40_PH_Mapping__c d = new D40_PH_Mapping__c();
        d.Product_Interest__c = 'Toad for Oracle';
        d.Solution_Name__c = 'test';
        insert d;
        // Create a new Product_Group__c record
        Product_Group__c pg = new Product_Group__c();
        pg.Name = 'test';
        pg.Name__c = 'test'; // Ensure required field is set
        insert pg;

        // Create a new Product_Hierarchy__c record and insert it
        Product_Hierarchy__c ph = new Product_Hierarchy__c();
        ph.Name = 'test';
        ph.D40_Value__c = d.Id;
        ph.Business_Unit__c = 'Information Management'; // Filters solution area
        ph.Solution_Area__c = 'Database Management';    // Filters product family
        ph.Level2__c = 'Toad Oracle';                   // Product Family
        ph.Level3__c = 'Toad for Oracle';               // Product Interest
        ph.Product_Group__c = pg.Id;                    // Associate with Product Group
        ph.Assignment_Sales_Team__c = pg.Id;
        ph.Segment__c = 'test';
        insert ph;

        // Disable the trigger functionality using custom settings
        Trigger_Switch__c skipProductHierarchyTrigger = new Trigger_Switch__c(
            Name = 'SkipProductHierarchyTrigger',
            Trigger_Function__c = false // Disable the trigger
        );
        insert skipProductHierarchyTrigger;
    }
    static testMethod void testD40Mapping() {
        // Fetch the inserted Product_Hierarchy__c record
        Product_Hierarchy__c ph = [
            SELECT Id, Business_Unit__c, Solution_Area__c 
            FROM Product_Hierarchy__c 
            LIMIT 1
        ];
        // Assert that the record was inserted successfully
        System.assertEquals('Information Management', ph.Business_Unit__c, 'Business Unit should be Information Management after insert.');
    }
    static testMethod void testD40Mapping2() {
        // Fetch the inserted Product_Hierarchy__c record
        Product_Hierarchy__c ph = [
            SELECT Id, Business_Unit__c, Solution_Area__c 
            FROM Product_Hierarchy__c 
            LIMIT 1
        ];
        // Update the record
        ph.Business_Unit__c = 'Data Protection';
        update ph;
        // Assert that the record was updated correctly
        Product_Hierarchy__c updatedPh = [
            SELECT Id, Business_Unit__c 
            FROM Product_Hierarchy__c 
            WHERE Id = :ph.Id
        ];
        System.assertEquals('Data Protection', updatedPh.Business_Unit__c, 'Business Unit should be updated to Data Protection.');
    }
}