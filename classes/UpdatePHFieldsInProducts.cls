public class UpdatePHFieldsInProducts {
    //Test class: Test_UpdateProductFieldsBatchable
    public static void createBatch(Set<Id> phId) {//, String BU, String SA, String QPF, String QPI) {       
        String query = 'SELECT id,Product_Hierarchy__c,Product_Business_Unit__c	, Product_Hierarchy__r.Business_Unit__c, Product_Solution_Area__c, Product_Hierarchy__r.Solution_Area__c, Product_Family__c, Product_Hierarchy__r.Level2__c ,Product_Interest__c , Product_Hierarchy__r.Level3__c FROM Product2 where Product_Hierarchy__c IN :phId';
        system.debug(query);
         system.debug(phId);
        String BU='',SA='',QPF='',QPI='';
        //UpdateProductFieldsBatchable batchable = new UpdateProductFieldsBatchable(query,'Product_Business_Unit__c',BU,'Product_Solution_Area__c',SA,'Product_Family__c',QPF,'Product_Interest__c',QPI,phId);
        UpdateProductFieldsBatchable batchable = new UpdateProductFieldsBatchable(query,'Product_Business_Unit__c','Product_Solution_Area__c','Product_Family__c','Product_Interest__c',phId);
	    Id batchInstanceId =	database.executebatch(batchable, 3000);
        system.debug('Batch Instance ID : '+ batchInstanceId);
    }
}