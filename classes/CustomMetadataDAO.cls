public class CustomMetadataDAO {
	@testvisible static private Map<string, List<SObject>> customMetadataRecordsMap = new Map<string, List<SObject>>();
    public list<SObject> getCustomMetadataRecords(String query){
        if(!customMetadataRecordsMap.containsKey(query) ){
            customMetadataRecordsMap.put(query, Database.query(query));
        }
        return customMetadataRecordsMap.get(query);
    }
}