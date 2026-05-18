@isTest public class CustomMetadataDAOTest {
    static testMethod void testGetMetadata(){
        List<SObject> customMetadataRecords;
        Test.startTest();
        	customMetadataRecords = new CustomMetadataDAO().getCustomMetadataRecords('select id,Label,DeveloperName,Object_Name__c,Number_Of_Days__c,Do_Auto_Purge__c from AutoPurgeBatchSettings__mdt  where  Do_Auto_Purge__c=true');
        Test.stopTest();
       // System.assertEquals([select id,Label,DeveloperName,Object_Name__c,Number_Of_Days__c,Do_Auto_Purge__c from AutoPurgeBatchSettings__mdt  where  Do_Auto_Purge__c=true].size(), customMetadataRecords.size(),'Size Should Match');
    }
    public static void setMetadata(string query, List<SObject> records){
     	   CustomMetadataDAO.customMetadataRecordsMap.put(query, records);
    }
}