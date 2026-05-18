@isTest
public class SBSupportProductTriggerHandlerTest {
	
    @isTest
    public static void testUpdate(){
        Support_Product__c prod = new Support_Product__c(
        	Name='Test123',
            Siebel_Row_Id__c='Tets123'
        );
        insert prod;
        prod.Stage__c = 'Full Support';
        try{
            update prod;
        }catch(Exception e){}
    }
    
    public static testmethod void testInsert(){
        Support_Product__c prod = new Support_Product__c(
        	Name='Test123',
            Siebel_Row_Id__c='Tets123',
            Stage__c = 'Full Support'
        );
        
        try{
	        insert prod;
        }catch(Exception e){}
    }
    
    public static testmethod void testValid(){
        Support_Product__c prod = new Support_Product__c(
        	Name='Test123',
            Siebel_Row_Id__c='Tets123',
            Type__c = 'Software', 
            Portal_Functionality__c='Full'            
        );
        insert prod;
        
        Support_Product_Version__c ver = new Support_Product_Version__c(
        	Name='Something',
            Support_Product__c = prod.id);
        insert ver;
        
        Support_Sub_Product__c sub = new Support_Sub_Product__c(
        	Name='None',
        	Support_Product__c = prod.id);
        insert sub;
        
        Support_Sub_Product_Module__c mod = new Support_Sub_Product_Module__c(
        	Name='Customer Closed',
        	Support_Product__c = prod.id,
        	Support_Sub_Product__c = sub.id);
        insert mod;
        
        prod.Stage__c = 'Full Support';
        update prod;
    }
    
}