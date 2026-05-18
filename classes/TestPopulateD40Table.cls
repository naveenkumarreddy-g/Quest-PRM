@isTest
public class TestPopulateD40Table {
    
    static testMethod void testPopulateD40Table() {
        
        Test.startTest();
        
        D40_PIPG_MAPPING__c d = new D40_PIPG_MAPPING__c();
        d.D40_Value__c = 'test';
        d.Lead_Product_Group__c = 'test';
        d.Product_Hierarchy_Group__c = 'test';
        d.Product_Interest__c = 'test';
        insert d;
        
        Product_Interest__c p2 = new Product_Interest__c();
        p2.name = d.product_interest__c;
        insert p2;
        
        Product_Group__c g = new Product_Group__c();
        g.name = d.Lead_Product_Group__c;
        insert g;
        
        Product_Hierarchy__c h = new Product_Hierarchy__c();
        h.name = d.Product_Hierarchy_Group__c;
        //h.Level1__c = 'test1';
        //h.Level2__c = 'test2';
        //h.Level3__c = 'test3';
        //h.Product_Group__c = 'testg';

        h.Business_Unit__c = 'Platform Management';//'Information Management';	//Filters solution area
        h.Solution_Area__c = 'Microsoft Platform Management';//'Database Management';  //Filters product family
        h.Level2__c = 'AD Auditing and Compliance';//'Toad Oracle';			//Product Family, filters product interest
        h.Level3__c = 'Auditing for SAP';//'Toad for Oracle';		//Product Interest
        h.Product_Group__c = g.Id;
        h.Assignment_Sales_Team__c =g.Id;
        insert h;
        
        PopulateD40Table.populateD40();
        
        Test.stopTest();
    }
}