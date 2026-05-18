@isTest
public class Test_UpdateProductFieldsBatchable {
    @isTest static void testUpdateProductFieldsBatchable(){

        
        Product_Hierarchy__c ph = new 	Product_Hierarchy__c(Name = 'Test Product Hierarchy', Product_Group__c='Test Product Hierarchy',
                                     Segment__c = 'Test PH Segment', Business_Unit__c = 'Platform Management', 
                                     Solution_Area__c = 'Microsoft Platform Management',Level2__c='UC Migration',Level3__c='Content Migrator SharePoint');
        insert ph;
                 Product2 prod2= new Product2(Name = 'Test Product - OneTime',
                                     Description = 'Test Product', Product_Hierarchy__c = ph.Id);
        insert prod2;
        
        insert new Trigger_Switch__c(Name='SkipProductHierarchyTrigger',Trigger_Function__c=false);
        
        Test.startTest();
		Set<Id> phId = new set<Id>();
        phId.add(ph.Id);
        UpdatePHFieldsInProducts.createBatch(phId);//, 'Data Protection and Unified Endpoint Management', 'Data Protection',                                             'NetVault', 'NetVault Backup'); 

        	ph.Business_Unit__c = 'Data Protection and Unified Endpoint Management';
        	ph.Solution_Area__c = 'Data Protection';
        	ph.Level2__c = 'NetVault';
        	ph.Level3__c = 'NetVault Backup';
        	update ph;
        
        Test.stopTest();

    }
     @isTest static void testUpdateProductFieldsBatchable_Skip(){
         
        
        Product_Hierarchy__c ph = new 	Product_Hierarchy__c(Name = 'Test Product Hierarchy', Product_Group__c='Test Product Hierarchy',
                                     Segment__c = 'Test PH Segment', Business_Unit__c = 'Platform Management', 
                                     Solution_Area__c = 'Microsoft Platform Management',Level2__c='UC Migration',Level3__c='Content Migrator SharePoint');
        insert ph;
                 Product2 prod2= new Product2(Name = 'Test Product - OneTime',
                                     Description = 'Test Product', Product_Hierarchy__c = ph.Id);
        insert prod2;
        
        insert new Trigger_Switch__c(Name='SkipProductHierarchyTrigger',Trigger_Function__c=true);
        
        Test.startTest();
		Set<Id> phId = new set<Id>();
        phId.add(ph.Id);
        UpdatePHFieldsInProducts.createBatch(phId);//, 'Data Protection and Unified Endpoint Management', 'Data Protection', 'NetVault', 'NetVault Backup'); 

        	ph.Business_Unit__c = 'Data Protection and Unified Endpoint Management';
        	ph.Solution_Area__c = 'Data Protection';
        	ph.Level2__c = 'NetVault';
        	ph.Level3__c = 'NetVault Backup';
        	update ph;
        
        Test.stopTest();
     }
}